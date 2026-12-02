# MouseMacro Manager

[![Windows CI](https://github.com/Gh0StCK/MouseMacro-Manager/actions/workflows/validate-ahk.yml/badge.svg?branch=main)](https://github.com/Gh0StCK/MouseMacro-Manager/actions/workflows/validate-ahk.yml)

A local mouse macro recorder and manager for Windows, built with AutoHotkey v2 and WebView2. Record mouse actions, edit their timing, and replay them with a configurable hotkey.

**Current preview:** `0.1.0-preview.17` · [Download ZIP](https://github.com/Gh0StCK/MouseMacro-Manager/archive/refs/heads/updates.zip) · [Changelog](CHANGELOG.md) · [Russian user guide](README.txt)

## Features

- Record left, right and middle mouse clicks and vertical scrolling, including screen coordinates and actual intervals between actions.
- Replay macros with configurable hotkeys and repeat counts.
- Edit, reorder, duplicate and delete steps; change multiple delays at once and undo step edits.
- Wait for a screen image to appear using AutoHotkey's built-in ImageSearch.
- Block physical mouse input during playback, restore the cursor afterwards, and stop playback with **F9**.
- Store macros locally; verify application update files using SHA-256.

## Getting started

**Requirements:** Windows, AutoHotkey v2 (64-bit), and Microsoft Edge WebView2 Runtime.

1. [Download the ZIP](https://github.com/Gh0StCK/MouseMacro-Manager/archive/refs/heads/updates.zip) and extract it into its own folder.
2. Run `Start_MouseMacro.ahk`. On the first launch it may ask permission to download the pinned [WebViewToo](https://github.com/The-CoDingman/WebViewToo) library from GitHub.
3. Select a hotkey, record mouse actions, and save the macro.
4. Use the assigned hotkey or the Play button to run it. Press **F9** to stop.

Choose Russian or English using the language selector at the upper-right of the menu bar. Your choice is saved locally in `MouseMacro.settings.ini` and restored at startup; macro names and data remain unchanged. `Ctrl+Alt+R` starts or saves recording; `Ctrl+Alt+Esc` cancels recording. Assigned global hotkeys intercept their usual actions in other applications.

## Updates and local data

Use **Справка → Проверить обновления** (Help → Check for updates) or run `Update_MouseMacro.cmd`. Updates come from the `updates` branch, with checksum verification and backups of replaced application files. The launcher can complete installation of missing modules after upgrading from an older updater.

Your macros are saved in `MouseMacro.ini`; image templates are stored in `MouseMacro_Images/`. Back up these files before important changes. Do not commit them, their backups, or the `Backups/` directory.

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

[GitHub Actions](https://github.com/Gh0StCK/MouseMacro-Manager/actions) checks the AHK and JavaScript syntax, bridge command contracts, core event data, version comparisons and update-package checksums on Windows.

These checks do not replace hands-on testing of mouse hooks, WebView2 interactions, DPI scaling or multiple monitors. Keyboard typing, drag recording and horizontal scrolling are not supported. Click hold duration is fixed during playback rather than recorded.

This is a preview release, not a fully validated production application. It is not code-signed. The external WebViewToo dependency has its own MIT license.
