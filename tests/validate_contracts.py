"""Static integration contracts for MouseMacro's HTML/WebView2/AHK bridge."""
from pathlib import Path
import hashlib
import base64
import struct
import zlib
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
check('id="interface-language"' in js and 'value="ru"' in js and 'value="en"' in js,
      "Missing bilingual language selector")
check("call('setAppSettings',...values())" in js and 'case "setAppSettings":' in ahk,
      "Language selector is not connected to the native host")
check("applyInterfaceLanguage(S.language)" in js and 'WebJsonQuote(AppLanguage)' in ahk,
      "Selected language is not sent to the WebView")
check('MouseMacro.settings.ini' in entry and 'ReadInterfaceLanguage(InterfaceSettingsPath)' in entry,
      "Language setting is not loaded from a separate local file")
check('WriteInterfaceLanguage(InterfaceSettingsPath, language)' in ahk,
      "Language setting is not persisted")
check('data-action="settings"' in html and "function settingsModal()" in js,
      "Application settings entry missing")
check("call('setAppSettings'," in js and 'case "setAppSettings":' in ahk,
      "Application preference bridge missing")
check("ProfileNotifications := ReadProfileNotifications(InterfaceSettingsPath)" in entry
      and "UpdateProfileNotice(activeProfile)" in ahk
      and "ShowProfileNotice(profile)" in ahk
      and 'template="ToastGeneric"' in ahk and 'placement="appLogoOverride"' in ahk
      and 'silent="true"' in ahk and "0x34)" in ahk,
      "Silent profile notifications must use the runtime profile and persisted preference")
check("OnError(LogUnhandledAppError)" in entry and "MouseMacro.errors.log" in entry
      and "LogAppError(area, message" in ahk and "NoticeTrace(" not in ahk
      and "NoticeTraceContext(" not in ahk and "InitNoticeTrace()" not in entry,
      "Error-only diagnostics must replace temporary tracing")
check('StartDiagnostics(A_ScriptDir' not in entry
      and 'call(\'pickerTrace\'' not in js
      and "StartDiagnostics(diagnosticPath, false)" in entry,
      "Public runtime must not start temporary measurements or transmit picker traces")
check('ComCall(8, notifier, "Int*", &setting, "Int")' in ahk
      and "NoticeMaySubmit(hr, setting)" in ahk
      and 'LogAppError("notification.setting"' in ahk,
      "A failed informational permission query must not prevent native toast submission")
check("StartMinimized := ReadStartMinimized(InterfaceSettingsPath)" in entry
      and "ShowInitialWindow(WebGui, StartMinimized)" in ahk
      and 'gui.Show("w1100 h600 Center" (minimized ? " Hide" : ""))' in ahk,
      "Startup visibility preference is not applied")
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
check("includeTables := forceActivity || tables.key != lastSentTableKey" in ahk
      and "function acceptWebState(d)" in js and "RefreshSteps(false)" in ahk,
      "Unchanged table payload must not be retransmitted; full snapshots must remain recoverable")
check("CountAppendedCompactSteps(" in ahk and "DuplicateStepRows(" in ahk and "RemainingStepRows(" in ahk,
      "Bounded recording and linear batch editing paths missing")
check("if !visible {" in ahk and "if IsRecording\n            PublishWebActivity()" in ahk
      and "(visible || ProfileNotifications || IsObject(Diagnostics)) ? ProfileForegroundId(-1) : 0" in ahk,
      "Hidden editor must skip heavy state refresh while retaining recording telemetry")
check("SafeNonnegativeInt(" not in ahk, "Unused legacy numeric helper remains")
check("MouseMacro.settings.ini" in ps1 and "Select-UiText" in ps1,
      "Updater language preference not connected")

# Keyboard capture is explicit and uses VK/SC down/up records; no text buffer.
check('InputHook("V L0 I101")' in ahk and 'hook.KeyOpt("{All}", "NI")' in ahk
      and 'hook.OnKeyDown := RecordKeyboard.Bind(true)' in ahk
      and 'hook.OnKeyUp := RecordKeyboard.Bind(false)' in ahk
      and "StopKeyboardRecording()" in ahk and "FinalizeKeyboardEvents(" in ahk,
      "Keyboard capture lifecycle or physical key codes missing")
