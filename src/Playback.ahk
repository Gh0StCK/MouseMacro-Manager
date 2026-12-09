PlayById(id, target := "") {
    global IsRecording, IsPlaying, StopRequested, PickerOpen, StatusText, CursorRestoreDelayMs, PlaybackProgress, MacrosPaused, ProfileMutationInProgress, AppUpdatePending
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
    } else if (IsObject(target) && !ProfileTargetMatches(target, ActiveWindowContext())) {
        return
    }

    ; Preserve legacy INI data, but never execute any part of an obsolete macro.
    for event in macro.events {
        kind := StepKind(event)
        if (kind != "click" && kind != "wheel") {
            WebReport(UiText("Макрос содержит устаревшие шаги. Удали их перед запуском.", "Macro contains obsolete steps. Remove them before playback."), "warning")
            return
        }
    }

    ; A mouse-bound hotkey fires on button-down. Wait asynchronously for
    ; its release before enabling the physical mouse-blocking guard.
    if PhysicalMouseButtonHeld() {
        QueuePlaybackAfterRelease(id, target)
        return
    }

    if !ProfileWindowActive(target)
        return
    if (macro.profileId = 1)
        target := ""
    MouseGetPos(&startX, &startY)
    IsPlaying := true
    StopRequested := false

    repeatCount := HasProp(macro, "repeat") ? macro.repeat : 1
    StatusText := UiText("Выполняется: ", "Playing: ") macro.name UiText(" — повторов: ", " — repeats: ") repeatCount UiText("; F9 для остановки.", "; F9 to stop.")
    ; Telemetry is sampled by the existing UI timer.
    PlaybackProgress := {name: macro.name, step: 1, steps: macro.events.Length, repeat: 1, repeats: repeatCount}
    wasStopped := false
    errorText := ""
    stopReason := ""
    heldButton := ""

    try {
        ; Block physical mouse input during playback, while allowing injected
        ; macro events and keyboard shortcuts (including emergency F9).
        StartMouseGuard()
        Loop repeatCount {
            PlaybackProgress.repeat := A_Index
            targetTick := A_TickCount
            for index, event in macro.events {
                PlaybackProgress.step := index
                targetTick += event.delay
                while (!PlaybackShouldStop(target) && A_TickCount < targetTick)
                    Sleep(Min(10, targetTick - A_TickCount))
                if PlaybackShouldStop(target) {
                    wasStopped := true
                    break
                }
                kind := StepKind(event)
                if (kind = "wheel") {
                    ; Replay one physical wheel notch at the recorded pointer position.
                    ; The next event keeps its own recorded delay.
                    MouseMove(event.x, event.y, 0)
                    if PlaybackShouldStop(target) || !PlaybackPointInTarget(target) {
                        stopReason := UiText("Действие отменено: указатель вне целевого окна.", "Action canceled: pointer outside the target window.")
                        wasStopped := true
                        break
                    }
                    SendEvent("{" event.button "}")
                    continue
                }
                clickX := event.x
                clickY := event.y
                clickButton := event.button
                MouseMove(clickX, clickY, 0)
                if PlaybackShouldStop(target) || !PlaybackPointInTarget(target) {
                    stopReason := UiText("Действие отменено: указатель вне целевого окна.", "Action canceled: pointer outside the target window.")
                    wasStopped := true
                    break
                }
                heldButton := clickButton
                SendEvent("{" heldButton " down}")
                Sleep(50)
                SendEvent("{" heldButton " up}")
                heldButton := ""
            }
            if (wasStopped || PlaybackShouldStop(target))
                break
        }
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
        if (heldButton != "")
            try SendEvent("{" heldButton " up}")
        try MouseMove(startX, startY, 0)
        ReleaseMouseGuard()
        wasStopped := wasStopped || StopRequested
        IsPlaying := false
        PlaybackProgress := ""
        StopRequested := false

        if (errorText != "")
            StatusText := UiText("Ошибка воспроизведения: ", "Playback error: ") errorText
        else if !ProfileWindowActive(target)
            StatusText := UiText("Воспроизведение остановлено: целевое окно потеряло фокус.", "Playback stopped: target window lost focus.")
        else if (stopReason != "")
            StatusText := stopReason
        else
            StatusText := wasStopped ? UiText("Воспроизведение остановлено.", "Playback stopped.") : UiText("Воспроизведение завершено: ", "Playback completed: ") macro.name
    }
    if (errorText != "")
        MsgBox(UiText("Воспроизведение прервано:`n", "Playback interrupted:`n") errorText, "MouseMacro", "Icon!")
}

PlaybackPointInTarget(target) {
    if !IsObject(target)
        return true
    MouseGetPos(,, &under)
    return under = target.hwnd || (under && DllCall("User32\GetAncestor", "Ptr", under, "UInt", 2, "Ptr") = target.hwnd)
}

PlaybackShouldStop(target) {
    global StopRequested
    if !ProfileWindowActive(target)
        StopRequested := true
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
    global IsPlaying, StopRequested
    ; F9 also cancels playback waiting for the physical mouse-button release.
    CancelPendingPlayback()
    if IsPlaying
        StopRequested := true
}

PhysicalMouseButtonHeld() {
    for button in ["LButton", "RButton", "MButton", "XButton1", "XButton2"] {
        if GetKeyState(button, "P")
            return true
    }
    return false
}

CancelPendingPlayback() {
    global PendingPlaybackId, PendingPlaybackDeadline, PendingPlaybackTarget
    PendingPlaybackTarget := ""
    PendingPlaybackId := 0
    PendingPlaybackDeadline := 0
    SetTimer(PlayPendingAfterRelease, 0)
}

QueuePlaybackAfterRelease(id, target := "") {
    global PendingPlaybackId, PendingPlaybackDeadline, PendingPlaybackTarget, StatusText
    PendingPlaybackTarget := target
    PendingPlaybackId := id
    PendingPlaybackDeadline := A_TickCount + 5000
    StatusText := UiText("Отпусти кнопку мыши для запуска макроса. F9 — отмена.", "Release the mouse button to start the macro. F9 — cancel.")
    SetTimer(PlayPendingAfterRelease, 20)
}

PlayPendingAfterRelease(*) {
    global PendingPlaybackId, PendingPlaybackDeadline, PendingPlaybackTarget
    global IsRecording, IsPlaying, PickerOpen, StatusText, MacrosPaused, EditorModalOpen
    id := PendingPlaybackId
    if !id {
        SetTimer(PlayPendingAfterRelease, 0)
        return
    }
    if (IsRecording || IsPlaying || PickerOpen || EditorModalOpen || MacrosPaused || !ProfileWindowActive(PendingPlaybackTarget)) {
        CancelPendingPlayback()
        return
    }
    if (A_TickCount > PendingPlaybackDeadline) {
        CancelPendingPlayback()
        StatusText := UiText("Запуск отменён: кнопка мыши не была отпущена.", "Start canceled: mouse button was not released.")
        return
    }
    if PhysicalMouseButtonHeld()
        return
    target := PendingPlaybackTarget
    CancelPendingPlayback()
    ; Run outside the originating mouse-hotkey callback and only after release.
    PlayById(id, target)
}

