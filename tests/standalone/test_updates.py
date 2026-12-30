"""Non-distributable update fixtures. Both binaries and HTTP stay on one Windows VM."""
import hashlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
from threading import Thread
import time

from build import HERE, edit, stage, original

A = "0.1.0-preview.331"
B = "0.1.0-preview.332"
TRACE = 'lab.log'


class Feed(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        server = self.server
        server.requests.append(self.path)
        if self.path == "/update.json":
            payload = json.dumps(dict(channel="portable-x64", version=server.version,sha256=server.pin)).encode()
        elif self.path == "/MouseMacro.exe":
            payload = server.payload
        else:
            return self.send_error(404)
        self.send_response(200)
        self.send_header("Content-Length", str(len(payload)))
        self.send_header("Content-Type", "application/json" if self.path.endswith(".json") else "application/octet-stream")
        self.end_headers()
        self.wfile.write(payload)


def instrument(path, version, port, pin):
    # This fixture driver is never included in the exported portable download.
    # Perform real UI clicks in the local WebView. The guard against early
    # acknowledgement requires the full profile state and a usable stylesheet.
    def patch(name, before, after):
        p = path/name
        p.write_bytes(edit(p.read_bytes().decode(),before,after).encode())
    v=original("VERSION.txt").decode().strip()
    patch("Standalone.ahk",v,version)
    patch("Standalone.ahk","SetVersion "+v.replace("-preview.","."),"SetVersion "+version.replace("-preview.","."))
    patch("MouseMacro_WebView.ahk", "    StandaloneStart()", r'''    if A_Args.Length && A_Args[1] = "--after-auto-update" && EnvGet("MM_CI_CASE") = "rollback" {
        LabTrace("broken-start")
        ExitApp(73)
    }
    StandaloneStart()''')
    patch("MouseMacro_WebView.ahk",'    MsgBox("Не удалось запустить MouseMacro.', '''    LabTrace("error " err.Line " " err.Message)
    ExitApp(71)
    MsgBox("Не удалось запустить MouseMacro.''')
    patch("src/WebViewHost.ahk",'''. ',"version":' WebJsonQuote(AppVersion())''',
          '''. ',"ciCase":' WebJsonQuote(EnvGet("MM_CI_CASE")) . ',"version":' WebJsonQuote(AppVersion())''')
    patch("src/WebActions.ahk",'PortableReady()', '''WebGui.Title := "MouseMacro — EXE Test"
                LabTrace("ready " (A_Args.Length ? A_Args[1] : "initial"))
                PortableReady()
            case "lab":
                LabTrace(String(a))''')
    patch("app.js","  call('standaloneLoaded');",'''  call('standaloneLoaded');
  if(['pref-toggle','pref-cancel'].includes(S.ciCase)){
   setTimeout(()=>{
    document.querySelector('[data-action="settings"]').click();
    const box=document.querySelector('#auto-update');
    const before=Number(box.checked);
    box.click();
    document.querySelector(S.ciCase==='pref-toggle'?'#modal-ok':'#modal-cancel').click();
    call('lab','preference-before='+before);
   },250);
  }
  if(['manual','cancel'].includes(S.ciCase) && S.version==='0.1.0-preview.331'){
   setTimeout(()=>{
    document.querySelector('[data-action="settings"]').click();
    document.querySelector('#settings-update').click();
    const timer=setInterval(()=>{
     const ok=document.querySelector('#modal-ok');
     if(!ok || ok.style.display==='none' || !document.querySelector('#modal-content').textContent.includes('0.1.0-preview.332'))return;
     clearInterval(timer);
     call('lab','confirm-dialog');
     document.querySelector(S.ciCase==='manual'?'#modal-ok':'#modal-cancel').click();
    },60);
   },250);
  }
  if(S.ciCase==='busy'){
    document.querySelector('[data-action="settings"]').click();
    call('lab','busy-dialog');
  }''')
    src = (HERE/"ExeUpdate.ahk").read_text(encoding="utf-8")
    src = src[:src.index("PortableManifest()")] + f'''
PortableManifest() => "http://127.0.0.1:{port}/update.json"
PortableSource(version) => "http://127.0.0.1:{port}/MouseMacro.exe"
''' + src[src.index("PortableRelease(data :="):]
    src = edit(src, "    return release\n}", f'    if release.sha != "{pin}"\n        throw Error("Bad lab pin")\n    return release\n}}')
    src += r'''
LabTrace(message) {
    FileAppend(ProcessExist() " " AppVersion() " " message "`n", A_ScriptDir "\lab.log", "UTF-8-RAW")
}
'''
    (path/"ExeUpdate.ahk").write_bytes(src.encode("utf-8-sig"))
    subprocess.run(["node","--check",path/"app.js"],check=True)


def compile_lab(root, built, engine, compiler, version, port, pin):
    folder = root/version
    folder.mkdir()
    stage(folder)
    for name in ("WebView2Loader.dll", "Notices.txt"):
        shutil.copyfile(built/name,folder/name)
    shutil.copytree(built/"Lib",folder/"Lib")
    instrument(folder, version, port, pin)
    target = folder/"MouseMacro.exe"
    src = folder/"MouseMacro_WebView.ahk"
    subprocess.run([engine,"/ErrorStdOut=UTF-8","/Validate",src],cwd=folder,check=True,timeout=20)
    subprocess.run([compiler,"/silent","verbose","/in",src,"/out",target,"/base",engine,"/ahk",engine,
                    "/icon",folder/"app.ico","/compress","0","/cp","65001"],cwd=folder,check=True,timeout=45)
    return target.read_bytes()


def exercise(server, folder, original, candidate, profile, case):
    from smoke import U, windows, dialog_text, w
    print("Update test:",case,flush=True)
    exe = folder/"MouseMacro Test.exe"
    ini = folder/"MouseMacro.profiles.ini"
    settings = folder/"MouseMacro.settings.ini"
    if not ini.exists():
        ini.write_bytes(profile)
    if not exe.exists() or exe.read_bytes()!=original:
        exe.write_bytes(original)
    cfg = "[Storage]\nProfilesMigrated=1\n[Interface]\nLanguage=ru\nControlStop=^f9\n"
    if case!='notify':
        cfg += "AutoUpdate=%d\n" % (case not in ("manual","cancel"))
    settings.write_text(cfg,encoding="utf-16")
    log = folder/TRACE
    log.unlink(missing_ok=True)
    errors = folder/"MouseMacro.errors.log"
    errors.unlink(missing_ok=True)
    server.requests=[]
    server.version=A if case=="latest" else B
    server.payload=(candidate[:-1]+bytes([candidate[-1]^1])) if case=="corrupt" else candidate
    proc = subprocess.Popen([exe], cwd=folder.parent, env=dict(os.environ, MM_CI_CASE=case))
    output=""
    live=proc.pid
    try:
        until=time.monotonic()+44
        first=last=None
        while time.monotonic()<until:
            output=log.read_text(encoding="utf-8",errors="replace") if log.exists() else ""
            records=[r for r in output.splitlines() if " ready " in r]
            if " error " in output:
                raise RuntimeError(output)
            if records:
                if not first:
                    first=time.monotonic()
                live=int(records[-1].split()[0])
            if len(records)>1:
                if not last:
                    last=time.monotonic()
                if time.monotonic()-last > (6 if case in ("auto","rollback") else 2):
                    break
            if first and case in ("latest","notify","cancel","busy","corrupt") and time.monotonic()-first>7.5:
                break
            for hwnd,kind,name in windows(live):
                if kind=="#32770":
                    raise RuntimeError("dialog: "+dialog_text(hwnd))
            time.sleep(.1)
        else:
            raise TimeoutError("Update cycle timed out")
        if case in ("auto","manual","rollback"):
            assert len(records)==2 and proc.wait(timeout=4)==0 and live!=proc.pid
            if case=="rollback":
                assert "broken-start" in output and A+" ready --auto-update-failed" in output
            else:
                assert B+" ready --after-auto-update" in output
        else:
            assert len(records)==1 and proc.poll() is None
        if case in ("manual","cancel"):
            assert "confirm-dialog" in output
        expected=[] if case=="busy" else ["/update.json"]
        if case in ("auto","manual","corrupt","rollback"):
            expected.append("/MouseMacro.exe")
        if case in ("auto","manual","rollback"):
            expected.append("/update.json")
        if case=="busy":
            assert "busy-dialog" in output
        if case=="corrupt":
            assert errors.exists() and "SHA-256 mismatch" in errors.read_text(encoding="utf-8-sig")
        elif case!="rollback":
            assert not errors.exists()
        assert expected==server.requests,server.requests
        assert exe.read_bytes()==(candidate if case in ("auto","manual") else original)
        assert ini.read_bytes()==profile
        saved=settings.read_text(encoding="utf-16")
        for line in cfg.splitlines():
            assert line in saved.splitlines(), (line,saved)
        if case=="notify":
            assert "LastNotifiedVersion="+B in saved
        assert not list(folder.glob("*.mm-*")) and not (folder/".MouseMacro.update.lock").exists()
        assert any(k=="AutoHotkeyGUI" for _,k,_ in windows(live))
        print("PASS",case,output.strip().replace("\n"," | "),server.requests,flush=True)
    except Exception:
        print("trace",output,"requests",server.requests,"files",[p.name for p in folder.iterdir()],flush=True)
        if errors.exists():
            print(errors.read_text(encoding="utf-8-sig",errors="replace")[-1400:])
        raise
    finally:
        for hwnd,kind,_ in windows(live):
            if kind=="AutoHotkeyGUI":
                U.PostMessageW(w.HWND(hwnd),0x10,0,0)
        for _ in range(60):
            if not windows(live):
                break
            time.sleep(.1)
        time.sleep(.6)


def check_preference(folder, original, profile):
    """Use one real settings file across launches. Never seed the expected toggle."""
    from smoke import U, windows, w
    folder.mkdir()
    exe=folder/"MouseMacro.exe"
    exe.write_bytes(original)
    ini=folder/"MouseMacro.profiles.ini"
    ini.write_bytes(profile)
    settings=folder/"MouseMacro.settings.ini"
    saved=("[Storage]\nProfilesMigrated=1\n[Interface]\nOtherSetting=keep\nLanguage=en\n"
           "StartMinimized=0\nProfileNotifications=0\nAutoRecordProfile=0\nControlStop=^f8\n")
    settings.write_text(saved,encoding="utf-16")
    log=folder/TRACE
    for case,before,after in (("pref-toggle",0,1),("pref-toggle",1,0),("pref-cancel",0,0)):
        log.unlink(missing_ok=True)
        proc=subprocess.Popen([exe],cwd=folder,env=dict(os.environ,MM_CI_CASE=case))
        try:
            until=time.monotonic()+25
            while time.monotonic()<until and proc.poll() is None:
                trace=log.read_text(encoding="utf-8") if log.exists() else ""
                if "preference-before=" in trace:
                    assert f"preference-before={before}" in trace,trace
                    break
                time.sleep(.1)
            else:
                raise RuntimeError("Settings dialog did not complete: "+case)
            for hwnd,kind,_ in windows(proc.pid):
                if kind=="AutoHotkeyGUI":
                    U.PostMessageW(w.HWND(hwnd),0x10,0,0)
            assert proc.wait(timeout=12)==0
        finally:
            if proc.poll() is None:
                proc.kill()
                proc.wait(timeout=5)
        lines=settings.read_text(encoding="utf-16").splitlines()
        assert [x for x in lines if x.startswith("AutoUpdate=")]==[f"AutoUpdate={after}"],(case,lines)
        assert all(x in lines for x in saved.splitlines()),lines
        assert ini.read_bytes()==profile
        print("PASS preference",case,before,after,flush=True)


def run_updates(built, engine, compiler, profile):
    lab = Path(tempfile.mkdtemp(prefix="Update lab ",dir=os.environ["RUNNER_TEMP"]))
    folder=lab/"Проверка обновлений"
    folder.mkdir()
    with ThreadingHTTPServer(("127.0.0.1",0),Feed) as server:
        candidate=compile_lab(lab,built,engine,compiler,B,server.server_port,"")
        pin=hashlib.sha256(candidate).hexdigest()
        server.pin=pin
        original=compile_lab(lab,built,engine,compiler,A,server.server_port,pin)
        assert candidate!=original
        print("Lab A",hashlib.sha256(original).hexdigest(),"B",pin)
        Thread(target=server.serve_forever,daemon=True).start()
        try:
            server.version=A
            check_preference(lab/"Настройки",original,profile)
            for case in ("manual","auto","rollback","corrupt","cancel","notify","latest","busy"):
                exercise(server,folder,original,candidate,profile,case)
        finally:
            server.shutdown()
    print("PASS: standalone update lab 8/8")
