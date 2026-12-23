using System;
using System.Collections.Generic;
using System.IO;
using System.Media;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Media.Animation;
using Data = System.Collections.Generic.Dictionary<string,object>;

internal sealed partial class Installer
{
    readonly Dictionary<string,object> standard = new Dictionary<string,object>();
    readonly Dictionary<string,string> night = new Dictionary<string,string> {
        {"Surface","#E9F9FCFF"}, {"Line","#94D3E0F3"}, {"Inset","#DDE5EDFA"},
        {"AccentInk","#3458A2"}, {"Accent","#547ACD"}, {"AccentSoft","#DFEBFF"},
        {"PrimaryBg","#284882"}, {"PrimaryHover","#3761AA"},
        {"RailTitle","#FFFBF3"}, {"RailLabel","#DBE9FF"}, {"RailInset","#98112A51"},
        {"RailPanel","#A0172B46"}, {"RailText","#FFFFFF"},
        {"HeadingInk","#FFFFFF"}, {"HintInk","#E4EEFF"},
        {"SignatureInk","#FFFFFF"}, {"SealBackground","#28436D9D"}, {"SealInk","#D8EAFF"},
        {"NavActive","#535D97E4"}, {"Text3","#465D75"},
        {"Warn","#3269A8"}, {"WarnSoft","#F2E1EFFF"}, {"WarnInk","#194579"},
        {"CaptionBg","#D71B3556"}, {"CaptionInk","#E3F1FF"}, {"StatusInk","#FFFFFF"}
    };
    Snowfall snow;
    SoundPlayer cue;
    bool winter, paused;
    LinearGradientBrush signaturePaper;
    static readonly Color[] signatureNight = {
        Color.FromArgb(235,21,43,74), Color.FromArgb(229,33,61,99), Color.FromArgb(223,45,80,126)
    };
    MediaPlayer player;
    string trackPath;
    ImageBrush scene, portrait;
    System.Threading.Tasks.Task<ImageBrush> pendingScene;

    // These are PC preferences only. Reopening with runas may use a different
    // Windows profile, so pass the current mode explicitly for that launch.
    string ThemeFile {get {return Path.Combine(host.DataDir,"theme.txt");}}
    string ThemeMode {get {return !winter ? "default" : paused ? "winter-paused" : "winter";}}
    string ThemeArgument {get {return "--theme="+ThemeMode;}}

    void SaveTheme() {
        if (preview) return;
        try {
            Directory.CreateDirectory(host.DataDir);
            File.WriteAllText(ThemeFile,ThemeMode,System.Text.Encoding.ASCII);
        } catch (Exception ex) {
            if (!(ex is IOException || ex is UnauthorizedAccessException)) throw;
            SetStatus(L("主题偏好未能保存，下次启动时可能无法恢复。"),WarnColor);
        }
    }

    void RestoreTheme(string[] args) {
        const string prefix="--theme=";
        string mode=null;
        if (args.Length==1 && args[0].StartsWith(prefix,StringComparison.Ordinal))
            mode=args[0].Substring(prefix.Length);
        else {
            try {if (File.Exists(ThemeFile)) mode=File.ReadAllText(ThemeFile).Trim();}
            catch (IOException) {return;}
            catch (UnauthorizedAccessException) {return;}
        }
        if (mode!="winter" && mode!="winter-paused") return;
        try {
            SetTheme(true,true);
            UI<TextBox>("NameEntry").Text="Setsuna";
            paused=mode=="winter-paused";
            MusicLabel();
        } catch (Exception) {
            SetTheme(false,true);
            SetStatus(L("主题资源加载失败。"),WarnColor);
        }
    }

