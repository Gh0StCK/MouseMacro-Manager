; Centralized validation, context resolution and OS registration.
ValidateMacroKey(key, allowService := false) {
    key := Trim(String(key))
    if (key = "" || InStr(key, "#")) {
        return {key: "", problem: UiText("Выбери клавишу или сочетание без Win. Системные клавиши Windows не переназначаются.", "Choose a key or combination without Win. Windows system keys cannot be reassigned.")}
    }
    ; Canonical modifier prefix (^ Ctrl, ! Alt, + Shift). Raw keys cannot
    ; contain AHK wildcard, pass-through, custom combo or key-up syntax.
    if !RegExMatch(key, "i)^([\^!+]*)([a-z0-9_]+)$", &parts) {
        return {key: "", problem: UiText("Неизвестная клавиша или формат сочетания.", "Unknown key or invalid hotkey format.")}
    }
    mods := parts[1], base := parts[2]
    if (StrLen(mods) != (InStr(mods, "^") ? 1 : 0) + (InStr(mods, "!") ? 1 : 0) + (InStr(mods, "+") ? 1 : 0)) {
        return {key: "", problem: UiText("Модификаторы Ctrl, Alt и Shift не должны повторяться.", "Ctrl, Alt and Shift modifiers must not be repeated.")}
    }
    ctrl := InStr(mods, "^") != 0
    alt := InStr(mods, "!") != 0
    shift := InStr(mods, "+") != 0
    b := StrLower(base)
    allowed := RegExMatch(base, "i)^(?:F(?:[1-9]|1[0-9]|2[0-4])|[a-z0-9]|sc(?:0(?:0[CD]|1[AB]|27|28|29|2B|33|34|35|56))|Numpad(?:[0-9]|Add|Sub|Mult|Div|Dot|Enter|Del|Ins|Up|Down|Left|Right|Home|End|PgUp|PgDn|Clear)|XButton[12]|MButton|Wheel(?:Up|Down|Left|Right)|LButton|RButton|Space|Esc|Up|Down|Left|Right|Delete|Insert|Backspace|PgUp|PgDn|Home|End|Enter|Tab|CapsLock|ScrollLock|Pause|PrintScreen|AppsKey|Volume_(?:Up|Down|Mute)|Media_(?:Play_Pause|Stop|Prev|Next)|Browser_(?:Back|Forward|Refresh|Stop|Search|Favorites|Home))$")
    if !allowed {
        return {key: "", problem: UiText("Эта клавиша не поддерживается для макросов.", "This key is not supported for macros.")}
    }
    ; Reserve emergency controls, Windows shortcuts, application editing keys,
    ; and bare essential keys needed for normal mouse/keyboard use.
    protected := (ctrl && alt && b = "delete")
        || (ctrl && shift && b = "esc")
        || (alt && (b = "tab" || b = "f4" || b = "esc" || b = "space"))
        || (ctrl && !alt && !shift && (b = "d" || b = "z"))
        || (!ctrl && !alt && !shift && (b = "esc" || b = "tab" || b = "enter" || b = "backspace" || b = "delete" || b = "space" || b = "capslock" || b = "scrolllock" || b = "printscreen" || b = "appskey" || b = "pause"))
        || (b = "lbutton" || b = "rbutton" || (InStr(b, "wheel") && !ctrl && !alt && !shift))
        || InStr(b, "browser_")
    if protected {
        return {key: "", problem: UiText("Комбинация зарезервирована или помешает обычному управлению Windows. Выбери другую.", "This hotkey is reserved or would interfere with normal Windows controls. Choose another.")}
    }
    canonical := (ctrl ? "^" : "") (alt ? "!" : "") (shift ? "+" : "") b
    if !allowService && IsServiceHotkey(canonical)
        return {key: "", problem: UiText("Эта комбинация назначена служебному действию.", "This hotkey is assigned to an application control.")}
    return {key: canonical, problem: ""}
}

CanonicalMacroKey(key) {
    ; Stored macros retain their keys even when a service shortcut shadows them.
    return ValidateMacroKey(key, true).key
}


