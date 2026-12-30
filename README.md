# MouseMacro

<img align="right" src="docs/assets/mousemacro.png" alt="MouseMacro icon" width="64" height="64">

**English** · [Русский](README.ru.md)

[![Windows CI](https://github.com/Gh0StCK/MouseMacro-Manager/actions/workflows/validate-ahk.yml/badge.svg?branch=main)](https://github.com/Gh0StCK/MouseMacro-Manager/actions/workflows/validate-ahk.yml)

MouseMacro is a local mouse and keyboard macro recorder and manager for Windows. Record repetitive actions, edit their sequence and timing, and replay them with a single hotkey. Organize macros by application so that the right hotkeys are active in the right window.

## Download

<p>
  <a href="https://github.com/Gh0StCK/MouseMacro-Manager/releases/download/v0.1.0-preview.35/MouseMacro.exe"><img src="docs/assets/download-en.svg" alt="Download EXE · Windows x64" width="182" height="42"></a>&nbsp;
  <a href="https://github.com/sponsors/Gh0StCK"><img src="docs/assets/sponsor-button.svg" alt="Sponsor on GitHub" width="182" height="42"></a>
</p>

Current public preview: `0.1.0-preview.35` · [Changelog](CHANGELOG.md) · [User guide (English)](docs/user-guide.en.md)

**Interface languages:** English and Russian (Русский). Switch languages in application settings (gear icon).

## Features

- **Record mouse and keyboard actions.** Left, right and middle mouse clicks, vertical scrolling, screen coordinates, key presses and releases, and the intervals between actions.
- **Edit macros step by step.** Repeated actions fold into expandable groups with a count. Change actions and delays, reorder, duplicate or delete steps, edit several delays together and undo step edits.
- **Nested macros.** Call a saved macro from a step, choose how often to repeat it or build a composite macro. A reusable macro can have no hotkey.
- **Run macros with hotkeys.** Assign a keyboard shortcut or a supported mouse button, set repeat counts and stop playback with the configurable stop shortcut (Ctrl+F9 by default).
- **Application profiles.** Automatically activate the profile of the focused application, assign different hotkeys to different apps, use shared macros and copy or move macros across profiles.
- **[Typing protection](#typing-protection).** Pause macro hotkeys while typing in a game or another application. Each profile has its own shortcuts.
- **Keyboard layout support.** Optionally reproduce keyboard events using their recorded, available Windows input layouts.
- **Work in the background.** Minimize to the system tray, temporarily pause all macros, and optionally receive notifications when an application profile activates.
- **Local data and updates.** Macros and profiles are stored on your computer. Built-in updates verify application files using SHA-256.

## Getting started

Windows 10/11 x64 with [Microsoft Edge WebView2 Runtime](https://developer.microsoft.com/en-us/microsoft-edge/webview2/). AutoHotkey is built in. This preview is unsigned.

1. Save [MouseMacro.exe](https://github.com/Gh0StCK/MouseMacro-Manager/releases/download/v0.1.0-preview.35/MouseMacro.exe) in a folder you can write to.
2. Run it directly. The app keeps settings, profiles and the `MouseMacro.WebView2` cache in that folder.
3. In the application you want to automate, press **Ctrl+Alt+R** and choose a hotkey for the new macro.
4. Perform the actions you want to record, then press **Ctrl+Alt+R** again to save.
5. Press your assigned hotkey to replay the macro.

| Default shortcut | Action |
| --- | --- |
| Ctrl+Alt+R | Start or save recording |
| Ctrl+Alt+Esc | Cancel recording |
| Ctrl+F9 | Stop playback |

Change these defaults in **Application settings → Control hotkeys**. Control hotkeys take priority. If a macro uses the same shortcut, it keeps its binding and the shortcut works again once you resolve the conflict. Plain F9 is available for macros and recording.

To assign a middle or side button, keep the pointer over the active editor while the hotkey dialog is open. Switching windows suspends capture.

Physical keyboard events are recorded only during explicit recording. Do not enter passwords while recording. Assigned hotkeys replace their usual actions in the applicable windows.

## Typing protection

1. Open **Manage profiles** next to the profile selector. Choose the application's profile and make sure it is enabled. For games, select the game executable itself.
2. Choose **Change name and settings → Typing protection** and save. Protection is off by default. Look for **Typing protection enabled** in the profile summary.
3. With the default bindings, press **Enter** to open chat. Typing **Shift + 1** now reaches the application without triggering a MouseMacro macro. Press **Enter** again or **Esc** to restore macro hotkeys.

In a protected window, keyboard and mouse shortcuts cannot trigger application or Common macros. The shortcut to start recording is also suspended.

MouseMacro follows the keys you assign and cannot see whether chat is open. If you open or close chat another way, use **Reset typing protection** in the tray to clear protection in all windows. If you used a separate test folder, check the setting in your regular copy.

## Updates and local data

Use **Settings → Check for updates** or the single startup check. Installation requires confirmation unless you enable automatic installation. When idle, the app verifies the new EXE against the SHA-256 digest in the portable channel, keeps the previous executable until the interface loads and restores it if the new process exits before opening.

If preview.34 lost your automatic update preference, select it again in Settings after updating and click Save.

**Upgrading from preview.33** — use the existing updater. Keep AutoHotkey installed until the transition finishes. The update opens the same profiles and settings, saves a copy in `Backups` and keeps launchers for old shortcuts. Start `MouseMacro.exe` directly from then on. If a download fails, the script can still run. To move to another PC, close the app and copy the folder.

Before upgrading, back up `MouseMacro.profiles.ini` and `MouseMacro.settings.ini` (and `MouseMacro.ini` if migrating from an older version). Preview.19 cannot read new keyboard records created by preview.20 or later. Versions before preview.31 may reject profiles containing newly permitted bindings such as F9; restore a compatible backup before downgrading.

## Limitations

MouseMacro is a preview release. It records physical key events rather than layout-independent text; mouse drag recording, horizontal scrolling and recorded click-hold duration are not supported. Screen coordinates depend on the position of the target window. The application is not code-signed.

Automated Windows checks do not replace hands-on testing of input hooks, playback, WebView2, DPI scaling and multiple monitors.

## Documentation and development

- [English user guide](docs/user-guide.en.md) — detailed setup, profile behavior, editing, compatibility and update notes.
- [Русское руководство пользователя](README.txt)
- [Profile behavior and hotkey priority](docs/application-profiles.md)
- [Changelog](CHANGELOG.md)
- [Automated checks](https://github.com/Gh0StCK/MouseMacro-Manager/actions)

For source development, use AutoHotkey v2 x64 and `Start_MouseMacro.ahk`. WebViewToo is MIT-licensed. The EXE bundles [AutoHotkey v2.0.32](https://github.com/AutoHotkey/AutoHotkey/tree/v2.0.32) (GPL v2). See [build instructions](build/README.md).

## License

MouseMacro's original source code and documentation are licensed under the [MIT License](LICENSE). Third-party components retain their own licenses; the toolbar icon notices are included in [`web/index.html`](web/index.html).