    static ImageBrush Artwork(string name) {
        var image=new BitmapImage();
        using (var stream=Host.Resource(name)) {
            image.BeginInit();
            image.CacheOption=BitmapCacheOption.OnLoad;
            image.StreamSource=stream;
            image.EndInit();
        }
        image.Freeze();
        var brush=new ImageBrush(image) {Stretch=Stretch.UniformToFill,AlignmentX=AlignmentX.Center,AlignmentY=AlignmentY.Bottom};
        brush.Freeze();
        return brush;
    }
    void WireAbout() {
        foreach(var key in night.Keys) standard.Add(key,win.Resources[key]);
        standard.Add("CaptionPadding",win.Resources["CaptionPadding"]);
        standard.Add("TilePadding",win.Resources["TilePadding"]);
        var bar=UI<Border>("Signature");
        signaturePaper=(LinearGradientBrush)bar.Background;
        bar.SizeChanged+=delegate {
            // Keep the title and composer visible even at the minimum window width.
            Show("TrackMeter",bar.ActualWidth>=640);
            Show("TrackTime",bar.ActualWidth>=572);
            Show("SnowSeal",bar.ActualWidth>=520);
        };
        var field=UI<TextBox>("NameEntry");
        // Start decoding off the UI thread while the user is entering the name.
        field.GotKeyboardFocus+=delegate {
            if (!preview && scene==null && pendingScene==null)
                pendingScene=System.Threading.Tasks.Task.Run(()=>Artwork("winter"));
        };
        field.TextChanged+=delegate {
            bool match=String.Equals(field.Text.Trim(),"Setsuna",StringComparison.Ordinal);
            if (winter==match) return;
            try { SetTheme(match); }
            catch(Exception) {
                SetTheme(false);
                SetStatus(L("主题资源加载失败。"),WarnColor);
                return;
            }
            SaveTheme();
        };
        B("ResetTheme").Click+=delegate {field.Clear();};
        B("PlayPause").Click+=delegate {
            if (!winter) return;
            if (player==null && !preview) StartMusic();
            else {
                paused=!paused;
                if (player!=null) {
                    if(paused) player.Pause(); else player.Play();
                }
            }
            MusicLabel();
            SaveTheme();
        };
        win.Closed+=delegate {
            StopMusic();
            if (snow!=null) snow.Stop();
            if (cue!=null) {
                cue.Stop();
                cue.Stream.Dispose();
                cue.Dispose();
            }
        };
    }

    void ThemeTransition(bool on) {
        if (!on) {
            if (snow!=null) snow.Stop();
            if (!preview && cue!=null) cue.Stop();
            return;
        }
        if (snow==null) {
            snow=new Snowfall();
            Grid.SetColumnSpan(snow,2);
            UI<Grid>("Workspace").Children.Add(snow);
        }
        if (!preview && SystemParameters.ClientAreaAnimation) snow.Play();
        // The cue is independent of the looping music and only runs on entry.
        try {
            if (cue==null) {
                cue=new SoundPlayer(Host.Resource("selection"));
                cue.Load();
            }
            if (!preview) cue.Play();
        } catch (Exception ex) {
            if (!(ex is IOException || ex is InvalidOperationException ||
                  ex is System.ComponentModel.Win32Exception || ex is TimeoutException)) throw;
            System.Diagnostics.Trace.WriteLine(ex.Message);
        }
    }

    // Keep layout, focus and scrolling live. Retarget a fade from its displayed
    // value, including when the user edits the name again before it has settled.
    static void BlendColor(Animatable owner, DependencyProperty property, Color from, Color to, int ms, int delay=0) {
        if (ms==0 || from==to) return;
        // An animation clock starts on the next compositor tick. Keep the current
        // color as the base value until then, even if a second transition starts.
        owner.SetValue(property,from);
        var tween=new ColorAnimation(from,to,TimeSpan.FromMilliseconds(ms)) {
            EasingFunction=new SineEase { EasingMode=EasingMode.EaseInOut },
            BeginTime=TimeSpan.FromMilliseconds(delay)
        };
        tween.Completed+=delegate {
            owner.SetValue(property,to);
            owner.BeginAnimation(property,null);
        };
        owner.BeginAnimation(property,tween);
    }

    void BlendLayer(string name, bool show, int ms, int hold=0) {
        var part=UI<UIElement>(name);
        double from=part.Opacity, to=show?1:0;
        part.BeginAnimation(UIElement.OpacityProperty,null);
        part.Opacity=from;
        bool controls=name=="PlayerControls";
        if (controls) {
            part.IsHitTestVisible=show;
            part.Visibility=Visibility.Visible;
        }
        if (ms==0 || from==to) {
            part.Opacity=to;
            if (controls && !show) part.Visibility=Visibility.Hidden;
            return;
        }
        if (from>0 && from<1) hold=0;
        var fade=new DoubleAnimation(from,to,TimeSpan.FromMilliseconds(ms-hold)) {
            BeginTime=TimeSpan.FromMilliseconds(hold),
            EasingFunction=new SineEase { EasingMode=EasingMode.EaseInOut }
        };
        fade.Completed+=delegate {
            if (part.Opacity!=to) return;
            part.Opacity=to;
            part.BeginAnimation(UIElement.OpacityProperty,null);
            if (controls && !winter) part.Visibility=Visibility.Hidden;
        };
        part.BeginAnimation(UIElement.OpacityProperty,fade);
    }

