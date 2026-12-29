PlayById(id, target := "") {
    global IsRecording, IsPlaying, StopRequested, PickerOpen, CursorRestoreDelayMs, PlaybackProgress, MacrosPaused, ProfileMutationInProgress, AppUpdatePending, PlaybackHeldKeys, PlaybackStopCause
    if (IsRecording || IsPlaying || PickerOpen || MacrosPaused || ProfileMutationInProgress || AppUpdatePending)
        return
    macro := FindById(id)
    if (!IsObject(macro) || macro.events.Length = 0)
        return

    profile := FindProfile(macro.profileId)
    if (!macro.enabled || !IsObject(profile) || !profile.enabled)
        return
    if (macro.profileId != 1) {
        if !IsObject(target) || target.path != NormalizeProfileExe(profile.exePath)
            || !ProfileTargetMatches(target, ActiveWindowContext())
            return WebReport(UiText("Целевое окно не активно.", "Target window is not active."), "warning")
    }
    ; Common macros are system-wide, including mixed mouse/keyboard macros.
    ; Drop the window constraint before queuing or starting playback.
    target := PlaybackScopeTarget(macro.profileId, target)

    ; Validate the entire reachable chain before sending any input.
    try {
        graph := MacroCallGraph(CurrentProfileState(), id)
        info := graph[id]
        if info.problem != ""
            return WebReport(info.problem, "warning")
        if info.calls.Length && info.count * macro.repeat > 1000000
            return WebReport(UiText("Слишком много действий во вложенной цепочке (предел 1 000 000).", "Too many actions in the nested chain (limit 1,000,000)."), "warning")
    } catch as err {
        return WebReport(err.Message, "warning")
    }
    hasKeyboard := info.hasKeyboard
    layoutChanges := Map()
    ; A mouse-bound hotkey fires on button-down. Wait asynchronously for
    ; its release before enabling the physical mouse-blocking guard.
    if PhysicalMouseButtonHeld() || (hasKeyboard && KeyboardTriggerHeld(macro.key)) {
        QueuePlaybackAfterRelease(id, target, hasKeyboard ? macro.key : "")
        return
    }

    ; Common macros intentionally have no target, so check the real foreground
    ; immediately before committing a start, including a delayed one.
    if !ProfileWindowActive(target) || GuardAtForeground()
        return
    MouseGetPos(&startX, &startY)
    IsPlaying := true
    StopRequested := false
    PlaybackStopCause := ""

    repeatCount := HasProp(macro, "repeat") ? macro.repeat : 1
    ; Telemetry is sampled by the existing UI timer.
    compactMap := CompactStepMap(macro.events)
    PlaybackProgress := {name: macro.name, step: 1, steps: macro.events.Length, repeat: 1, repeats: repeatCount,
        compactMap: compactMap, completed: 0}
    wasStopped := false
    errorText := ""
    session := {heldButton: "", stopReason: "", hasKeyboard: hasKeyboard,
        executed: 0, lateTotal: 0, lateMax: 0, macros: Map()}
    for item in CurrentProfileState().macros
        session.macros[item.id] := item
    diagnosticStart := DiagnosticClock()
    DiagnosticEvent("play_start", "id=" id " | steps=" macro.events.Length " | repeats=" repeatCount)

    try {
        ; Block physical mouse input during playback, while allowing injected
        ; macro events and keyboard shortcuts (including the emergency stop shortcut).
        StartMouseGuard()
        if hasKeyboard
            SetKeyDelay(-1, -1)
        wasStopped := !PlaybackRunSteps(macro, repeatCount, target, session, layoutChanges, true)
        ; Allow the last mouse-up to reach the target before restoring position.
        if (!wasStopped && !StopRequested) {
            endTick := A_TickCount + CursorRestoreDelayMs
            while (!PlaybackShouldStop(target) && A_TickCount < endTick)
                Sleep(Min(10, endTick - A_TickCount))
            if PlaybackShouldStop(target)
                wasStopped := true
        }
    } catch as err {
        LogAppError("playback", "Playback failed", err)
        errorText := err.Message
    } finally {
        try {
            if (session.heldButton != "")
                try SendEvent((hasKeyboard ? "{Blind}" : "") "{" session.heldButton " up}")
            try ReleasePlaybackKeys()
            catch as err
                LogAppError("playback.keyboard", "Keyboard cleanup failed", err)
            try MouseMove(startX, startY, 0)
        } finally {
            ReleaseMouseGuard()
        }
        try RestorePlaybackLayouts(layoutChanges)
        catch as err
            LogAppError("playback.layout", "Layout cleanup failed", err)
        wasStopped := wasStopped || StopRequested
        DiagnosticEvent("play_end", "id=" id " | outcome=" (errorText != "" ? "error" : wasStopped ? "stopped" : "completed")
            " | reason=" (errorText != "" ? "exception" : PlaybackStopCause != "" ? PlaybackStopCause : wasStopped ? "unspecified_stop" : "none")
            " | step=" PlaybackProgress.step " | repeat=" PlaybackProgress.repeat
            " | elapsed_ms=" (DiagnosticClock() - diagnosticStart) " | executed=" session.executed
            " | planned=" (info.count * repeatCount)
            " | lateness_avg_ms=" (session.executed ? Round(session.lateTotal / session.executed, 2) : 0) " | lateness_max_ms=" session.lateMax)
        IsPlaying := false
        PlaybackProgress := ""
        StopRequested := false

        ; The exception dialog below already reports playback errors.
        ; Do not show a success toast for each normal background macro.
        if (errorText = "" && PlaybackStopCause = "focus_lost")
            WebReport(UiText("Макрос остановлен: окно потеряло фокус.", "Macro stopped: window lost focus."), "warning")
        else if (errorText = "" && session.stopReason != "")
            WebReport(session.stopReason, "warning")
        else if (errorText = "" && wasStopped && WebWindowVisible())
            WebReport(UiText("Макрос остановлен.", "Macro stopped."), "info")
    }
    if (errorText != "")
        MsgBox(UiText("Воспроизведение прервано:`n", "Playback interrupted:`n") errorText, "MouseMacro", "Icon!")
}