check("KeyboardPlaybackStep(event, PlaybackHeldKeys, SendEvent)" in ahk
      and "ReleasePlaybackKeys()" in ahk and "KeyboardStepKind(kind)" in ahk,
      "Keyboard playback or cleanup missing")
check('case "editKey":' in ahk and "function keyboardStepModal(step,release=null)" in js
      and "KeyboardTapAt(" in ahk and "CompactStepCount(" in ahk,
      "Keyboard step editor missing")

check("KeyboardLayoutContext()" in ahk and "GetKeyboardLayoutList" in ahk
      and "EnsurePlaybackLayout(event, layoutChanges, target)" in ahk
      and "RestorePlaybackLayouts(layoutChanges)" in ahk
      and 'case "macroLayout":' in ahk and 'data-action="macroSettings"' in html,
      "Optional keyboard layout capture/playback or preference missing")

check('CoordMode("ToolTip", "Screen")' in ahk
      and "MonitorGetWorkArea(MonitorGetPrimary()" in ahk
      and "ShowRecordingHint(hint " in ahk,
      "Recording tooltip must stay near the bottom of the monitor work area")

check('FileOpen(temp, "w", "UTF-16")' in ahk
      and "WriteProfileSection(file, text)" in ahk
      and "FlushFileBuffers" in ahk
      and "saved := ReadProfileStore(temp)" in ahk
      and 'FileCopy(path, path ".bak", true)' in ahk
      and "MoveFileExW" in ahk,
      "Buffered store writer must retain verification and atomic replacement")
check("MergeRecordedSteps(macro.events, Draft.events, insertIndex)" in ahk,
      "Recorded step insertion must use the linear merge")

check("context := AutoRecordProfile ? WindowContext(RecordingSourceHwnd)" in ahk
      and "RecordingProfileForContext(" in ahk and "ReadAutoRecordProfile(" in ahk
      and "SaveApplicationProfile(0, baseName, context.path)" in ahk
      and 'id="auto-record-profile"' in js,
      "Automatic recording destination and opt-out missing")

check('StartPickerDiagnostics(String(b) = "initial")' in ahk
      and "if initialOpen\n        SetTimer(FocusHotkeyPicker, -1)" in ahk
      and "WebGui.Control.MoveFocus(0)" in ahk and "PickerProbeKey(" not in ahk
      and 'case "pickerTrace":' not in ahk and "pickerTrace(" not in js
      and "'#key-preview').focus()" in js and js.count("call('picker','on','initial')")==1,
      "Native focus must be one-shot and picker key logging must stay disabled")

# Every HTML-to-AHK bridge call must be handled by the command dispatcher.
calls = set(re.findall(r"\bcall\(\s*['\"]([A-Za-z]\w*)['\"]", js))
start = ahk.find("WebAction(view, command")
end = ahk.find("\nWebEditClick(", start)
check(start >= 0 and end > start, "WebAction dispatcher not found")
cases = set(re.findall(r'\bcase\s+"([A-Za-z]\w*)":', ahk[start:end])) if end > start else set()
check(not (calls - cases), "Missing AHK handlers: " + str(sorted(calls - cases)))
for obsolete in ("transferMacro", "toggleMacro", "copy", "deleteMacro", "play", "playWindow", "imageSave", "testImage", "browseImage", "previewImage"):
    check(obsolete not in cases, "Obsolete duplicate native command: " + obsolete)
check('case "transferBatch":' in ahk and 'case "batchMacro":' in ahk,
      "Shared macro mutation commands missing")
check("ProfileTransferMacro(" not in ahk and "CopyMacro(" not in ahk,
      "Obsolete separate macro copy implementation remains")
check('data-action="transferProfile"' in html and 'data-action="copyToProfile"' not in html
      and 'data-action="moveToProfile"' not in html, "Duplicate transfer UI commands remain")
