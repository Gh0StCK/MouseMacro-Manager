"""Launch the actual compiled app in disposable folders on a Windows runner."""
import ctypes as c
from ctypes import wintypes as w
import os
from pathlib import Path
import shutil
import statistics
import subprocess
import tempfile
import time

U = c.windll.user32
CB = c.WINFUNCTYPE(w.BOOL, w.HWND, w.LPARAM)
U.GetDlgItem.restype = w.HWND
TITLE = "MouseMacro — EXE Test"


def readstr(f, hwnd):
    buf = c.create_unicode_buffer(1800)
    f(w.HWND(hwnd), buf, len(buf))
    return buf.value


def windows(pid):
    found = []

    @CB
    def callback(hwnd, unused):
        current = w.DWORD()
        U.GetWindowThreadProcessId(w.HWND(hwnd), c.byref(current))
        if current.value == pid and U.IsWindowVisible(w.HWND(hwnd)):
            found.append((hwnd, readstr(U.GetClassNameW, hwnd), readstr(U.GetWindowTextW, hwnd)))
        return 1
    U.EnumWindows(callback, 0)
    return found


def dialog_text(hwnd):
    parts = []

    @CB
    def child(win, unused):
        buf = c.create_unicode_buffer(1600)
        U.SendMessageTimeoutW(w.HWND(win), 13, len(buf), buf, 2, 800, None)
        if buf.value:
            parts.append(buf.value)
        return 1
    U.EnumChildWindows(w.HWND(hwnd), child, 0)
    return " ".join(parts)


def move_after_exit(folder, moved):
    # The WebView2 browser exits asynchronously. Observe release of handles,
    # never force-stop other processes and never skip the actual rename.
    start = time.perf_counter()
    reported = False
    while True:
        try:
            folder.rename(moved)
            break
        except PermissionError:
            elapsed = time.perf_counter() - start
            if elapsed > 25:
                raise
            if elapsed > .4 and not reported:
                reported = True
                probe = """Get-CimInstance Win32_Process -Filter "Name='msedgewebview2.exe'" |
                    Where-Object { $_.CommandLine -like "*MouseMacro-Test.WebView2*" } |
                    ForEach-Object { 'test WebView2 PID ' + $_.ProcessId }"""
                subprocess.run(["powershell.exe","-NoProfile","-Command",probe],timeout=8,check=True)
            time.sleep(.15)
    print("Portable directory released and renamed after %.2f s" % (time.perf_counter()-start))


def launch(exe, cwd, duplicate=False, approve=False, wait=0, expected_dialog=None, offline=True):
    start = time.perf_counter()
    env = os.environ.copy()
    # No PATH lookup of AHK or external web content. The UI is local.
    env["PATH"] = os.environ["SystemRoot"] + r"\System32"
    if offline:
        env["WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS"] = '--host-resolver-rules="MAP * ~NOTFOUND" --disable-background-networking'
    proc = subprocess.Popen([exe], cwd=cwd, env=env)
    try:
        submitted = False
        while True:
            if proc.poll() is not None:
                raise RuntimeError("Premature exit: %s" % proc.returncode)
            shown = windows(proc.pid)
            for hwnd, kind, title in shown:
                if kind == "#32770":
                    msg = dialog_text(hwnd)
                    if expected_dialog and expected_dialog in msg:
                        print("Verified the read-only directory warning before UI startup.")
                        for _ in range(50):
                            if proc.poll() is not None:
                                assert proc.returncode != 0
                                return
                            if any(h == hwnd for h,_,_ in windows(proc.pid)):
                                U.PostMessageW(w.HWND(hwnd), 0x10, 0, 0)
                            time.sleep(.1)
                        raise RuntimeError("Still open: " + repr([(k,t,dialog_text(h)) for h,k,t in windows(proc.pid)]))
                    if approve and "Скопировать" in msg:
                        if not submitted:
                            U.PostMessageW(w.HWND(hwnd), 0x111, 6, 0)
                            submitted = True
                        break
                    raise RuntimeError("Unexpected dialog: " + title + " / " + msg)
                if kind == "AutoHotkeyGUI" and title == TITLE:
                    elapsed = round(1000*(time.perf_counter()-start))
                    assert submitted == approve
                    if duplicate:
                        subprocess.run([exe], cwd=cwd, env=env, timeout=7, check=True)
                        assert proc.poll() is None and (hwnd, kind, title) in windows(proc.pid)
                    if wait:
                        time.sleep(wait)
                        assert proc.poll() is None and (hwnd, kind, title) in windows(proc.pid)
                    # Win64 PROCESS_MEMORY_COUNTERS_EX. Working set / private commit of the engine.
                    counters = (c.c_uint64 * 10)()
                    counters[0] = c.sizeof(counters)
                    if not c.windll.psapi.GetProcessMemoryInfo(w.HANDLE(int(proc._handle)), c.byref(counters), c.sizeof(counters)):
                        raise c.WinError()
                    print("Rendered state", elapsed, "ms | engine WS %.2f MiB, private %.2f MiB" %
                          (counters[2]/1048576, counters[9]/1048576), flush=True)
                    U.PostMessageW(w.HWND(hwnd), 0x10, 0, 0)
                    assert proc.wait(timeout=12) == 0
                    return elapsed
            if time.perf_counter()-start > 24:
                raise RuntimeError("No complete HTML/CSS/JS and native state round trip: %r" % shown)
            time.sleep(.015)
    finally:
        if proc.poll() is None:
            proc.kill()
            proc.wait(timeout=5)
        for log in exe.parent.glob("MouseMacro-Test.*.log"):
            print(log.read_text(encoding="utf-8-sig", errors="replace")[-1400:])
            raise AssertionError("Unexpected app error log")


