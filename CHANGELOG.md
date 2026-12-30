# Changelog

Notable changes are listed by preview version. The dates below refer to the recorded GitHub changes.

## 0.1.0-preview.35 — 2026-12-30

- Fixed saving the automatic update preference when it was the only setting changed. Enabling or disabling it now survives a restart. If preview.34 lost your choice, set it once more in Settings after updating.
- Added a Windows check that changes only this checkbox, restarts the EXE, checks both states and verifies Cancel leaves the saved choice intact.

## 0.1.0-preview.34 — 2026-12-30

- Download a single Windows x64 EXE with AutoHotkey and the web interface built in. WebView2 Runtime is required.
- Keep profiles, settings and the WebView2 cache next to the executable. Use the existing tray identity without creating a Start menu shortcut.
- Upgrade from preview.33 through the existing updater. Preserve INI files and back them up before switching.
- Check once at startup, support manual or opt-in automatic installation and restore the previous EXE if startup exits before the interface is ready.

## 0.1.0-preview.33 — 2026-12-30

- Add optional typing protection per application. Configure start and finish shortcuts, restore defaults or reset protection from the tray. Enter toggles protection and Esc ends it by default.
- Suspend Common and application macro triggers and recording starts in protected windows. Cancel queued playback and stop active playback when typing begins.
- Limit guard callbacks to configured keys. Keep protection settings from compatible test profiles without typing observations or automatic switching.
- Request native focus once when opening the hotkey picker and remove temporary key tracing.

## 0.1.0-preview.32 — 2026-12-23

- Limit middle and side button capture to the active editor under the pointer while assigning a hotkey. Suspend capture on focus loss and clear stale capture on dismissal, replacement or hiding.
- Ensure mouse guard release even if keyboard cleanup fails. Skip diagnostic focus and layout lookups when diagnostics are disabled.
- Test focus changes, cancellation, tray restore and repeated guard teardown. Intermittent physical clicks in Edge have not been independently reproduced.

## 0.1.0-preview.31 — 2026-12-19

- Make record/save, cancel and emergency stop shortcuts configurable in application settings. Default stop is now Ctrl+F9; plain F9 can be recorded or assigned to a macro. Control shortcuts take priority without erasing conflicting macro bindings; changing the control shortcut restores the binding.
- Filter recording controls by cached terminal key and modifier mask; ordinary keystrokes need no additional modifier queries. Avoid redundant service-key checks during macro table rendering and foreground-window lookup for shadowed shortcuts.
- Extend RU/EN settings, persistence, dispatch, keyboard filtering, conflict and stop regression coverage. Add a comparative renderer benchmark for development (not part of the installed app).

## 0.1.0-preview.30 — 2026-12-19

- Clarify the profile manager: make Change name and settings the primary action, group the other existing commands, show the executable filename, macro count and enabled state, and keep the full path available in a tooltip and editor. Test that renaming preserves the profile ID and executable binding.

## 0.1.0-preview.29 — 2026-12-19

- Restore the original three macro toolbar actions. Move composite macro creation into the existing macro context menu. Keep the toolbar on one row using bounded responsive button sizing (28–32 px for icon buttons) and a 300 px minimum sidebar width in the side-by-side layout. Verify both interface languages at 550–1300 px and up to 200% zoom.

## 0.1.0-preview.28 — 2026-12-19

- Restore the original macro toolbar buttons and text labels. Keep the enable/disable and delete buttons adjacent when the toolbar wraps, without imposing a new window size restriction. Verify resizing and zoom up to 200% in both interface languages.

## 0.1.0-preview.27 — 2026-12-19

- Fix macro toolbar wrapping during window resize and zoom. Keep all four actions on a single row with adaptive labels and accessible icon buttons; add regression coverage through 200% zoom.

## 0.1.0-preview.26 — 2026-12-19

- Add linked macro calls with per-call delays and repeats, searchable insertion, composite creation, optional hotkeys, and guarded nested playback. Validate profile dependencies and cycles; preserve a schema-2 backup before writing schema 3.

## 0.1.0-preview.25 — 2026-12-19

- Add opt-in automatic installation of a newer version found by the single startup check; keep notification-only behavior by default and manual confirmation for manual checks. Reuse checksum verification and backups, snapshot local INI files before unattended installation, and recover the application after failure without a startup retry loop. Prevent concurrent updating and reopening during file replacement.

## 0.1.0-preview.24 — 2026-12-19

- Check for updates once after startup instead of daily; no automatic retry after a network failure. Manual checks cancel any not-yet-started background check. Retain the quiet availability indicator and notification.

## 0.1.0-preview.23 — 2026-12-18

- Check for updates quietly after startup and daily, with an hourly retry after a network error. Show an available release in the status bar and tray and notify only once per version. Defer checks during macro operations; require explicit installation confirmation.

## 0.1.0-preview.22 — 2026-12-18

- Automatically fold consecutive identical click, wheel and keyboard-tap actions into expandable counted rows. Support selecting, moving, duplicating, deleting and editing groups without changing recorded events or playback timing.

## 0.1.0-preview.21 — 2026-12-13

- Sort macro table columns within profile groups without changing step order; show selected macro count.
- Move editor notifications into a separate strip without covering controls.
- Delete steps without transferring their delays to surviving steps. Preserve undo, file format and playback engine.

## 0.1.0-preview.20 — 2026-12-12

