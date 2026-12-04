# Application profiles — reviewed implementation specification

Status: development branch, foundation only; **not a released feature**. Base: 0.1.0-preview.18.

## Functional requirements
- Permanent common profile ID 1, one application profile per normalized absolute executable path.
- Selection in the manager edits data only; foreground executable determines active hotkeys.
- Canonical modifiers Ctrl/Alt/Shift; reject reserved keys and duplicates within a profile (including disabled macros). Reuse across profiles is allowed.
- Enabled application macro overrides enabled common macro. Disabled profile or macro falls back to common; no match means native input. Unknown foreground identity, manager window, editor dialogs, recording/playback, or master pause prevent dispatch.
- Show shared macros optionally; display ownership and overrides independently of editing selection. Profile/macro enable state affects dispatch, not visibility. Master pause persists. Common profile cannot be deleted or rebound.
- Copy across profiles preserves key when free and deep-copies events with new ID. Move preserves ID. Conflicts prompt for another key; no partial changes. Deletion of a nonempty profile requires explicit move-all or delete-all confirmation.
- Profile selection via running visible application windows and EXE browse. Match full path, not PID/title. Missing/unreadable paths are not guessed by basename. Rebinding requires duplicate-path validation.
- Manual playback of a scoped macro activates a known eligible window only after explicit user action; multiple matching windows require choosing one. Failed activation or unavailable process cancels. Capture HWND, PID and executable identity at launch; verify after mouse-button release, during waits and before each injected action; stop/release guard on mismatch. Focus checks are best effort, not an atomic OS input guarantee. Common macros retain existing playback semantics. F9 and recording controls remain globally reserved.
- Recording target is fixed when recording starts (not changed by UI selection); global recording shortcut captures foreground profile before showing manager and confirms target. Manager-initiated recording uses selected profile. Step edits and undo must retain ownership; stale undo entries for deleted macros must not restore them.

## Data and rollback
- Separate MouseMacro.profiles.ini (schema 2), one atomic store for profiles, macros, counters and pause. Never include user data in updater or Git. Original MouseMacro.ini is left intact as pre-profile snapshot; a rollback reads only that old snapshot, not newly scoped macros. Warn that later profile edits are not visible to older versions.
- One-time migration parses every old macro and step without registering any key. Invalid/duplicate data fails closed; no partial migration. Preserve legacy image-click records. Stable IDs and next-ID counters. Verify temporary serialized file before atomic replacement, maintain last good backup. Marker in settings prevents a missing migrated store from silently loading stale global macros. Unknown future schemas and damaged stores must fail closed with explicit recovery options.
- Keep old package files; extend updater list, launcher repair and hash manifest together. Test direct upgrade from .18 and older fixed-list updater. No release until complete and verified.

## Implementation stages and acceptance gates
1. Profile domain model, key normalization, indexed deterministic resolver, isolated migration/storage and copy/move tests (this branch's first commit).
2. Centralize all dynamic Hotkey calls in Hotkeys.ahk. Use one stable HotIf callback and one dynamic variant per canonical chord, immutable validated dispatch index swapped transactionally, no registration churn on focus changes. Account for existing wildcard mouse variants and recording passthrough. Do not retain direct global registrations from Storage/Recording/MacroEditor/WebActions. Revalidate on actual callback; cancel stale deferred starts. Registration failure must not silently lose a macro or leave conflicting bindings.
3. Integrate schema 2 startup and transactional mutations, profile operations, focus safety in Playback/Recording, status and active profile. Keep data model authoritative in AHK; renderer is not a security or conflict authority.
4. RU/EN UI, profile management, app picker, filtered macro table, shared/override indicators, transfer, pause and enable controls. Preserve selection/focus behavior and .18 ergonomics.
5. Tests: all old CI; migration with real isolated INI fixtures; duplicate keys/path, copy independence, move ID, pause/disabled/unknown context, write failure, malformed schema; real Windows windows and actual hotkey dispatch including pass-through, side buttons, F9, loss of focus during waits, multiple instances and update repair; Chromium layout in both languages.
6. Only after all integration gates, bump version, hash exact package, publish tested tree to main/updates. Until then keep .18 published and use draft PR.

No external libraries, services, custom low-level keyboard hook or additional continuous hotkey polling.
