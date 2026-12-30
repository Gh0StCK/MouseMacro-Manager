# MouseMacro — English user guide

[Project overview](../README.md) · [Русский README](../README.ru.md) · [Русское руководство](../README.txt)

This guide describes the detailed behavior of the current public preview. For the download, see the project overview; for changes by version, see the [changelog](../CHANGELOG.md).

## Features

- Sort the macro list by name, hotkey or step count within each profile group; the selected count appears in the list heading. Notices occupy a separate strip. Deleting steps does not carry their delays to surviving steps.

- Record left, right and middle mouse clicks and vertical scrolling, including screen coordinates and actual intervals between actions.
- Replay macros with configurable hotkeys and repeat counts.
- Application settings (gear icon) → Automatically select profile when recording (on by default). Ctrl+Alt+R resolves the foreground application's full executable path before showing MouseMacro. Select an existing profile, or prompt to create one, record into Common, or cancel. Manual selection is retained when disabled, invoked from MouseMacro itself, or when the executable cannot be identified. Existing disabled profiles are not enabled automatically. A newly created profile remains even if hotkey selection is canceled. Appending to an existing macro is unaffected.
- Macro settings (document with gear icon) → Use recorded keyboard layouts (off by default). New key events store the active input locale HKL. When enabled, playback requests an exact already-loaded layout and checks the result, aborting if unavailable or rejected. It attempts to restore layouts it changed; closed windows, input-method behavior and application restrictions can prevent restoration. Old steps without HKL use the current layout. No layout is installed automatically.
- Record keyboard VK/SC down/up with visible recording status, including distinct main/numpad Enter and left/right modifiers. Outside a recording, MouseMacro checks configured shortcuts without keeping a text buffer or a typing history. Do not enter passwords while recording. Common macros work across windows; application-scoped macros stop when their target loses focus; injected keys are released on completion, Ctrl+F9 and normal exit. Keyboard step codes and delay are editable. Back up your profile store before upgrading; preview.19 cannot read new keyboard records created by preview.20.
- Edit, reorder, duplicate and delete steps; change multiple delays at once and undo step edits. Matching key-down/up pairs are grouped by default. Consecutive identical clicks, wheel actions at the same coordinates and complete keyboard taps fold into expandable rows with an ×N count. Delays of one second or more start a new group. A collapsed row selects all its original actions for moving, duplication, deletion or bulk delay editing. Expand to edit individual steps; collapsing clears a partial selection inside that group. The detail toggle shows individual events. Playback timing and stored events are unchanged. Deletion and transfer dialogs identify affected macros.
- Automatically activate the matching foreground application profile, independently of the persistent editor selection; optionally include Common macros, which win conflicting hotkeys. Copy or move individual or multiple macros between profiles.
- Block physical mouse input during playback, restore the cursor afterwards, and stop playback with **Ctrl+F9**.
- Store macros locally; verify application update files using SHA-256.

## Getting started

**Requirements:** Windows, AutoHotkey v2 (64-bit), and Microsoft Edge WebView2 Runtime.

