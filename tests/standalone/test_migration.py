"""Use the unmodified .33 installer, substituting only GitHub transport and
the shell association for .ahk files on the disposable hosted VM."""
import hashlib
from http.server import BaseHTTPRequestHandler,ThreadingHTTPServer
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
from threading import Thread
import time
import zipfile

from channel import blob,channel
from smoke import windows,dialog_text,U,w,TITLE

DRIVER=r'''
$ErrorActionPreference='Stop'
function Invoke-RestMethod {
  param([switch]$UseBasicParsing,[string]$Uri,[int]$TimeoutSec)
  if($Uri -like '*/branches/updates'){return @{commit=@{sha=('a'*40)}}}
  if($Uri -like '*/update.json'){return (Get-Content -Raw -LiteralPath $env:LAB_MANIFEST | ConvertFrom-Json)}
  throw "unexpected URL $Uri"
}
function Invoke-WebRequest {
  param([switch]$UseBasicParsing,[string]$Uri,[string]$OutFile,[int]$TimeoutSec)
  Copy-Item -LiteralPath $env:LAB_ZIP -Destination $OutFile
}
function Start-Process {
  param([string]$FilePath,[string[]]$ArgumentList,[string]$WorkingDirectory)
  if($FilePath -like '*.ahk'){
     $ArgumentList=@(('"' + $FilePath + '"'))
     $FilePath=$env:LAB_AHK
  }
  $p=Microsoft.PowerShell.Management\Start-Process -FilePath $FilePath -WorkingDirectory $WorkingDirectory -ArgumentList $ArgumentList -PassThru
  Set-Content -Path $env:LAB_PID -Value $p.Id -Encoding ASCII
}
if($env:LAB_MODE -eq 'auto'){
  & .\Update_MouseMacro.ps1 -AutomaticVersion $env:LAB_VERSION -PreviousProcessId 999999 -AutoHotkeyPath $env:LAB_AHK
} else { & .\Update_MouseMacro.ps1 }
'''


class Feed(BaseHTTPRequestHandler):
    def log_message(self,*args):
        pass
    def do_GET(self):
        if self.path!="/MouseMacro.exe":
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Length",str(len(self.server.exe)))
        self.end_headers()
        self.wfile.write(self.server.exe)


