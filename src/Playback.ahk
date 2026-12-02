PlayById(id, *) {
    global IsRecording, IsPlaying, StopRequested, PickerOpen, StatusText, CursorRestoreDelayMs
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := FindById(id)
    if (!IsObject(macro) || macro.events.Length = 0)
        return

    ; Older INI files may contain image-click actions. Keep them in the file for
    ; non-destructive migration, but never execute an unsupported click action.
    for event in macro.events {
        if (StepKind(event) = "image_click") {
            MsgBox(UiText("Этот макрос содержит устаревший шаг «Клик по изображению».`n", "This macro contains an obsolete Image click step.`n") 
                . UiText("Функция удалена: удали этот шаг и замени обычным кликом. `n", "This feature was removed. Delete the step and replace it with a normal click. `n") 
                . UiText("Исходные данные сохранены в MouseMacro.ini.", "Original data is preserved in MouseMacro.ini."), "MouseMacro", "Icon!")
            return
        }
    }

    ; Validate image file references before blocking physical mouse input.
    for event in macro.events {
        if ((StepKind(event) = "image_click" || StepKind(event) = "wait_image") && !FileExist(ResolveTemplatePath(event.image))) {
            MsgBox(UiText("Не найден файл образца:`n", "Template file not found:`n") event.image UiText("`n`nПроверь папку MouseMacro_Images.", "`n`nCheck the MouseMacro_Images folder."), "MouseMacro", "Icon!")
            return
        }
    }

    ; A mouse-bound hotkey fires on button-down. Wait asynchronously for
    ; its release before enabling the physical mouse-blocking guard.
    if PhysicalMouseButtonHeld() {
        QueuePlaybackAfterRelease(id)
        return
    }

    MouseGetPos(&startX, &startY)
    IsPlaying := true
    StopRequested := false
    UpdateButtons()
    repeatCount := HasProp(macro, "repeat") ? macro.repeat : 1
    StatusText.Text := UiText("Выполняется: ", "Playing: ") macro.name UiText(" — повторов: ", " — repeats: ") repeatCount UiText("; F9 для остановки.", "; F9 to stop.")
    targetTick := A_TickCount
    wasStopped := false
    errorText := ""
    stopReason := ""
    heldButton := ""
    imageSizes := Map()

    try {
        ; Block physical mouse input during playback, while allowing injected
        ; macro events and keyboard shortcuts (including emergency F9).
        StartMouseGuard()
        Loop repeatCount {
            targetTick := A_TickCount
            for event in macro.events {
                targetTick += event.delay
                while (!StopRequested && A_TickCount < targetTick)
                    Sleep(Min(10, targetTick - A_TickCount))
                if StopRequested {
                    wasStopped := true
                    break
                }
                kind := StepKind(event)
                if (kind = "wheel") {
                    ; Replay one physical wheel notch at the recorded pointer position.
                    ; The next event keeps its own recorded delay.
                    MouseMove(event.x, event.y, 0)
                    SendEvent("{" event.button "}")
                    continue
                }
                if (kind = "click") {
                    clickX := event.x
                    clickY := event.y
                    clickButton := event.button
                } else {
                    found := FindImageWithTimeout(event, &foundX, &foundY)
                    if StopRequested {
                        wasStopped := true
                        break
                    }
                    if !found {
                        if (kind = "wait_image") {
                            stopReason := UiText("Изображение не появилось за ", "Image did not appear within ") event.timeout UiText(" мс: ", " ms: ") event.image
                            wasStopped := true
                            break
                        }
                        ; Conditional click: no match means no click, not a blind click.
                        targetTick := A_TickCount
                        continue
                    }
                    if (kind = "wait_image") {
                        targetTick := A_TickCount
                        continue
                    }
                    imagePath := ResolveTemplatePath(event.image)
                    if !imageSizes.Has(imagePath)
                        imageSizes[imagePath] := GetTemplateSize(imagePath)
                    size := imageSizes[imagePath]
                    clickX := foundX + Floor(size.w / 2)
                    clickY := foundY + Floor(size.h / 2)
                    clickButton := event.button
                }
                MouseMove(clickX, clickY, 0)
                heldButton := clickButton
                SendEvent("{" heldButton " down}")
                Sleep(50)
                SendEvent("{" heldButton " up}")
                heldButton := ""
                if (kind != "click")
                    targetTick := A_TickCount
            }
            if (wasStopped || StopRequested)
                break
        }
        ; Allow the last mouse-up to reach the target before restoring position.
        if (!wasStopped && !StopRequested) {
            endTick := A_TickCount + CursorRestoreDelayMs
            while (!StopRequested && A_TickCount < endTick)
                Sleep(Min(10, endTick - A_TickCount))
            if StopRequested
                wasStopped := true
        }
    } catch as err {
        errorText := err.Message
    } finally {
        if (heldButton != "")
            try SendEvent("{" heldButton " up}")
        try MouseMove(startX, startY, 0)
        ReleaseMouseGuard()
        IsPlaying := false
        StopRequested := false
        UpdateButtons()
        if (errorText != "")
            StatusText.Text := UiText("Ошибка воспроизведения: ", "Playback error: ") errorText
        else if (stopReason != "")
            StatusText.Text := stopReason
        else
            StatusText.Text := wasStopped ? UiText("Воспроизведение остановлено.", "Playback stopped.") : UiText("Воспроизведение завершено: ", "Playback completed: ") macro.name
    }
    if (errorText != "")
        MsgBox(UiText("Воспроизведение прервано:`n", "Playback interrupted:`n") errorText, "MouseMacro", "Icon!")
}