    void BlendTheme(bool on, int ms) {
        double progress=UI<Grid>("WinterScene").Opacity;
        bool reversing=progress>0 && progress<1;
        if (ms>0 && reversing)
            ms=(int)(ms*Math.Sqrt(on ? 1-progress : progress));
        foreach(var pair in night) {
            var before=(SolidColorBrush)win.Resources[pair.Key];
            var after=(SolidColorBrush)(on ? ColorOf(pair.Value) : standard[pair.Key]);
            if (ms>0) {
                after=after.Clone();
                // Inverting text over a light-to-dark background for the entire
                // dissolve would wash it out. Cross the midpoint in a shorter beat.
                bool invert=pair.Key=="RailTitle" || pair.Key=="RailText" || pair.Key=="RailLabel" ||
                    pair.Key=="HeadingInk" || pair.Key=="HintInk" || pair.Key=="SignatureInk" ||
                    pair.Key=="StatusInk" || pair.Key=="CaptionInk";
                int delay=invert && !reversing ? ms*(on ? 50 : 29)/100 : 0;
                BlendColor(after,SolidColorBrush.ColorProperty,before.Color,after.Color,
                    invert && !reversing ? ms/5 : ms,delay);
            }
            win.Resources[pair.Key]=after;
        }

        var bar=UI<Border>("Signature");
        var beforePaper=(LinearGradientBrush)bar.Background;
        var afterPaper=signaturePaper.Clone();
        for(int i=0;i<afterPaper.GradientStops.Count;i++) {
            var stop=afterPaper.GradientStops[i];
            if (on) stop.Color=signatureNight[i];
            BlendColor(stop,GradientStop.ColorProperty,beforePaper.GradientStops[i].Color,stop.Color,ms);
        }
        bar.Background=afterPaper;

        BlendLayer("WinterScene",on,ms);
        BlendLayer("FooterPaper",!on,ms);
        BlendLayer("BrandMark",!on,ms);
        BlendLayer("WinterMark",on,ms);
        // Exchange the two wordmarks and the music controls without superimposing text.
        int first=ms*45/100, second=ms*35/100;
        BlendLayer("BrandName",!on,on?first:ms,on?0:second);
        BlendLayer("WinterName",on,on?ms:first,on?second:0);
        BlendLayer("Staff",!on,on?first:ms,on?0:second);
        BlendLayer("InkLine",!on,ms);
        BlendLayer("TrackInfo",on,on?ms:first,on?second:0);
        BlendLayer("PlayerControls",on,on?ms:first,on?second:0);
    }

    void SetTheme(bool on, bool restoring=false) {
        if (on && scene==null) {
            portrait=Artwork("portrait");
            scene=pendingScene==null ? Artwork("winter") : pendingScene.GetAwaiter().GetResult();
            pendingScene=null;
            UI<Grid>("WinterScene").Background=scene;
            UI<Border>("WinterMark").Background=portrait;
        }
        winter=on;
        // These affect the card and log pages only. The About page has fixed padding.
        win.Resources["CaptionPadding"]=on ? (object)new Thickness(15,10,15,10) : standard["CaptionPadding"];
        win.Resources["TilePadding"]=on ? (object)new Thickness(22,15,22,16) : standard["TilePadding"];
        bool animate=!restoring && !preview && win.IsVisible && SystemParameters.ClientAreaAnimation;
        BlendTheme(on,animate ? (on?680:460) : 0);
        win.Icon=on ? portrait.ImageSource : null;
        paused=false;
        if (restoring) return;
        ThemeTransition(on);
        if (!on) StopMusic();
        else if (!preview) StartMusic();
        MusicLabel();
        if (!on || !paused) SetStatus(L(titles[activePage]),IdleColor);
    }

    void MusicLabel() { B("PlayPause").Content=paused ? L("播放") : L("暂停"); }
    void StartMusic() {
        StopMusic();
        try {
            // MediaPlayer needs a file URI. Extract only the track, never the device runtime.
            trackPath=Path.Combine(Path.GetTempPath(),"CrazyLantern-"+Guid.NewGuid().ToString("N")+".mp3");
            using (var file=new FileStream(trackPath,FileMode.CreateNew,FileAccess.Write,FileShare.None))
            using (var src=Host.Resource("answer")) src.CopyTo(file);
            var current=new MediaPlayer {Volume=0.36,IsMuted=preview};
            player=current;
            paused=false;
            current.MediaEnded+=delegate {
                if (player!=current || !winter || paused) return;
                current.Position=TimeSpan.Zero;
                current.Play();
            };
            current.MediaFailed+=delegate {
                if (player==current) CannotPlay();
            };
            current.Open(new Uri(trackPath,UriKind.Absolute));
            current.Play();
        } catch (Exception) { CannotPlay(); }
    }
    void CannotPlay() {
        StopMusic();
        paused=true;
        MusicLabel();
        SetStatus(L("音乐播放失败，请检查 Windows 媒体组件。"),WarnColor);
    }
    void StopMusic() {
        var old=player;
        player=null;
        if(old!=null) old.Close();
        if(trackPath==null) return;
        try { File.Delete(trackPath); }
        catch(IOException) {} catch(UnauthorizedAccessException) {}
        trackPath=null;
    }

