using System;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Media;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Markup;
using System.Windows.Media;
using System.Windows.Media.Animation;
using System.Windows.Media.Effects;
using System.Windows.Media.Imaging;
using Shape = System.Windows.Shapes.Shape;
using Glyph = System.Windows.Shapes.Path;
using Microsoft.Win32;
using Data = System.Collections.Generic.Dictionary<string,object>;

internal sealed partial class Installer
{
    const string RepositoryUrl = "https://github.com/UUhiteCat/R52-Setsuna";
    readonly Host host = new Host();
    readonly Window win;
    readonly string[] pages = {"Card", "Cam", "Log", "Help", "About", "Features", "Calibration", "Crm"};
    readonly string[] titles = {"存储卡", "机身 BOOT", "操作记录", "使用说明", "关于软件", "功能简介", "DGO 黑电平矫正", "达芬奇 CRM 修复"};
    readonly string[] hints = {
        "使用读卡器管理启动卡和 V7.4.3 插件文件，无需连接相机。",
        "通过 USB 读取机身版本，查询或更改启动设置。",
        "查看本次操作和保存在电脑上的记录。",
        "按顺序完成安装或移除，避免启动卡与机身状态不匹配。",
        "切换界面语言，查看运行库许可和开发者信息。",
        "了解 CrazyLantern V7.4.3 为 EOS R5 Mark II 添加的拍摄与监看功能。",
        "使用本机暗场在电脑上制作校正文件。卡包已有默认值，个性化校正可按需进行。",
        "扩大 DaVinci Resolve 的 Canon RAW 解码缓冲区，改善 8K Open Gate 素材的 Full 解码。"
    };
    readonly string logName = "Session-" + DateTime.Now.ToString("yyyyMMdd-HHmmss-fff") + ".txt";
    List<Data> cards = new List<Data>();
    Data card, camera;
    Data identity;
    bool busy, preview, hasRefreshed;
    T UI<T>(string id) where T : class { return (T)win.FindName(id); }
    Button B(string id) { return UI<Button>(id); }
    TextBlock T(string id) { return UI<TextBlock>(id); }
    static Brush ColorOf(string hex) { return (Brush)new BrushConverter().ConvertFromString(hex); }
    static string S(Data d, string k) { return d == null || !d.ContainsKey(k) ? "" : Convert.ToString(d[k]); }
    static bool Yes(Data d, string k) { return d != null && d.ContainsKey(k) && d[k] is bool && (bool)d[k]; }
    static string[] Values(Data d, string k) { return ((IEnumerable)d[k]).Cast<object>().Select(x => (string)x).ToArray(); }
    static string GB(object value) { return (Convert.ToDouble(value) / 1000000000).ToString("0.0", CultureInfo.InvariantCulture) + " GB"; }
    string Label(Data d) {
        return S(d,"drive") + ":    " + (String.IsNullOrWhiteSpace(S(d,"label")) ? L("无卷标") : S(d,"label")) + "     " + GB(d["capacity"]) + L("   ·   磁盘 ") + S(d,"disk");
    }
    void Show(string id, bool on) { UI<UIElement>(id).Visibility = on ? Visibility.Visible : Visibility.Collapsed; }

    // Palette shared with Main.xaml. Tone = background, dot / glyph, text.
    const string OkColor = "#16A06A", BadColor = "#D9443F", BusyColor = "#2B8FE8", IdleColor = "#A3A8B1", WarnColor = "#E08A00";
    static readonly Dictionary<string,string[]> Tones = new Dictionary<string,string[]> {
        {"neutral", new[]{"#EBEDF0", "#A3A8B1", "#545B66"}},
        {"ok",      new[]{"#E6F6EE", "#16A06A", "#0E7A4F"}},
        {"bad",     new[]{"#FDECEC", "#D9443F", "#B4312C"}},
        {"info",    new[]{"#E8F3FE", "#2B8FE8", "#1769B8"}},
        {"warn",    new[]{"#FFF4DC", "#E08A00", "#8F5A00"}},
    };
    void Chip(string box, string dot, string label, string tone, string text) {
        var t = Tones[tone];
        UI<Border>(box).Background = ColorOf(t[0]);
        UI<Shape>(dot).Fill = ColorOf(t[1]);
        T(label).Foreground = ColorOf(t[2]);
        T(label).Text = text;
    }
    void Hero(string tone) {
        var t = Tones[tone];
        UI<Border>("HeroIcon").Background = ColorOf(t[0]);
        var glyph = UI<Glyph>("HeroGlyph");
        glyph.Stroke = ColorOf(tone=="neutral" ? "#545B66" : t[1]);
        glyph.Data = (Geometry)win.FindResource(tone=="bad" ? "GWarn" : "GCamera");
    }
    // Rail step marker: done, current, todo or bad.
    void Step(string name, int number, string state, string note) {
        bool done = state=="done";
        UI<UIElement>("Tick"+name).Visibility = done ? Visibility.Visible : Visibility.Collapsed;
        var num = T("Num"+name);
        num.Visibility = done ? Visibility.Collapsed : Visibility.Visible;
        num.Text = state=="bad" ? "!" : number.ToString(CultureInfo.InvariantCulture);
        num.Foreground = ColorOf(state=="current" ? "#1769B8" : state=="bad" ? "#B4312C" : "#8A909A");
        var dot = UI<Border>("Dot"+name);
        dot.Background = ColorOf(done ? OkColor : state=="current" ? "#E8F3FE" : state=="bad" ? "#FDECEC" : "#FFFFFF");
        dot.BorderBrush = ColorOf(done ? OkColor : state=="current" ? BusyColor : state=="bad" ? BadColor : "#D3D6DC");
        T("Note"+name).Text = note;
    }
    // The next suggested action is drawn as the primary button.
    void Emphasize(string id, bool primary) {
        var style = (Style)win.FindResource(primary ? (object)"Primary" : typeof(Button));
        if (B(id).Style != style) B(id).Style = style;
    }
    void SetStatus(string message, string color) {
        T("StatusText").Text = message.Replace("\r"," ").Replace("\n"," ");
        T("StatusText").ToolTip = message;
        UI<Shape>("StatusDot").Fill = ColorOf(color);
    }
    void Record(string msg, bool failed = false, string summary = null) {
        SetStatus(summary ?? msg, failed ? BadColor : OkColor);
        string line = DateTime.Now.ToString("HH:mm:ss") + "    " + msg + Environment.NewLine;
        var history = UI<TextBox>("History");
        history.AppendText(line); history.ScrollToEnd();
        if (!preview) {
            try {
                Directory.CreateDirectory(host.DataDir);
                File.AppendAllText(Path.Combine(host.DataDir,logName), line, Encoding.UTF8);
            } catch (Exception) { T("LogPath").Text = L("电脑记录目录不可写。当前会话的消息只显示在此处。"); }
        }
    }
    void OnClick(string id, Func<Task> fn) { B(id).Click += async (s,e) => await Run(fn); }
    async Task Run(Func<Task> fn) {
        if (busy || preview) return;
        busy = true;
        UI<FrameworkElement>("Pages").IsEnabled = UI<FrameworkElement>("Navigation").IsEnabled = false;
        Show("Progress",true);
        try { await fn(); }
        catch(CardDiagnosticException ex) {
            var dialog=CardFailure(ex, Clipboard.SetText);
            SystemSounds.Exclamation.Play();
            dialog.ShowDialog();
        }
        catch(Exception ex) {
            string message=LocalError(ex.Message);
            Record(message,true);
            Alert(L("操作未完成"),L("操作未完成"),message,"bad");
        } finally {
            Show("Progress",false);
            UI<FrameworkElement>("Pages").IsEnabled = UI<FrameworkElement>("Navigation").IsEnabled = true;
            busy = false; Update();
        }
    }
    async Task<Data> Job(string message, Data job) {
        SetStatus(message,BusyColor);
        T("BusyText").Text=message;
        PrepareCardRequest(job,Assembly.GetExecutingAssembly().Location);
        return await Task.Run(() => host.Run(job));
    }
    void PrepareCardRequest(Data job, string program) {
        if (!Host.IsCardOperation(job)) return;
        object selected;
        var target=job.TryGetValue("card",out selected) ? selected as Data : null;
        string drive=S(target,"drive").TrimEnd(':','\\','/');
        job["english"]=english;
        // String comparison only. Do not query a drive or send the program path.
        job["running_from_card"]=drive.Length==1 &&
            String.Equals(Path.GetPathRoot(program),drive+":\\",StringComparison.OrdinalIgnoreCase);
    }

    bool Compatible { get { return Yes(identity,"compatible") && S(identity,"version")=="1.3.2" && S(identity,"device")!=""; } }
    int activePage = -1;
    void Reveal(FrameworkElement element) {
        if (preview || !SystemParameters.ClientAreaAnimation || !win.IsVisible) return;
        var ease = new QuadraticEase { EasingMode=EasingMode.EaseOut };
        var shift = new TranslateTransform();
        element.RenderTransform=shift;
        var fade = new DoubleAnimation(.2,1,TimeSpan.FromMilliseconds(160)) { EasingFunction=ease, FillBehavior=FillBehavior.Stop };
        var slide = new DoubleAnimation(9,0,TimeSpan.FromMilliseconds(210)) { EasingFunction=ease, FillBehavior=FillBehavior.Stop };
        element.BeginAnimation(UIElement.OpacityProperty,fade);
        shift.BeginAnimation(TranslateTransform.YProperty,slide);
    }

