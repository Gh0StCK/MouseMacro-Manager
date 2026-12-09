# Application profiles — reviewed implementation specification

Status: released in 0.1.0-preview.19. Base: 0.1.0-preview.18.

## Functional requirements
- Permanent common profile ID 1, one application profile per normalized absolute executable path.
- Selection in the manager determines the editable list and ownership of new recordings, and persists after restart. Runtime dispatch independently matches the foreground executable against enabled application profiles. If no enabled application profile matches, Common applies. A matching enabled profile uses its own macros and includes Common only when its IncludeCommon checkbox is on. Background processes and editor selection do not determine dispatch.
- Canonical modifiers Ctrl/Alt/Shift; reject reserved keys and duplicates within a profile (including disabled macros). Reuse across profiles is allowed.
- Enabled Common macro wins conflicts when included. When Common is excluded for the matched enabled application profile, only that application's macros may dispatch. Disabled macros never dispatch; no match means native input. Unknown foreground identity, manager window, editor dialogs, recording/playback, or master pause prevent dispatch.
- The per-profile IncludeCommon checkbox controls both display and dispatch. Display grouped ownership and indicate shadowed application macros. Profile/macro enable state affects dispatch, not visibility. Master pause persists. Common profile cannot be deleted or rebound.
- Copy across profiles preserves key when free and deep-copies events with new ID. Move preserves ID. Conflicts prompt for another key; no partial changes. Deletion of a nonempty profile requires explicit move-all or delete-all confirmation.
- Profile selection via running visible application windows and EXE browse. Match full path, not PID/title. Missing/unreadable paths are not guessed by basename. Rebinding requires duplicate-path validation.
- Playback starts only via the assigned hotkey in the matching foreground window; the manager does not activate a target window for playback. Failed identity checks cancel playback. Capture HWND, PID and executable identity at launch; verify after mouse-button release, during waits and before each injected action; stop/release guard on mismatch. Focus checks are best effort, not an atomic OS input guarantee. Common macros retain existing playback semantics. F9 and recording controls remain globally reserved.
- Recording target is fixed when recording starts (not changed by UI selection); global recording shortcut retains selected profile before showing manager. New recording is started via Ctrl+Alt+R; additional-step recording uses the selected macro's profile. Step edits and undo must retain ownership; stale undo entries for deleted macros must not restore them.

## Data and rollback
- Separate MouseMacro.profiles.ini (schema 2), one atomic store for profiles, macros, counters, pause, selected profile and per-profile IncludeCommon. Missing new fields in earlier schema-2 stores default to Common selected and IncludeCommon on. Never include user data in updater or Git. Original MouseMacro.ini is left intact as pre-profile snapshot; a rollback reads only that old snapshot, not newly scoped macros. Warn that later profile edits are not visible to older versions.
- One-time migration parses every old macro and step without registering any key. Invalid/duplicate data fails closed; no partial migration. Preserve legacy image-click and image-wait records, mark them obsolete and block their entire macro from running until corrected. Stable IDs and next-ID counters. Verify temporary serialized file before atomic replacement, maintain last good backup. Marker in settings prevents a missing migrated store from silently loading stale global macros. Unknown future schemas and damaged stores must fail closed with explicit recovery options.
- Keep old package files; extend updater list, launcher repair and hash manifest together. Test direct upgrade from .18 and older fixed-list updater. No release until complete and verified.

## Implementation stages and acceptance gates
1. Profile domain model, key normalization, indexed deterministic resolver, isolated migration/storage and copy/move tests (this branch's first commit).
2. Centralize all dynamic Hotkey calls in Hotkeys.ahk. Use one stable HotIf callback and one dynamic variant per canonical chord, immutable validated dispatch index swapped transactionally, no registration churn on focus changes. Account for existing wildcard mouse variants and recording passthrough. Do not retain direct global registrations from Storage/Recording/MacroEditor/WebActions. Revalidate on actual callback; cancel stale deferred starts. Registration failure must not silently lose a macro or leave conflicting bindings.
3. Integrate schema 2 startup and transactional mutations, profile operations, focus safety in Playback/Recording, status and active profile. Keep data model authoritative in AHK; renderer is not a security or conflict authority.
4. RU/EN UI, profile management, app picker, filtered macro table, shared/override indicators, transfer, pause and enable controls. Preserve selection/focus behavior and .18 ergonomics.
5. Tests: all old CI; migration with real isolated INI fixtures; duplicate keys/path, copy independence, move ID, pause/disabled/unknown context, write failure, malformed schema; real Windows windows and actual hotkey dispatch including pass-through, side buttons, F9, loss of focus during waits, multiple instances and update repair; Chromium layout in both languages.
6. Validate source and the exact update package before publication.

No external libraries, services, custom low-level keyboard hook or additional continuous hotkey polling.