def migration_test(target,profile,base,deps):
    root=Path(tempfile.mkdtemp(prefix="Upgrade ",dir=os.environ["RUNNER_TEMP"]))
    old=blob("Update_MouseMacro.ps1")
    assert hashlib.sha256(old).hexdigest()=="e2232a1def6e1d444053386799e0d80b76e302cbc32bf7c35aa80a177000c5d4"
    binary=target.read_bytes()
    with ThreadingHTTPServer(("127.0.0.1",0),Feed) as server:
        server.exe=binary
        files=channel(hashlib.sha256(binary).hexdigest(),f"http://127.0.0.1:{server.server_port}")
        (root/"manifest.json").write_bytes(files["update.json"])
        with zipfile.ZipFile(root/"channel.zip","w") as archive:
            for name,data in files.items():
                archive.writestr("MouseMacro/"+name,data)
        Thread(target=server.serve_forever,daemon=True).start()
        try:
            for mode in ("manual","auto","bad-hash"):
                print("Migration:",mode,flush=True)
                server.exe=binary if mode!="bad-hash" else binary[:-1]
                folder=root/("Программа "+mode)
                folder.mkdir()
                shutil.copytree(deps/"Lib",folder/"Lib")
                (folder/"VERSION.txt").write_text("0.1.0-preview.33")
                (folder/"Update_MouseMacro.ps1").write_bytes(old)
                (folder/"MouseMacro.profiles.ini").write_bytes(profile)
                settings=("[Interface]\nLanguage=en\nAutoUpdate="+str(int(mode=="auto"))+"\n[Storage]\nProfilesMigrated=1\n").encode("utf-16")
                (folder/"MouseMacro.settings.ini").write_bytes(settings)
                (folder/"untouched.txt").write_text("keep")
                # Match the stock Windows PowerShell module search path used by .33.
                env=dict({k:v for k,v in os.environ.items() if k.lower()!="psmodulepath"},
                         LAB_MODE=mode,LAB_PID=str(root/(mode+".pid")),LAB_AHK=str(base),
                         LAB_VERSION=files["VERSION.txt"].decode().strip(),LAB_MANIFEST=str(root/"manifest.json"),LAB_ZIP=str(root/"channel.zip"))
                subprocess.run(["powershell.exe","-NoProfile","-NonInteractive","-Command",DRIVER],
                               cwd=folder,env=env,check=True,timeout=60)
                pid=int(Path(env["LAB_PID"]).read_text())
                until=time.monotonic()+40
                native=folder/"MouseMacro.exe"
                entry=folder/"MouseMacro_WebView.ahk"
                fallback_pid=None
                while time.monotonic()<until:
                    if mode=="bad-hash" and fallback_pid is None and (folder/"MouseMacro.errors.log").exists():
                        # The manual launcher exits after spawning the script host.
                        # Follow only its child running our exact fallback script.
                        raw=subprocess.check_output(["powershell.exe","-NoProfile","-Command",
                             f'(Get-CimInstance Win32_Process -Filter "ParentProcessId={pid}" | '
                             'Where-Object { $_.ExecutablePath -eq $env:LAB_AHK -and '
                             '$_.CommandLine.Contains($env:LAB_ENTRY) }).ProcessId'],
                             env=dict(env,LAB_ENTRY=str(entry)),timeout=10)
                        if raw.strip():
                            fallback_pid=pid=int(raw.strip())
                    for hwnd,kind,name in windows(pid):
                        if kind=="#32770":
                            raise RuntimeError(dialog_text(hwnd))
                    if mode=="bad-hash":
                        if fallback_pid and any(k=="AutoHotkeyGUI" for _,k,_ in windows(pid)):
                            assert not native.exists()
                            assert not list(folder.glob("MouseMacro.exe.*.part"))
                            assert "checksum" in (folder/"MouseMacro.errors.log").read_text(encoding="utf-8-sig")
                            break
                    elif entry.exists() and entry.stat().st_size<512 and native.exists() and not (folder/"VERSION.txt").exists():
                        assert native.read_bytes()==binary
                        assert any((folder/"Backups").glob("Portable-*/data/MouseMacro.profiles.ini"))
                        raw=subprocess.check_output(["powershell.exe","-NoProfile","-Command",
                             "(Get-Process MouseMacro | Where-Object Path -eq $env:LAB_EXE).Id"],
                             env=dict(os.environ,LAB_EXE=str(native)))
                        pid=int(raw.strip())
                        assert any(k=="AutoHotkeyGUI" and t==TITLE for _,k,t in windows(pid))
                        for name in ("Start_MouseMacro.ahk","MouseMacro_WebView.ahk"):
                            subprocess.run([base,"/ErrorStdOut=UTF-8","/Validate",folder/name],check=True,timeout=10)
                        break
                    time.sleep(.2)
                else:
                    for log in folder.glob("*.log"):
                        print(log.read_text(encoding="utf-8-sig",errors="replace")[-800:])
                    raise RuntimeError("Migration timeout: "+str([p.name for p in folder.iterdir()]))
                assert (folder/"MouseMacro.profiles.ini").read_bytes()==profile
                assert (folder/"MouseMacro.settings.ini").read_bytes()==settings
                assert (folder/"untouched.txt").read_text()=="keep"
                for hwnd,kind,_ in windows(pid):
                    if kind=="AutoHotkeyGUI":
                        U.PostMessageW(w.HWND(hwnd),0x10,0,0)
                time.sleep(1.5)
                print("PASS .33 migration",mode,flush=True)
        finally:
            server.shutdown()