    void PaintNavigation() {
        for(int n=0;n<pages.Length;n++) {
            var nav=B("Nav"+pages[n]);
            if (n==activePage) nav.SetResourceReference(Control.BackgroundProperty,"NavActive");
            else nav.Background=Brushes.Transparent;
            nav.SetResourceReference(Control.ForegroundProperty,n==activePage ? "RailTitle" : "RailText");
        }
    }
    void Navigate(int i) {
        bool changed = activePage!=i;
        activePage=i;
        for (int n=0;n<pages.Length;n++) Show(pages[n],n==i);
        PaintNavigation();
        T("PageTitle").Text=L(titles[i]);
        T("PageHint").Text=L(hints[i]);
        UI<ScrollViewer>("Scroll").ScrollToHome();
        Update();
        if(changed) {
            if (pages[i]=="Card")
                SetStatus(card==null ? L("请插入读卡器并刷新列表。") : Label(card)+"    "+L(S(card,"detail")),IdleColor);
            else if (pages[i]=="Cam")
                SetStatus(Compatible ? L("已核对机身固件 ")+S(identity,"version") : L("请连接相机，读取机身版本。"),IdleColor);
            else SetStatus(L(titles[i]), IdleColor);
            Reveal(UI<FrameworkElement>("Pages"));
        }
    }

    bool Elevated { get {return Host.Admin || preview;} }
    void Update() {
        bool valid=Compatible;
        bool mismatch=identity!=null && !valid;
        Show("StateBox", activePage==1);
        if (activePage==1)
            Chip("StateBox","StateLight","StateLabel",valid ? "ok" : mismatch ? "bad" : "neutral",
                 valid ? L("已验证  ·  ") + S(identity,"version") : mismatch ? L("版本不兼容") : L("等待读取"));
        Hero(valid ? "ok" : mismatch ? "bad" : "neutral");
        T("VersionTitle").Text=valid?L("机身版本匹配"):mismatch?L("需要固件 1.3.2"):L("连接 EOS R5 Mark II");
        T("VersionHint").Text=valid ?
            L("机型和固件版本匹配，请确认机身状态后查询 BOOT。") :
            mismatch ? F("读到的版本是 {0}。请核对相机固件后重试。",S(identity,"version")) :
            L("取出所有存储卡，无卡开机后用 USB 连接电脑。");
        T("ModelValue").Text=identity==null ? L("等待读取") : S(identity,"model");
        T("VersionValue").Text=identity==null ? L("等待读取") : S(identity,"version");
        T("VersionValue").Foreground=ColorOf(mismatch?"#B4312C":"#12141A");
        B("ReadVersion").Content=identity==null ? L("读取机身版本") : L("重新读取");
        Emphasize("ReadVersion",!valid);
        Show("BootControls",valid);
        T("Admin").Text=Elevated?L("管理员权限"):L("普通权限");
        Show("Elevation",!Elevated);
        B("Reload").IsEnabled=Elevated;
        var targets=UI<ComboBox>("Targets");
        targets.IsEnabled=Elevated && cards.Count>0;
        Show("TargetHint",targets.SelectedIndex<0);
        B("Inspect").IsEnabled=Elevated && targets.SelectedIndex>=0;
        string state = S(card,"state");
        bool usable = Elevated && (state=="marked" || state=="clear");
        B("Install").IsEnabled = B("Remove").IsEnabled = UI<CheckBox>("Purge").IsEnabled = usable;
        B("Mark").IsEnabled=Elevated && state=="clear";
        B("Clear").IsEnabled = Elevated && (state=="marked" || (!usable && !String.IsNullOrEmpty(S(card,"backup"))));
        B("Backup").IsEnabled=Elevated && card!=null && state!="clear";
        Chip("MarkerChip","MarkerDot","Marker",card==null ? "neutral" : state=="marked" ? "ok" : !usable ? "bad" : "neutral",
            card==null ? L("未检查") : L(S(card,"detail")));
        string backup=S(card,"backup");
        T("BackupText").Text=card==null || state=="clear" ?
            L("设置时在本机备份原始启动区。清除时优先恢复原始备份。") :
            backup!="" ? L("已匹配原始启动区备份   ") + Path.GetFileName(backup) :
            state=="marked" ? L("未找到原始备份。可选择原备份恢复，或确认后仅清除标记字段。") : L("仅可使用这张卡对应的原始备份恢复。");
        T("BackupText").ToolTip=backup;
        string bins=S(card,"bins");
        Chip("BinsChip","BinsDot","Bins",card==null ? "neutral" : bins=="2" ? "ok" : bins=="1" ? "bad" : "neutral",
            card==null ? L("未检查") : bins=="2" ? L("两份启动文件已存在") : bins=="1" ? L("启动文件不完整") :
            bins=="0" ? L("未发现启动文件") : L("待检查"));
        Emphasize("Reload",cards.Count==0);
        Emphasize("Inspect",cards.Count>0 && card==null);
        Emphasize("Install",usable && bins!="2");
        Emphasize("Mark",state=="clear" && bins=="2");
        bool idle = UI<CheckBox>("Idle").IsChecked==true;
        B("Query").IsEnabled=idle && valid;
        bool on=Yes(camera,"enabled");
        B("Enable").IsEnabled=valid && idle && camera!=null && !on;
        B("Disable").IsEnabled=valid && idle && camera!=null && on;
        Emphasize("Query",camera==null);
        Emphasize("Enable",camera!=null && !on);
        T("CamNote").Text=camera==null ? L("查询完成后会自动结束 USB 服务。") :
            L("设备 ")+S(camera,"label")+L("  ·  USB 服务已结束，更换机身后请重新读取版本。");
        foreach (var id in new[]{"Main","Sub"}) {
            T(id+"State").Text=camera==null ? "—" : on ? L("已开启") : L("已关闭");
            T(id+"State").Foreground=ColorOf(camera==null ? "#545B66" : on ? "#1769B8" : "#12141A");
            UI<Shape>(id+"Light").Fill=ColorOf(camera==null ? IdleColor : on ? BusyColor : "#8A909A");
        }
        bool cardDone = card!=null && bins=="2" && state=="marked";
        Step("Card",1,cardDone ? "done" : card!=null && !usable ? "bad" : activePage==0 ? "current" : "todo",CardNote());
        Step("Cam",2,mismatch ? "bad" : camera!=null && on ? "done" : activePage==1 ? "current" : "todo",
            identity==null ? L("未读取机身版本") : mismatch ? L("固件 ")+S(identity,"version")+L(" 不兼容") :
            camera==null ? L("已验证  ·  ")+S(identity,"version") : on ? L("BOOT 已开启") : L("BOOT 已关闭"));
    }
    string CardNote() {
        if (card==null) return L("未检查");
        string state=S(card,"state"), bins=S(card,"bins");
        if (state!="marked" && state!="clear") return L("需用原始备份恢复");
        return (bins=="2" ? L("卡包已写入") : bins=="1" ? L("卡包不完整") : L("未写入卡包")) + "  ·  " + (state=="marked" ? L("已标记") : L("未标记"));
    }

    void ResetSelection() {
        card = null;
        UI<CheckBox>("Purge").IsChecked=false;
        int n=UI<ComboBox>("Targets").SelectedIndex;
        UpdateTargetNote(n);
        Update();
    }
    void UpdateTargetNote(int n) {
        T("TargetNote").Text=n>=0 && n<cards.Count ? F("可用空间 {0}。请检查卷标和容量，再点击「检查存储卡」。",GB(cards[n]["free"])) :
            L("将存储卡插入 USB 读卡器，点击「刷新列表」。");
    }
    async Task ReadVersion() {
        identity=null; camera=null;
        UI<CheckBox>("Idle").IsChecked=false;
        Update();
        T("VersionTitle").Text=L("正在读取机身信息");
        T("VersionHint").Text=L("请保持相机开机并连接 USB。");
        Hero("info");
        identity=await Job(L("正在读取 USB 相机的机型与固件版本…"),new Data{{"op","version"}});
        Update();
        if (!Compatible) {
            Record(F("读取到 {0} 固件 {1}，此版本不兼容。",S(identity,"model"),S(identity,"version")),true);
            return;
        }
        Record(S(identity,"model")+L("  ·  固件 ")+S(identity,"version")+L(" 已验证"));
        Reveal(UI<FrameworkElement>("BootControls"));
    }