; Service shortcuts have a separate, persistent configuration. Validation of
; stored macro data must not depend on these runtime reservations.
DefaultServiceKeys() {
    return {record: "^!r", cancel: "^!esc", stop: "^f9"}
}

CanonicalServiceKey(key) {
    key := StrLower(Trim(String(key)))
    ; Keep the existing cancel shortcut available despite Alt+Esc generally
    ; being a Windows shortcut. Other service keys require Ctrl and/or Alt.
    if (key = "^!esc" || key = "!^esc")
        return "^!esc"
    result := ValidateMacroKey(key, true).key
    if !RegExMatch(result, "^[\^!+]+(?:[a-z0-9]|f(?:[1-9]|1[0-9]|2[0-4]))$")
        return ""
    return InStr(result, "^") || InStr(result, "!") ? result : ""
}

ValidateServiceKeys(record, cancel, stop) {
    record := CanonicalServiceKey(record), cancel := CanonicalServiceKey(cancel), stop := CanonicalServiceKey(stop)
    if (!record || !cancel || !stop)
        throw ValueError(UiText("Для служебных действий выбери сочетания с Ctrl или Alt (буква, цифра или F1–F24).", "Choose control hotkeys with Ctrl or Alt (letter, digit or F1–F24)."))
    if (record = cancel || record = stop || cancel = stop)
        throw ValueError(UiText("Служебные сочетания должны различаться.", "Control hotkeys must be different."))
    return {record: record, cancel: cancel, stop: stop}
}

ServiceKeysEqual(a, b) {
    return a.record = b.record && a.cancel = b.cancel && a.stop = b.stop
}

IsServiceHotkey(key) {
    global ServiceKeys
    return key != "" && (key = ServiceKeys.record || key = ServiceKeys.cancel || key = ServiceKeys.stop)
}

ServiceKeyText(role) {
    global ServiceKeys
    key := role = "record" ? ServiceKeys.record : role = "cancel" ? ServiceKeys.cancel : ServiceKeys.stop
    base := RegExReplace(key, "^[\^!+]+")
    return (InStr(key, "^") ? "Ctrl+" : "") (InStr(key, "!") ? "Alt+" : "") (InStr(key, "+") ? "Shift+" : "")
        . (base = "esc" ? "Esc" : StrUpper(base))
}

ServiceHotkeyRole(hotkey) {
    global ServiceKeys
    ; The emergency stop uses a wildcard so it works even when a macro
    ; has injected an additional held modifier. Its context is playback only.
    return hotkey = "*" ServiceKeys.stop ? "stop" : hotkey = ServiceKeys.record ? "record"
        : hotkey = ServiceKeys.cancel ? "cancel" : ""
}

ServiceHotkeyAllowed(hotkey) {
    global IsRecording, IsPlaying, PendingPlaybackId, PickerOpen, EditorModalOpen, AppUpdatePending, ProfileMutationInProgress, ProfileRuntimeReady
    role := ServiceHotkeyRole(hotkey)
    if role = "stop"
        return IsPlaying || PendingPlaybackId
    if role = "cancel"
        return IsRecording
    if role = "record" && !IsRecording && Guard.sessions.Count && GuardBlocks(ActiveWindowContext(), "")
        return false
    return role = "record" && (IsRecording || ProfileRuntimeReady) && !IsPlaying && !PendingPlaybackId
        && !PickerOpen && !EditorModalOpen && !AppUpdatePending && !ProfileMutationInProgress
}

RunServiceHotkey(hotkey) {
    if !ServiceHotkeyAllowed(hotkey)
        return
    switch ServiceHotkeyRole(hotkey) {
        case "record": ToggleRecording()
        case "cancel": CancelRecording()
        case "stop": StopPlayback()
    }
}

ServiceRegistrationKeys(keys) {
    return Map(keys.record, true, keys.cancel, true, "*" keys.stop, true)
}

