"""Package the isolated chat test on the Windows runner. No release/update writes."""
from pathlib import Path
import base64
import hashlib
import json
import os
import re
import subprocess
import tempfile
import zipfile

root = Path(__file__).resolve().parents[2]
temp = Path(os.environ["RUNNER_TEMP"])
out = Path(tempfile.mkdtemp(prefix="ChatTest build ", dir=temp))
compiler = Path(os.environ["WINDIR"]) / "Microsoft.NET/Framework64/v4.0.30319/csc.exe"
target = out / "MouseMacro-ChatTest-v2.exe"
revision = "53fc321984d1ad9665038950f5ef4cedd1face35"
libroot = temp / "webviewtoo" / ("WebViewToo-" + revision)
runtime = next((temp / "ahk").rglob("AutoHotkey64.exe"))
payload = out / "payload.zip"
icon = out / "MouseMacro.ico"


def original(name):
    return subprocess.check_output(["git", "show", "HEAD:" + name], cwd=root)


def digest(data):
    return hashlib.sha256(data).hexdigest()


assert digest((temp / "ahk.zip").read_bytes()) == "384a4c125e8d7b5b77ddbd5a593ec761d3e9e96e97a95931cf56e9a077fda114"
with zipfile.ZipFile(temp / "ahk.zip") as official:
    assert runtime.read_bytes() == official.read(next(n for n in official.namelist() if n.endswith("AutoHotkey64.exe")))
manifest = json.loads(original("update.json"))["files"]
with zipfile.ZipFile(payload, "w", zipfile.ZIP_DEFLATED) as z:
    for name, expected in manifest.items():
        data = original(name)
        assert digest(data) == expected
        z.writestr(name, data)
    for name in ("update.json", "LICENSE"):
        z.writestr(name, original(name))
    z.writestr("CHAT-TEST.txt", ("MouseMacro Manager / ChatTest v2\r\n"
        "Keep this marker to retain the test mode. Exit via the tray before switching versions.\r\n"
        "AutoHotkey 2.0.32 x64 (GPL v2), unmodified. Corresponding source and license:\r\n"
        "https://github.com/AutoHotkey/AutoHotkey/tree/v2.0.32\r\n"
        "WebViewToo (MIT): https://github.com/The-CoDingman/WebViewToo/tree/" + revision + "\r\n"))
    z.write(runtime, "Runtime/AutoHotkey64.exe")
    z.write(next((temp / "ahk").rglob("license.txt")), "Runtime/license.txt")
    z.write(libroot / "LICENSE", "Lib/LICENSE-WebViewToo.txt")
    for p in (libroot / "Lib").rglob("*"):
        if p.is_file() and (p.suffix.lower() == ".ahk" or p.name == "WebView2Loader.dll"):
            z.write(p, p.relative_to(libroot).as_posix())
    assert {"Lib/64bit/WebView2Loader.dll", "Lib/WebViewToo.ahk", "Lib/WebView2.ahk"} <= set(z.namelist())
icon.write_bytes(base64.b64decode(re.search(rb'data:image/x-icon;base64,([^"]+)', original("web/index.html"))[1]))
subprocess.run([compiler, "/nologo", "/target:winexe", "/platform:x64", "/optimize+", "/codepage:65001",
                "/r:System.IO.Compression.dll", "/r:System.IO.Compression.FileSystem.dll",
                "/r:System.Windows.Forms.dll", "/win32icon:" + str(icon),
                "/resource:" + str(payload) + ",Payload", "/out:" + str(target),
                Path(__file__).with_name("Portable.cs").resolve()], cwd=out, check=True)

app = out / "ChatTest-v2-Portable"
files = ("MouseMacro.profiles.ini", "MouseMacro.settings.ini")
for name in files:
    (out / name).write_bytes(b"fixture")
for check in range(2):
    subprocess.run([target, "--test-package"], cwd=root, check=True, timeout=40)
    for name in files:
        assert (out / name).read_bytes() == b"fixture"
        assert (app / name).read_bytes() == (b"edited" if check else b"fixture")
        (app / name).write_bytes(b"edited")
    for name, expected in manifest.items():
        assert digest((app / name).read_bytes()) == expected

ahk = app / "Runtime/AutoHotkey64.exe"
for mode in ("--test-core", "--test-tray"):
    result = subprocess.run([ahk, "/ErrorStdOut=UTF-8", app / "MouseMacro_WebView.ahk", mode],
                            cwd=app, capture_output=True, timeout=45)
    if result.returncode:
        print((result.stdout + result.stderr).decode("utf-8", errors="replace"))
        log = Path(tempfile.gettempdir()) / "MouseMacro_core_test_error.log"
        if log.exists():
            print(log.read_text(encoding="utf-8-sig"))
        result.check_returncode()
(app / "web/app.js").write_bytes(b"changed")
assert subprocess.run([target, "--test-package"], timeout=40).returncode == 1
assert (app / "web/app.js").read_bytes() == b"changed"
print("ChatTest EXE checked. SHA256 " + digest(target.read_bytes()))
with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as output:
    print("exe=" + str(target), file=output)
