using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Web.Script.Serialization;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Controls;
using System.Windows.Documents;
using System.Windows.Media;

internal sealed partial class Installer
{
    Dictionary<string,string> translations;
    readonly List<Action> refreshLabels = new List<Action>();
    bool english, changingLanguage;
    string LanguageFile { get { return Path.Combine(host.DataDir,"language.txt"); } }

    string L(string source) {
        string translated;
        return english && translations.TryGetValue(source,out translated) ? translated : source;
    }
    string F(string format, params object[] args) { return String.Format(L(format),args); }

    // Backend errors can end with a filename or a native diagnostic. Keep those verbatim.
    string LocalError(string message) {
        if (!english) return message;
        var lines=message.Split('\n');
        for (int i=0;i<lines.Length;i++) {
            var line=lines[i];
            if (line.StartsWith("操作未完成，已写入 ",StringComparison.Ordinal)) {
                line=line.Replace(" 项，已移除 ",L(" 项，已移除 ")).Replace(" 项。",L(" 项。"))
                    .Replace("请勿装入相机，重新检查后再操作。",L("请勿装入相机，重新检查后再操作。"));
            }
            string prefix=translations.Keys.Where(k=>line.StartsWith(k.TrimEnd('\n'),StringComparison.Ordinal))
                .OrderByDescending(k=>k.Length).FirstOrDefault();
            if (prefix!=null) line=L(prefix).TrimEnd('\n')+line.Substring(prefix.TrimEnd('\n').Length);
            lines[i]=line;
        }
        return String.Join("\n",lines);
    }

    // Capture only original, translatable XAML captions before live data is bound.
    // Do not rebuild the window or reissue commands on a language change.
    void Remember(string text, Action<string> set) {
        if (!String.IsNullOrEmpty(text) && translations.ContainsKey(text)) refreshLabels.Add(()=>set(L(text)));
    }
    void CaptureLabels(DependencyObject node) {
        var block=node as TextBlock;
        if (block!=null) {
            if (block.Inlines.Count>1) {
                foreach (Run r in block.Inlines.OfType<Run>()) Remember(r.Text,t=>r.Text=t);
            } else if (block.Name!="TargetHint" && block.Name!="TargetNote") {
                Remember(block.Text,t=>block.Text=t);
            }
            return;
        }
        var control=node as ContentControl;
        if (control!=null) Remember(control.Content as string,t=>control.Content=t);
        foreach (object child in LogicalTreeHelper.GetChildren(node))
            if (child is DependencyObject) CaptureLabels((DependencyObject)child);
    }
    void InitLanguage() {
        using(var r=new StreamReader(Host.Resource("english"), Encoding.UTF8))
            translations=new JavaScriptSerializer().Deserialize<Dictionary<string,string>>(r.ReadToEnd());
        CaptureLabels(win);
        Remember(win.Title,t=>win.Title=t);
        var link=UI<Hyperlink>("RepoLink");
        Remember(link.ToolTip as string,t=>link.ToolTip=t);
        var nameEntry=UI<TextBox>("NameEntry");
        Remember(nameEntry.ToolTip as string,t=>nameEntry.ToolTip=t);
        var notice=UI<Grid>("StartupNotice");
        Remember(AutomationProperties.GetName(notice),t=>AutomationProperties.SetName(notice,t));
        bool saved=false;
        if (!preview) {
            try { saved=File.Exists(LanguageFile) && File.ReadAllText(LanguageFile).Trim()=="en"; }
            catch (IOException) {} catch (UnauthorizedAccessException) {}
        }
        var choice=UI<ComboBox>("LanguageChoice");
        choice.SelectionChanged+=delegate {
            if (!changingLanguage && choice.SelectedIndex>=0) ChangeLanguage(choice.SelectedIndex==1,true);
        };
        B("NoticeLanguage").Click+=delegate {ChangeLanguage(!english,true);};
        ChangeLanguage(saved,false);
    }

    void ChangeLanguage(bool useEnglish, bool save) {
        changingLanguage=true;
        try {
            english=useEnglish;
            UI<ComboBox>("LanguageChoice").SelectedIndex=english?1:0;
            foreach(var apply in refreshLabels) apply();
            B("NoticeLanguage").Content=english?"简体中文":"English";
            T("LogPath").Text=L("电脑记录目录   ")+host.DataDir+L("\nCardBackups 保存卡启动区备份，Camera 保存机身回执。");
            var targets=UI<ComboBox>("Targets");
            int selected=targets.SelectedIndex;
            if(cards.Count>0) {
                targets.ItemsSource=cards.Select(Label).ToArray();
                targets.SelectedIndex=selected;
            }
            if (hasRefreshed || cards.Count>0) RefreshHints();
            else T("TargetHint").Text=L("请先刷新，再选择盘符");
            if(card!=null && S(card,"boot_id").Length>=12) InspectedNote();
            else if (selected>=0 || !hasRefreshed) UpdateTargetNote(selected);
            if(activePage>=0) {
                T("PageTitle").Text=L(titles[activePage]);
                T("PageHint").Text=L(hints[activePage]);
                SetStatus(activePage==0 ? L("请插入读卡器并刷新列表。") : L(titles[activePage]), IdleColor);
                Update();
                MusicLabel();
                if (pages[activePage]=="Crm") PaintCrm();
                if (darkFolder==null) T("DarkFolder").Text=L("请选择电脑上的原始 CR3 文件夹。");
            }
        } finally { changingLanguage=false; }
        if (preview || !save) return;
        try {
            Directory.CreateDirectory(host.DataDir);
            File.WriteAllText(LanguageFile,english?"en":"zh",Encoding.ASCII);
        } catch (Exception e) {
            if (!(e is IOException || e is UnauthorizedAccessException)) throw;
            SetStatus(L("本次语言选择仅在当前窗口有效。"),WarnColor);
        }
    }
}