PrepareServiceHotkeys(keys) {
    global RegisteredServiceKeys
    HotIf(ServiceHotkeyAllowed)
    try {
        for key in ServiceRegistrationKeys(keys) {
            if !RegisteredServiceKeys.Has(key) {
                ; Input level 1 ignores default-level injected macro input.
                Hotkey(key, RunServiceHotkey, "On I1")
                RegisteredServiceKeys[key] := true
            }
        }
    } finally {
        HotIf()
    }
}

PruneServiceHotkeys(keys) {
    global RegisteredServiceKeys
    wanted := ServiceRegistrationKeys(keys)
    HotIf(ServiceHotkeyAllowed)
    try {
        for key in RegisteredServiceKeys.Clone() {
            if !wanted.Has(key) {
                try {
                    Hotkey(key, "Off")
                    RegisteredServiceKeys.Delete(key)
                }
                ; The context predicate also rejects stale variants.
            }
        }
    } finally {
        HotIf()
    }
}

InitServiceHotkeys() {
    global ServiceKeys, InterfaceSettingsPath
    candidate := ReadServiceKeys(InterfaceSettingsPath)
    try PrepareServiceHotkeys(candidate)
    catch as err {
        LogAppError("controls.register", "Could not register saved control hotkeys; using defaults", err)
        candidate := DefaultServiceKeys()
        PrepareServiceHotkeys(candidate)
    }
    ServiceKeys := candidate
    PruneServiceHotkeys(ServiceKeys)
}


BuildProfileHotkeyIndex(state) {
    ; Build only when the model changes, not when a foreground window changes.
    ValidateProfileState(state)
    paths := Map()
    byProfile := Map()
    includeCommon := Map(), guards := Map(), guardBases := Map()
    for profile in state.profiles {
        if profile.enabled {
            byProfile[profile.id] := Map()
            if (profile.id != 1) {
                path := NormalizeProfileExe(profile.exePath)
                paths[path] := profile.id
                includeCommon[profile.id] := profile.includeCommon
                spec := GuardSpec(profile)
                if SubStr(spec, 1, 1) = "1" {
                    cfg := ParseGuard(spec)
                    guards[path] := cfg
                    for combo in cfg.keys
                        guardBases[LTrim(combo,"^!+")] := true
                }
            }
        }
    }
    for macro in state.macros {
        if (macro.enabled && macro.key != "" && byProfile.Has(macro.profileId))
            byProfile[macro.profileId][CanonicalMacroKey(macro.key)] := macro.id
    }
    return {guardBases: guardBases, guards: guards, paths: paths, byProfile: byProfile, paused: state.paused, includeCommon: includeCommon}
}

ResolveProfileHotkey(index, key, exePath, blocked := false) {
    ; Never fall back to a global action when foreground identity is unknown.
    if (blocked || index.paused)
        return 0
    key := CanonicalMacroKey(key)
    path := NormalizeProfileExe(exePath)
    if (key = "" || path = "")
        return 0
    return ResolveIndexedHotkey(index, key, path)
}

ResolveIndexedHotkey(index, key, path) {
    if (index.paused || key = "" || path = "" || IsServiceHotkey(key))
        return 0
    ; Resolve by the foreground executable, never by the editor selection.
    profileId := index.paths.Get(path, 0)
    ; Disabled or unconfigured applications have the normal Common fallback.
    if index.includeCommon.Get(profileId, true) && index.byProfile.Has(1) {
        commonId := index.byProfile[1].Get(key, 0)
        if commonId
            return commonId
    }
    return profileId ? index.byProfile[profileId].Get(key, 0) : 0
}

ResolveForegroundProfile(index, path, unmatched := 0) {
    if (index.paused || path = "")
        return 0
    return index.paths.Get(path, index.byProfile.Has(1) ? 1 : unmatched)
}


ProfileDispatchBlocked() {
    global ProfileRuntimeReady, ProfileMutationInProgress, IsRecording, IsPlaying, PickerOpen, MacrosPaused, EditorModalOpen, AppUpdatePending
    return AppUpdatePending || !ProfileRuntimeReady || ProfileMutationInProgress || IsRecording || IsPlaying
        || PickerOpen || EditorModalOpen || MacrosPaused
}

