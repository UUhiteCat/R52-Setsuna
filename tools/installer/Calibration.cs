using System;
using System.Diagnostics;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using Data = System.Collections.Generic.Dictionary<string,object>;

internal sealed partial class Installer
{
    string darkFolder, darkResult;

    void ResetDarkSelection() {
        darkFolder=darkResult=null;
        T("DarkFolder").ToolTip=null;
        T("DarkFolder").Text=L("请选择电脑上的原始 CR3 文件夹。");
        T("DarkResult").Text="";
        Show("DarkResult",false);
        Show("OpenDark",false);
        UI<CheckBox>("DarkConfirm").IsChecked=false;
        B("ComputeDark").IsEnabled=false;
    }

    void WireCalibration() {
        var confirmed=UI<CheckBox>("DarkConfirm");
        ResetDarkSelection();
        OnClick("SavePlan",delegate {
            var save=new Microsoft.Win32.SaveFileDialog {
                Title=L("保存拍摄清单"), FileName=english?"DGO-64-Checklist-en.png":"DGO-64-Checklist.png",
                Filter="PNG (*.png)|*.png", DefaultExt=".png", AddExtension=true, OverwritePrompt=true
            };
            if (save.ShowDialog(win)==true) {
                using (var image=Host.Resource(english?"plan_en":"plan_zh"))
                using (var file=save.OpenFile()) image.CopyTo(file);
                SetStatus(L("拍摄清单已保存。"),OkColor);
            }
            return System.Threading.Tasks.Task.FromResult(0);
        });
        confirmed.Checked+=delegate {B("ComputeDark").IsEnabled=darkFolder!=null;};
        confirmed.Unchecked+=delegate {B("ComputeDark").IsEnabled=false;};
        B("PickDark").Click+=delegate {
            using(var d=new System.Windows.Forms.FolderBrowserDialog()) {
                d.ShowNewFolderButton=false;
                d.Description=L("请选择包含 64 张原始 CR3 的目录");
                if(d.ShowDialog()!=System.Windows.Forms.DialogResult.OK) return;
                ResetDarkSelection();
                darkFolder=d.SelectedPath;
                T("DarkFolder").Text=darkFolder;
                T("DarkFolder").ToolTip=darkFolder;
            }
        };
        OnClick("ComputeDark",async delegate {
            if (darkFolder==null || confirmed.IsChecked!=true) return;
            Show("OpenDark",false);
            T("DarkResult").Text="";
            Show("DarkResult",false);
            var job=new Data{{"op","calibrate"},{"mode","complete"},{"input",darkFolder},
                             {"confirmed",true},{"english",english}};
            var result=await Job(L("正在解码 64 张暗场并计算三份校正文件…"),job);
            darkResult=S(result,"folder");
            T("DarkResult").Text=S(result,"summary")+Environment.NewLine
                +String.Join(", ",Values(result,"files"))+Environment.NewLine+darkResult;
            Show("DarkResult",true);
            Show("OpenDark",true);
            Record(L("校正完成。输出目录 ")+darkResult);
            UI<ScrollViewer>("Scroll").ScrollToBottom();
        });
        OnClick("OpenDark",delegate {
            if (!String.IsNullOrEmpty(darkResult) && Directory.Exists(darkResult))
                Process.Start(new ProcessStartInfo(darkResult){UseShellExecute=true});
            return System.Threading.Tasks.Task.FromResult(0);
        });
    }

    void PreviewCalibration(string dir) {
        int previous=activePage;
        var scroll=UI<ScrollViewer>("Scroll");
        double offset=scroll.VerticalOffset;
        B("NavCalibration").RaiseEvent(new RoutedEventArgs(Button.ClickEvent));
        if(B("ComputeDark").IsEnabled || UI<StackPanel>("Calibration").Visibility!=Visibility.Visible ||
           UI<StackPanel>("CompletePlan").Visibility!=Visibility.Visible || activePage!=6)
            throw new InvalidOperationException("Bad calibration page");
        string suffix=english?"-en":"";
        using (var image=Host.Resource(english?"plan_en":"plan_zh"))
            if (image==null || image.Length<1024 || image.ReadByte()!=137)
                throw new InvalidDataException("Missing shooting checklist");
        scroll.ScrollToHome();
        Snapshot(dir,"dark-complete"+suffix);
        scroll.ScrollToVerticalOffset(240);
        Snapshot(dir,"dark-shots"+suffix);
        scroll.ScrollToBottom();
        Snapshot(dir,"dark-complete-bottom"+suffix);
        Navigate(previous);
        scroll.UpdateLayout();
        scroll.ScrollToVerticalOffset(offset);
    }
}
