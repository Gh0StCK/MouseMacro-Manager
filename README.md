# MouseMacro

<img align="right" src="docs/assets/mousemacro.png" alt="MouseMacro icon" width="64" height="64">

**English** · [Русский](README.ru.md)

[![Windows CI](https://github.com/Gh0StCK/MouseMacro-Manager/actions/workflows/validate-ahk.yml/badge.svg?branch=main)](https://github.com/Gh0StCK/MouseMacro-Manager/actions/workflows/validate-ahk.yml)

MouseMacro is a local mouse and keyboard macro recorder and manager for Windows. Record repetitive actions, edit their sequence and timing, and replay them with a single hotkey. Organize macros by application so that the right hotkeys are active in the right window.

## Download

<p>
  <a href="https://github.com/Gh0StCK/MouseMacro-Manager/archive/refs/heads/updates.zip"><img src="docs/assets/download-en.png" alt="Download MouseMacro (ZIP)" width="182" height="42"></a>&nbsp;
  <a href="https://github.com/sponsors/Gh0StCK"><img src="docs/assets/sponsor-button.svg" alt="Sponsor on GitHub" width="182" height="42"></a>
</p>

Current public preview: `0.1.0-preview.33` · [Changelog](CHANGELOG.md) · [User guide (English)](docs/user-guide.en.md)

**Interface languages:** English and Russian (Русский). Switch languages in application settings (gear icon).

## Features

- **Nested macros.** Insert linked calls, configure their own repeats and create composites from existing macros. Reusable macros may have no hotkey.

- **Record mouse and keyboard actions.** Left, right and middle mouse clicks, vertical scrolling, screen coordinates, key presses and releases, and the intervals between actions.
- **Edit macros step by step.** Repeated actions fold into expandable groups with a count. Change actions and delays, reorder, duplicate or delete steps, edit several delays together and undo step edits.
- **Run macros with hotkeys.** Assign a keyboard shortcut or a supported mouse button, set repeat counts and stop playback with the configurable stop shortcut (Ctrl+F9 by default).
- **Application profiles.** Automatically activate the profile of the focused application, assign different hotkeys to different apps, use shared macros and copy or move macros across profiles.
- **Typing protection.** In **Manage profiles → Change name and settings**, enable typing protection for the application. By default, Enter pauses macro triggers and recording shortcuts in that window. Press Enter again or Esc to resume. Customize both lists or reset the active protection from the tray.
- **Keyboard layout support.** Optionally reproduce keyboard events using their recorded, available Windows input layouts.
- **Work in the background.** Minimize to the system tray, temporarily pause all macros, and optionally receive notifications when an application profile activates.
- **Local data and updates.** Macros and profiles are stored on your computer. Built-in updates verify application files using SHA-256.

## Getting started

**Requirements:** Windows, [AutoHotkey v2 (64-bit)](https://github.com/AutoHotkey/AutoHotkey/releases) and [Microsoft Edge WebView2 Runtime](https://developer.microsoft.com/en-us/microsoft-edge/webview2/).

1. [Download the ZIP](https://github.com/Gh0StCK/MouseMacro-Manager/archive/refs/heads/updates.zip) and extract it into a separate folder.
2. Run `Start_MouseMacro.ahk`. On the first launch, allow the download of the pinned [WebViewToo](https://github.com/The-CoDingman/WebViewToo) library if prompted.
3. In the application you want to automate, press **Ctrl+Alt+R** and choose a hotkey for the new macro.
4. Perform the actions you want to record, then press **Ctrl+Alt+R** again to save.
5. Press your assigned hotkey to replay the macro.

| Default shortcut | Action |
| --- | --- |
| Ctrl+Alt+R | Start or save recording |
| Ctrl+Alt+Esc | Cancel recording |
| Ctrl+F9 | Stop playback |

Change all three shortcuts in **Settings → Control hotkeys**. Control hotkeys take priority over macro hotkeys. A conflicting macro keeps its binding and can run from the editor, but its hotkey remains inactive until the conflict is resolved. Plain F9 is available for macros and recording.

To assign a middle or side button, keep the pointer over the active editor while the hotkey dialog is open. Switching windows suspends capture.

Physical keyboard events are recorded only during explicit recording. Do not enter passwords while recording. Assigned hotkeys replace their usual actions in the applicable windows.

## Updates and local data

Check for updates in application settings (gear icon) or run `Update_MouseMacro.cmd`. Optionally enable **Install updates automatically** (off by default); installation then occurs after the startup check, when no protected operation is active, and restarts the app. Updates come from the public `updates` branch; your saved macros are not replaced.

Before upgrading, back up `MouseMacro.profiles.ini` and `MouseMacro.settings.ini` (and `MouseMacro.ini` if migrating from an older version). Preview.19 cannot read new keyboard records created by preview.20 or later. Versions before preview.31 may reject profiles containing newly permitted bindings such as F9; restore a compatible backup before downgrading.

## Limitations

MouseMacro is a preview release. It records physical key events rather than layout-independent text; mouse drag recording, horizontal scrolling and recorded click-hold duration are not supported. Screen coordinates depend on the position of the target window. The application is not code-signed.

Automated Windows checks do not replace hands-on testing of input hooks, playback, WebView2, DPI scaling and multiple monitors.

## Documentation and development

- [English user guide](docs/user-guide.en.md) — detailed setup, profile behavior, editing, compatibility and update notes.
- [Русское руководство пользователя](README.txt)
- [Changelog](CHANGELOG.md)
- [Automated checks](https://github.com/Gh0StCK/MouseMacro-Manager/actions)

Built with AutoHotkey v2 and WebView2. The external WebViewToo library has its own MIT license.

## License

MouseMacro's original source code and documentation are licensed under the [MIT License](LICENSE). Third-party components retain their own licenses; the toolbar icon notices are included in [`web/index.html`](web/index.html).