; All children run inside the root mouse guard and target scope.
PlaybackRunSteps(macro, repeatCount, target, session, layoutChanges, root) {
    global PlaybackProgress, PlaybackHeldKeys, PlaybackStopCause
    useLayout := MacroUsesLayout(macro)
    Loop repeatCount {
        if root
            PlaybackProgress.repeat := A_Index
        targetTick := A_TickCount
        for index, event in macro.events {
            if root
                PlaybackProgress.step := index
            targetTick += event.delay
            while (!PlaybackShouldStop(target) && A_TickCount < targetTick)
                Sleep(Min(10, targetTick - A_TickCount))
            if PlaybackShouldStop(target) {
                return false
            }
            kind := StepKind(event)
            if kind = "macro_call" {
                child := session.macros[event.targetId]
                childLayouts := Map()
                try {
                    if !PlaybackRunSteps(child, event.callRepeat, target, session, childLayouts, false)
                        return false
                } finally {
                    ; A stopped child may still hold injected keys. Release them
                    ; before restoring its local layout; root cleanup retries.
                    ReleasePlaybackKeys()
                    RestorePlaybackLayouts(childLayouts)
                }
                ; The next parent delay starts when the child finishes.
                targetTick := A_TickCount
                if root
                    PlaybackProgress.completed += 1
                continue
            }
            if KeyboardStepKind(kind) {
                if useLayout && !EnsurePlaybackLayout(event, layoutChanges, target) {
                    return false
                }
                if PlaybackShouldStop(target) {
                    return false
                }
                late := Max(0, A_TickCount - targetTick)
                KeyboardPlaybackStep(event, PlaybackHeldKeys, SendEvent)
                session.executed += 1, session.lateTotal += late, session.lateMax := Max(session.lateMax, late)
                if root
                    PlaybackProgress.completed += 1
                continue
            }
            if (kind = "wheel") {
                ; Replay one physical wheel notch at the recorded pointer position.
                ; The next event keeps its own recorded delay.
                MouseMove(event.x, event.y, 0)
                if PlaybackShouldStop(target) || !PlaybackPointInTarget(target) {
                    if (PlaybackStopCause = "")
                        PlaybackStopCause := "pointer_outside_target"
                    session.stopReason := UiText("Действие отменено: указатель вне целевого окна.", "Action canceled: pointer outside the target window.")
                    return false
                }
                late := Max(0, A_TickCount - targetTick)
                SendEvent((session.hasKeyboard ? "{Blind}" : "") "{" event.button "}")
                session.executed += 1, session.lateTotal += late, session.lateMax := Max(session.lateMax, late)
                if root
                    PlaybackProgress.completed += 1
                continue
            }
            clickX := event.x
            clickY := event.y
            clickButton := event.button
            MouseMove(clickX, clickY, 0)
            if PlaybackShouldStop(target) || !PlaybackPointInTarget(target) {
                if (PlaybackStopCause = "")
                    PlaybackStopCause := "pointer_outside_target"
                session.stopReason := UiText("Действие отменено: указатель вне целевого окна.", "Action canceled: pointer outside the target window.")
                return false
            }
            session.heldButton := clickButton
            late := Max(0, A_TickCount - targetTick)
            SendEvent((session.hasKeyboard ? "{Blind}" : "") "{" session.heldButton " down}")
            Sleep(50)
            SendEvent((session.hasKeyboard ? "{Blind}" : "") "{" session.heldButton " up}")
            session.heldButton := ""
            session.executed += 1, session.lateTotal += late, session.lateMax := Max(session.lateMax, late)
            if root
                PlaybackProgress.completed += 1
        }
        if PlaybackShouldStop(target)
            return false
        if !ReleasePlaybackKeys()
            throw Error("Could not release injected keyboard keys")
    }
    return true
}