    async Task Reload() {
        var targets=UI<ComboBox>("Targets");
        targets.ItemsSource=null; cards.Clear(); ResetSelection();
        var data=await Job(L("正在查找 USB 读卡器中的 exFAT 卡…"),new Data{{"op","cards"}});
        cards=((IEnumerable)data["items"]).Cast<Data>().ToList();
        hasRefreshed=true;
        targets.ItemsSource=cards.Select(Label).ToArray();
        targets.SelectedIndex=-1;
        RefreshHints();
        Record(F("找到 {0} 个可选的 USB 存储卷。",cards.Count));
    }
    void RefreshHints() {
        T("TargetHint").Text=cards.Count>0 ? L("请选择目标盘符、卷标和容量") : L("未找到兼容的卡");
        T("TargetNote").Text=cards.Count>0 ? L("选择目标后请点击「检查存储卡」。") : L("请确认读卡器已连接，卡为 exFAT、512 字节逻辑扇区。");
    }
    async Task Inspect() {
        int n=UI<ComboBox>("Targets").SelectedIndex;
        if (n<0) return;
        card=null;
        card=await Job(L("正在核对卷身份和主、备启动区…"),new Data{{"op","inspect"},{"card",cards[n]}});
        InspectedNote();
        Record(Label(card)+"    "+L(S(card,"detail")));
    }

    void InspectedNote() {
        T("TargetNote").Text=L("卷标识 ") + S(card,"boot_id").Substring(0,12).ToUpperInvariant() + "   ·   exFAT   ·   " + GB(card["capacity"]);
    }

    // Borderless modal card in the window's style. Callers add content to panel, then the button row.
    Window BuildDialog(string caption, string title, string subtitle, string tone, string glyph, out StackPanel panel,
                       StackPanel fixedActions=null) {
        var dialog=new Window { Title=caption, Owner=preview ? null : win, WindowStartupLocation=WindowStartupLocation.CenterOwner,
            ResizeMode=ResizeMode.NoResize, ShowInTaskbar=false, SizeToContent=SizeToContent.Height, Width=580,
            MaxHeight=Math.Max(445,SystemParameters.WorkArea.Height-25), WindowStyle=WindowStyle.None,
            AllowsTransparency=true, Background=Brushes.Transparent, UseLayoutRounding=true,
            FontFamily=win.FontFamily, FontSize=14, Foreground=ColorOf("#12141A"), Resources=win.Resources };
        TextOptions.SetTextFormattingMode(dialog,TextFormattingMode.Display);
        var frame=new Grid { Margin=new Thickness(20,14,20,26) };
        frame.Children.Add(new Border { CornerRadius=new CornerRadius(14), Background=Brushes.White,
            Effect=new DropShadowEffect { ShadowDepth=8, BlurRadius=30, Opacity=0.2, Color=Color.FromRgb(11,13,18) } });
        var card=new Border { CornerRadius=new CornerRadius(14), Background=Brushes.White,
            BorderBrush=ColorOf("#E5E7EB"), BorderThickness=new Thickness(1) };
        frame.Children.Add(card);
        panel=new StackPanel { Margin=new Thickness(26,24,26,22) };
        var scroll=new ScrollViewer { Content=panel, VerticalScrollBarVisibility=ScrollBarVisibility.Auto,
            HorizontalScrollBarVisibility=ScrollBarVisibility.Disabled };
        bool compact=false;
        if (fixedActions==null) {
            card.Child=scroll;
        } else {
            // Let long reports scroll without moving the copy and dismiss controls.
            double available=Math.Min(SystemParameters.WorkArea.Height,preview ? win.Height : win.ActualHeight);
            dialog.MaxHeight=Math.Max(220,Math.Min(660,available-12));
            compact=dialog.MaxHeight<500;
            dialog.Width=Math.Min(compact ? 640 : 602,Math.Max(350,SystemParameters.WorkArea.Width-12));
            frame.MaxHeight=dialog.MaxHeight-frame.Margin.Top-frame.Margin.Bottom;
            panel.Margin=compact ? new Thickness(20,12,20,0) : new Thickness(24,20,24,0);
            card.Background=(Brush)win.FindResource("Surface");
            card.BorderBrush=(Brush)win.FindResource("Line");
            var areas=new DockPanel();
            DockPanel.SetDock(fixedActions,Dock.Bottom);
            areas.Children.Add(fixedActions);
            areas.Children.Add(scroll);
            card.Child=areas;
        }
        dialog.Content=frame;
        dialog.MouseLeftButtonDown += delegate { try { dialog.DragMove(); } catch (InvalidOperationException) {} };
        var t=Tones[tone];
        var head=new DockPanel();
        var tile=new Border { Width=42, Height=42, CornerRadius=new CornerRadius(11), Background=ColorOf(t[0]),
            Margin=new Thickness(0,0,14,0), VerticalAlignment=VerticalAlignment.Top };
        if (compact) tile.Width=tile.Height=34;
        tile.Child=new Glyph { Style=(Style)win.FindResource("Icon"), Stroke=ColorOf(t[1]), Data=(Geometry)win.FindResource(glyph) };
        DockPanel.SetDock(tile,Dock.Left);
        head.Children.Add(tile);
        var names=new StackPanel { VerticalAlignment=VerticalAlignment.Center };
        names.Children.Add(new TextBlock { Text=title, FontSize=18, FontWeight=FontWeights.SemiBold, TextWrapping=TextWrapping.Wrap });
        if (!String.IsNullOrEmpty(subtitle)) names.Children.Add(new TextBlock { Text=subtitle, FontSize=12.5, TextWrapping=TextWrapping.Wrap,
            Foreground=ColorOf("#545B66"), Margin=new Thickness(0,3,0,0) });
        head.Children.Add(names);
        panel.Children.Add(head);
        return dialog;
    }
    static TextBlock Paragraph(string text) {
        return new TextBlock { Text=text, FontSize=13.5, LineHeight=22, TextWrapping=TextWrapping.Wrap, Margin=new Thickness(0,18,0,0) };
    }
    StackPanel ButtonRow(StackPanel panel) {
        var row=new StackPanel { Orientation=Orientation.Horizontal, HorizontalAlignment=HorizontalAlignment.Right, Margin=new Thickness(0,22,0,0) };
        panel.Children.Add(row);
        return row;
    }

    Window BuildConfirm(string title, string target, string note, string details, string button, bool danger, string ack=null) {
        StackPanel panel;
        var dialog=BuildDialog(L("请确认操作"),title,target,danger ? "bad" : "info",danger ? "GWarn" : "GCard",out panel);
        panel.Children.Add(Paragraph(note));
        if (!String.IsNullOrEmpty(details)) panel.Children.Add(new Border { CornerRadius=new CornerRadius(8), Background=ColorOf("#F4F5F7"),
            Margin=new Thickness(0,14,0,0), Child=new TextBox { Text=details, IsReadOnly=true, FontFamily=new FontFamily("Consolas, Microsoft YaHei UI"),
                FontSize=12.5, MaxHeight=190, TextWrapping=TextWrapping.Wrap, VerticalScrollBarVisibility=ScrollBarVisibility.Auto,
                BorderThickness=new Thickness(0), Padding=new Thickness(12,10,12,10), Background=Brushes.Transparent, Foreground=ColorOf("#30343C") } });
        var cancel = new Button { Content=L("取消"), IsCancel=true, IsDefault=true, MinWidth=92, MinHeight=40 };
        var ok = new Button { Content=button, MinWidth=112, MinHeight=40, Margin=new Thickness(10,0,0,0),
            Style=(Style)win.FindResource(danger ? "DangerSolid" : "Primary") };
        if (ack!=null) {
            var cb=new CheckBox { Content=new TextBlock { Text=ack, TextWrapping=TextWrapping.Wrap, LineHeight=21, Foreground=ColorOf("#12141A") },
                Margin=new Thickness(0,16,0,0) };
            ok.IsEnabled=false;
            cb.Checked += delegate {ok.IsEnabled=true;}; cb.Unchecked += delegate {ok.IsEnabled=false;};
            panel.Children.Add(cb);
        }
        ok.Click+=delegate {dialog.DialogResult=true;};
        var row=ButtonRow(panel);
        row.Children.Add(cancel); row.Children.Add(ok);
        dialog.ContentRendered += delegate { cancel.Focus(); };
        return dialog;
    }
    bool Confirm(string title, string target, string note, string details, string button, bool danger, string ack=null) {
        return BuildConfirm(title,target,note,details,button,danger,ack).ShowDialog()==true;
    }

    // Replaces the system message box: same modal OK prompt and sound, in the window's style.
    Window BuildAlert(string caption, string title, string message, string tone) {
        StackPanel panel;
        var dialog=BuildDialog(caption,title,null,tone,tone=="ok" ? "GCheck" : tone=="bad" ? "GWarn" : "GInfo",out panel);
        panel.Children.Add(Paragraph(message));
        var ok=new Button { Content=L("确定"), MinWidth=104, MinHeight=40, IsDefault=true, IsCancel=true, Style=(Style)win.FindResource("Primary") };
        ok.Click+=delegate {dialog.DialogResult=true;};
        ButtonRow(panel).Children.Add(ok);
        dialog.ContentRendered += delegate { ok.Focus(); };
        return dialog;
    }
    void Alert(string caption, string title, string message, string tone) {
        var dialog=BuildAlert(caption,title,message,tone);
        if (tone=="bad" || tone=="warn") SystemSounds.Exclamation.Play(); else SystemSounds.Asterisk.Play();
        dialog.ShowDialog();
    }