for obsolete in ("play", "new", "wait_image", "delay", "macroMore", "stepMore"):
    check(f'data-action="{obsolete}"' not in html, "Obsolete visible command: " + obsolete)
for obsolete in ("FindImageWithTimeout(", "ImageSearch(", "StoreTemplate(", "ScheduleManualPlayback(", "PlaySelected("):
    check(obsolete not in ahk, "Obsolete execution path: " + obsolete)
check('class="step-order"' in html and 'data-icon="up"' in html and 'data-icon="down"' in html, "Step arrows missing")
check('class="menubar"' not in html and 'data-menu=' not in html and '.menu-wrap' not in js,
      "Classic menu still present")
check('id="show-common"' not in html and 'id="profile-include-common"' in js, "Common macro preference must live in profile edit")
check('class="app-tools"' in html and 'data-action="settings"' in html
      and 'class="icon-button macro-settings"' in html and 'class="icon-button profile-settings"' in html,
      "Scoped settings controls missing")
check("case \"applyUpdate\":" in ahk, "Update command missing")
check("ApplyAppUpdate()" in ahk and "ProcessExist() : \"\"" in ahk and "Update_MouseMacro_Test.cmd" in ahk, "Private update dispatch missing")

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
check("d.type==='openHotkeyPicker'" in js and "keyModal(mode,null,Number(d.profileId)||0)" in js,
      "WebView is missing native-to-HTML hotkey-picker message handler")
check("d.type==='capturedHotkey'" in js,
      "Mouse buttons are not forwarded to the picker")
check('case "picker":' in ahk, "Hotkey picker state not managed by AHK")
check("OpenRecordingPicker()" in ahk,
      "Ctrl+Alt+R entry path no longer opens hotkey picker")
check("function keyModal(mode,transfer=null,recordProfileId=0)" in js,
      "Shared HTML key picker no longer exists")

# A handler-level return is too late: only suppress input inside the active picker.
picker_hotkeys = re.search(r"#HotIf PickerMouseCaptureActive\(\)\s*(.*?)#HotIf", entry, re.S)
check(bool(picker_hotkeys) and "#HotIf PickerOpen" not in entry,
      "Mouse picker must not intercept another foreground window")
gate = re.search(r"PickerMouseCaptureActive\(\) \{(.*?)\n\}", ahk, re.S)
check(bool(gate) and all(term in gate.group(1) for term in
      ("PickerOpen", "EditorModalOpen", "WebWindowIsActive()", "WebWindowVisible()", "MouseGetPos", "IsManagerWindow")),
      "Mouse capture requires the live picker and pointer over the active manager")
check('~*MButton::RecordClick("MButton")' in entry, "Recording must pass middle clicks through")
if picker_hotkeys:
    for button in ("XButton1", "XButton2", "MButton"):
        check(f"*{button}::OnWebSideButton(\"{button}\")" in picker_hotkeys.group(1),
              "Picker cannot capture " + button)
check("|| PickerOpen || EditorModalOpen || MacrosPaused || WebWindowIsActive()" not in ahk
      and "context.pid = ProcessExist()" not in (root / "src/Hotkeys.ahk").read_text(encoding="utf-8-sig")
      and "#HotIf WebWindowIsActive() && !PickerOpen" not in ahk,
      "Manager window must support assigned macro hotkeys outside picker/modal")
check("window.addEventListener('mouseup',suppressMouseNavigation,true)" in js
      and "window.addEventListener('auxclick',suppressMouseNavigation,true)" in js,
      "Browser side-button navigation not suppressed during key capture")
check("window.removeEventListener('mouseup',keyMouseReleaseListener,true)" in js
      and "window.removeEventListener('auxclick',keyMouseReleaseListener,true)" in js,
      "Mouse capture listeners are not removed after key selection")

# Mouse-bound playback must not freeze physical cursor movement.
playback_start = ahk.find('PlayById(id, target := "") {')
playback_end = ahk.find("StartMouseGuard() {", playback_start)
playback = ahk[playback_start:playback_end] if playback_start >= 0 and playback_end > playback_start else ""
check(bool(playback), "Playback function not found")
check("StartMouseGuard()" in playback,
      "Playback must install the hook that blocks physical mouse input")