    Rect PositionOf(string name) {
        var item=UI<FrameworkElement>(name);
        return new Rect(item.TranslatePoint(new Point(),(UIElement)win.Content),item.RenderSize);
    }

    void PreviewAbout(string dir, Data selected) {
        var field=UI<TextBox>("NameEntry");
        var choice=UI<ComboBox>("LanguageChoice");
        if(!UI<StackPanel>("About").IsAncestorOf(B("License")) || T("PageTitle").Text!="关于软件")
            throw new InvalidOperationException("About page missing");
        Snapshot(dir,"about");
        var inputBox=PositionOf("NameEntry");
        var profileList=PositionOf("Profiles");
        field.Text="Ogiso";
        if (winter) throw new InvalidOperationException("Wrong answer accepted");
        field.Text="Setsuna";
        if (!winter || portrait.ImageSource.Width<=0 || player!=null)
            throw new InvalidOperationException("Theme preview failed");
        Snapshot(dir,"winter");
        if (PositionOf("NameEntry")!=inputBox || PositionOf("Profiles")!=profileList)
            throw new InvalidOperationException("Theme changed the About layout");
        if (!cue.IsLoadCompleted || snow.IsHitTestVisible || UI<Border>("FooterPaper").Opacity!=0)
            throw new InvalidOperationException("Winter transition resources missing");
        snow.PreviewFrame(0.85);
        Snapshot(dir,"winter-snow");
        snow.PreviewFrame(0);
        Navigate(0);
        Show("Elevation",true);
        T("Admin").Text="普通权限";
        B("Reload").IsEnabled=false;
        Snapshot(dir,"winter-card");
        UI<ScrollViewer>("Scroll").ScrollToBottom();
        Snapshot(dir,"winter-card-bottom");
        Navigate(1);Snapshot(dir,"winter-camera");
        Navigate(4);
        B("PlayPause").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        choice.SelectedIndex=1;
        if (!paused || (string)B("PlayPause").Content!="Play" || !winter || T("PageTitle").Text!="About" ||
            (string)B("License").Content!="Runtime license" || selected!=card || UI<ComboBox>("Targets").SelectedIndex!=0 ||
            !UI<CheckBox>("Idle").IsChecked.GetValueOrDefault() || !B("Disable").IsEnabled)
            throw new InvalidOperationException("Language change affected an active session");
        Snapshot(dir,"winter-en");
        Navigate(5); Snapshot(dir,"features-winter-en");
        Navigate(4);
        B("ResetTheme").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if (winter || player!=null || field.Text!="" || UI<Image>("BrandCrystal").Visibility!=Visibility.Visible ||
            snow.Visibility!=Visibility.Collapsed || UI<Border>("FooterPaper").Opacity!=1 ||
            UI<Border>("CardReminder").Padding.Left!=0)
            throw new InvalidOperationException("Reset failed");
        Snapshot(dir,"about-en");
        PreviewCalibration(dir);
        Navigate(5);Snapshot(dir,"features-en");
        Navigate(3);Snapshot(dir,"guide-en");
        Navigate(1);Snapshot(dir,"camera-en");
        Overlay(dir,"disable-en",BuildBootConfirm(false,"Demo"));
        Navigate(0);Snapshot(dir,"card-en");
        Show("StartupNotice",true);Snapshot(dir,"notice-en");
        B("NoticeLanguage").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if (english || choice.SelectedIndex!=0 || (string)B("License").Content!="查看运行库许可")
            throw new InvalidOperationException("Language reset failed");
        Show("StartupNotice",false);
        Navigate(4);
        win.Width=800;win.Height=410;
        UI<ScrollViewer>("Scroll").ScrollToBottom();
        Snapshot(dir,"about-small");
        inputBox=PositionOf("NameEntry");
        field.Text="Setsuna";
        Snapshot(dir,"winter-small");
        if (PositionOf("NameEntry")!=inputBox || PositionOf("Composer").Right>PositionOf("PlayPause").Left)
            throw new InvalidOperationException("Narrow signature layout changed or artist clipped");
        choice.SelectedIndex=1;
        Snapshot(dir,"winter-small-en");
        field.Clear();
    }
}