    Window CardFailure(CardDiagnosticException failure, Action<string> copyText) {
        Show("Progress",false);
        string message=failure.Message.Trim();
        int split=message.IndexOf('\n');
        string title=(split<0 ? message : message.Substring(0,split)).Trim();
        string detail=split<0 ? "" : message.Substring(split+1).Trim();
        if (title.Length==0 || title.Length>90) {
            title=L("存储卡操作未完成");
            detail=message;
        }
        string label=L("诊断详情");
        Record(message+Environment.NewLine+label+Environment.NewLine+failure.Diagnostic,true,title);
        var actions=new StackPanel { Orientation=Orientation.Horizontal, HorizontalAlignment=HorizontalAlignment.Right,
            Margin=new Thickness(18,16,24,20) };
        StackPanel panel;
        var dialog=BuildDialog(title,title,null,winter ? "info" : "bad","GWarn",out panel,actions);
        bool compact=dialog.MaxHeight<500;
        if (compact) actions.Margin=new Thickness(14,10,20,12);
        if (!String.IsNullOrEmpty(detail)) {
            var advice=Paragraph(detail);
            advice.Margin=new Thickness(0,compact ? 8 : 12,0,0);
            if (compact) { advice.FontSize=13; advice.LineHeight=19; }
            panel.Children.Add(advice);
        }
        var fields=new StackPanel();
        fields.Children.Add(new TextBlock { Text=label, Foreground=(Brush)win.FindResource("AccentInk"),
            FontSize=13, FontWeight=FontWeights.SemiBold, Margin=new Thickness(0,0,0,compact ? 3 : 6) });
        fields.Children.Add(new TextBlock { Text=failure.Diagnostic, TextWrapping=TextWrapping.Wrap,
            Foreground=(Brush)win.FindResource("Text1"), FontFamily=new FontFamily("Consolas, Microsoft YaHei UI"),
            FontSize=compact ? 12.5 : 13, LineHeight=compact ? 17 : 21 });
        panel.Children.Add(new Border { CornerRadius=new CornerRadius(9), Background=(Brush)win.FindResource("Inset"),
            Margin=new Thickness(0,compact ? 8 : 14,0,0),
            Padding=compact ? new Thickness(12,8,12,8) : new Thickness(14,12,14,12), Child=fields });
        var copy=new Button { Content=L("复制诊断信息"), MinWidth=146, MinHeight=40 };
        copy.Click+=delegate {
            try {
                // Copy only the backend's redacted field. Never copy the message,
                // the request, the selected card's label or the session history.
                copyText(failure.Diagnostic);
                copy.Content=L("已复制诊断信息");
            } catch (System.Runtime.InteropServices.ExternalException) {
                copy.Content=L("复制失败，请重试");
            }
        };
        // Only the explicit secondary action opens the risk confirmation.
        var ok=new Button { Content=failure.CanForce ? L("取消") : L("确定"), MinWidth=92, MinHeight=40, IsDefault=true, IsCancel=true,
            Margin=new Thickness(10,0,0,0), Style=(Style)win.FindResource("Primary") };
        ok.Click+=delegate {dialog.DialogResult=false;};
        actions.Children.Add(copy);
        if (failure.CanForce) {
            var force=new Button { Content=L("强制设置"), MinWidth=106, MinHeight=40, Margin=new Thickness(10,0,0,0),
                Style=(Style)win.FindResource("Danger") };
            force.Click+=delegate {dialog.DialogResult=true;};
            actions.Children.Add(force);
        }
        actions.Children.Add(ok);
        if (preview) dialog.Tag=actions;
        dialog.ContentRendered+=delegate {ok.Focus();};
        return dialog;
    }

    Window ForceMarkWarning(Data info) {
        var actions=new StackPanel { Orientation=Orientation.Horizontal, HorizontalAlignment=HorizontalAlignment.Right,
            Margin=new Thickness(18,18,24,20) };
        StackPanel panel;
        string title=L("强制设置存储卡启动标记");
        var dialog=BuildDialog(title,title,Label(info),"bad","GWarn",out panel,actions);
        bool compact=dialog.MaxHeight<500;
        if (compact) actions.Margin=new Thickness(14,10,20,12);
        var risk=Paragraph(L("助手会再次尝试锁定存储卡。若仍无法独占访问，将无锁写入启动区。此时其他程序访问存储卡可能导致文件系统损坏或数据丢失。"));
        risk.Margin=new Thickness(0,compact ? 9 : 16,0,0);
        risk.LineHeight=compact ? 19 : 22;
        panel.Children.Add(risk);
        var caution=new TextBlock { Text=L("请先备份重要数据，关闭所有访问该卡的程序。写入期间请勿操作存储卡或断开读卡器。"),
            TextWrapping=TextWrapping.Wrap, FontSize=13, LineHeight=compact ? 19 : 21, Foreground=(Brush)win.FindResource("WarnInk") };
        panel.Children.Add(new Border { CornerRadius=new CornerRadius(9), Background=(Brush)win.FindResource("WarnSoft"),
            Padding=new Thickness(12,compact ? 7 : 10,12,compact ? 7 : 10), Margin=new Thickness(0,compact ? 8 : 13,0,0), Child=caution });
        var accept=new CheckBox { IsChecked=false, Margin=new Thickness(0,compact ? 10 : 16,0,0), Content=new TextBlock {
            Text=L("我已备份重要数据，了解并接受本次无锁写入的风险。"), TextWrapping=TextWrapping.Wrap,
            FontSize=13, LineHeight=20, Foreground=(Brush)win.FindResource("Text1") } };
        panel.Children.Add(accept);
        var cancel=new Button { Content=L("取消"), MinWidth=92, MinHeight=40, IsDefault=true, IsCancel=true };
        var submit=new Button { Content=L("确认强制设置"), MinWidth=120, MinHeight=40, IsEnabled=false,
            Margin=new Thickness(10,0,0,0), Style=(Style)win.FindResource("DangerSolid") };
        accept.Checked+=delegate {submit.IsEnabled=true;};
        accept.Unchecked+=delegate {submit.IsEnabled=false;};
        submit.Click+=delegate {if (accept.IsChecked==true) dialog.DialogResult=true;};
        cancel.Click+=delegate {dialog.DialogResult=false;};
        actions.Children.Add(cancel); actions.Children.Add(submit);
        if (preview) {dialog.Tag=actions; actions.Tag=accept;}
        dialog.ContentRendered+=delegate {cancel.Focus();};
        return dialog;
    }

    static Data ConfirmedForceRequest(Data info) {
        return new Data{{"op","force_mark"},{"card",info},{"confirmed",true},{"risk_accepted",true}};
    }

    async Task Marker(bool clear, bool choose) {
        var info = card;
        string backup = S(info,"backup");
        if (choose) {
            var file=new OpenFileDialog { Title=L("选择本卡原始启动区备份"), Filter=L("启动区备份 (*.json)|*.json"), CheckFileExists=true };
            if (file.ShowDialog(win)!=true) return;
            backup=file.FileName;
        }
        bool noBackup = clear && backup=="";
        string detail = clear ? (noBackup ?
            L("未找到原始备份。将主、备启动区各 19 字节的标记字段清零并重算校验，无法恢复设置标记前的原始字节。") :
            L("将核对此卡的原始启动区备份并恢复标记字段。\n") + backup) :
            L("将设置主、备启动区的启动标记并重算校验。原始启动区会备份到电脑，不会格式化存储卡。");
        if (!clear && S(info,"bins")!="2") detail += L("\n本卡缺少启动文件。请在装入相机前写入完整卡包。");
        if (!Confirm(clear ? L("清除存储卡启动标记") : L("设置存储卡启动标记"), Label(info),detail,
            clear ? L("若这是最后一张启动卡，先关闭机身 BOOT。") : L("原始备份目录\n")+Path.Combine(host.DataDir,"CardBackups"),
            clear ? L("确认清除") : L("确认设置"),clear, clear ? L("机身 BOOT 已关闭，或仍有另一张可用启动卡。"):null)) return;
        card=null;
        bool forceOnce=false;
        try {
            card=await Job(L("正在获取独占访问并处理启动区，请勿断开读卡器…"),new Data{{"op",clear?"clear":"mark"},
                {"card",info},{"backup",backup},{"unbacked",noBackup},{"confirmed",true}});
        } catch (CardDiagnosticException ex) {
            if (clear || !ex.CanForce) throw;
            var failure=CardFailure(ex, Clipboard.SetText);
            SystemSounds.Exclamation.Play();
            if (failure.ShowDialog()!=true || ForceMarkWarning(info).ShowDialog()!=true) {
                string canceled=L("已取消强制设置，未写入启动区。");
                Record(canceled);
                SetStatus(canceled,IdleColor);
                return;
            }
            forceOnce=true;
        }
        if (forceOnce) {
            Show("Progress",true);
            card=await Job(L("正在重新核对存储卡并设置标记，请勿访问存储卡或断开读卡器…"),ConfirmedForceRequest(info));
            if (S(card,"lock_mode")=="unlocked") {
                string status=L("已无锁设置主、备启动标记并通过回读校验。");
                string backupNote=L("原始启动区备份已保存到电脑。");
                Record(S(card,"drive")+":  "+status+Environment.NewLine+backupNote+"  "+S(card,"backup"),false,status);
                Show("Progress",false);
                Alert(L("启动标记已设置"),L("启动标记已设置"),status+" "+backupNote,"ok");
                return;
            }
        }
        if (S(card,"lock_attempts")!="1")
            Record(F("第 {0} 次尝试取得独占访问。",S(card,"lock_attempts")));
        Record(S(card,"drive")+":  "+(clear ? (noBackup?L("已清零标记并核对校验。"):L("已按备份恢复启动区标记。")) :
            L("已设置主、备标记并核对。备份保存到 ")+S(card,"backup")));
    }