FindImageWithTimeout(event, &foundX, &foundY) {
    global StopRequested
    path := ResolveTemplatePath(event.image)
    if !FileExist(path)
        throw Error(UiText("Отсутствует образец изображения: ", "Image template missing: ") path)
    left := SysGet(76)   ; SM_XVIRTUALSCREEN (may be negative)
    top := SysGet(77)    ; SM_YVIRTUALSCREEN
    width := SysGet(78)  ; SM_CXVIRTUALSCREEN
    height := SysGet(79) ; SM_CYVIRTUALSCREEN
    if (width < 1 || height < 1)
        throw Error(UiText("Не удалось определить размеры рабочего стола.", "Could not determine desktop dimensions."))
    imageSize := GetTemplateSize(path)
    if (imageSize.w > width || imageSize.h > height)
        return false
    options := "*" event.variation " " path
    deadline := A_TickCount + event.timeout
    Loop {
        if StopRequested
            return false
        if ImageSearch(&foundX, &foundY, left, top, left + width - 1, top + height - 1, options)
            return true
        if (event.timeout = 0 || A_TickCount >= deadline)
            return false
        Sleep(Min(100, Max(1, deadline - A_TickCount)))
    }
}

; WH_MOUSE_LL: suppress physical mouse events, but let our SendEvent/MouseMove through.
; Unlike BlockInput On, it leaves keyboard input (including emergency F9) available.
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
    global PendingPlaybackId, PendingPlaybackDeadline
    PendingPlaybackId := 0
    PendingPlaybackDeadline := 0
    SetTimer(PlayPendingAfterRelease, 0)
}

QueuePlaybackAfterRelease(id) {
    global PendingPlaybackId, PendingPlaybackDeadline, StatusText
    PendingPlaybackId := id
    PendingPlaybackDeadline := A_TickCount + 5000
    StatusText.Text := UiText("Отпусти кнопку мыши для запуска макроса. F9 — отмена.", "Release the mouse button to start the macro. F9 — cancel.")
    SetTimer(PlayPendingAfterRelease, 20)
}

PlayPendingAfterRelease(*) {
    global PendingPlaybackId, PendingPlaybackDeadline
    global IsRecording, IsPlaying, PickerOpen, StatusText
    id := PendingPlaybackId
    if !id {
        SetTimer(PlayPendingAfterRelease, 0)
        return
    }
    if (IsRecording || IsPlaying || PickerOpen) {
        CancelPendingPlayback()
        return
    }
    if (A_TickCount > PendingPlaybackDeadline) {
        CancelPendingPlayback()
        StatusText.Text := UiText("Запуск отменён: кнопка мыши не была отпущена.", "Start canceled: mouse button was not released.")
        return
    }
    if PhysicalMouseButtonHeld()
        return
    CancelPendingPlayback()
    ; Run outside the originating mouse-hotkey callback and only after release.
    PlayById(id)
}

