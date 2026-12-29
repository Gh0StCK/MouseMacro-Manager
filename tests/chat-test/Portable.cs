using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Security.Cryptography;
using System.Windows.Forms;

[assembly: AssemblyTitle("MouseMacro Manager – ChatTest v2")]
[assembly: AssemblyProduct("MouseMacro Manager")]
[assembly: AssemblyVersion("0.1.0.32")]

internal static class Portable {
    const string Title = "MouseMacro • ChatTest v2";
    const string Profiles = "MouseMacro.profiles.ini";
    const string Settings = "MouseMacro.settings.ini";
    const string Startup = "Start_MouseMacro.ahk";

    static string Source(string parent, bool test) {
        if (File.Exists(Path.Combine(parent, Profiles))) return parent;
        if (test) return null;
        var answer = MessageBox.Show("Скопировать профили и настройки из предыдущей версии?\n\nДа — выбрать MouseMacro.profiles.ini.\nНет — начать с пустыми профилями.",
            Title, MessageBoxButtons.YesNoCancel, MessageBoxIcon.Question);
        if (answer == DialogResult.Cancel) return null;
        if (answer == DialogResult.No) return "";
        using (var pick = new OpenFileDialog()) {
            pick.Title = "Выбери файл профилей MouseMacro";
            pick.Filter = "Профили MouseMacro|" + Profiles;
            pick.CheckFileExists = true;
            pick.RestoreDirectory = true;
            if (pick.ShowDialog() != DialogResult.OK) return null;
            if (!String.Equals(Path.GetFileName(pick.FileName), Profiles, StringComparison.OrdinalIgnoreCase))
                throw new IOException("Нужен файл " + Profiles);
            return Path.GetDirectoryName(pick.FileName);
        }
    }

    static void Check(string dir, ZipArchive bundle) {
        using (var sha = SHA256.Create()) {
            foreach (var item in bundle.Entries) {
                var file = Path.Combine(dir, item.FullName);
                using (var src = item.Open())
                using (var dst = File.OpenRead(file))
                    if (item.Length != dst.Length || !sha.ComputeHash(src).SequenceEqual(sha.ComputeHash(dst)))
                        throw new IOException("Файл отличается от тестовой сборки. Запусти EXE в отдельной папке.\n" + file);
            }
        }
    }

    static bool Prepare(string parent, string dir, bool test) {
        using (var data = Assembly.GetExecutingAssembly().GetManifestResourceStream("Payload"))
        using (var bundle = new ZipArchive(data, ZipArchiveMode.Read)) {
            if (Directory.Exists(dir)) {
                Check(dir, bundle);
                return true;
            }
            var source = Source(parent, test);
            if (source == null) return false;
            var stage = Path.Combine(parent, "ChatTest-tmp-" + Guid.NewGuid().ToString("N"));
            Directory.CreateDirectory(stage);
            try {
                bundle.ExtractToDirectory(stage);
                Check(stage, bundle);
                if (source.Length != 0) {
                    File.Copy(Path.Combine(source, Profiles), Path.Combine(stage, Profiles));
                    if (File.Exists(Path.Combine(source, Settings)))
                        File.Copy(Path.Combine(source, Settings), Path.Combine(stage, Settings));
                }
                Directory.Move(stage, dir);
            } finally {
                if (Directory.Exists(stage)) Directory.Delete(stage, true);
            }
            return true;
        }
    }

    [STAThread]
    static int Main(string[] args) {
        bool test = args.Length == 1 && args[0] == "--test-package";
        try {
            var parent = AppDomain.CurrentDomain.BaseDirectory;
            var dir = Path.Combine(parent, "ChatTest-v2-Portable");
            if (!Prepare(parent, dir, test)) return test ? 2 : 0;
            var run = new ProcessStartInfo(Path.Combine(dir, @"Runtime\AutoHotkey64.exe")) {
                WorkingDirectory = dir, UseShellExecute = false,
                Arguments = test ? "/ErrorStdOut=UTF-8 /Validate \"" + Startup + "\"" : "\"" + Startup + "\""
            };
            using (var proc = Process.Start(run)) {
                if (!test) return 0;
                if (!proc.WaitForExit(30000)) { proc.Kill(); return 3; }
                return proc.ExitCode;
            }
        } catch (Exception err) {
            if (test) Console.Error.WriteLine(err.ToString());
            else MessageBox.Show(err.Message, Title, MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