    static string ListBlock(Data plan, string caption, string key) {
        var values=Values(plan,key);
        return values.Length==0 ? "" : caption + "  " + values.Length + "\n" + String.Join("\n",values) + "\n\n";
    }
    async Task ManageFiles(bool remove) {
        var info=card;
        bool purge = remove && UI<CheckBox>("Purge").IsChecked==true;
        Data plan;
        try {
            plan=await Job(L("正在检查可用空间和目标文件…"),new Data{{"op","plan"},{"card",info},
                {"action",remove?"remove":"install"},{"purge",purge}});
        } catch { card=null; throw; }
        if (Values(plan,"conflicts").Length>0) throw new IOException(String.Join("\n",Values(plan,"conflicts")));
        int count=Values(plan,"remove").Length+Values(plan,"create").Length+Values(plan,"replace").Length;
        if(count==0) {Record(L("当前选择下没有需要移除的插件文件。"));return;}
        string summary=(remove ?
            F("将移除 {0} 个文件。",count) + (purge?L("同时清理选中的插件配置与已识别的 LUT 缓存。"):L("保留配置与已导入的 LUT 缓存。")) +
            L("个人标定、照片、视频、自定义 CUBE 和 WAV 均保留。") :
            F("将新增 {0} 个文件，替换 {1} 个文件。已有启动 BIN 将直接覆盖，不备份或回读。已有配置和个人文件会保留。",Values(plan,"create").Length,Values(plan,"replace").Length));
        string detail=ListBlock(plan,L("替换"),"replace")+ListBlock(plan,L("移除"),"remove")+ListBlock(plan,L("新增"),"create")+
            ListBlock(plan,L("新建目录"),"mkdir")+ListBlock(plan,L("迁移到 CFG"),"migrate")+ListBlock(plan,L("保留"),"preserve");
        if (!Confirm(remove?L("移除卡包文件"):L("写入 V7.4.3 完整卡包"),Label(info),summary,detail.TrimEnd(),
            remove?L("确认移除"):L("确认写入"),remove,remove?L("机身 BOOT 已关闭，或仍有另一张可用启动卡。"):null)) return;
        card=null;
        var result=await Job(remove?L("正在移除文件，请勿断开读卡器…"):L("正在写入卡包，请勿断开读卡器…"),
            new Data{{"op","apply"},{"card",info},{"plan",plan},{"confirmed",true}});
        string report = S(info,"drive")+":  "+F(remove?"已移除 {0} 个文件。":"已写入 {0} 个文件。",Values(result,remove?"removed":"written").Length);
        UI<CheckBox>("Purge").IsChecked=false;
        Record(report);
        try { await Inspect(); }
        catch (CardDiagnosticException ex) {
            string done=remove ? L("文件已移除，但未能重新检查存储卡。") : L("文件已写入，但未能重新检查存储卡。");
            // Only this fixed, localized status can accompany the redacted fields.
            throw new CardDiagnosticException(done+Environment.NewLine+ex.Message,
                                              ex.Diagnostic+Environment.NewLine+done);
        }
        catch (Exception ex) {
            throw new IOException(report + L("重新检查状态时失败，请核对存储卡。\n") + LocalError(ex.Message));
        }
        Record(report+(remove ? (S(card,"state")=="marked"?L("此卡仍有启动标记，请在装机前确认。"):L("可安全弹出存储卡。")) :
            S(card,"state")=="marked" ? L("启动标记已设置，可安全弹出。") : L("下一步请设置卡标记。")));
    }

    Window BuildBootConfirm(bool enable, string deviceLabel) {
        string note = enable ?
            L("这会开启机身的持久启动设置。带卡开机时，至少一张卡须有启动标记和完整卡包。") :
            L("这会关闭机身的持久启动设置。完成后请断开 USB、正常关机，再清理启动卡。");
        string details = L("请保持供电和 USB 连接。操作完成后，助手会核对主处理器和协处理器的启动标志。");
        return BuildConfirm(enable ? L("开启机身 BOOT") : L("关闭机身 BOOT"),
            L("EOS R5 Mark II    ·    设备 ")+deviceLabel, note, details,
            enable ? L("确认开启") : L("确认关闭"), true, enable ?
            L("已备好有效启动卡，机身无卡且空闲，我确认更改持久设置。") :
            L("机身无卡且空闲，我确认关闭持久启动设置。"));
    }

    async Task Camera(string action) {
        var old = camera;
        bool query = action=="status";
        bool enable = action=="enable";
        if (!query && BuildBootConfirm(enable,S(old,"label")).ShowDialog()!=true) return;
        camera=null;
        try {
            camera = await Job(query?L("正在核对版本和机身状态，请勿断开 USB…"):L("正在核对版本并更改机身 BOOT，请勿断开 USB…"),new Data{
                {"op","camera"},{"action",action},{"idle",UI<CheckBox>("Idle").IsChecked==true},
                {"confirmed",!query},{"device",S(old,"device")},{"identity",identity}});
        } catch {
            identity=null;
            UI<CheckBox>("Idle").IsChecked=false;
            Update();
            throw;
        }
        Record(L("机身 BOOT ")+(Yes(camera,"enabled")?L("已开启"):L("已关闭"))+L("，两侧一致，USB 服务已结束。"));
        if(!query) Alert(L("已核对机身状态"),Yes(camera,"enabled") ? L("机身 BOOT 已开启") : L("机身 BOOT 已关闭"),Yes(camera,"enabled") ?
            L("机身 BOOT 已开启。请断开 USB，正常关机后插入已标记且有完整卡包的启动卡。") :
            L("机身 BOOT 已关闭。请断开 USB 并正常关机，再清除卡标记和移除卡包。"),"ok");
    }

    async Task Elevate() {
        try {
            var start=new ProcessStartInfo(Assembly.GetExecutingAssembly().Location);
            start.Arguments=ThemeArgument;
            if (pages[activePage]=="Crm" && !String.IsNullOrEmpty(crmFolder))
                start.Arguments+=" "+CrmResumeArgument();
            start.Verb="runas"; start.UseShellExecute=true;
            start.WorkingDirectory=Environment.SystemDirectory;
            var child=Process.Start(start);
            if(child!=null) {
                busy=false;
                win.Close();
            }
        } catch (Win32Exception err) {
            if (err.NativeErrorCode!=1223) throw;
            SetStatus(L("已取消管理员权限请求。"),IdleColor);
        }
        await Task.FromResult(0);
    }

