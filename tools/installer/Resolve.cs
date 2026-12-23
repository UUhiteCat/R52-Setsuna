using System;
using System.IO;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using Data = System.Collections.Generic.Dictionary<string,object>;

internal sealed partial class Installer
{
    Data crm;
    string crmFolder;
    // Elevation can resume a read-only check. Never pass a write request.
    string CrmResumeArgument() {
        return "--crm="+(CrmTarget=="opencl" ? "opencl:" : "")+Convert.ToBase64String(Encoding.UTF8.GetBytes(crmFolder));
    }
    void RestoreCrmPage(string[] args) {
        foreach(string arg in args) {
            if (!arg.StartsWith("--crm=",StringComparison.Ordinal)) continue;
            try {
                string value=arg.Substring(6);
                bool opencl=value.StartsWith("opencl:",StringComparison.Ordinal);
                string path=Encoding.UTF8.GetString(Convert.FromBase64String(opencl ? value.Substring(7) : value));
                if (path.Length<3 || path[1]!=':' || path[2]!='\\' || path.IndexOf('\0')>=0) return;
                crmFolder=path;
                UI<ComboBox>("CrmMode").SelectedIndex=opencl ? 1 : 0;
                Navigate(Array.IndexOf(pages,"Crm"));
            } catch (FormatException) {}
            return;
        }
    }
    string CrmTarget { get { return UI<ComboBox>("CrmMode").SelectedIndex==1 ? "opencl" : "cuda"; } }