; Verify the thread/window still belongs to the original process before
; sending a layout request. Do not send input to a stale or recycled HWND.
LayoutWindowMatches(ctx) {
    pid := 0
    tid := DllCall("User32\GetWindowThreadProcessId", "Ptr", ctx.hwnd, "UInt*", &pid, "UInt")
    return tid = ctx.tid && pid = ctx.pid
}

RequestKeyboardLayout(ctx, hkl, target := "", restoring := false) {
    if !LayoutWindowMatches(ctx)
        return false
    if !DllCall("User32\PostMessageW", "Ptr", ctx.hwnd, "UInt", 0x50, "UPtr", 0, "Ptr", hkl, "Int")
        return false
    deadline := A_TickCount + 350
    desired := KeyboardLayoutId(hkl)
    Loop {
        if !LayoutWindowMatches(ctx)
            return false
        if !restoring {
            if PlaybackShouldStop(target)
                return false
            current := KeyboardLayoutContext()
            if !IsObject(current) || current.tid != ctx.tid || current.pid != ctx.pid
                return false
        }
        if KeyboardLayoutId(DllCall("User32\GetKeyboardLayout", "UInt", ctx.tid, "Ptr")) = desired
            return true
        if A_TickCount >= deadline
            return false
        Sleep(10)
    }
}

EnsurePlaybackLayout(event, changes, target) {
    id := KeyboardStepLayout(event)
    if id = ""
        return true ; Older keyboard steps lack layout metadata.
    ctx := KeyboardLayoutContext()
    if !IsObject(ctx)
        throw Error(UiText("Не удалось определить раскладку.", "Could not determine keyboard layout."))
    if KeyboardLayoutId(ctx.hkl) = id
        return true
    hkl := FindKeyboardLayout(id)
    if !hkl
        throw Error(UiText("Раскладка недоступна: ", "Keyboard layout unavailable: ") id)
    if !changes.Has(ctx.tid) {
        changes[ctx.tid] := {hwnd: ctx.hwnd, tid: ctx.tid, pid: ctx.pid, hkl: ctx.hkl, requested: id, order: changes.Count + 1}
    } else {
        changes[ctx.tid].hwnd := ctx.hwnd
        changes[ctx.tid].requested := id
    }
    if !RequestKeyboardLayout(ctx, hkl, target) {
        if PlaybackShouldStop(target)
            return false
        throw Error(UiText("Окно не подтвердило смену раскладки: ", "Window did not confirm keyboard layout: ") id)
    }
    return true
}

