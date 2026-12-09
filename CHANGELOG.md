# Changelog

Notable changes are listed by preview version. The dates below refer to the recorded GitHub changes.

## 0.1.0-preview.19 — 2026-12-09

- Add persistent application profiles, automatic foreground EXE dispatch independent of editor selection, and per-application Common inclusion with Common hotkey priority.
- Add transactional bulk macro copy/move and grouped selection; preserve independent copies and data during migration.
- Simplify macro and step editor controls, combine step editing and batch delay editing, and expose move arrows.
- Remove manual recording/playback buttons and image-wait execution. Preserve obsolete image steps in storage and block playback until corrected.
- Improve profile EXE guidance, pause access in File and the system tray, and keep bulk edit dialogs open on save failure.

- Refine the macro header, contextual controls and grouped selection; prevent accidental numeric changes, repeated confirmations and unintended dialog dismissal.
- Standardize the application name as MouseMacro and add a multi-resolution Windows icon.
- Keep the application running in the system tray when its window is minimized; close quits the application; restore it on double-click and expose update checking from the tray menu.
- Add a minimal Settings dialog with an optional start-minimized-to-tray preference, saved locally and off by default.
- Avoid full editor refresh while hidden, retain recording feedback, and consolidate redundant CSS and hotkey normalization.
- Add optional silent Windows notifications for foreground application profile activation, with duplicate suppression and no extra timer.
- Use native Windows ToastGeneric notifications with MouseMacro identity, extracted application icon, silent audio, and tray fallback.
- Suppress repeated profile notifications when Alt+Tab returns to the last announced application profile, while still announcing different application profiles.
- Replace temporary notification tracing with a bounded, persistent error-only runtime log; remove the obsolete diagnostic file.
- Do not abort native toast submission when the informational Setting query fails; still respect explicit notification denial.
- Optimize JSON escaping and profile serialization; expand regression coverage for native tray behavior, application icons and upgrade recovery.

## 0.1.0-preview.18 — 2026-12-02

- Unify visual styling, spacing, typography, and responsive layout without changing the existing workspace.
- Add contextual button states and tooltips, full-name and hotkey tooltips, selection count and nominal duration.
- Show recording count and playback step/repeat progress using the existing UI timer and separate small messages.
- Improve modal focus, field labels, and notification feedback in both languages.
- Expand UI regression tests.

## 0.1.0-preview.17 — 2026-12-02

- Remove hidden duplicate native GUI and unused native editor dialogs.
- Store step selection and status as plain data instead of hidden Windows controls.
- Preserve legacy image-click records but remove unreachable execution/editor code.
- Enforce the total step limit when appending a recording and the macro count limit for new and copied macros.
- Correct the playback status if F9 is pressed during the final click.
- Exercise edit, duplicate, move, remove, undo and INI persistence on isolated temporary data.
- Check image preview file size before loading it.
- Add native selection regression checks; preserve package file names and macro format.

## 0.1.0-preview.16 — 2026-12-02

- Fix untranslated macro-step heading and localize launcher/updater messages.
- Cache native table snapshots until model data, selection or language changes.
- Avoid rebuilding table markup on selection-only updates and use set-based selection lookup.
- Add renderer and cache regression checks without new dependencies.

## 0.1.0-preview.15 — 2026-12-02

- Add a Russian/English language selector and persist the choice across restarts.
- Localize interface labels, dialogs, step descriptions, status messages and native notifications.
- Keep existing macro names, data, hotkeys and event format unchanged.
- Add automated language round-trip and user-data preservation tests.

## 0.1.0-preview.14 — 2026-11-30

- Split AutoHotkey implementation into responsibility-based modules.
- Separate local HTML, CSS and JavaScript assets.
- Preserve the existing macro format, recording and playback behavior.
- Extend regression checks and run Windows CI for pull requests.
- Install and verify all newly introduced modules and assets in the updater.
- Add launcher recovery for installations upgraded using the older fixed-file-list updater.

Pull requests: [#2](https://github.com/Gh0StCK/MouseMacro-Manager/pull/2), [#3](https://github.com/Gh0StCK/MouseMacro-Manager/pull/3).

## 0.1.0-preview.13 — 2026-11-23

- Restore physical mouse input blocking during playback.
- Preserve injected macro actions and F9 cancellation.
- Release the mouse guard during playback cleanup.

Pull request: [#1](https://github.com/Gh0StCK/MouseMacro-Manager/pull/1).

## 0.1.0-preview.12

- Previous preview before restoring the physical mouse guard. See the Git history for earlier changes.