def run(target, dll):
    lab = Path(tempfile.mkdtemp(prefix="EXE test ", dir=os.environ["RUNNER_TEMP"]))
    cwd = lab/"Empty working dir"
    cwd.mkdir()
    folder = lab/"Чистая папка"
    folder.mkdir()
    exe = folder/target.name
    shutil.copyfile(target, exe)
    assert list(folder.iterdir()) == [exe]
    first = launch(exe, cwd, duplicate=True, wait=6)
    cache = folder/"MouseMacro-Test.WebView2"
    loader = cache/"WebView2Loader.dll"
    profile = folder/"MouseMacro-Test.profiles.ini"
    settings = folder/"MouseMacro-Test.settings.ini"
    assert (cache/"Browser").is_dir() and loader.read_bytes() == dll
    assert {exe, profile, settings, cache} == set(folder.iterdir())
    assert not list(cwd.iterdir())
    # Exercise an existing non-empty profile file, without firing a macro.
    text = profile.read_text(encoding="utf-16").replace("ProfileCount=1", "ProfileCount=2").replace("NextProfileId=2", "NextProfileId=3")
    text += '\n[Profile2]\nId=2\nEnabled=1\nName="Проверка"\nExePath="C:\\Games\\Test.exe"\n'
    text = text.replace("SchemaVersion=2","SchemaVersion=3").replace("MacroCount=0","MacroCount=2").replace("NextMacroId=1","NextMacroId=3")
    text += """
[Macro1]
Id=1
ProfileId=2
Enabled=1
Name="Вложенный без клавиши"
Hotkey=""
Repeat=1
StepCount=1
Step1="S|0|WheelUp|12|23"

[Macro2]
Id=2
ProfileId=2
Enabled=0
Name="Отдельный отключённый макрос"
Hotkey="+1"
Repeat=1
StepCount=1
Step1="M|0|1|2"
"""
    profile.write_text(text, encoding="utf-16")
    settings.write_text("[Storage]\nProfilesMigrated=1\n[Interface]\nLanguage=en\nAutoUpdate=1\n", encoding="utf-16")
    files = [exe, profile, settings, loader]
    baseline = [(p.read_bytes(), p.stat().st_mtime_ns) for p in files]
    warm = [launch(exe, cwd) for _ in range(5)]
    assert baseline == [(p.read_bytes(), p.stat().st_mtime_ns) for p in files]
    print("First launch ms:", first, "warm median ms:", statistics.median(warm), flush=True)
    loader.write_bytes(b"X" + dll[1:])
    launch(exe, cwd)
    assert loader.read_bytes() == dll
    # Moving the complete folder must retain profiles and settings.
    moved = lab/"Перенесено"
    move_after_exit(folder, moved)
    print("Test cache MiB", round(sum(p.stat().st_size for p in (moved/cache.name).rglob("*") if p.is_file()) / 1048576, 2))
    launch(moved/exe.name, cwd, offline=False)
    assert all((moved/p.relative_to(folder)).read_bytes() == old[0] for p,old in zip(files,baseline))
    # An explicit copy must not overwrite neighbouring files or repeat later.
    classic = lab/"Classic folder"
    classic.mkdir()
    for name in ("MouseMacro_WebView.ahk","MouseMacro.settings.ini","MouseMacro.notifications.log"):
        (classic/name).write_bytes(b"untouched")
    source = classic/"MouseMacro.profiles.ini"
    source.write_bytes(baseline[1][0])
    shutil.copyfile(target, classic/exe.name)
    launch(classic/exe.name, cwd, approve=True)
    assert (classic/profile.name).read_bytes() == source.read_bytes() == baseline[1][0]
    source.write_bytes(b"changed externally")
    launch(classic/exe.name, cwd)
    assert source.read_bytes() == b"changed externally"
    assert (classic/profile.name).read_bytes() == baseline[1][0]
    assert (classic/"MouseMacro.notifications.log").read_bytes() == b"untouched"
    assert (classic/"MouseMacro.settings.ini").read_bytes() == b"untouched"
    assert (classic/"MouseMacro_WebView.ahk").read_bytes() == b"untouched"
    assert not list(cwd.iterdir())
    # Isolated runner fixture only. Deny creating files in this single disposable
    # directory, leaving all children and folders outside the lab untouched.
    locked = lab/"Read only"
    locked.mkdir()
    shutil.copyfile(target, locked/exe.name)
    subprocess.run(["icacls", locked, "/deny", "*S-1-1-0:(WD,AD)"], check=True)
    try:
        launch(locked/exe.name, cwd, expected_dialog="Нет доступа к записи")
        assert list(locked.iterdir()) == [locked/exe.name]
    finally:
        subprocess.run(["icacls", locked, "/remove:d", "*S-1-1-0"], check=True)
    print("PASS: single EXE, offline UI, single instance, local profiles, warm reuse, loader repair, move, import and read-only handling.")
    return baseline[1][0]
