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
                paths[NormalizeProfileExe(profile.exePath)] := profile.id
                includeCommon[profile.id] := profile.includeCommon
                cfg := ParseGuard(GuardSpec(profile))
                if cfg.enabled {
                    guards[NormalizeProfileExe(profile.exePath)] := cfg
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
    if GuardBlocks(context, hotkey) {
        if Guard.sessions.Has(context.hwnd)
            Guard.sessions[context.hwnd].blocked += 1
        Guard.rejected += 1
        return false
    }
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
    if GuardBlocks(context, hotkey)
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
    PrepareGuard(index)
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

; Test build. Only explicit shortcuts change protection. Observations never drive it.
GuardSpec(profile) {
    return profile.HasOwnProp("guardSpec") ? profile.guardSpec : "0|0|enter|enter,esc"
}

ParseGuard(spec) {
    parts := StrSplit(spec, "|")
    if parts.Length != 4 || !RegExMatch(spec, "^[01]\|[01]\|[a-z0-9^!+,]*\|[a-z0-9^!+,]*$")
        throw ValueError("Invalid typing protection")
    cfg := {enabled: Integer(parts[1]), observe: Integer(parts[2]), spec: spec, keys: Map()}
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

PrepareGuard(index) {
    if !index.guards.Count || IsObject(Guard.hook)
        return
    listener := InputHook("V L0 I101")
    listener.KeyOpt("{All}", "NI")
    listener.OnKeyDown := GuardEvent.Bind(true)
    listener.OnKeyUp := GuardEvent.Bind(false)
    listener.Start()
    Guard.hook := listener
}

SyncGuard(index) {
    if !index.guards.Count && IsObject(Guard.hook) {
        Guard.hook.Stop()
        Guard.hook := ""
        Guard.held.Clear()
    }
    for hwnd, session in Guard.sessions.Clone()
        if !index.guards.Has(session.path) || index.guards[session.path].spec != session.spec
            GuardLogEnd(Guard.sessions.Delete(hwnd), "settings_changed")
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
    token := vk * 1024 + sc
    now := A_TickCount
    if !down {
        if Guard.held.Has(token) {
            press := Guard.held.Delete(token)
            if IsObject(press) && Guard.sessions.Get(press.session.hwnd, "") = press.session
                && DllCall("GetForegroundWindow","Ptr") = press.session.hwnd
                GuardObserve(press.session, "release", now, now - press.time)
        }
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
    if !Guard.sessions.Has(hwnd) && !ProfileHotkeyIndex.guardBases.Has(base)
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
        GuardTransition(ctx, cfg, combo, now)
        return
    }
    session := Guard.sessions.Get(hwnd, "")
    if IsPlaying || !cfg.observe || !ProfileTargetMatches(session, ctx)
        return
    if vk >= 65 && vk <= 90 {
        Guard.held[token] := {session: session, time: now}
        GuardObserve(session, "letter", now)
    } else if vk = 32 || vk = 8
        GuardObserve(session, "edit", now)
}

GuardTransition(ctx, cfg, combo, now) {
    global PendingPlaybackId, IsPlaying, StopRequested, PlaybackStopCause
    mode := cfg.keys.Get(combo,0)
    active := ProfileTargetMatches(Guard.sessions.Get(ctx.hwnd,""), ctx)
    if active && (mode & 2) {
        GuardLogEnd(Guard.sessions.Delete(ctx.hwnd), mode = 3 ? "toggle" : "finish")
    }
    else if !active && (mode & 1) {
        s := {hwnd: ctx.hwnd, pid: ctx.pid, path: ctx.path, spec: cfg.spec, started: now,
            last: now, letters: 0, longPresses: 0, textSeen: false, gameSeen: false}
        Guard.sequence += 1
        s.number := Guard.sequence
        s.blocked := 0
        Guard.sessions[ctx.hwnd] := s
        queued := PendingPlaybackId != 0
        playing := IsPlaying
        if queued
            CancelPendingPlayback()
        if playing && !StopRequested {
            ; Let normal playback cleanup release synthetic keys and mouse guard.
            PlaybackStopCause := "typing_guard"
            StopRequested := true
        }
        DiagnosticEvent("guard_begin", "episode=" s.number " | observed=" cfg.observe " | toggle=" (mode = 3)
            " | canceled_pending=" queued " | during_playback=" playing)
        if cfg.observe
            Guard.total += 1
    }
}

GuardObserve(s, kind, now, duration := 0) {
    ; A gap resets evidence, never the guard. No characters or event log retained.
    if now - s.last > 2500
        s.letters := 0, s.longPresses := 0
    s.last := now
    if kind = "letter"
        s.letters += 1
    if kind = "release" && duration >= 450
        s.longPresses += 1
    if !s.textSeen && ((kind = "edit" && s.letters >= 2) || s.letters >= 7) {
        s.textSeen := true
        Guard.textCount += 1
        DiagnosticEvent("typing_signal", "episode=" s.number " | ms=" (now-s.started) " | after_game=" s.gameSeen)
        if s.gameSeen
            Guard.mixed += 1
    }
    if !s.gameSeen && s.longPresses >= 2 {
        s.gameSeen := true
        Guard.gameCount += 1
        DiagnosticEvent("would_resume", "episode=" s.number " | ms=" (now-s.started) " | after_text=" s.textSeen)
        Guard.delay += now - s.started
        if s.textSeen
            Guard.mixed += 1
    }
}

GuardCleanup() {
    if !Guard.sessions.Count
        return
    for hwnd, session in Guard.sessions.Clone()
        if !ProfileTargetMatches(session, WindowContext(hwnd))
            GuardLogEnd(Guard.sessions.Delete(hwnd), "window_closed")
}

GuardReset(*) {
    for _, s in Guard.sessions {
        GuardLogEnd(s, "manual_reset")
        if ParseGuard(s.spec).observe
            Guard.resets += 1
    }
    Guard.sessions.Clear()
}

GuardLogEnd(s, reason) {
    DiagnosticEvent("guard_end", "episode=" s.number " | reason=" reason " | ms=" (A_TickCount-s.started)
        " | text=" s.textSeen " | game=" s.gameSeen " | rejected_checks_window=" s.blocked)
}

GuardMark(*) {
    Guard.marks += 1
    DiagnosticEvent("user_mark", "last_episode=" Guard.sequence " | protected_windows=" Guard.sessions.Count
        " | pending=" (PendingPlaybackId != 0) " | playing=" IsPlaying " | checks=" Guard.rejected)
    for _, session in Guard.sessions
        DiagnosticEvent("guard_at_mark", "episode=" session.number " | ms=" (A_TickCount-session.started)
            " | text=" session.textSeen " | game=" session.gameSeen " | checks=" session.blocked)
    FlushDiagnostics()
    TrayTip(UiText("Событие отмечено в журнале", "Event marked in log"), "MouseMacro")
}

GuardExitSummary(*) {
    DiagnosticEvent("guard_totals", "observed=" Guard.total " | text=" Guard.textCount " | game=" Guard.gameCount
        " | mixed=" Guard.mixed " | manual=" Guard.resets " | marks=" Guard.marks " | rejected_checks=" Guard.rejected)
    FlushDiagnostics()
}

GuardReport(*) {
    GuardExitSummary()
    file := A_Temp "\MouseMacro-Guard-v2-" A_Now "-" A_TickCount ".txt"
    report := "MouseMacro Chat Test v2 (session totals, observation only)"
        . "`r`nObserved entries: " Guard.total "`r`nTyping candidates: " Guard.textCount
        . "`r`nPossible returns to game: " Guard.gameCount "`r`nBoth signals: " Guard.mixed
        . "`r`nMean ms to game signal: " (Guard.gameCount ? Round(Guard.delay / Guard.gameCount) : "n/a")
        . "`r`nManual resets: " Guard.resets "`r`nNo automatic resumption. Signals are not verified outcomes."
    if IsObject(Diagnostics) && FileExist(Diagnostics.path)
        report .= "`r`n`r`nLocal test log (may include earlier sessions)`r`n" FileRead(Diagnostics.path,"UTF-8")
    try {
        FileAppend(report, file, "UTF-8")
        Run('notepad.exe "' file '"')
    } catch {
        MsgBox(report)
    }
}

TestChatGuard() {
    ctx := {hwnd: 1234, pid: 12, path: "c:\game.exe"}
    cfg := ParseGuard("1|1|enter,t|enter,esc")
    Loop 1000 {
        GuardTransition(ctx,cfg,"enter",0)
        GuardTransition(ctx,cfg,"t",1)
        if !Guard.sessions.Has(ctx.hwnd)
            throw Error("Guard missed entry")
        GuardTransition(ctx,cfg,"enter",2)
        if Guard.sessions.Count
            throw Error("Guard missed exit")
    }
    GuardTransition(ctx,cfg,"t",0)
    s := Guard.sessions[ctx.hwnd]
    GuardObserve(s,"letter",1)
    GuardObserve(s,"letter",2)
    GuardObserve(s,"edit",3)
    GuardObserve(s,"release",600,500)
    GuardObserve(s,"release",1200,500)
    if !s.gameSeen || !s.textSeen || !Guard.sessions.Has(ctx.hwnd)
        throw Error("Observation changed protection")
    GuardTransition(ctx,cfg,"esc",1210)
    if Guard.sessions.Count
        throw Error("Guard missed Esc")
    idx := {guards: Map(ctx.path,cfg)}
    PrepareGuard(idx)
    PrepareGuard(idx)
    SyncGuard({guards: Map()})
    if IsObject(Guard.hook)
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
        GuardEvent(true,Guard.hook,65,30)
        GuardEvent(false,Guard.hook,65,30)
        if Guard.sessions[ctx.hwnd].letters != 1
            throw Error("Synthetic input counted by observation")
        GuardEvent(true,Guard.hook,27,1)
        GuardEvent(false,Guard.hook,27,1)
        if GuardAtForeground() || Guard.held.Count || !ProfileHotkeyAllowed("+1")
            throw Error("Release check failed")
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
        SyncGuard({guards:Map()})
        ProfileHotkeyIndex := oldIndex
        PruneProfileHotkeys(oldIndex)
        ProfileRuntimeReady := oldReady, MacrosPaused := oldPause
    }
}
