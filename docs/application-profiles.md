# Application profiles — architecture and behavior

This guide covers the [current public preview](../VERSION.txt), including typing protection introduced in preview.33. See the [English user guide](user-guide.en.md), [Russian user guide](../README.txt) and [changelog](../CHANGELOG.md).

## Profile and hotkey resolution

- Permanent Common profile (ID 1). Each application profile is identified by its normalized absolute executable path, not its window title or PID. Prefer selecting the running application when setting up a profile; a game's launcher may use a different EXE.
- The **editor selection** determines which macros are displayed and edited. The **runtime profile** independently depends on the foreground executable. Background applications do not activate profiles.
- An enabled application profile uses its own macros; if Include Common is enabled, Common macros take priority over conflicting hotkeys. A known application without an enabled matching profile uses Common. Unknown foreground identity prevents dispatch.
- The main MouseMacro window can run and record macros like other applications. Modal dialogs, the hotkey picker, recording, playback, pending updates, profile mutations and master pause prevent re-entrant macro dispatch.
- Ctrl/Alt/Shift modifiers are canonicalized; reserved combinations and duplicate keys within a profile are rejected, including duplicates of disabled macros. Different profiles may use the same key.
- Profile and macro enable states affect dispatch, not editor visibility. The Common profile cannot be deleted or rebound. Editor selection, pause state and Include Common preferences are persisted.
- The validated hotkey index changes when the data model changes, not when focus switches between applications. Dynamic hotkey registration and pruning are centralized in `src/Hotkeys.ahk`; the callback rechecks the foreground context before dispatch.

## Typing protection and shortcut priority

Protection is optional for each application profile. In **Manage profiles**, select an enabled profile and open **Change name and settings → Typing protection**. Saving adds **Typing protection enabled** to the profile summary. The status bar shows **Typing protection active** while a window is protected.

| Default input | Effect in the matching window |
| --- | --- |
| Enter with protection inactive | Start protection, cancel a pending macro and request a stop for ongoing playback |
| Macro shortcut such as Shift + 1 while protected | Pass the input to the application without starting the macro |
| Record shortcut while protected | Prevent a new recording |
| Enter again or Esc | End protection and restore normal shortcut handling |

- A shortcut listed in both rows toggles protection. A start-only shortcut keeps an already protected window protected. A finish-only shortcut has no effect on an inactive window. Holding a key does not toggle the state repeatedly. Each row supports up to ten shortcuts.
- Control shortcuts take priority over macro bindings. The settings editor checks for conflicts with protection shortcuts. Protection keys pass through to the application, even when a macro shares a binding. The stop and cancel controls remain available during their respective operations.
- Protection covers application and Common macros, including mouse shortcuts. It follows the window and owning process. Switching focus preserves the original window's state without pausing other windows. **Reset typing protection** in the tray clears all protected windows without changing their saved settings.
- MouseMacro has no direct signal from a game's chat box. Opening chat with the mouse or another shortcut can leave the state out of sync. Assign the actual chat controls, including Numpad Enter if you use it.
- The listener requests notifications only for the configured control keys. No typing statistics or message text are stored. Without an enabled application profile using protection, the additional listener stays off.

## Recording, editing and playback

- With automatic recording-profile selection enabled, the record shortcut (Ctrl+Alt+R by default) resolves the foreground EXE before opening the manager. An existing profile is selected, or the user may create a profile, record into Common or cancel. Unknown EXE, recording initiated from the manager itself or disabling the setting retains manual selection. An existing disabled profile is not automatically enabled.
- Recording ownership stays fixed once recording starts. Appending steps retains the existing macro's profile; newly created profiles remain even if the subsequent hotkey picker is canceled.
- Copying macros creates independent events and new IDs. Calls between macros copied together point to the new copies. Other calls keep their original targets. Moving preserves IDs. Calls can target the same profile or Common. A transfer that breaks these rules is rejected. Key conflicts request a replacement key; group operations are transactional. Deleting a nonempty profile requires explicit selection of how to handle its macros.
- Playback starts via an assigned hotkey. Application-scoped playback only targets the matching foreground window; the manager does not activate a target for playback. HWND/PID/EXE and focus checks prevent stale execution on a best-effort basis, not as an atomic Windows input guarantee.
- Common playback can span multiple windows. Application-scoped playback stops when the target loses focus. The stop shortcut (Ctrl+F9 by default) stops the entire playback chain. Cleanup releases injected keys and the mouse guard. Edit and undo operations retain macro ownership.

## Storage, migration and updates

- `MouseMacro.profiles.ini` (schema 2 for ordinary macros; schema 3 when nested calls or unassigned hotkeys are used) is the authoritative store for profiles, macros, counters, pause and editor selection. Each profile stores its Include Common preference and optional `ChatGuard` setting. Profiles without this field start with protection off. Compatible test settings retain their shortcut lists. The test observation flag is ignored. A separate folder has its own INI files.
- The first migration preserves the original `MouseMacro.ini`. Invalid or duplicate data prevents partial migration; stable IDs and counters are preserved. Legacy image actions are retained but must be removed before the affected macro can run.
- Storage verifies a temporary serialized file before atomic replacement and maintains a last-good backup. A settings marker prevents silently reloading the old store if a migrated one is missing. Invalid or unknown schemas fail closed.
- The settings file and macro data are excluded from Git and the updater's replaceable file list. Back up the profile and settings files before upgrading. Preview.19 cannot read new keyboard records from preview.20 or later, and pre-profile releases do not see changes to the profile store.
- When adding program modules, keep the launcher requirements, updater file list and SHA-256 manifest consistent. Public updates come from the `updates` branch.

## Implementation and verification

| Component | Responsibility |
| --- | --- |
| `src/Profiles.ahk` | Profile state, resolution helpers and transactional profile operations |
| `src/Hotkeys.ahk` | Hotkey validation, context dispatch, registration and per-window typing protection |
| `src/Storage.ahk` | Data persistence and migration |
| `src/Recording.ahk`, `src/Playback.ahk` | Recording ownership and scoped playback |
| `src/LegacyGui.ahk` | Native window/tray helpers, profile notifications and recording prompt |
| `src/WebActions.ahk`, `src/WebViewHost.ahk`, `web/` | Editor controls and AHK/WebView2 bridge |

The [Windows CI workflow](../.github/workflows/validate-ahk.yml) covers core profile and migration contracts, hotkey priority, Enter → Shift + 1 → Enter in a native test window, bridge commands, responsive RU/EN layout, tray behavior and update integrity. For actual input behavior, manually verify profile switching, hotkey pass-through, recording, loss of focus during playback, Ctrl+F9, and restoration of saved data. CI success is not a substitute for hands-on testing.