    void OpenGitHub(string url) {
        try { Process.Start(new ProcessStartInfo(url){UseShellExecute=true}); }
        catch(Win32Exception) { Alert("GitHub",L("无法打开浏览器"),L("请在浏览器中访问 ")+url,"warn"); }
    }
    void AddDeveloper(string name, string tint, string ink) {
        string url="https://github.com/"+name;
        var list=UI<StackPanel>("Profiles");
        if (list.Children.Count>0)
            list.Children.Add(new Border{Height=1, Margin=new Thickness(72,2,12,2), Background=(Brush)win.FindResource("Line")});
        var button=new Button {
            Style=(Style)win.FindResource("Nav"), Padding=new Thickness(11,9,11,9), ToolTip=url,
            ContentTemplate=(DataTemplate)win.FindResource("DeveloperRow"),
            Content=new { Name=name, Initial=name.Substring(0,1).ToUpperInvariant(), Url=url,
                          Tint=ColorOf(tint), Ink=ColorOf(ink) }
        };
        Action accessible=()=>System.Windows.Automation.AutomationProperties.SetName(button,F("打开 {0} 的 GitHub 主页",name));
        refreshLabels.Add(accessible);
        accessible();
        button.Click+=delegate { OpenGitHub(url); };
        list.Children.Add(button);
    }
    void Wire() {
        for (int j=0; j<pages.Length; j++) {
            int n=j; B("Nav"+pages[n]).Click+=delegate {Navigate(n);};
        }
        AddDeveloper("vibecoder114", "#E8F3FE", "#1769B8");
        AddDeveloper("WinHGGG", "#EFECFF", "#6550B3");
        AddDeveloper("UUhiteCat", "#E4F5EF", "#177759");
        T("DeveloperRepoUrl").Text=RepositoryUrl;
        B("OpenRepository").Click+=delegate { OpenGitHub(RepositoryUrl); };
        OnClick("ReadVersion",ReadVersion);
        UI<ComboBox>("Targets").SelectionChanged+=delegate { if (!changingLanguage) ResetSelection(); };
        UI<CheckBox>("Idle").Checked+=delegate { Update(); };
        UI<CheckBox>("Idle").Unchecked+=delegate { camera=null;Update(); };
        OnClick("Reload",Reload);
        OnClick("Inspect",Inspect);
        OnClick("Elevate",Elevate);
        OnClick("Mark",()=>Marker(false,false));
        OnClick("Clear",()=>Marker(true,false));
        OnClick("Backup",()=>Marker(true,true));
        OnClick("Install",()=>ManageFiles(false));
        OnClick("Remove",()=>ManageFiles(true));
        OnClick("Query",()=>Camera("status"));
        OnClick("Enable",()=>Camera("enable"));
        OnClick("Disable",()=>Camera("disable"));
        OnClick("LogsFolder", delegate {
            Directory.CreateDirectory(host.DataDir);
            Process.Start(new ProcessStartInfo(host.DataDir){UseShellExecute=true});
            return Task.FromResult(0);
        });
        OnClick("License",delegate {
            using (var stream=Host.Resource("license"))
            using (var reader=new StreamReader(stream)) {
                var dialog=new Window { Owner=win, Title=L("Python、NumPy 和 RAW 解码运行库许可"), WindowStartupLocation=WindowStartupLocation.CenterOwner,Width=670,Height=480,
                    Resources=win.Resources, Background=Brushes.White, UseLayoutRounding=true,
                    Content=new TextBox {IsReadOnly=true,Text=reader.ReadToEnd(),Padding=new Thickness(18,14,12,14),FontSize=12.5,TextWrapping=TextWrapping.Wrap,
                        FontFamily=new FontFamily("Consolas, Microsoft YaHei UI"),Foreground=ColorOf("#30343C"),BorderThickness=new Thickness(0),
                        VerticalScrollBarVisibility=ScrollBarVisibility.Auto} };
                TextOptions.SetTextFormattingMode(dialog,TextFormattingMode.Display);
                dialog.ShowDialog();
            }
            return Task.FromResult(0);
        });
        win.Closing+=delegate(object sender,CancelEventArgs e) {
            if (busy) {e.Cancel=true;SetStatus(L("请等待当前操作完成。"),WarnColor);}
        };
    }

    void WireNotice() {
        var link = UI<Hyperlink>("RepoLink");
        link.Inlines.Add(new Run(RepositoryUrl));
        link.Click += delegate { OpenGitHub(RepositoryUrl); };
        B("CopyRepo").Click += delegate {
            try {
                Clipboard.SetText(RepositoryUrl);
                B("CopyRepo").Content=L("地址已复制");
            } catch (System.Runtime.InteropServices.ExternalException) {
                Alert(L("项目仓库"),L("剪贴板暂时不可用"),L("剪贴板暂时不可用，请稍后再试。"),"warn");
            }
        };
        win.ContentRendered += delegate {
            if (UI<Grid>("StartupNotice").IsVisible) B("Acknowledge").Focus();
        };
        B("Acknowledge").Click += delegate {
            if (UI<Grid>("StartupNotice").Visibility != Visibility.Visible) return;
            Show("StartupNotice",false);
            UI<Grid>("Workspace").IsEnabled=true;
            B(pages[activePage]=="Crm" ? "ScanCrm" : Elevated ? "Reload" : "Elevate").Focus();
            if (pages[activePage]=="Crm" && !preview) B("ScanCrm").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            Reveal(UI<FrameworkElement>("Pages"));
            if (winter && !paused && !preview) StartMusic();
        };
    }

    Installer(bool render) {
        preview=render;
        using (Stream stream=Host.Resource("layout")) win=(Window)XamlReader.Load(stream);
        win.MinHeight=Math.Min(win.MinHeight,Math.Max(410,SystemParameters.WorkArea.Height-12));
        win.MinWidth=Math.Min(win.MinWidth,Math.Max(770,SystemParameters.WorkArea.Width-12));
        win.MaxHeight=Math.Max(win.MinHeight,SystemParameters.WorkArea.Height-12);
        win.MaxWidth=Math.Max(win.MinWidth,SystemParameters.WorkArea.Width-12);
        InitLanguage();
        Wire();
        WireAbout();
        WireCalibration();
        WireCrm();
        WireNotice();
        Navigate(0);
    }
    void Snapshot(string folder, string name) {
        double w=win.Width, h=win.Height;
        var root=(FrameworkElement)win.Content;
        root.Measure(new Size(w,h));
        root.Arrange(new Rect(0,0,w,h));
        root.UpdateLayout();
        var image=new RenderTargetBitmap((int)w,(int)h,96,96,PixelFormats.Pbgra32);
        image.Render(root);
        var encoder=new PngBitmapEncoder();
        encoder.Frames.Add(BitmapFrame.Create(image));
        using(var f=File.Create(Path.Combine(folder,name+".png"))) encoder.Save(f);
    }
    // Preview helpers: the busy toast as Run() shows it, and a dialog drawn over the window.
    void Busy(string message, bool on) {
        if (on) { SetStatus(message,BusyColor); T("BusyText").Text=message; }
        Show("Progress",on);
        UI<FrameworkElement>("Pages").IsEnabled = UI<FrameworkElement>("Navigation").IsEnabled = !on;
    }
    void Overlay(string dir, string name, Window dialog) {
        var content=(FrameworkElement)dialog.Content;
        dialog.Content=null;
        var root=(Grid)win.Content;
        var shade=new Grid { Background=(Brush)win.FindResource("Scrim") };
        content.Width=dialog.Width;
        content.HorizontalAlignment=HorizontalAlignment.Center;
        content.VerticalAlignment=VerticalAlignment.Center;
        shade.Children.Add(content);
        root.Children.Add(shade);
        Snapshot(dir,name);
        root.Children.Remove(shade);
    }
    void Preview(string dir) {
        Directory.CreateDirectory(dir);
        win.Width=1100;win.Height=732;
        ((Grid)win.Content).Background=win.Background;
        T("Admin").Text="普通权限";
        if (UI<Grid>("Workspace").IsEnabled || UI<Grid>("StartupNotice").Visibility!=Visibility.Visible)
            throw new InvalidOperationException("Startup notice missing");
        Snapshot(dir,"notice");
        B("Acknowledge").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if (!UI<Grid>("Workspace").IsEnabled || UI<Grid>("StartupNotice").Visibility!=Visibility.Collapsed)
            throw new InvalidOperationException("Startup notice did not dismiss");
        if (activePage!=0 || !B("NavCard").IsEnabled || !B("NavCam").IsEnabled ||
            !B("Reload").IsEnabled || identity!=null || B("Query").IsEnabled)
            throw new InvalidOperationException("Storage must be available without a camera");
        Navigate(2);Snapshot(dir,"log");
        Navigate(0);
        SetStatus("界面示例  ·  未连接真实存储卡",BusyColor);
        // Without administrator rights the card tools stay locked behind the elevation note.
        Show("Elevation",true); B("Reload").IsEnabled=false; T("Admin").Text="普通权限";
        Snapshot(dir,"card-elevate");
        Update();
        Snapshot(dir,"card-empty");
        var mock=new Data{{"drive","X"},{"label","示例存储卡"},{"disk",3},{"capacity",128000000000L},{"free",95000000000L},
            {"state","clear"},{"boot_id","3F2A9C01B7E4"},{"detail","未设置启动标记"},{"bins",0}};
        cards.Add(mock);
        UI<ComboBox>("Targets").ItemsSource=cards.Select(Label).ToArray();
        UI<ComboBox>("Targets").SelectedIndex=0;
        card=mock;Update();
        if(!B("Install").IsEnabled || !B("Mark").IsEnabled || !B("Remove").IsEnabled)
            throw new InvalidOperationException("Card actions locked without a camera");
        T("TargetNote").Text="卷标识 3F2A9C01B7E4   ·   exFAT   ·   128.0 GB";
        SetStatus("界面示例  ·  未连接真实存储卡",BusyColor);
        Snapshot(dir,"card");
        Overlay(dir,"confirm-write",BuildConfirm("写入 V7.4.3 完整卡包",Label(mock),
            "将新增 39 个文件，替换 0 个文件。已有启动 BIN 将直接覆盖，不备份或回读。已有配置和个人文件会保留。",
            "新增  39\nAUTOEXEC.BIN\nS1_AUTOEXEC.BIN\nCFG/R52SW0.CFG\nCFG/R52SW1.CFG\nCFG/DGO_CFG/DGO28.TBL\nCFG/PHOTO_LUT/PHOTO_LUT.CAT\nCFG/PHOTO_LUT/Library/Cool.cube\n…\n\n新建目录  6\nCFG/\nCFG/DGO_CFG/\nCFG/PHOTO_LUT/\nCFG/PHOTO_LUT/Library/\nCFG/PHOTO_LUT/Cache/\nCFG/SOUND/",
            "确认写入",false));
        Busy("正在写入卡包，请勿断开读卡器…",true);
        Snapshot(dir,"card-busy");
        Busy(null,false);
        SetStatus("界面示例  ·  读卡器在写入过程中断开",BadColor);
        Overlay(dir,"error",BuildAlert("操作未完成","操作未完成",
            "界面示例：读卡器在写入过程中断开。请重新连接读卡器，检查存储卡后再试。","bad"));
        var ready=new Data(mock);
        ready["state"]="marked"; ready["detail"]="主、备启动区均已标记"; ready["bins"]=2;
        ready["backup"]=Path.Combine(host.DataDir,"CardBackups","3F2A9C01B7E4-preview.json");
        card=ready;Update();
        Record("X:  已写入 39 个文件。启动标记已设置，可安全弹出。");
        Snapshot(dir,"card-ready");
        Overlay(dir,"confirm-clear",BuildConfirm("清除存储卡启动标记",Label(ready),
            "将核对此卡的原始启动区备份并恢复标记字段。\n" + S(ready,"backup"),
            "若这是最后一张启动卡，先关闭机身 BOOT。","确认清除",true,"机身 BOOT 已关闭，或仍有另一张可用启动卡。"));
        Navigate(1);
        Snapshot(dir,"firmware");
        ChangeLanguage(true,false);
        Snapshot(dir,"firmware-en");
        ChangeLanguage(false,false);
        T("VersionTitle").Text="正在读取机身信息";
        T("VersionHint").Text="请保持相机开机并连接 USB。";
        Hero("info");
        Busy("正在读取 USB 相机的机型与固件版本…",true);
        Snapshot(dir,"reading");
        Busy(null,false);
        identity=new Data{{"model","Canon EOS R5 Mark II"},{"version","1.1.1"},{"device","preview"},{"compatible",false}};
        Update(); SetStatus("界面示例  ·  固件版本不匹配",BadColor);
        Snapshot(dir,"incompatible");
        if(B("Query").IsEnabled || B("Enable").IsEnabled || B("Disable").IsEnabled)
            throw new InvalidOperationException("Incompatible camera allowed BOOT actions");
        Navigate(0);
        if(!B("Reload").IsEnabled || !B("Clear").IsEnabled || !B("Remove").IsEnabled ||
           card!=ready || UI<ComboBox>("Targets").SelectedIndex!=0)
            throw new InvalidOperationException("Camera mismatch affected the selected card");
        Snapshot(dir,"card-independent");
        Navigate(1);
        identity["version"]="1.3.2";identity["compatible"]=true;
        Update(); SetStatus("界面示例  ·  USB 机身版本匹配",OkColor);
        Snapshot(dir,"verified");
        if(B("Query").IsEnabled) throw new InvalidOperationException("Idle confirmation required");
        UI<CheckBox>("Idle").IsChecked=true;
        if(!B("Query").IsEnabled) throw new InvalidOperationException("BOOT query unavailable");
        camera=new Data{{"enabled",false},{"label","示例机身"}};
        Update(); SetStatus("界面示例  ·  未连接真实相机",BusyColor);
        Snapshot(dir,"camera");
        Overlay(dir,"confirm-boot-enable",BuildBootConfirm(true,S(camera,"label")));
        camera["enabled"]=true;
        Record("机身 BOOT 已开启，两侧一致，USB 服务已结束。");
        Update();
        Snapshot(dir,"camera-on");
        Overlay(dir,"confirm-boot-disable",BuildBootConfirm(false,S(camera,"label")));
        Overlay(dir,"camera-done",BuildAlert("已核对机身状态","机身 BOOT 已开启",
            "机身 BOOT 已开启。请断开 USB，正常关机后插入已标记且有完整卡包的启动卡。","ok"));
        Navigate(2);Snapshot(dir,"log-history");
        B("NavFeatures").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if (UI<StackPanel>("Features").Visibility!=Visibility.Visible || T("PageTitle").Text!="功能简介")
            throw new InvalidOperationException("Feature overview unavailable");
        Snapshot(dir,"features");
        B("NavHelp").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if (UI<StackPanel>("Help").Visibility!=Visibility.Visible || T("PageTitle").Text!="使用说明")
            throw new InvalidOperationException("Guide unavailable");
        Snapshot(dir,"guide");
        B("NavAbout").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if (UI<StackPanel>("About").Visibility!=Visibility.Visible)
            throw new InvalidOperationException("About page unavailable");
        PreviewCalibration(dir);
        PreviewCrm(dir);
        Navigate(4);
        PreviewAbout(dir,ready);
    }