check(playback.find("StartMouseGuard()") < playback.find("Loop repeatCount"),
      "Mouse guard must start before the playback loop")
check(bool(re.search(r"ReleasePlaybackKeys\(\).*?\} finally \{\s*ReleaseMouseGuard\(\)", playback, re.S)),
      "Guard release must survive earlier cleanup failures")
check("target := PlaybackScopeTarget(macro.profileId, target)" in playback
      and playback.find("target := PlaybackScopeTarget") < playback.find("QueuePlaybackAfterRelease")
      and 'return profileId = 1 ? "" : target' in ahk,
      "Common macros must not inherit application window constraints")
check('PlaybackStopCause := "focus_lost"' in ahk
      and 'PlaybackStopCause := "manual_stop"' in ahk
      and 'PlaybackStopCause := "pointer_outside_target"' in ahk,
      "Playback stop cause must be recorded")

# Macro hotkeys on mouse buttons fire while the trigger is physically pressed.
# Playback must defer until release, and the stop shortcut must cancel that pending start.
check("if PhysicalMouseButtonHeld()" in ahk and 'QueuePlaybackAfterRelease(id, target, hasKeyboard ? macro.key : "")' in ahk,
      "Mouse hotkey still refuses to start rather than waiting for release")
check("PlayPendingAfterRelease" in ahk and "SetTimer(PlayPendingAfterRelease, 20)" in ahk,
      "Mouse release callback/timer missing")
check("CancelPendingPlayback()" in ahk,
      "Pending mouse-hotkey launch cannot be cancelled with the configured stop shortcut")

# The route to updates must be unique; About is informational.
check(html.count('data-action="checkUpdate"') == 0 and js.count('id="settings-update"') == 1, "Update entry must live in settings")
check("ScheduleBackgroundUpdate(5000)" in entry and "SetTimer(BackgroundUpdateTick, -delay)" in ahk
      and "CheckAppUpdates(true)" in ahk and "SetTimer(BackgroundUpdateTick, 0)" in ahk
      and "ScheduleBackgroundUpdate(60000)" in ahk,
      "Single deferred startup update check or manual cancellation missing")
finish_check = ahk[ahk.index("FinishAppUpdateCheck(status, version"):ahk.index("PollAppUpdates(*)")]
check("ScheduleBackgroundUpdate(" not in finish_check
      and "3600000 : 86400000" not in ahk,
      "Finished update checks must not schedule periodic checks or network retries")
check("if background && BackgroundUpdateBlocked()" in ahk
      and "if background && IsObject(UpdateCheckRequest)" in ahk
      and "if !UpdateCheckInteractive && BackgroundUpdateBlocked()" in ahk
      and "if !background\n            ApplyAppUpdate()" in ahk,
      "Background checks must defer during protected operations and never start the test updater")
check("if interactive\n        WebUpdateMessage(status, version, message)" in ahk
      and "LastNotifiedVersion" in ahk and "MarkUpdateNotice(InterfaceSettingsPath, version)" in ahk,
      "Background results must be silent and deduplicate update notices")
check('id="auto-update"' in js and 'S.autoUpdate===true' in js
      and 'AutoUpdate := ReadAutoUpdate(InterfaceSettingsPath)' in entry
      and 'IniRead(path, "Interface", "AutoUpdate", "0") == "1"' in ahk
      and 'SetAppSettings(String(a), String(b), String(c), String(d), String(e), String(f), String(g), String(h))' in ahk,
      "Automatic update preference must be opt-in and persist through the settings bridge")
check('ShouldAutoInstall(status, interactive, AutoUpdate, BackgroundUpdateBlocked(),' in finish_check
      and 'if ApplyAppUpdate(version)' in finish_check
      and 'if automatic && (!AutoUpdate || UpdateOperationBusy()' in ahk
      and 'if ($automatic -and [string]$manifest.version -ne $AutomaticVersion)' in ps1,
      "Automatic installation must use the safe background result and expected version")
