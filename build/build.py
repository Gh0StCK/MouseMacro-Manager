"""Compile the Windows x64 distribution from verified Git blobs."""
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
REPO = HERE.parent
import sys
sys.path.insert(0,str(REPO/"tests"/"standalone"))
REV = "53fc321984d1ad9665038950f5ef4cedd1face35"


def original(name):
    return subprocess.check_output(["git", "show", "HEAD:" + name], cwd=REPO)


def edit(text, old, new):
    assert text.count(old) == 1, old
    return text.replace(old, new)


def cut(text, start, end):
    return edit(text, text[text.index(start):text.index(end, text.index(start))], "")


def stage(dest):
    # Shape an isolated compiled copy without modifying the source checkout.
    # No changes to the ordinary executable scripts, ZIP or update channel.
    manifest = json.loads(original("update.json"))
    version = manifest["version"]
    assert re.fullmatch(r"0\.1\.0-preview\.\d+",version)
    app = {}
    for name, checksum in manifest["files"].items():
        data = original(name)
        assert hashlib.sha256(data).hexdigest() == checksum
        app[name] = data.decode("utf-8-sig")
    s = app["MouseMacro_WebView.ahk"]
    s = edit(s, "#SingleInstance Force", "#SingleInstance Off\n#Include Standalone.ahk\n#Include ExeUpdate.ahk")
    s = cut(s, "; Automated version-check regression", "ErrorLogPath := A_ScriptDir")
    s = cut(s, "if UpdateInstallerRunning(", "try InitServiceHotkeys()")
    s = edit(s, 'A_Args[1] = "--after-auto-update"', '(A_Args[1] = "--after-auto-update" || A_Args[1] = "--migrate")')
    s = s[:s.index("; Only on the disposable Windows runner.")]
    s = cut(s, "; Remove only the obsolete temporary", "OnError(LogUnhandledAppError)")
    s = edit(s, "ErrorLogPath := A_ScriptDir", """try {
    if A_Args.Length = 2 && A_Args[1] = "--portable-swap" {
        PortableSwap(A_Args[2])
        ExitApp()
    }
    if (!A_Args.Length || !(A_Args[1] ~= "^--(after-auto-update|auto-update-failed)$")) && UpdateInstallerRunning(PortableLock())
        ExitApp()
    StandaloneStart()
} catch as err {
    MsgBox("Не удалось запустить MouseMacro. " err.Message, "MouseMacro", "Icon!")
    ExitApp(1)
}
ErrorLogPath := A_ScriptDir""")
    app["MouseMacro_WebView.ahk"] = s
    s = app["src/LegacyGui.ahk"]
    s = cut(s, "; Use native WinRT", "PauseMacrosFromTray(*) {")
    app["src/LegacyGui.ahk"] = cut(s, "InstallAppIcon(gui,", "ExitManager(*) {")
    s = app["src/WebViewHost.ahk"]
    s = cut(s, "AppVersion() {", "AppUpdateState(available, installed) {")
    s = s[:s.index('ApplyAppUpdate(automaticVersion := "") {')]
    s = cut(s, '    if FileExist(A_ScriptDir "\\.testing-channel") {', '    ; A manual request')
    s = s.replace('FileExist(A_ScriptDir "\\.testing-channel")', 'false')
    s = edit(s, '"https://raw.githubusercontent.com/Gh0StCK/MouseMacro-Manager/updates/update.json"', 'PortableManifest()')
    s = edit(s, 'req.SetRequestHeader("Cache-Control", "no-cache")', 'req.Option[6] := false\n        req.SetRequestHeader("Cache-Control", "no-cache")')
    s = cut(s, "        if !RegExMatch(data,", "        state := AppUpdateState(")
    s = edit(s, "        state := AppUpdateState(", "        version := PortableRelease(data).version\n        state := AppUpdateState(")
    s = edit(s, "    if background && IsObject(UpdateCheckRequest)", "    if AppUpdatePending\n        return\n    if background && IsObject(UpdateCheckRequest)")
    s = edit(s, "    if AppUpdatePending\n        return\n    if background", "    global AppUpdatePending\n    if AppUpdatePending\n        return\n    if background")
    s = cut(s, '    WebGui := WebViewGui(', '    ; WebView2 is ONLY')
    s = edit(s, '    global WebGui, StartMinimized\n    ; WebView2 is ONLY',
             r'''    global WebGui, StartMinimized
    opts := {DataDir: A_ScriptDir "\MouseMacro.WebView2\Browser", DllPath: A_ScriptDir "\MouseMacro.WebView2\WebView2Loader.dll"}
    WebGui := WebViewGui("+Resize MinSize850x480", "MouseMacro",, opts)
    ; WebView2 is ONLY''')
    s = edit(s, '    WebGui.BrowseFolder(A_ScriptDir "\\web")\n', '')
    app["src/WebViewHost.ahk"] = s
    s = app["src/WebActions.ahk"]
    app["src/WebActions.ahk"] = edit(s, '            case "ready":',
        '''            case "standaloneLoaded":
                WebGui.Title := "MouseMacro " AppVersion()
                PortableReady()
            case "ready":''')
    s = app["src/Hotkeys.ahk"]
    app["src/Hotkeys.ahk"] = s[:s.index("TestChatGuard() {")]
    s = app["web/app.js"]
    s = edit(s, "function acceptWebState(d){", "let standaloneReady=false;\nfunction acceptWebState(d){")
    s = edit(s, ' render();\n return true;\n}\nif(host){', ''' render();
 if(!standaloneReady && full && getComputedStyle(document.documentElement).getPropertyValue('--bg').trim()){
  standaloneReady=true;
  call('standaloneLoaded');
 }
 return true;
}
if(host){''')
    app["web/app.js"] = s
    for name, text in app.items():
        destfile = dest / name
        if name.startswith("web/"):
            destfile = dest / destfile.name
        elif not name.startswith("src/") and name != "MouseMacro_WebView.ahk":
            continue
        destfile.parent.mkdir(exist_ok=True)
        destfile.write_bytes(text.encode("utf-8-sig" if destfile.suffix in (".ahk", ".html") else "utf-8"))
    standalone = (HERE/"Standalone.ahk").read_text(encoding="utf-8").replace("@VERSION@",version).replace("@FILEVERSION@",version.replace("-preview.","."))
    (dest/"Standalone.ahk").write_bytes(standalone.encode("utf-8-sig"))
    (dest/"ExeUpdate.ahk").write_bytes(b"\xef\xbb\xbf"+(HERE/"ExeUpdate.ahk").read_bytes())
    (dest/"app.ico").write_bytes(base64.b64decode(re.search(r'data:image/x-icon;base64,([^"]+)',app["web/index.html"])[1]))
    subprocess.run(["node", "--check", dest/"app.js"], check=True)