    // Check the actual embedded backend report through the dialog's copy action.
    void CheckBundledCardFailure(Data offline) {
        try {
            Host.CheckedResult(new Data{{"op","mark"}}, (Data)offline["card_failure"]);
            throw new InvalidDataException("Expected simulated volume lock failure");
        } catch (CardDiagnosticException ex) {
            string copied=null;
            var dialog=CardFailure(ex,delegate(string value) { copied=value; });
            var copy=(Button)((StackPanel)dialog.Tag).Children[0];
            copy.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
            if (copied!=ex.Diagnostic || !copied.StartsWith("CrazyLantern "+S(offline,"version")) ||
                !copied.Contains("FSCTL_LOCK_VOLUME") || !copied.Contains("WinError 5") ||
                copied.Contains("PRIVATE_LABEL"))
                throw new InvalidDataException("Invalid copied card diagnostics");
        }
    }

    // No calls to Job or the system clipboard from these previews.
    void PreviewForceWarning(string dir,string name,bool small) {
        var info=new Data{{"drive","X"},{"disk",7},{"capacity",1024200000000L},
            {"label",english ? "Example card" : "示例存储卡"},{"boot_id","mock-id"},{"boot_hash","mock-hash"}};
        var warning=ForceMarkWarning(info);
        var row=(StackPanel)warning.Tag;
        var accept=(CheckBox)row.Tag;
        var cancel=(Button)row.Children[0];
        var submit=(Button)row.Children[1];
        if (accept.IsChecked!=false || submit.IsEnabled || submit.IsDefault || submit.IsCancel ||
            !cancel.IsDefault || !cancel.IsCancel || (string)submit.Content!=(english ? "Confirm and mark" : "确认强制设置"))
            throw new InvalidOperationException("Unsafe force confirmation defaults");
        Overlay(dir,name,warning);
        if (row.ActualWidth>win.Width-64 || submit.ActualHeight<39 || cancel.ActualHeight<39 ||
            ((ScrollViewer)((DockPanel)row.Parent).Children[1]).ScrollableWidth>0)
            throw new InvalidOperationException("Force confirmation clipped");
        accept.IsChecked=true;
        if (!submit.IsEnabled) throw new InvalidOperationException("Force acknowledgement ignored");
        accept.IsChecked=false;
        if (submit.IsEnabled) throw new InvalidOperationException("Force acknowledgement retained");
        var fresh=ForceMarkWarning(info);
        var next=(StackPanel)fresh.Tag;
        if (((CheckBox)next.Tag).IsChecked!=false || ((Button)next.Children[1]).IsEnabled)
            throw new InvalidOperationException("Stale force acknowledgement");
        if (!small) {
            ((CheckBox)next.Tag).IsChecked=true;
            Overlay(dir,name+"-accepted",fresh);
        }
        var req=ConfirmedForceRequest(info);
        PrepareCardRequest(req,@"Y:\private\assistant.exe");
        if (!Object.ReferenceEquals(req["card"],info) || !Yes(req,"confirmed") || !Yes(req,"risk_accepted") ||
            S(req,"op")!="force_mark" || (bool)req["english"]!=english || Yes(req,"running_from_card"))
            throw new InvalidOperationException("Incorrect force request");
    }

