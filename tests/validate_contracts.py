"""Static integration contracts for MouseMacro's HTML/WebView2/AHK bridge."""
from pathlib import Path
import hashlib
import io
import json
import os
import re
import urllib.request
import zipfile
import shutil
import subprocess
import sys

root = Path(__file__).resolve().parents[1]
html = (root / "web/index.html").read_text(encoding="utf-8-sig")
js = (root / "web/app.js").read_text(encoding="utf-8-sig")
css = (root / "web/styles.css").read_text(encoding="utf-8-sig")
entry = (root / "MouseMacro_WebView.ahk").read_text(encoding="utf-8-sig")
modules = ["LegacyGui.ahk", "Recording.ahk", "MacroEditor.ahk", "Playback.ahk",
           "Storage.ahk", "WebViewHost.ahk", "WebActions.ahk", "Profiles.ahk", "Hotkeys.ahk"]
ahk = entry + "\n"
for module in modules:
    path = root / "src" / module
    if path.is_file():
        ahk += path.read_text(encoding="utf-8-sig") + "\n"
ps1 = (root / "Update_MouseMacro.ps1").read_text(encoding="utf-8-sig")
manifest = (root / "update.json").read_text(encoding="utf-8-sig")
version = (root / "VERSION.txt").read_text(encoding="utf-8-sig").strip()

errors = []
def check(condition, detail):
    if not condition:
        errors.append(detail)

# Assert the complete module layout is shipped with the application.
for module in modules:
    check((root / "src" / module).is_file(), "AHK module missing: " + module)
    check("#Include src" + chr(92) + module in entry, "AHK include missing: " + module)
check('<link rel="stylesheet" href="styles.css">' in html, "External CSS is not loaded")
check('<script src="app.js"></script>' in html, "External JavaScript is not loaded")
check("<style>" not in html and "<script>" not in html, "Inline web assets remain")
check(":root" in css and len(css) > 1000, "CSS asset is empty")
node = shutil.which("node")
check(bool(node), "Node.js is needed for JavaScript syntax checking")
if node:
    result = subprocess.run([node, "--check", "web/app.js"], cwd=root,
                            text=True, encoding="utf-8", capture_output=True, timeout=20)
    check(result.returncode == 0, "JavaScript syntax: " + result.stderr.strip())


# RU/EN localization: verify both dictionaries and protect user-supplied values.
check('id="interface-language"' in html and 'value="ru"' in html and 'value="en"' in html,
      "Missing bilingual language selector")
check("call('setLanguage',next)" in js and 'case "setLanguage":' in ahk,
      "Language selector is not connected to the native host")
check("applyInterfaceLanguage(S.language)" in js and 'WebJsonQuote(AppLanguage)' in ahk,
      "Selected language is not sent to the WebView")
check('MouseMacro.settings.ini' in entry and 'ReadInterfaceLanguage(InterfaceSettingsPath)' in entry,
      "Language setting is not loaded from a separate local file")
check('WriteInterfaceLanguage(InterfaceSettingsPath, language)' in ahk,
      "Language setting is not persisted")
check("MouseMacro.settings.ini" in (root / ".gitignore").read_text(encoding="utf-8-sig"),
      "Local interface settings are not ignored by Git")
translations = re.search(r"// BEGIN UI TRANSLATIONS\n(.*?)\n// END UI TRANSLATIONS", js, re.S)
check(bool(translations), "Missing testable UI localization functions")
if node and translations:
    runtime_test = """
for (const ru of Object.keys(EN)) {
    if (tr(ru) !== ru) throw Error('Russian translation changed: ' + ru);
}
interfaceLanguage = 'en';
for (const [ru, en] of Object.entries(EN)) {
    if (tr(ru) !== en) throw Error('English translation mismatch: ' + ru);
}
const userValue = 'Макрос / Изображение.png';
if (loc`<p>Шагов: ${userValue} мс</p>` !== '<p>Steps: Макрос / Изображение.png ms</p>')
    throw Error('Localization changed user data');
interfaceLanguage = 'ru';
if (loc`<p>Шагов: ${userValue} мс</p>` !== '<p>Шагов: Макрос / Изображение.png мс</p>')
    throw Error('Switching back to Russian failed');
"""
    result = subprocess.run([node, "-e", translations.group(1) + "\n" + runtime_test],
                            cwd=root, text=True, encoding="utf-8", capture_output=True, timeout=20)
    check(result.returncode == 0, "RU/EN runtime tests: " + result.stderr.strip())

# Run the actual render and language-switch functions against a minimal DOM harness.
if node:
    result = subprocess.run([node, "tests/test_interface.js"], cwd=root,
                            text=True, encoding="utf-8", capture_output=True, timeout=20)
    check(result.returncode == 0, "UI render regression tests: " + result.stderr.strip())
check('WebDataSnapshot()' in ahk and 'InvalidateWebData()' in ahk,
      "Native table snapshot cache missing")
check("MouseMacro.settings.ini" in ps1 and "Select-UiText" in ps1,
      "Updater language preference not connected")