ProfileHotkeyAllowed(hotkey) {
    global ProfileHotkeyIndex
    if ProfileDispatchBlocked() || !IsObject(ProfileHotkeyIndex) || IsServiceHotkey(hotkey)
        return false
    context := ActiveWindowContext()
    if !IsObject(context)
        return false
    if ProfileHotkeyIndex.guards.Count && GuardBlocks(context, hotkey)
        return false
    return ResolveIndexedHotkey(ProfileHotkeyIndex, CanonicalMacroKey(hotkey), context.path) != 0
}

RunProfileHotkey(hotkey) {
    global ProfileHotkeyIndex
    if ProfileDispatchBlocked() || !IsObject(ProfileHotkeyIndex) || IsServiceHotkey(hotkey)
        return
    context := ActiveWindowContext()
    if !IsObject(context)
        return
    key := CanonicalMacroKey(hotkey)
    if ProfileHotkeyIndex.guards.Count && GuardBlocks(context, hotkey)
        return
    id := ResolveIndexedHotkey(ProfileHotkeyIndex, key, context.path)
    if id {
        macro := FindById(id)
        if IsObject(macro) && CanonicalMacroKey(macro.key) = key
            PlayById(id, context)
    }
}

ProfileIndexKeys(index) {
    keys := Map()
    if IsObject(index) {
        for _, scoped in index.byProfile {
            for key, id in scoped
                keys[key] := true
        }
    }
    return keys
}

PrepareProfileHotkeys(index) {
    global RegisteredProfileKeys
    wanted := ProfileIndexKeys(index)
    HotIf(ProfileHotkeyAllowed)
    try {
        for key in wanted {
            if !RegisteredProfileKeys.Has(key) {
                ; Input level 1 ignores the application's own default-level SendEvent.
                Hotkey(key, RunProfileHotkey, "On I1")
                RegisteredProfileKeys[key] := true
            }
        }
    } finally {
        HotIf()
    }
    PrepareGuard(index)
}

PruneProfileHotkeys(index) {
    global RegisteredProfileKeys
    wanted := ProfileIndexKeys(index)
    HotIf(ProfileHotkeyAllowed)
    try {
        for key in RegisteredProfileKeys.Clone() {
            if !wanted.Has(key) {
                try {
                    Hotkey(key, "Off")
                    RegisteredProfileKeys.Delete(key)
                }
                ; If disabling fails, the context predicate still rejects it.
            }
        }
    } finally {
        HotIf()
    }
}

; Only explicit profile shortcuts switch typing protection. The second
; field is reserved for compatibility with existing test profiles.
DefaultGuardSpec() => "0|0|enter|enter,esc"

NormalizeGuardSpec(spec) => RegExReplace(spec, "^([01])\|1\|", "$1|0|")

GuardSpec(profile) {
    return profile.HasOwnProp("guardSpec") ? NormalizeGuardSpec(profile.guardSpec) : DefaultGuardSpec()
}

ParseGuard(spec) {
    parts := StrSplit(spec, "|")
    if parts.Length != 4 || !RegExMatch(spec, "^[01]\|[01]\|[a-z0-9^!+,]*\|[a-z0-9^!+,]*$")
        throw ValueError("Invalid typing protection")
    cfg := {enabled: Integer(parts[1]), spec: NormalizeGuardSpec(spec), keys: Map()}
    for bit in [1,2] {
        list := parts[bit+2]
        if !cfg.enabled && list = ""
            continue
        if list = "" || StrLen(list) > 160
            throw ValueError("Invalid typing shortcuts")
        for combo in StrSplit(list, ",") {
            if !RegExMatch(combo, "^\^?!?\+?(enter|numpadenter|esc|space|tab|backspace|[a-z0-9]|f([1-9]|1[0-9]|2[0-4]))$")
                throw ValueError("Unsupported typing shortcut")
            cfg.keys[combo] := cfg.keys.Get(combo,0) | bit
        }
    }
    return cfg
}