check('UpdateInstallerRunning(A_ScriptDir "\\.mousemacro-update.lock")' in entry
      and '[IO.FileShare]::None' in ps1 and '$updateLock.Dispose()' in ps1
      and '.mousemacro-update.lock' in (root / ".gitignore").read_text(),
      "Update installer must prevent concurrent installs and app reopening during replacement")
check('--auto-update-failed' in entry and '--after-auto-update' in entry
      and "Start-Process -FilePath $AutoHotkeyPath" in ps1
      and "'--auto-update-failed'" in ps1 and "'--after-auto-update'" in ps1,
      "Automatic updater must restore the app without initiating another automatic check")
check('id="update-available" hidden' in html and "S.updateAvailable" in js
      and "WebJsonQuote(AvailableUpdateVersion)" in ahk,
      "Missing persistent update availability indicator")

about_pos = js.find("if(action==='about')")
check(about_pos >= 0, "About dialog missing")
if about_pos >= 0:
    check("noOK:true" in js[about_pos:about_pos+900],
          "About dialog unexpectedly has an action button")
check("launch" not in version.lower(), "Unexpected version format")
check("<title>MouseMacro</title>" in html and 'WebViewGui("+Resize MinSize850x480", "MouseMacro")' in ahk,
      "Application title differs")
check('A_IconTip := "MouseMacro"' in ahk and "A_TrayMenu.ClickCount := 2" in ahk,
      "Tray identity or restore gesture differs")
check("WebGui.Hide()" in ahk and "CheckUpdatesFromTray" in ahk and "trayCheckUpdate" in js,
      "Tray hide or shared update route missing")
check("OnMessage(0x0112, OnWindowSystemCommand)" in ahk and "(wParam & 0xFFF0) != 0xF020" in ahk,
      "Native minimize command is not routed to tray")
close_handler = re.search(r"OnWindowClose\(\*\) \{(.*?)\n\}", ahk, re.S)
check(bool(close_handler) and "ExitManager()" in close_handler.group(1) and "HideToTray()" not in close_handler.group(1),
      "Close button must exit, not hide")
recording_source = (root / "src/Recording.ahk").read_text(encoding="utf-8-sig")
check(recording_source.count("HideToTray()") == 2 and "WinMinimize(" not in recording_source and "WinRestore(" not in recording_source
      and "RecordingKeepsEditor(profileId, RecordingSourceHwnd)" in recording_source
      and "RecordingKeepsEditor(macro.profileId)" in recording_source,
      "Recording must keep the manager visible when it is the target")
check(recording_source.count("RecordingStepDelay(Draft.events, now, LastRecordedAt, RecordingTargetId)") == 2
      and "!targetId && events.Length = 0 ? 0" in recording_source,
      "New keyboard and mouse recordings must start at zero delay")
icon_match = re.search(r'data:image/x-icon;base64,([A-Za-z0-9+/=]+)"', html)
check(bool(icon_match), "Bundled ICO missing")
if icon_match:
    ico = base64.b64decode(icon_match.group(1), validate=True)
    reserved, kind, count = struct.unpack_from("<HHH", ico)
    check(reserved == 0 and kind == 1 and count == 8, "Invalid ICO header")
    dimensions = []
    for i in range(count):
        w, h, _, _, planes, depth, length, offset = struct.unpack_from("<BBBBHHII", ico, 6 + 16*i)
        w, h = w or 256, h or 256
        dimensions.append(w)
        check(w == h and planes == 1 and depth == 32 and offset + length <= len(ico), "Invalid ICO entry")
        frame = ico[offset:offset+length]
        if frame.startswith(b"\x89PNG\r\n\x1a\n"):
            pw, ph = struct.unpack_from(">II", frame, 16)
            check((pw, ph) == (w, h), "PNG icon dimensions differ")
            pos = 8
            compressed = b""
            while pos < len(frame):
                size, tag = struct.unpack_from(">I4s", frame, pos)
                payload = frame[pos+8:pos+8+size]
                check(zlib.crc32(tag+payload) == struct.unpack_from(">I", frame, pos+8+size)[0], "PNG icon CRC mismatch")
                if tag == b"IDAT":
                    compressed += payload
                pos += 12+size
            check(len(zlib.decompress(compressed)) == h*(1+4*w), "PNG icon pixel length differs")
        else:
            header, dw, dh = struct.unpack_from("<Iii", frame)
            check(header == 40 and (dw, dh) == (w, h*2), "DIB icon dimensions differ")
    check(dimensions == [16, 20, 24, 32, 48, 64, 128, 256], "Missing multi-size icon frames")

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