RestorePlaybackLayouts(changes) {
    ; Restore in reverse order, leaving the first changed window until last.
    threads := []
    threads.Length := changes.Count
    for tid, ctx in changes
        threads[ctx.order] := tid
    while threads.Length {
        ctx := changes[threads.Pop()]
        try {
            if !LayoutWindowMatches(ctx)
                continue
            current := KeyboardLayoutId(DllCall("User32\GetKeyboardLayout", "UInt", ctx.tid, "Ptr"))
            if current = KeyboardLayoutId(ctx.hkl) || current != ctx.requested
                continue
            if !RequestKeyboardLayout(ctx, ctx.hkl, "", true)
                LogAppError("playback.layout", "Could not restore original keyboard layout")
        } catch as err {
            LogAppError("playback.layout", "Could not restore original keyboard layout", err)
        }
    }
}

KeyboardPlaybackStep(event, held, sendKey) {
    id := KeyboardIdentity(event.vk, event.sc)
    if event.type = "key_down" {
        token := KeyboardToken(event.vk, event.sc)
        held[id] := token
        sendKey("{Blind}{" token " down}")
    } else if held.Has(id) {
        sendKey("{Blind}{" held[id] " up}")
        held.Delete(id)
    }
}

ReleaseKeyboardKeys(held, sendKey) {
    ; Use a copy so successful releases are removed, failed releases remain
    ; available for retry on exit. Never release unrelated user-held keys.
    for id, token in held.Clone() {
        try {
            sendKey("{Blind}{" token " up}")
            held.Delete(id)
        } catch as err {
            LogAppError("playback.keyboard", "Could not release injected key", err)
        }
    }
}

ReleasePlaybackKeys(*) {
    global PlaybackHeldKeys
    ReleaseKeyboardKeys(PlaybackHeldKeys, SendEvent)
    return PlaybackHeldKeys.Count = 0
}


PlaybackPointInTarget(target) {
    if !IsObject(target)
        return true
    MouseGetPos(,, &under)
    return under = target.hwnd || (under && DllCall("User32\GetAncestor", "Ptr", under, "UInt", 2, "Ptr") = target.hwnd)
}

PlaybackScopeTarget(profileId, target) {
    return profileId = 1 ? "" : target
}

PlaybackShouldStop(target) {
    global StopRequested, PlaybackStopCause
    if !StopRequested && GuardAtForeground() {
        PlaybackStopCause := "typing_guard"
        StopRequested := true
    }
    if !StopRequested && !ProfileWindowActive(target) {
        PlaybackStopCause := "focus_lost"
        StopRequested := true
    }
    return StopRequested
}

StartMouseGuard() {
    global MouseGuardHook, MouseGuardCallback, MouseGuardActive
    if MouseGuardHook {
        MouseGuardActive := true
        return
    }
    MouseGuardCallback := CallbackCreate(MouseGuardProc, "Fast", 3)
    MouseGuardHook := DllCall("SetWindowsHookExW", "Int", 14, "Ptr", MouseGuardCallback,
        "Ptr", 0, "UInt", 0, "Ptr")
    if !MouseGuardHook {
        errCode := A_LastError
        CallbackFree(MouseGuardCallback)
        MouseGuardCallback := 0
        throw Error(UiText("Не удалось включить защиту мыши (код Windows ", "Could not enable mouse protection (Windows code ") errCode ").")
    }
    MouseGuardActive := true
}

MouseGuardProc(nCode, wParam, lParam) {
    global MouseGuardHook, MouseGuardActive
    ; MSLLHOOKSTRUCT.flags is at offset 12. Bit 0 = LLMHF_INJECTED.
    if (MouseGuardActive && nCode >= 0 && !(NumGet(lParam, 12, "UInt") & 1))
        return 1
    return DllCall("CallNextHookEx", "Ptr", MouseGuardHook, "Int", nCode,
        "UPtr", wParam, "Ptr", lParam, "Ptr")
}