    string CrmLabel(string mode) {
        switch(mode) {
            case "original":return L("原版 SDK");
            case "cpu":return "CPU";
            case "cuda":return "CPU + CUDA";
            case "opencl":return "CPU + CUDA + OpenCL";
            case "unknown":return L("不支持此版本");
            case "missing":return L("未找到 SDK");
            default:return L("未检查");
        }
    }
    void PaintCrm() {
        string mode=S(crm,"mode");
        bool patched=mode=="cpu" || mode=="cuda" || mode=="opencl";
        bool known=patched || mode=="original";
        bool conflict=Yes(crm,"conflict");
        bool access=known && !conflict;
        Chip("CrmChip","CrmDot","CrmLabel", conflict?"bad":patched?"ok":known?"info":
             crm==null?"neutral":"warn",CrmLabel(mode));
        T("CrmPath").Text=crm==null ? L("检测默认安装目录，或手动选择 Resolve.exe。") : S(crm,"file");
        T("CrmInfo").Text=known ? "Canon CRM SDK  2.10.0.22   ·   SHA-256   "+S(crm,"digest").Substring(0,16)+"…"
                          : mode=="missing"?L("找不到 Resolve.exe 或 CrmSdk.dll，请手动选择安装位置。")
                          : mode=="unknown"?L("此文件与支持的版本不匹配，助手不会修改它。"):"";
        T("CrmInfo").ToolTip=known ? S(crm,"digest") : null;
        T("CrmModeHint").Text=CrmTarget=="opencl"?
            L("包含 CPU 和 CUDA 修复，另扩大 OpenCL 缓冲区。OpenCL 未经过完整测试，建议使用 CUDA。"):
            L("适合 NVIDIA CUDA 用户，同时扩大 CPU 缓冲区。不会切换达芬奇的 GPU 模式。");
        T("CrmBackup").Text=conflict?L("备份文件与原版不符，请先将它移到其他目录。"):
            Yes(crm,"saved")?L("原件备份已核对。")+" "+S(crm,"backup"):
            L("首次更改时在安装目录保留原件备份。已修复的已知版本也可还原。");
        B("ApplyCrm").IsEnabled=access && Elevated && mode!=CrmTarget;
        B("RestoreCrm").IsEnabled=access && Elevated && patched;
        UI<ComboBox>("CrmMode").IsEnabled=access;
        Show("ElevateCrm",access && !Elevated);
        Show("ApplyCrm",!access || Elevated);
        Show("RestoreCrm",!access || Elevated);
    }
    async Task ScanCrm() {
        crm=null; PaintCrm();
        ShowCrmResult(await Job(L("正在核对达芬奇的 CRM SDK…"),new Data {
            {"op","resolve_crm"},{"action","inspect"},{"folder",crmFolder}
        }));
    }
    void ShowCrmResult(Data state) {
        // The installed variant belongs in the badge, not in the target selector.
        crm=state;
        crmFolder=S(crm,"folder");
        PaintCrm();
        SetStatus(CrmLabel(S(crm,"mode")),B("ApplyCrm").IsEnabled?BusyColor:IdleColor);
    }
    async Task ChangeCrm(bool restore) {
        if (crm==null || !Elevated) return;
        string to=restore?"original":CrmTarget;
        string title=restore?L("还原原版"):L("应用修复");
        string note=restore?L("将 CrmSdk.dll 恢复为已核对的原版，保留备份文件。"):
            L("仅更换本机 CrmSdk.dll。修改会使原数字签名失效，可能增加内存和显存占用。");
        string details=CrmLabel(S(crm,"mode"))+"  →  "+CrmLabel(to)+"\n\n"+
             S(crm,"file")+"\n\n"+L("原件备份")+"  "+S(crm,"backup");
        if (!Confirm(title,"DaVinci Resolve",note,details,title,true,L("我已保存工作并完全退出达芬奇。"))) return;
        var request=new Data {{"op","resolve_crm"},{"action","change"},{"folder",crmFolder},
            {"expected",S(crm,"digest")},{"target",to},{"confirmed",true}};
        crm=null; PaintCrm();
        crm=await Job(L("正在更新并校验 CRM SDK…"),request);
        PaintCrm();
        string msg=restore?L("已还原原版 CRM SDK。"):L("CRM 修复已应用。请重新打开达芬奇检查原始素材。");
        Record(msg+" "+S(crm,"file")+" · "+CrmLabel(to));
        Alert("DaVinci Resolve",CrmLabel(to),msg,"ok");
    }
    void WireCrm() {
        PaintCrm();
        B("NavCrm").Click+=async delegate { if (!preview) await Run(ScanCrm); };
        OnClick("ScanCrm",ScanCrm);
        OnClick("PickCrm",async delegate {
            var picker=new Microsoft.Win32.OpenFileDialog {
                Title=L("选择达芬奇的 Resolve.exe"),Filter="DaVinci Resolve|Resolve.exe",CheckFileExists=true
            };
            if(picker.ShowDialog(win)!=true) return;
            if(!String.Equals(Path.GetFileName(picker.FileName),"Resolve.exe",StringComparison.OrdinalIgnoreCase))
                throw new IOException(L("选择达芬奇的 Resolve.exe"));
            crmFolder=Path.GetDirectoryName(picker.FileName);
            await ScanCrm();
        });
        UI<ComboBox>("CrmMode").SelectionChanged+=delegate { PaintCrm(); };
        OnClick("ApplyCrm",()=>ChangeCrm(false));
        OnClick("RestoreCrm",()=>ChangeCrm(true));
        OnClick("ElevateCrm",Elevate);
    }
    void PreviewCrm(string dir) {
        bool lang=english;
        string example=@"C:\Resolve Test\测试";
        RestoreCrmPage(new[]{"--crm="+Convert.ToBase64String(Encoding.UTF8.GetBytes(example))});
        if (pages[activePage]!="Crm" || crmFolder!=example) throw new InvalidOperationException("CRM resume");
        crmFolder=null;
        B("NavCrm").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if (pages[activePage]!="Crm" || B("ApplyCrm").IsEnabled) throw new InvalidOperationException("CRM page");
        crm=new Data{{"mode","original"},{"digest","75481252ed5e12a699a5e9732207552baab3fe9233fd686b1eed1f9e47bda3dc"},
            {"file",@"C:\Program Files\Blackmagic Design\DaVinci Resolve\CrmSdk.dll"}};
        ChangeLanguage(false,false);PaintCrm();
        if(!B("ApplyCrm").IsEnabled || B("RestoreCrm").IsEnabled) throw new InvalidOperationException("CRM original");
        Snapshot(dir,"crm");
        ShowCrmResult(new Data{{"mode","opencl"},{"folder",example},{"file",S(crm,"file")},
            {"digest","89a9f0b904974aae25d623ac0fa3eb8e426fdfa44afc90d6df108d654e43cd15"}});
        if(CrmTarget!="cuda" || T("CrmLabel").Text!="CPU + CUDA + OpenCL" || !B("ApplyCrm").IsEnabled)
            throw new InvalidOperationException("CRM detected mode changed the default");
        Snapshot(dir,"crm-default");
        UI<ComboBox>("CrmMode").SelectedIndex=1;
        string resume=CrmResumeArgument();
        UI<ComboBox>("CrmMode").SelectedIndex=0;
        RestoreCrmPage(new[]{resume});
        if(CrmTarget!="opencl" || !T("CrmModeHint").Text.Contains("未经过完整测试，建议使用 CUDA"))
            throw new InvalidOperationException("CRM manual selection");
        Snapshot(dir,"crm-opencl");
        ChangeLanguage(true,false);
        if(B("ApplyCrm").IsEnabled || !B("RestoreCrm").IsEnabled) throw new InvalidOperationException("CRM restore");
        Snapshot(dir,"crm-en");
        crm["mode"]="unknown";PaintCrm();
        if(B("ApplyCrm").IsEnabled || B("RestoreCrm").IsEnabled) throw new InvalidOperationException("CRM unknown");
        crm=null;crmFolder=null;UI<ComboBox>("CrmMode").SelectedIndex=0;ChangeLanguage(lang,false);
    }
}