    // Local-only diagnostics fixtures. No backend process, card or system clipboard.
    void PreviewCardDiagnostics(string dir) {
        Directory.CreateDirectory(dir);
        B("Acknowledge").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        var fallback=new Data{{"ok",false},{"error","test error"},{"diagnostic","fixture"}};
        foreach (string op in new[]{"version","camera","calibrate","resolve_crm","inspect"}) {
            var req=new Data{{"op",op}};
            PrepareCardRequest(req,@"X:\private\assistant.exe");
            if (op!="inspect" && req.Count!=1) throw new InvalidOperationException("Changed a non-card request");
            if (op=="inspect") fallback.Remove("diagnostic");
            try {
                Host.CheckedResult(req,fallback);
                throw new InvalidOperationException("Missing legacy exception");
            } catch (CardDiagnosticException) {throw;}
            catch (IOException ex) {
                if (ex.Message!="test error") throw;
            }
        }
        foreach (bool dark in new[]{false,true}) {
            UI<TextBox>("NameEntry").Text=dark ? "Setsuna" : "";
            if (winter!=dark) throw new InvalidOperationException("Unexpected diagnostics theme");
            foreach (bool en in new[]{false,true}) {
                ChangeLanguage(en,false);
                string name="card-error"+(dark ? "-winter" : "")+(en ? "-en" : "");
                string first=en ? "Could not lock the X: card for exclusive access." : "无法独占访问 X: 存储卡。";
                string message=first+(en ?
                    "\nClose folders, importers and sync apps using the card. If access is still denied, try another reader or PC.\nThis attempt did not write to the boot regions." :
                    "\n请关闭访问存储卡的文件夹、照片导入或同步程序。若仍被拒绝，可换读卡器或电脑重试。\n本次尚未写入启动区。");
                string diagnostic="CrazyLantern V"+Assembly.GetExecutingAssembly().GetName().Version.ToString(3)+" · Windows build 26200\n"+(en ?
                    "Action  Set card marker\nTarget  X: · Disk 7 · 1024.2 GB · exFAT / USB\nAccess  Administrator\n"+
                    "Sector  logical 512 B / physical 4096 B · read-only no\nStage  Lock volume for exclusive access\n"+
                    "API  DeviceIoControl / FSCTL_LOCK_VOLUME\nSystem  WinError 5 (0x00000005) · Access denied\n"+
                    "Lock attempts  6 · errors 5 → 5 → 5 → 5 → 5 → 5\nThis attempt did not write to the boot regions." :
                    "操作  设置卡标记\n目标  X: · 磁盘 7 · 1024.2 GB · exFAT / USB\n权限  管理员\n"+
                    "扇区  逻辑 512 B / 物理 4096 B · 只读标志 否\n步骤  独占锁定卷\n"+
                    "接口  DeviceIoControl / FSCTL_LOCK_VOLUME\n系统  WinError 5 (0x00000005) · 拒绝访问\n"+
                    "锁卷尝试  6 次 · 错误码 5 → 5 → 5 → 5 → 5 → 5\n本次尚未写入启动区。");
                var reply=new Data{{"ok",false},{"error",message},{"diagnostic",diagnostic},{"can_force",true}};
                CardDiagnosticException failure=null, plain=null;
                foreach (string op in new[]{"cards","inspect","plan","apply","mark","clear","force_mark"}) {
                    var req=new Data{{"op",op}};
                    PrepareCardRequest(req,@"X:\private\assistant.exe");
                    if ((bool)req["english"]!=en || (bool)req["running_from_card"] || req.Count!=3)
                        throw new InvalidOperationException("Missing language or unexpected drive");
                    req["card"]=new Data{{"drive","x"},{"label","PRIVATE-LABEL"}};
                    PrepareCardRequest(req,@"X:\private\assistant.exe");
                    if (!(bool)req["running_from_card"] || req.Count!=4)
                        throw new InvalidOperationException("Missed same-drive launch");
                    PrepareCardRequest(req,@"Y:\private\assistant.exe");
                    if ((bool)req["running_from_card"]) throw new InvalidOperationException("Unrelated drive");
                    try {Host.CheckedResult(req,reply); throw new InvalidOperationException("Missing diagnostic");}
                    catch (CardDiagnosticException ex) {
                        if (ex.Message!=message || ex.Diagnostic!=diagnostic || ex.CanForce!=(op=="mark")) throw;
                        if (op=="mark") failure=ex;
                        if (op=="force_mark") plain=ex;
                    }
                }
                foreach (object flag in new object[]{null,false,1,"true"}) {
                    if (flag==null) reply.Remove("can_force"); else reply["can_force"]=flag;
                    try {Host.CheckedResult(new Data{{"op","mark"}},reply); throw new InvalidOperationException("Missing error");}
                    catch (CardDiagnosticException ex) {if (ex.CanForce) throw;}
                }
                for (int layout=0; layout<3; layout++) {
                    bool small=layout!=0, overflow=layout==2;
                    win.Width=small ? 800 : 1100;
                    win.Height=small ? 410 : 732;
                    Navigate(0);
                    UI<TextBox>("History").Clear();
                    Busy("test",true);
                    string copied=null;
                    bool blocked=true;
                    string expected=overflow ? diagnostic+"\n"+new string('A',480) : diagnostic;
                    var problem=overflow ? new CardDiagnosticException(message,expected,true) : failure;
                    var dialog=CardFailure(problem,delegate(string value) {
                        if (blocked) throw new System.Runtime.InteropServices.ExternalException();
                        copied=value;
                    });
                    var history=UI<TextBox>("History").Text.Replace("\r\n","\n");
                    if (UI<FrameworkElement>("Progress").Visibility!=Visibility.Collapsed ||
                        T("StatusText").Text!=first || (string)T("StatusText").ToolTip!=first ||
                        !history.Contains(message) || !history.Contains(expected) || history.Contains("PRIVATE-LABEL"))
                        throw new InvalidOperationException("Card failure status or history mismatch");
                    var row=(StackPanel)dialog.Tag;
                    var copy=(Button)row.Children[0];
                    var force=(Button)row.Children[1];
                    var close=(Button)row.Children[2];
                    if ((string)force.Content!=(en ? "Mark anyway" : "强制设置") || force.IsDefault || force.IsCancel ||
                        !close.IsDefault || !close.IsCancel || (string)close.Content!=L("取消"))
                        throw new InvalidOperationException("Invalid force option or default action");
                    if ((string)copy.Content!=(en ? "Copy diagnostics" : "复制诊断信息"))
                        throw new InvalidOperationException("Missing localized copy action");
                    Overlay(dir,name+(overflow ? "-long" : small ? "-small" : ""),dialog);
                    var scroll=(ScrollViewer)((DockPanel)row.Parent).Children[1];
                    if (copy.ActualHeight<39 || close.ActualHeight<39 || force.ActualHeight<39 || row.ActualWidth>win.Width-64 ||
                        (overflow && scroll.ScrollableHeight<=0) || scroll.ScrollableWidth>0)
                        throw new InvalidOperationException("Diagnostic actions clipped");
                    copy.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
                    if (copied!=null || (string)copy.Content!=L("复制失败，请重试"))
                        throw new InvalidOperationException("Missing clipboard retry");
                    blocked=false;
                    copy.RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
                    if (copied!=expected || (string)copy.Content!=L("已复制诊断信息"))
                        throw new InvalidOperationException("Unexpected clipboard data");
                    if (!overflow)
                        PreviewForceWarning(dir,name.Replace("card-error","force-warning")+(small ? "-small" : ""),small);
                    Busy(null,false);
                    if (!small) {
                        Navigate(2);
                        T("LogPath").Text=T("LogPath").Text.Replace(host.DataDir,@"%LOCALAPPDATA%\CrazyLantern\R52");
                        Snapshot(dir,name+"-log");
                        Navigate(0);
                        var blockedDialog=CardFailure(plain,delegate(string value) {copied=value;});
                        var ordinary=(StackPanel)blockedDialog.Tag;
                        if (ordinary.Children.Count!=2 || (string)((Button)ordinary.Children[1]).Content!=L("确定"))
                            throw new InvalidOperationException("Repeat force option on a failed forced request");
                        Overlay(dir,name+"-plain",blockedDialog);
                    }
                }
            }
        }
        File.WriteAllText(Path.Combine(dir,"check.txt"),"Card diagnostics, force eligibility and confirmation defaults OK. Mock responses and clipboard only.");
    }

    [STAThread]
    public static int Main(string[] args) {
        bool diagnostics=args.Length>=2 && args[0]=="--card-diagnostics-check";
        bool test = diagnostics || (args.Length>=2 && args[0]=="--offline-check");
        Installer ui=null;
        try {
            var app=new Application();
            ui=new Installer(test);
            if (diagnostics) { ui.PreviewCardDiagnostics(args[1]); return 0; }
            if(test) {
                ui.Preview(args[1]);
                var offline=ui.host.Run(new Data{{"op","offline"}});
                if(S(offline,"version")!="V7.4.3" || S(offline,"files")!="39") throw new InvalidDataException("Package check failed");
                ui.CheckBundledCardFailure(offline);
                File.WriteAllText(Path.Combine(args[1],"check.txt"),"WPF + embedded host + 39 files OK\nIndependent card actions and BOOT version gate checked with simulated devices"
                    +"\nEmbedded card failure and redacted copy action OK"
                    +"\nSimulated install / remove = "+S(offline,"written")+" / "+S(offline,"removed"));
                return 0;
            }
            ui.RestoreTheme(args.Where(a=>!a.StartsWith("--crm=",StringComparison.Ordinal)).ToArray());
            ui.RestoreCrmPage(args);
            return app.Run(ui.win);
        } catch (Exception err) {
            if(test) {Directory.CreateDirectory(args[1]); File.WriteAllText(Path.Combine(args[1],"error.txt"),err.ToString());}
            else MessageBox.Show((ui==null ? "无法启动安装助手。\n" : ui.L("无法启动安装助手。\n"))+err.GetBaseException().Message, "CrazyLantern", MessageBoxButton.OK, MessageBoxImage.Error);
            return 1;
        } finally {if(ui!=null) {ui.StopMusic();ui.host.Dispose();}}
    }
}