# Every HTML-to-AHK bridge call must be handled by the command dispatcher.
calls = set(re.findall(r"\bcall\(\s*['\"]([A-Za-z]\w*)['\"]", js))
start = ahk.find("WebAction(view, command")
end = ahk.find("\nWebEditClick(", start)
check(start >= 0 and end > start, "WebAction dispatcher not found")
cases = set(re.findall(r'\bcase\s+"([A-Za-z]\w*)":', ahk[start:end])) if end > start else set()
check(not (calls - cases), "Missing AHK handlers: " + str(sorted(calls - cases)))
check("case \"applyUpdate\":" in ahk, "Update command missing")

# No hidden native GUI is required for the editor anymore.
for obsolete in ("MainGui", "MacroLV", "StepLV", "BuildGui()", "OpenImageEditor(", "ConfigureRepeats("):
    check(not re.search(r"\b" + re.escape(obsolete), ahk), "Obsolete native UI remains: " + obsolete)
check("SetSelectedRows(rows)" in ahk and "SelectedStepRows()" in ahk,
      "Plain editor selection helpers missing")

# Every picker entry point must use HTML; the native Hotkey control misses mouse keys.
check("picker.AddHotkey(" not in ahk,
      "Native Hotkey input still used instead of mouse-aware picker")
show_picker = re.search(r"OpenRecordingPicker\(\)\s*\{(.*?)\n\}", ahk, re.S)
check(bool(show_picker) and "openHotkeyPicker" in show_picker.group(1),
      "Native entry points not routed to HTML hotkey picker")
check("d.type==='openHotkeyPicker'" in js and "keyModal(mode)" in js,
      "WebView is missing native-to-HTML hotkey-picker message handler")
check("d.type==='capturedHotkey'" in js,
      "Mouse buttons are not forwarded to the picker")
check('case "picker":' in ahk, "Hotkey picker state not managed by AHK")
check("OpenRecordingPicker()" in ahk,
      "Ctrl+Alt+R entry path no longer opens hotkey picker")
check("function keyModal(mode)" in js,
      "Shared HTML key picker no longer exists")

# Mouse side-button capture must survive focus loss while selecting a hotkey.
picker_hotkeys = re.search(r"#HotIf PickerOpen\s*(.*?)#HotIf", ahk, re.S)
check(bool(picker_hotkeys), "Missing global mouse hotkeys during key selection")
if picker_hotkeys:
    for button in ("XButton1", "XButton2", "MButton"):
        check(f"*{button}::OnWebSideButton(\"{button}\")" in picker_hotkeys.group(1),
              "Picker cannot capture " + button)
check("WebWindowIsActive() && !PickerOpen" in ahk,
      "Foreground mouse handler must exclude active hotkey picker")
check("window.addEventListener('mouseup',suppressMouseNavigation,true)" in js
      and "window.addEventListener('auxclick',suppressMouseNavigation,true)" in js,
      "Browser side-button navigation not suppressed during key capture")
check("window.removeEventListener('mouseup',keyMouseReleaseListener,true)" in js
      and "window.removeEventListener('auxclick',keyMouseReleaseListener,true)" in js,
      "Mouse capture listeners are not removed after key selection")

# Mouse-bound playback must not freeze physical cursor movement.
playback_start = ahk.find("PlayById(id, *) {")
playback_end = ahk.find("StartMouseGuard() {", playback_start)
playback = ahk[playback_start:playback_end] if playback_start >= 0 and playback_end > playback_start else ""
check(bool(playback), "Playback function not found")
check("StartMouseGuard()" in playback,
      "Playback must install the hook that blocks physical mouse input")
check(playback.find("StartMouseGuard()") < playback.find("Loop repeatCount"),
      "Mouse guard must start before the playback loop")
check("ReleaseMouseGuard()" in playback, "Playback cleanup must release old hooks")

# Macro hotkeys on mouse buttons fire while the trigger is physically pressed.
# Playback must defer until release, and F9 must cancel that pending start.
check("if PhysicalMouseButtonHeld()" in ahk and "QueuePlaybackAfterRelease(id)" in ahk,
      "Mouse hotkey still refuses to start rather than waiting for release")
check("PlayPendingAfterRelease" in ahk and "SetTimer(PlayPendingAfterRelease, 20)" in ahk,
      "Mouse release callback/timer missing")
check("CancelPendingPlayback()" in ahk,
      "Pending mouse-hotkey launch cannot be cancelled with F9")

# The route to updates must be unique; About is informational.
check(html.count('data-action="checkUpdate"') == 1, "Duplicate update menu entry")
about_pos = js.find("if(action==='about')")
check(about_pos >= 0, "About dialog missing")
if about_pos >= 0:
    check("noOK:true" in js[about_pos:about_pos+450],
          "About dialog unexpectedly has an action button")
check("launch" not in version.lower(), "Unexpected version format")