1. [Download the ZIP](https://github.com/Gh0StCK/MouseMacro-Manager/archive/refs/heads/updates.zip) and extract it into its own folder.
2. Run `Start_MouseMacro.ahk`. On the first launch it may ask permission to download the pinned [WebViewToo](https://github.com/The-CoDingman/WebViewToo) library from GitHub.
3. In the intended application, press **Ctrl+Alt+R**, select a hotkey, record mouse and keyboard actions, then press **Ctrl+Alt+R** again to save.
4. Use the assigned hotkey to run it. Press **Ctrl+F9** to stop.

Choose Russian or English in application settings (gear icon). The language changes immediately; switching is unavailable during recording or playback. Your choice is saved locally in `MouseMacro.settings.ini` and restored at startup; macro names and data remain unchanged. `Ctrl+Alt+R` starts or saves recording; `Ctrl+Alt+Esc` cancels recording. All three control shortcuts can be changed in Application settings → Control hotkeys. Use distinct combinations with Ctrl or Alt and a letter, digit or F1–F24 (Ctrl+Alt+Esc is also supported). The stop shortcut is active during playback or a queued start, and cancel is active during recording. Control shortcuts take precedence over macro triggers; conflicting macros keep their original binding, and the binding becomes active again when the conflict is removed. Plain F9 is available for recording or a macro. Assigned global hotkeys intercept their usual actions in other applications.

## Updates and local data

The public version checks for updates once in the background shortly after startup. If recording, playback or a dialog is active, that single check is deferred until safe. There are no periodic checks or automatic network retries; manual checking remains available. A new release is indicated in the status bar and tray menu, with one quiet notice per version. By default, installation requires confirmation and background checks never open a modal dialog. Enable **Install updates automatically** in application settings to install a new release after the startup check while idle, without confirmation. The app restarts after the attempt and skips another automatic check; a failure is reported without a retry loop. Click the indicator or use **Настройки программы → Проверить обновления** (Application settings → Check for updates), or run `Update_MouseMacro.cmd`. Updates come from the `updates` branch, with checksum verification and backups of replaced application files. Automatic installations also make a local copy of existing macro and settings INI files in the backup directory. The launcher can complete installation of missing modules after upgrading from an older updater.

Macros and profiles are saved in `MouseMacro.profiles.ini` (schema 2 for ordinary macros; schema 3 when nested calls or unassigned hotkeys are used), with a `.bak` backup. The original `MouseMacro.ini` is preserved on first migration. Back up both data files and `MouseMacro.settings.ini` before upgrading. Older versions do not see changes made to the new profile store. Do not commit these files, their backups, legacy image templates, or `Backups/`.

## Profiles and editing

In the profile manager, select a profile and choose **Change name and settings**. Renaming a profile without changing its executable path preserves its macros and application binding. Hover over the executable filename or open the editor to see the full path.

Select a profile in the editor to view, edit or record its macros. Runtime dispatch automatically matches the foreground executable, independently of editor selection. An enabled application profile uses its own macros and, if its Common checkbox is on, Common macros with priority on conflicts. Apps without an enabled matching profile use Common. Background processes do not select runtime profiles. Editor selection and per-profile Common preferences are remembered. Prefer choosing a running application when setting up a profile, especially for games whose launcher and actual process have different EXE paths. The manager's main window supports macro hotkeys; modal dialogs retain input guards.

Use Ctrl/Shift-click to select rows, and Edit to modify one step or the delays of several selected steps. Move steps with the visible arrows. Pause or resume all macros from the top toolbar or the system tray. Minimizing hides the window in the tray; double-click the tray icon to restore it. Application settings (gear icon) → Start minimized to tray saves a preference for future launches in `MouseMacro.settings.ini` (off by default). The same dialog includes silent Windows notifications when the foreground application activates a different application profile (on by default); Common, unconfigured apps and Alt+Tab back to the last announced application profile do not repeat notices. Switching to a different application profile announces it. Native Windows toast notifications use the MouseMacro sender name and the active application's extracted icon (MouseMacro logo as fallback). First use registers the notification identity for the current Windows user, creates a Start menu shortcut and a local PNG cache. The older silent tray notification is used if native toast setup fails. Windows notification settings can suppress these notices. Runtime errors are recorded in `MouseMacro.errors.log` beside the application, created only when needed, preserved across restarts, and rotated at approximately 256 KiB into `MouseMacro.errors.log.1.log`. Routine activity is not logged. The temporary notification trace is removed on startup. Closing the window or choosing Exit quits the application. The generated `MouseMacro.ico` can be used for shortcuts. The manager's main window can be recorded and can run assigned hotkeys like other applications; modal and recording/playback guards still prevent re-entrant operations. The first step of a new recording has zero delay; existing macros and appended intervals are unchanged. Mouse coordinates remain screen-relative. Manual playback and image-wait creation have been removed; old image steps remain in the data but block playback until removed.

### Typing protection

Open **Manage profiles**, choose an enabled application profile, then select **Change name and settings → Typing protection**. Save the profile and check that its summary says **Typing protection enabled**. Protection is off by default. Enter starts protection in that window. Enter again or Esc ends it. Each row accepts up to ten shortcuts. Remove a shortcut with its × button or restore both rows with **Reset defaults**.

Protection shortcuts pass through to the application and take precedence over macro bindings. Choose different keys for application controls. While protected, the window ignores Common and application macro triggers, including mouse shortcuts, and the shortcut to start recording. Entering protection cancels queued playback and requests a stop for ongoing playback. Actions already sent cannot be recalled.

Switching windows preserves the original window's state. MouseMacro follows the configured shortcuts and cannot tell whether a game chat is open. If the two fall out of sync, choose **Reset typing protection** from the tray to clear all protected windows. The public release does not collect typing statistics. An update keeps the settings in its own folder. Settings from a separate test folder are not automatically imported.

If a macro still runs in chat, check the active application and its executable path. Protection enabled for the launcher does not cover the game window. With chat closed, reset protection from the tray, press **Enter** once and try typing. A game or another application may also have its own assignment for that shortcut. See [profile matching and shortcut priority](application-profiles.md).

## Project structure

| Path | Responsibility |
| --- | --- |
| `Start_MouseMacro.ahk` | Launcher and dependency setup |
| `MouseMacro_WebView.ahk` | Entry point, shared state and hotkeys |
| `src/` | Recording, playback, storage, editor and WebView integration |
| `web/` | Local HTML, CSS and JavaScript interface |
| `tests/` | Automated regression checks |
| `.github/workflows/` | Windows CI |
| `Update_MouseMacro.ps1`, `Update_MouseMacro.cmd` | Update utilities |
| `update.json`, `VERSION.txt` | Update manifest and version |

WebView2 is the only application UI. Macro and step selection and status are kept in plain AHK data; the historical `src/LegacyGui.ahk` filename is retained only for updater compatibility.

## Testing and limitations

[GitHub Actions](https://github.com/Gh0StCK/MouseMacro-Manager/actions) checks AHK and JavaScript syntax, bridge contracts, both interface languages, the profile store, shortcut handling in a Windows test window, update recovery and the SHA-256 checksums in the downloadable ZIP.

These checks do not replace hands-on testing of mouse hooks, WebView2 interactions, DPI scaling or multiple monitors. Keyboard recording is physical key-event based, not layout-independent Unicode text. Drag recording and horizontal scrolling are not supported. Click hold duration is fixed during playback rather than recorded.

This is a preview release, not a fully validated production application. It is not code-signed. The external WebViewToo dependency has its own MIT license.

## Nested macros

Use **Insert macro** after the selected step (or append when none is selected). The call references the original, so edits propagate. Double-click to replace it, set per-call repeats (independent of standalone repeats), or set its delay. Right-click a call to open the original. Right-click a macro and choose **Create composite macro** to create a new macro from an existing one. Choose **No hotkey** in the hotkey picker for a reusable macro. Calls are limited to the caller's profile and Common; explicit Common calls remain available even if Common hotkeys are hidden. Ctrl+F9 stops the whole chain. Dependencies prevent deletion or incompatible transfer. A new profile format is used only when needed; the first conversion preserves the previous file as `.pre-nested.bak`. Older versions cannot open format 3.