; Stage the new listener before committing a profile file. Reuse an existing
; subscription when only a modifier, a binding or a macro has changed.
PrepareGuard(index) {
    keys := ""
    for base in index.guardBases
        keys .= "{" base "}"
    index.guardKeys := keys
    if keys = "" || keys == Guard.keys {
        index.guardHook := keys != "" ? Guard.hook : ""
        return
    }
    listener := InputHook("V L0 I101")
    listener.KeyOpt("{All}", "I")
    listener.KeyOpt(keys, "N")
    listener.OnKeyDown := GuardEvent.Bind(true)
    listener.OnKeyUp := GuardEvent.Bind(false)
    listener.Start()
    index.guardHook := listener
}

DiscardPreparedGuard(index) {
    if index.HasOwnProp("guardHook") && IsObject(index.guardHook) && index.guardHook != Guard.hook
        index.guardHook.Stop()
}

SyncGuard(index) {
    if index.guardHook != Guard.hook {
        previous := Guard.hook
        Guard.hook := index.guardHook
        Guard.keys := index.guardKeys
        Guard.held.Clear()
        if IsObject(previous)
            previous.Stop()
    }
    for hwnd, session in Guard.sessions.Clone()
        if !index.guards.Has(session.path) || index.guards[session.path].spec != session.spec
            Guard.sessions.Delete(hwnd)
    GuardCleanup()
}

GuardBlocks(ctx, key) {
    if !IsObject(ctx) || !IsObject(ProfileHotkeyIndex) || !ProfileHotkeyIndex.guards.Has(ctx.path)
        return false
    return ProfileTargetMatches(Guard.sessions.Get(ctx.hwnd, ""), ctx)
        || ProfileHotkeyIndex.guards[ctx.path].keys.Has(StrLower(key))
}

; Only resolve the process if there is an armed session for this HWND.
GuardAtForeground() {
    if !Guard.sessions.Count
        return false
    hwnd := DllCall("User32\GetForegroundWindow", "Ptr")
    session := Guard.sessions.Get(hwnd, "")
    if !IsObject(session)
        return false
    try return WinGetPID("ahk_id " hwnd) = session.pid
    return false
}

GuardEvent(down, listener, vk, sc) {
    global ProfileMutationInProgress, IsPlaying, IsRecording, EditorModalOpen, PickerOpen
    if listener != Guard.hook
        return
    token := vk * 1024 + sc
    if !down {
        if Guard.held.Has(token)
            Guard.held.Delete(token)
        return
    }
    ; I101 filters our own SendEvent events. Physical chat controls still
    ; matter during playback. Do not lose the event that opens chat.
    if Guard.held.Has(token) || IsRecording || PickerOpen || EditorModalOpen || ProfileMutationInProgress
        return
    if !IsObject(ProfileHotkeyIndex) || !ProfileHotkeyIndex.guards.Count
        return
    base := vk = 13 ? (sc = 284 ? "numpadenter" : "enter") : vk = 27 ? "esc"
        : vk = 32 ? "space" : vk = 9 ? "tab" : vk = 8 ? "backspace"
        : vk >= 112 && vk <= 135 ? "f" (vk-111)
        : ((vk >= 65 && vk <= 90) || (vk >= 48 && vk <= 57)) ? StrLower(Chr(vk)) : ""
    if base = ""
        return
    hwnd := DllCall("GetForegroundWindow","Ptr")
    if !ProfileHotkeyIndex.guardBases.Has(base)
        return
    ctx := WindowContext(hwnd)
    if !IsObject(ctx) || !ProfileHotkeyIndex.guards.Has(ctx.path)
        return
    cfg := ProfileHotkeyIndex.guards[ctx.path]
    combo := (GetKeyState("Ctrl","P") ? "^" : "") (GetKeyState("Alt","P") ? "!" : "")
        . (GetKeyState("Shift","P") ? "+" : "") base
    if GetKeyState("LWin","P") || GetKeyState("RWin","P") || IsServiceHotkey(combo)
        return
    if cfg.keys.Has(combo) {
        Guard.held[token] := true
        GuardTransition(ctx, cfg, combo)
    }
}

