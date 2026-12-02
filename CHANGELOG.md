# Changelog

Notable changes are listed by preview version. The dates below refer to the recorded GitHub changes.

## 0.1.0-preview.18 — 2026-12-02

- Consolidate interface styling, increase table text size, improve contrast, spacing and small-window layout.
- Add full-text hints, context-aware button availability, keyboard row navigation and improved modal focus.
- Show selected-step counts, approximate duration, recording count and playback step/repeat progress.
- Use small progress-only messages instead of resending macro tables on each progress update.
- Distinguish success, warning, error and informational notifications; retain Russian and English support.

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