- Public preview based on validated test.46. Disable temporary runtime and picker diagnostics during normal operation; retain error-only logging and picker focus behavior. Keyboard records are not readable by preview.19; back up the profile store before upgrading.

- Optimize sparse selection in long step tables with a lazy revision-scoped index, update only changed selection rows, share selection rendering and macro toggle planning, normalize already sorted native selections without scanning the entire macro, and validate batch macro IDs using a single scoped index. No new UI behavior or storage changes.

- Keep the Edit command label consistent for single and multiple step selections. Preserve the existing single-step and bulk-delay dialogs and context menu structure.

- UX clarity audit: list affected macros for profile deletion and transfer; explicit copy/move/delete labels; distinguish profile removal options, name the macro in edit dialogs, clarify bulk delay and advanced key-code controls, show visible step numbers in bulk deletion and reject stale selections. Keep rename and deletion dialogs open on save failure; retain existing single-step undo and playback behavior.

- Identify every macro by name, profile and hotkey in the deletion confirmation. Use an explicit Delete button and bounded scrollable list; retain common-profile warning and the original confirmed target IDs.

- Adopt the approved Lucide toolbar icon set, preserving its original outlines and existing 20/16 px sizes. Use distinct profiles, rename, macro-settings and step-detail symbols; retain all commands, UI layout and runtime behavior. Include upstream license notices.

- Refresh toolbar SVG icons on native 20/16-pixel grids with consistent outlines, simplified geometry and distinct document-settings icon for individual macros. Add icon geometry and scaling regression checks; no command or engine changes.

- Reduce unnecessary table serialization and WebView traffic by reusing library snapshots across selections and sending only state changes when table data is unchanged. Reuse step groups and skip unchanged row-selection updates. Count newly recorded events incrementally and use linear batch duplication/deletion with unchanged timing and rollback semantics.

- Align recording and playback counts with compact/detailed step display, scope undo to the selected macro, prevent enabling macros in disabled profiles, disable redundant selection, and prioritize warnings/errors over ordinary notifications. Count only actually changed macros in batch results.

- Separate live runtime state, active profile, macro progress and temporary operation results. Use action-specific notifications for macro enable/disable/delete; keep errors and recording results visible as notifications without overwriting the state indicator.

- Polish Russian and English UI wording: concise contextual tooltips, clearer key detail controls, direct help, shorter settings and status messages. Remove the duplicate name from the application toolbar and avoid exposing raw event counts as step counts in completion messages.

- Fix the Help toolbar button: route its command to the information dialog without calling the shadowed dispatcher parameter. Test the actual toolbar click and guide command in both languages.

- Allow macro hotkeys and recording in the manager's main window, retaining modal and re-entrancy guards. New recordings start with a zero-delay step; existing macros and append timing are unchanged. Clarify keyboard layout preference and complete missing translations.

- Separate application controls from the profile/macro list and macro editor. Move common macro policy to profile editing, language and updates to application settings, and combine help/about. Use consistent selection controls and isolate destructive actions.

- Replace the classic menu bar with scoped controls for application, profiles, selected macro and steps. Keep contextual commands and keyboard shortcuts; use labelled, accessible SVG icon buttons for common actions.

- Show adjacent matching key-down/up pairs as one compact action by default, with a details toggle, atomic editing and movement, and preserved hold times during bulk delay changes.

- Confirm the hotkey picker with plain Enter, retain Escape cancellation, ignore repeat/composition events, and avoid redundant DOM diagnostic records for recognized keys.

- Explicitly focus the hotkey picker and temporarily trace its native and DOM input, validation, and recording start; keep the trace scoped to the picker.

- Optionally resolve the source application when starting a new recording, select its existing profile or ask to create one, and allow opting out to retain manual profile selection.

- Serialize the profile INI through a single buffered UTF-16 file handle, retaining full native round-trip verification, validated backup and atomic replacement.
- Merge extra recorded steps in linear time; reuse the foreground window handle when recording keyboard layout information.
- Allocate a small executable-path buffer with long-path retry, avoid saving unchanged macro settings, and hoist invariant layout-ID formatting outside the confirmation loop.

- Move the floating recording hint to the lower-left of the primary monitor work area, independent of the active window.

- Add an optional per-macro recorded keyboard layout preference; preserve exact HKL metadata, request available layouts with verification, and attempt restoration during cleanup.

- Add experimental explicit keyboard recording and playback with physical VK/SC codes, down/up events, modifier holds, repeated keys and keyboard step editing.
- Keep application-profile playback scoped to its target window, allow Common macros across windows, wait for the launch chord to be released, and release injected keys on cleanup.
- Log the stop reason and step/repeat of interrupted playback.

## 0.1.0-preview.19 — 2026-12-09

- Add persistent application profiles, automatic foreground EXE dispatch independent of editor selection, and per-application Common inclusion with Common hotkey priority.
- Add transactional bulk macro copy/move and grouped selection; preserve independent copies and data during migration.
- Simplify macro and step editor controls, combine step editing and batch delay editing, and expose move arrows.
- Remove manual recording/playback buttons and image-wait execution. Preserve obsolete image steps in storage and block playback until corrected.
- Add private test update flow and repeat-install validation; keep the public update channel separate.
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
- Optimize JSON escaping for ordinary strings and avoid repeated profile lookups when serializing tables.
- Temporarily collect private runtime diagnostics (CPU, memory, UI timing, storage and playback metrics) for pre-release testing.
- Expand automated coverage for native window visibility, application icons, public .18 upgrade recovery and private installation with local data preservation.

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