ReleaseMouseGuard(*) {
    global MouseGuardHook, MouseGuardCallback, MouseGuardActive
    ; Fail-safe: even if Windows cannot remove the hook, it stops blocking input.
    MouseGuardActive := false
    if MouseGuardHook {
        try {
            if DllCall("UnhookWindowsHookEx", "Ptr", MouseGuardHook, "Int")
                MouseGuardHook := 0
        }
    }
    ; Do not free the callback while its hook could still be installed.
    if (!MouseGuardHook && MouseGuardCallback) {
        CallbackFree(MouseGuardCallback)
        MouseGuardCallback := 0
    }
}

StopPlayback(*) {
    global IsPlaying, StopRequested, PlaybackStopCause
    ; The stop control also cancels playback waiting for the physical mouse-button release.
    CancelPendingPlayback()
    if IsPlaying && !StopRequested {
        PlaybackStopCause := "manual_stop"
        StopRequested := true
    }
}

PhysicalMouseButtonHeld() {
    for button in ["LButton", "RButton", "MButton", "XButton1", "XButton2"] {
        if GetKeyState(button, "P")
            return true
    }
    return false
}

KeyboardTriggerHeld(key) {
    ; A keyboard macro must not inherit the physical launch chord.
    for modifier in ["Ctrl", "Alt", "Shift", "LWin", "RWin"] {
        if GetKeyState(modifier, "P")
            return true
    }
    base := RegExReplace(CanonicalMacroKey(key), "^[\^!+]+")
    if (base = "" || InStr(base, "wheel") || InStr(base, "button"))
        return false
    return GetKeyState(base, "P")
}

CancelPendingPlayback() {
    global PendingPlaybackId, PendingPlaybackDeadline, PendingPlaybackTarget, PendingPlaybackKeyboardKey
    PendingPlaybackKeyboardKey := ""
    PendingPlaybackTarget := ""
    PendingPlaybackId := 0
    PendingPlaybackDeadline := 0
    SetTimer(PlayPendingAfterRelease, 0)
}

QueuePlaybackAfterRelease(id, target := "", keyboardKey := "") {
    global PendingPlaybackId, PendingPlaybackDeadline, PendingPlaybackTarget, PendingPlaybackKeyboardKey
    PendingPlaybackKeyboardKey := keyboardKey
    PendingPlaybackTarget := target
    PendingPlaybackId := id
    PendingPlaybackDeadline := A_TickCount + 5000
    SetTimer(PlayPendingAfterRelease, 20)
}

PlayPendingAfterRelease(*) {
    global PendingPlaybackId, PendingPlaybackDeadline, PendingPlaybackTarget, PendingPlaybackKeyboardKey
    global IsRecording, IsPlaying, PickerOpen, MacrosPaused, EditorModalOpen
    id := PendingPlaybackId
    if !id {
        SetTimer(PlayPendingAfterRelease, 0)
        return
    }
    if GuardAtForeground() {
        CancelPendingPlayback()
        DiagnosticEvent("guard_cancel_pending", "at=release")
        return
    }
    if (IsRecording || IsPlaying || PickerOpen || EditorModalOpen || MacrosPaused || !ProfileWindowActive(PendingPlaybackTarget)) {
        CancelPendingPlayback()
        return
    }
    if (A_TickCount > PendingPlaybackDeadline) {
        CancelPendingPlayback()
        WebReport(UiText("Запуск отменён: клавиша или кнопка не отпущена.", "Start canceled: key or button was not released."), "warning")
        return
    }
    if PhysicalMouseButtonHeld() || (PendingPlaybackKeyboardKey != "" && KeyboardTriggerHeld(PendingPlaybackKeyboardKey))
        return
    target := PendingPlaybackTarget
    CancelPendingPlayback()
    ; Run outside the originating mouse-hotkey callback and only after release.
    PlayById(id, target)
}