GuardTransition(ctx, cfg, combo) {
    global PendingPlaybackId, IsPlaying, StopRequested, PlaybackStopCause
    mode := cfg.keys.Get(combo,0)
    active := ProfileTargetMatches(Guard.sessions.Get(ctx.hwnd,""), ctx)
    if active && (mode & 2) {
        Guard.sessions.Delete(ctx.hwnd)
    } else if !active && (mode & 1) {
        Guard.sessions[ctx.hwnd] := {hwnd: ctx.hwnd, pid: ctx.pid, path: ctx.path, spec: cfg.spec}
        if PendingPlaybackId
            CancelPendingPlayback()
        if IsPlaying && !StopRequested {
            ; Let normal playback cleanup release synthetic keys and mouse guard.
            PlaybackStopCause := "typing_guard"
            StopRequested := true
        }
    }
}

GuardCleanup() {
    ; A background window keeps its own state across Alt+Tab. Check its
    ; owner without re-reading process paths on every UI tick.
    for hwnd, session in Guard.sessions.Clone() {
        pid := 0
        try pid := WinGetPID("ahk_id " hwnd)
        if pid != session.pid
            Guard.sessions.Delete(hwnd)
    }
}

GuardReset(*) {
    Guard.sessions.Clear()
}

TestChatGuard() {
    ctx := {hwnd: 1234, pid: 12, path: "c:\game.exe"}
    cfg := ParseGuard("1|1|enter,t|enter,esc")
    if cfg.spec != "1|0|enter,t|enter,esc" || ParseGuard(DefaultGuardSpec()).enabled
        throw Error("Unexpected protection defaults or compatibility")
    Loop 1000 {
        GuardTransition(ctx,cfg,"enter")
        GuardTransition(ctx,cfg,"t")
        if !Guard.sessions.Has(ctx.hwnd)
            throw Error("Guard missed entry")
        GuardTransition(ctx,cfg,"enter")
        if Guard.sessions.Count
            throw Error("Guard missed exit")
    }
    GuardTransition(ctx,cfg,"t")
    GuardTransition(ctx,cfg,"esc")
    if Guard.sessions.Count
        throw Error("Guard missed Esc")
    state := ProfileAdd(NewProfileState(), "Test", ctx.path).state
    state.profiles[2].guardSpec := "1|0|enter,t|enter,esc"
    idx := BuildProfileHotkeyIndex(state)
    PrepareGuard(idx)
    SyncGuard(idx)
    hook := Guard.hook
    PrepareGuard(idx)
    if hook != idx.guardHook || !hook.InProgress
        throw Error("Protection installed twice")
    state.profiles[2].guardSpec := "1|0|numpadenter|esc"
    replacement := BuildProfileHotkeyIndex(state)
    PrepareGuard(replacement)
    DiscardPreparedGuard(replacement)
    if replacement.guardHook.InProgress || !hook.InProgress
        throw Error("Protection rollback failed")
    state.profiles[2].enabled := false
    disabled := BuildProfileHotkeyIndex(state)
    PrepareGuard(disabled)
    SyncGuard(disabled)
    if IsObject(Guard.hook) || hook.InProgress
        throw Error("Guard hook retained")
}