# Updating from an older release must install newly introduced source assets.
# The old updater copied only its original hard-coded list. The new launcher
# triggers the updated updater again if the new src and web assets are absent.
launcher = (root / "Start_MouseMacro.ahk").read_text(encoding="utf-8-sig")
for required in ["src\\LegacyGui.ahk", "src\\Recording.ahk",
                 "src\\MacroEditor.ahk", "src\\Playback.ahk",
                 "src\\Storage.ahk", "src\\WebViewHost.ahk",
                 "src\\WebActions.ahk", "src\\Profiles.ahk", "src\\Hotkeys.ahk", "web\\app.js", "web\\styles.css"]:
    check(required in launcher, "Launcher does not verify a new asset: " + required)
check("if needsRepair" in launcher and 'Update_MouseMacro.cmd' in launcher,
      "Launcher does not repair installs from older updater versions")

# Profile foundation is tested before it is wired into the live application.
check("RunProfileFoundationTests()" in entry and "ResolveProfileHotkey(" in ahk,
      "Profile foundation regression suite missing")
check("MouseMacro.profiles.ini*" in (root / ".gitignore").read_text(encoding="utf-8-sig"),
      "Profile data is not excluded from Git")
# User data must not be part of the updater's replaceable files.
for private_file in ("MouseMacro.ini", "MouseMacro.profiles.ini", "MouseMacro.settings.ini", "MouseMacro_Images", "Backups"):
    check(private_file not in re.search(r"\$files\s*=\s*@\(([^\n]+)", ps1).group(1),
          "Updater targets user data: " + private_file)
check("Get-FileHash -Algorithm SHA256" in ps1, "Update verification missing")
check("'channel':" not in manifest, "Unexpected non-JSON manifest format")
data = json.loads(manifest)
check(data.get("channel") == "updates", "Unexpected update channel")
check(data.get("version") == version, "VERSION.txt differs from update.json")
expected_files = data.get("files", {})
check(len(expected_files) >= 6, "Missing update manifest file entries")
file_list = re.search(r"\$files\s*=\s*@\(([^\n]+)", ps1)
check(bool(file_list), "Updater file list missing")
if file_list:
    packaged_files = set(re.findall(r"'([^']+)'", file_list.group(1)))
    check(packaged_files == set(expected_files), "Updater and manifest file list differ")
for relative_path, expected_hash in expected_files.items():
    source_file = root / relative_path
    check(source_file.is_file(), "Update manifest references missing file: " + relative_path)
    if source_file.is_file():
        # GitHub's ZIP contains Git blob bytes (LF), while Windows checkout can
        # change line endings to CRLF. Hash the Git blob, not the worktree.
        blob = subprocess.run(["git", "show", "HEAD:" + relative_path],
                              cwd=root, capture_output=True, check=True).stdout
        actual_hash = hashlib.sha256(blob).hexdigest()
        check(actual_hash.lower() == str(expected_hash).lower(),
              "SHA-256 mismatch in Git blob for " + relative_path +
              ": expected " + str(expected_hash) + ", actual " + actual_hash)

# End-to-end: verify the very ZIP URL that the updater downloads.
if "--check-package" in sys.argv:
    commit = os.environ.get("GITHUB_SHA", "")
    check(bool(re.fullmatch(r"[0-9a-fA-F]{40}", commit)), "Missing GITHUB_SHA")
    if re.fullmatch(r"[0-9a-fA-F]{40}", commit):
        url = "https://codeload.github.com/Gh0StCK/MouseMacro-Manager/zip/" + commit
        request = urllib.request.Request(url, headers={"User-Agent": "MouseMacro-CI"})
        with urllib.request.urlopen(request, timeout=50) as response:
            payload = response.read()
        with zipfile.ZipFile(io.BytesIO(payload)) as archive:
            for relative_path, expected_hash in expected_files.items():
                archive_paths = [name for name in archive.namelist()
                                 if name.endswith("/" + relative_path)]
                check(len(archive_paths) == 1,
                      "Expected exactly one ZIP entry for " + relative_path)
                if len(archive_paths) == 1:
                    actual_hash = hashlib.sha256(archive.read(archive_paths[0])).hexdigest()
                    check(actual_hash.lower() == str(expected_hash).lower(),
                          "ZIP SHA-256 mismatch for " + relative_path +
                          ": expected " + str(expected_hash) + ", actual " + actual_hash)

# Reject truncated/invalid PowerShell syntax before distributing an updater.
pwsh = shutil.which("pwsh") or shutil.which("powershell")
if pwsh:
    validation = "$t=$null;$e=$null;[System.Management.Automation.Language.Parser]::ParseFile(" +         "'Update_MouseMacro.ps1',[ref]$t,[ref]$e)|Out-Null;if($e){$e|Out-String|Write-Error;exit 1}"
    result = subprocess.run([pwsh, "-NoProfile", "-Command", validation],
                            cwd=root, text=True, encoding="utf-8",
                            capture_output=True, timeout=20)
    check(result.returncode == 0, "PowerShell updater parse error: " + result.stderr.strip())

if errors:
    for item in errors:
        print("ERROR:", item)
    sys.exit(1)
print(f"OK: JavaScript syntax, {len(calls)} bridge commands, update UI and file safety")