def build():
    temp = Path(os.environ["RUNNER_TEMP"])
    build_dir = Path(tempfile.mkdtemp(prefix="MouseMacro build ", dir=temp))
    stage(build_dir)
    deps = temp / "webviewtoo" / ("WebViewToo-" + REV)
    shutil.copytree(deps/"Lib", build_dir/"Lib", ignore=shutil.ignore_patterns("*bit"))
    dll = (deps/"Lib/64bit/WebView2Loader.dll").read_bytes()
    assert hashlib.sha1(b"blob %d\0" % len(dll) + dll).hexdigest() == "c757cca2fd65e95b1dc7e65d9f113ec9233a0415"
    (build_dir/"WebView2Loader.dll").write_bytes(dll)
    base = next((temp/"ahk").rglob("AutoHotkey64.exe"))
    assert hashlib.sha256((temp/"ahk.zip").read_bytes()).hexdigest() == "384a4c125e8d7b5b77ddbd5a593ec761d3e9e96e97a95931cf56e9a077fda114"
    with zipfile.ZipFile(temp/"ahk.zip") as arch:
        assert base.read_bytes() == arch.read(next(n for n in arch.namelist() if n.endswith("AutoHotkey64.exe")))
    (build_dir/"Notices.txt").write_bytes(original("LICENSE") + b"\nWebViewToo\n" + (deps/"LICENSE").read_bytes()
        + b"\nAutoHotkey v2.0.32 - https://github.com/AutoHotkey/AutoHotkey/tree/v2.0.32\n"
        + next((temp/"ahk").rglob("license.txt")).read_bytes())
    compiler = next((temp/"compiler").rglob("Ahk2Exe.exe"))
    target = build_dir/"MouseMacro.exe"
    src = build_dir/"MouseMacro_WebView.ahk"
    subprocess.run([base, "/ErrorStdOut=UTF-8", "/Validate", src], cwd=build_dir, check=True, timeout=30)
    subprocess.run([compiler, "/silent", "verbose", "/in", src, "/out", target, "/base", base,
                    "/ahk", base, "/icon", build_dir/"app.ico", "/compress", "0", "/cp", "65001"],
                   cwd=build_dir, timeout=60, check=True)
    data = target.read_bytes()
    assert data.startswith(b"MZ") and dll in data
    assert (build_dir/"app.js").read_bytes() in data and (build_dir/"styles.css").read_bytes() in data
    print("EXE bytes", len(data), "SHA256", hashlib.sha256(data).hexdigest(), flush=True)
    from smoke import run
    profile = run(target, dll)
    from test_migration import migration_test
    migration_test(target, profile, base, deps)
    from test_updates import run_updates
    run_updates(build_dir, base, compiler, profile)
    with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
        assert target.read_bytes() == data
        print("exe=" + str(target), file=output)
        print("digest=" + hashlib.sha256(data).hexdigest(), file=output)
        print("version=" + original("VERSION.txt").decode().strip(), file=output)


if __name__ == "__main__":
    build()