; Called from --test-tray only on the disposable Windows runner. The GUI is a
; real native window but contains no user data. No macro actions are executed.
TestGuardEvents() {
    global ProfileHotkeyIndex, WebGui, ProfileRuntimeReady, MacrosPaused
    global IsPlaying, StopRequested, PlaybackStopCause, PendingPlaybackId
    oldIndex := ProfileHotkeyIndex, oldReady := ProfileRuntimeReady, oldPause := MacrosPaused
    try {
        ctx := WindowContext(WebGui.Hwnd)
        cfg := ParseGuard("1|1|enter|enter,esc")
        ProfileHotkeyIndex := {guards: Map(ctx.path,cfg), guardBases: Map("enter",1,"esc",1),
            paths: Map(ctx.path,2), paused: false, includeCommon: Map(2,true),
            byProfile: Map(1,Map("+1",11,"+sc035",12),2,Map("+h",20,"+o",21,"+p",22,"+t",23))}
        ProfileRuntimeReady := true
        MacrosPaused := false
        PrepareProfileHotkeys(ProfileHotkeyIndex)
        SyncGuard(ProfileHotkeyIndex)
        combos := ["+1","+sc035","+h","+o","+p","+t"]
        for combo in combos
            if !ProfileHotkeyAllowed(combo)
                throw Error("Test shortcut not registered outside chat: " combo)
        ; A queued Common macro no longer has a window target.
        QueuePlaybackAfterRelease(11, "", "+1")
        GuardEvent(true,Guard.hook,13,28)
        GuardEvent(true,Guard.hook,13,28)
        GuardEvent(false,Guard.hook,13,28)
        if PendingPlaybackId || !GuardAtForeground() || ServiceHotkeyAllowed(ServiceKeys.record)
            throw Error("Guard missed queue, repeat or recording shortcut")
        for combo in combos
            if ProfileHotkeyAllowed(combo)
                throw Error("A Common or app shortcut escaped protection: " combo)
        testEdit := WebGui.AddEdit("x8 y8 w240")
        testEdit.Focus()
        Sleep(50)
        if !WebWindowIsActive() || !testEdit.Focused
            throw Error("Test edit was not active")
        ; Let the dynamic hook see these artificial shortcuts, but keep the
        ; production guard input level. Test both pass-through and text content.
        SendLevel(2)
        SendEvent("+1+h+o+p+t+1")
        SendLevel(0)
        Sleep(100)
        if !(testEdit.Value == "!HOPT!") || !GuardAtForeground()
            throw Error("Protected edit did not receive Shift shortcuts")
        GuardEvent(true,Guard.hook,27,1)
        GuardEvent(false,Guard.hook,27,1)
        if GuardAtForeground() || Guard.held.Count || !ProfileHotkeyAllowed("+1")
            throw Error("Release check failed")
        ; Exercise real key notifications in the isolated test window.
        ; Only the fixture permits synthetic controls, production stays at I101.
        try {
            Guard.hook.MinSendLevel := 2
            SendLevel(2)
            SendEvent("{Enter}")
            Sleep(70)
            if !GuardAtForeground()
                throw Error("Enter did not reach the selected-key listener")
            testEdit.Value := ""
            SendEvent("+1")
            Sleep(70)
            if !(testEdit.Value == "!") || !GuardAtForeground()
                throw Error("Shift+1 did not pass through the protected edit")
            SendEvent("{Enter}")
            Sleep(70)
            if GuardAtForeground() || !ProfileHotkeyAllowed("+1")
                throw Error("Second Enter failed to restore the Common hotkey")
        } finally {
            SendLevel(0)
            Guard.hook.MinSendLevel := 101
        }
        ; A physical opening shortcut during playback must stop the current
        ; chain, even if the user then immediately closes the chat.
        IsPlaying := true
        GuardEvent(true,Guard.hook,13,28)
        GuardEvent(false,Guard.hook,13,28)
        if !GuardAtForeground() || !StopRequested || PlaybackStopCause != "typing_guard"
            throw Error("Opening chat during playback lost")
        IsPlaying := false
        StopRequested := false, PlaybackStopCause := ""
        QueuePlaybackAfterRelease(20, ctx, "+h")
        PlayPendingAfterRelease()
        if PendingPlaybackId || !GuardAtForeground()
            throw Error("Delayed app macro survived the release check")
        if !PlaybackShouldStop("") || PlaybackStopCause != "typing_guard"
            throw Error("Common macro continued inside protected window")
        GuardEvent(true,Guard.hook,13,28)
        GuardEvent(false,Guard.hook,13,28)
        if GuardAtForeground()
            throw Error("Enter did not release chat")
    } finally {
        SendLevel(0)
        CancelPendingPlayback()
        IsPlaying := false
        StopRequested := false, PlaybackStopCause := ""
        SyncGuard({guards:Map(),guardHook:"",guardKeys:""})
        ProfileHotkeyIndex := oldIndex
        PruneProfileHotkeys(oldIndex)
        ProfileRuntimeReady := oldReady, MacrosPaused := oldPause
    }
}
