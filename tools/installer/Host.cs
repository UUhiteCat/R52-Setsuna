using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Security.AccessControl;
using System.Security.Principal;
using System.Text;
using System.Threading.Tasks;
using System.Web.Script.Serialization;
using Data = System.Collections.Generic.Dictionary<string,object>;

[assembly: AssemblyTitle("CrazyLantern 安装助手")]
[assembly: AssemblyProduct("R52 CrazyLantern")]
[assembly: AssemblyVersion("7.4.3.0")]
[assembly: AssemblyFileVersion("7.4.3.0")]

// The card backend supplies localized guidance and a separate redacted report.
internal sealed class CardDiagnosticException : IOException
{
    internal readonly string Diagnostic;
    internal readonly bool CanForce;
    internal CardDiagnosticException(string message, string diagnostic, bool canForce=false) : base(message) {
        Diagnostic = diagnostic;
        CanForce = canForce;
    }
}

internal sealed class Host : IDisposable
{
    internal static bool IsCardOperation(Data request) {
        switch ((string)request["op"]) {
            case "cards": case "inspect": case "plan": case "apply": case "mark": case "clear": case "force_mark": return true;
            default: return false;
        }
    }
    internal static Data CheckedResult(Data request, Data result) {
        if ((bool)result["ok"]) return (Data)result["data"];
        string message = (string)result["error"];
        object value;
        if (IsCardOperation(request) && result.TryGetValue("diagnostic", out value) &&
            !String.IsNullOrWhiteSpace(value as string)) {
            // Only an explicit backend decision on a normal marker request can
            // offer the warning. A failed forced request cannot offer it again.
            object flag;
            bool canForce=(string)request["op"]=="mark" && result.TryGetValue("can_force",out flag)
                && flag is bool && (bool)flag;
            throw new CardDiagnosticException(message, (string)value, canForce);
        }
        throw new IOException(message);
    }
    internal static bool Admin {
        get { return new WindowsPrincipal(WindowsIdentity.GetCurrent()).IsInRole(WindowsBuiltInRole.Administrator); }
    }
    internal readonly string DataDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "CrazyLantern", "R52");
    readonly string folder = Path.Combine(Path.GetTempPath(), "CrazyLantern-" + Guid.NewGuid().ToString("N"));
    bool ready, calibrationReady;
    internal static Stream Resource(string name) {
        return Assembly.GetExecutingAssembly().GetManifestResourceStream(name);
    }
    void Unpack() {
        if (ready) return;
        DirectorySecurity acl = new DirectorySecurity();
        acl.SetAccessRuleProtection(true, false);
        var ids = new[] {new SecurityIdentifier(WellKnownSidType.LocalSystemSid, null),
            new SecurityIdentifier(WellKnownSidType.BuiltinAdministratorsSid, null),
            Admin ? null : WindowsIdentity.GetCurrent().User};
        foreach (var id in ids) {
            if (id != null) acl.AddAccessRule(new FileSystemAccessRule(id,FileSystemRights.FullControl,
                InheritanceFlags.ContainerInherit|InheritanceFlags.ObjectInherit, PropagationFlags.None, AccessControlType.Allow));
        }
        Directory.CreateDirectory(folder, acl);
        Extract("runtime");
        ready = true;
    }
    void Extract(string name) {
        using (var stream = Resource(name))
        using (var zip = new ZipArchive(stream, ZipArchiveMode.Read)) {
            foreach (var file in zip.Entries) {
                string dest = Path.GetFullPath(Path.Combine(folder, file.FullName));
                if (!dest.StartsWith(folder + "\\", StringComparison.OrdinalIgnoreCase)) throw new IOException("内置组件路径无效。");
                Directory.CreateDirectory(Path.GetDirectoryName(dest));
                using (var input = file.Open())
                using (var output = File.Create(dest)) input.CopyTo(output);
            }
        }
    }
    internal Data Run(Data request) {
        Unpack();
        if (!calibrationReady && ((string)request["op"]=="calibrate" || (string)request["op"]=="offline")) {
            Extract("calibration");
            calibrationReady=true;
        }
        var json = new JavaScriptSerializer();
        var proc = new ProcessStartInfo(Path.Combine(folder,"python.exe"), "-I -B -S -X utf8 tools\\installer\\engine.py");
        proc.UseShellExecute = false;
        proc.CreateNoWindow = true;
        proc.WorkingDirectory = folder;
        proc.RedirectStandardInput = proc.RedirectStandardError = proc.RedirectStandardOutput = true;
        proc.StandardOutputEncoding = proc.StandardErrorEncoding = Encoding.UTF8;
        proc.EnvironmentVariables["PATH"] = folder + ";" + Environment.SystemDirectory + ";" + Environment.GetFolderPath(Environment.SpecialFolder.Windows);
        using (var child = Process.Start(proc)) {
            var output = child.StandardOutput.ReadToEndAsync();
            var error = child.StandardError.ReadToEndAsync();
            byte[] message = Encoding.UTF8.GetBytes(json.Serialize(request));
            child.StandardInput.BaseStream.Write(message,0,message.Length);
            child.StandardInput.BaseStream.Close();
            // A standard read-only identification request has no BootDisk session.
            if ((string)request["op"]=="version" && !child.WaitForExit(20000)) {
                if (!child.HasExited) child.Kill();
                child.WaitForExit();
                throw new IOException("读取机身版本超时。请检查 USB 数据线，并关闭占用相机的软件。");
            }
            child.WaitForExit();
            string reply = output.Result;
            string err = error.Result.Trim();
            if (child.ExitCode == 124) throw new IOException("相机响应超时，USB 服务结束状态未知。请检查相机和操作记录，勿重复执行。");
            if (child.ExitCode != 0 || reply.Length == 0)
                throw new IOException("本次操作未确认完成。 " + (err.Length > 450 ? err.Substring(err.Length-450) : err));
            return CheckedResult(request, json.Deserialize<Data>(reply));
        }
    }
    public void Dispose() {
        try {
            if (Directory.Exists(folder)) Directory.Delete(folder, true);
        } catch (IOException) {} catch (UnauthorizedAccessException) {}
    }
}
