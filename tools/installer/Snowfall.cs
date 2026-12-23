using System;
using System.Windows;
using System.Windows.Media;
using System.Windows.Media.Animation;

// A single, input-transparent layer. WPF drives the short animation and releases
// its clock when it ends. No timers or rendering callbacks run between entries.
internal sealed class Snowfall : FrameworkElement
{
    public const double Seconds = 2.8;
    static readonly DependencyProperty TimeProperty = DependencyProperty.Register(
        "Elapsed", typeof(double), typeof(Snowfall),
        new FrameworkPropertyMetadata(0.0, FrameworkPropertyMetadataOptions.AffectsRender));

    struct Flake {
        public double X, Y, Size, Speed, Phase, Delay;
        public bool Crystal;
    }
    readonly Flake[] flakes = new Flake[174];
    readonly Brush halo;
    readonly Pen ice;
    readonly Geometry crystal;

    public Snowfall() {
        IsHitTestVisible=false;
        Focusable=false;
        ClipToBounds=true;
        SnapsToDevicePixels=false;
        Visibility=Visibility.Collapsed;
        var random=new Random(731);
        for(int i=0;i<flakes.Length;i++) {
            double depth=Math.Pow(random.NextDouble(),2);
            flakes[i]=new Flake {
                X=random.NextDouble(), Y=random.NextDouble(),
                Size=1.2+3.4*depth,
                Speed=59+117*depth+random.NextDouble()*23,
                Phase=2*Math.PI*random.NextDouble(),
                Delay=random.NextDouble()*.45, Crystal=i%13==0
            };
        }
        var glow=new RadialGradientBrush();
        glow.GradientStops.Add(new GradientStop(Colors.White,0));
        glow.GradientStops.Add(new GradientStop(Color.FromArgb(206,232,247,255),.28));
        glow.GradientStops.Add(new GradientStop(Color.FromArgb(86,118,175,225),.51));
        glow.GradientStops.Add(new GradientStop(Color.FromArgb(0,156,210,249),1));
        glow.Freeze();
        halo=glow;
        // Six branching arms, centred on the origin.
        var arms=new GeometryGroup();
        for(int i=0;i<6;i++) {
            var arm=Geometry.Parse("M0,0 L0,-8 M-2.2,-6.5 L0,-4.6 L2.2,-6.5").Clone();
            arm.Transform=new RotateTransform(i*60);
            arms.Children.Add(arm);
        }
        arms.Freeze();
        crystal=arms;
        ice=new Pen(Brushes.White,1.15) {StartLineCap=PenLineCap.Round,EndLineCap=PenLineCap.Round};
        ice.Freeze();
    }

    public void Play() {
        Visibility=Visibility.Visible;
        var move=new DoubleAnimation(0,Seconds,TimeSpan.FromSeconds(Seconds)) {FillBehavior=FillBehavior.Stop};
        move.Completed+=delegate { Stop(); };
        BeginAnimation(TimeProperty,move);
    }
    public void Stop() {
        BeginAnimation(TimeProperty,null);
        Visibility=Visibility.Collapsed;
    }
    public void PreviewFrame(double seconds) {
        SetValue(TimeProperty,seconds);
        Visibility=seconds>0 ? Visibility.Visible : Visibility.Collapsed;
    }
    static double Ease(double t) {
        t=Math.Max(0,Math.Min(1,t));
        return t*t*(3-2*t);
    }

    protected override void OnRender(DrawingContext dc) {
        double t=(double)GetValue(TimeProperty);
        double width=ActualWidth, height=ActualHeight;
        if (t<=0 || t>=Seconds || width<=0 || height<=0) return;
        int count=Math.Min(flakes.Length,Math.Max(54,(int)(width*height/5100)));
        for(int i=0;i<count;i++) {
            Flake f=flakes[i];
            double age=t-f.Delay;
            if (age<=0) continue;
            double y=f.Y*(height+280)-280+age*f.Speed;
            if (y < -24 || y > height+24) continue;
            double x=f.X*(width+110)-85+age*27+(8+f.Size*3.5)*Math.Sin(age*2+f.Phase);
            double fade=Ease(age/.32)*Ease((Seconds-t-.38*f.Y)/.85);
            double radius=f.Size*(.92+.08*Math.Sin(age*4+f.Phase));
            if (fade<=0) continue;
            dc.PushOpacity(fade*(.58+.40*radius/4.6));
            var center=new Point(x,y);
            double glow=f.Crystal ? 12+radius : radius*2.85;
            dc.DrawEllipse(halo,null,center,glow,glow);
            if (f.Crystal) {
                dc.PushTransform(new TranslateTransform(x,y));
                dc.PushTransform(new RotateTransform(f.Phase*57+age*35));
                dc.DrawGeometry(null,ice,crystal);
                dc.Pop();
                dc.Pop();
            } else {
                dc.DrawEllipse(Brushes.White,null,center,radius,radius);
            }
            dc.Pop();
        }
    }
}