# All dynamic registrations must be centralized in Hotkeys.ahk.
for module in modules:
    if module != "Hotkeys.ahk":
        check(not re.search(r"\bHotkey\(", (root / "src" / module).read_text(encoding="utf-8-sig")), "Direct registration outside Hotkeys: " + module)
resolver = (root / "src/Hotkeys.ahk").read_text(encoding="utf-8-sig")
check(all(tag not in ahk+js+(root / "Start_MouseMacro.ahk").read_text(encoding="utf-8-sig") for tag in
          ("CHAT-TEST.txt", "ChatTest v2", "GuardObserve(", "GuardReport(", "guard-observe", "guard_totals")),
      "Test launcher, typing observation or telemetry present in public code")
check('listener.KeyOpt(keys, "N")' in resolver and 'listener.KeyOpt("{All}", "NI")' not in resolver
      and 'GuardBlocks(context, hotkey)' in resolver and 'GuardAtForeground()' in playback,
      "Only selected typing controls should notify the guard, which must gate both dispatch and playback")
check("PrepareProfileHotkeys(index)" in ahk and "ProfileHotkeyAllowed(hotkey)" in ahk,
      "Contextual hotkey runtime missing")
# Profile foundation regression tests remain active.
check('title="Редактируемый профиль. Активный зависит от приложения."' in html,
      "Editor scope is not explained")
check("selectedProfileId" not in resolver and "SelectedProfileId" not in resolver,
      "Editor selection leaked into runtime hotkey index")
check("ResolveForegroundProfile(ProfileHotkeyIndex, context.path, unmatched)" in ahk,
      "Foreground indicator must use runtime resolver")
check("StatusText" not in ahk and "S.status" not in js,
      "Operation text must not overwrite live runtime state")
check("DeferredWebNotice" in ahk and "FlushDeferredWebNotice()" in ahk,
      "Hidden-window failures must not disappear before the editor opens")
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
for readme in ("README.md", "README.ru.md", "README.txt"):
    header = "\n".join((root / readme).read_text(encoding="utf-8-sig").splitlines()[:20])
    check(version in header, readme + " version header differs from VERSION.txt")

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
        prefix = subprocess.run(["git", "rev-parse", "--show-prefix"], cwd=root, capture_output=True, check=True, text=True).stdout.strip()
        blob = subprocess.run(["git", "show", "HEAD:" + prefix + relative_path],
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

# Run the real Windows PowerShell updater against isolated local fixtures.
# The package-verification CI step already ran this test in the first step.
windows_ps = shutil.which("powershell.exe") or shutil.which("powershell")
if os.name == "nt" and "--check-package" not in sys.argv:
    check(bool(windows_ps), "Windows PowerShell needed for automatic updater recovery tests")
    if windows_ps:
        # CI runs Python under PowerShell 7. Do not pass its module path to
        # Windows PowerShell 5.1; let the latter resolve its own built-ins.
        ps_env = {key: value for key, value in os.environ.items() if key.lower() != "psmodulepath"}
        result = subprocess.run([windows_ps, "-NoProfile", "-ExecutionPolicy", "Bypass",
                                 "-File", str(root / "tests/test_auto_updater.ps1")],
                                cwd=root, encoding="utf-8", errors="replace", text=True,
                                capture_output=True, timeout=90, env=ps_env)
        print(result.stdout)
        check(result.returncode == 0 and result.stdout.count("Automatic update scenario passed:") == 8,
              "Automatic updater runtime tests: " + result.stderr.strip())

if errors:
    for item in errors:
        print("ERROR:", item)
    sys.exit(1)
print(f"OK: JavaScript syntax, {len(calls)} bridge commands, update UI and file safety")
