; Keyboard actions store both the logical VK and physical SC, not text.
KeyboardStepKind(kind) {
    return kind = "key_down" || kind = "key_up"
}

KeyboardCodesValid(vk, sc) {
    return IsInteger(vk) && IsInteger(sc) && vk >= 8 && vk <= 254
        && vk != 0xE7 && sc >= 0 && sc <= 0x1FF
}

KeyboardIdentity(vk, sc) {
    return sc ? "sc" sc : "vk" vk
}

KeyboardToken(vk, sc) {
    if !KeyboardCodesValid(vk, sc)
        throw ValueError("Invalid keyboard event codes")
    return sc ? Format("vk{:02X}sc{:03X}", vk, sc) : Format("vk{:02X}", vk)
}

KeyboardLabel(vk, sc) {
    token := KeyboardToken(vk, sc)
    name := vk = 0x0D && sc = 0x11C ? "NumpadEnter" : GetKeyName(token)
    return (name = "" ? token : name) " (" Format("VK {:02X}, SC {:03X}", vk, sc) ")"
}

IsRecordingControlModifier(vk) {
    global ServiceKeys
    key := ServiceKeys.record
    return (InStr(key, "^") && (vk = 0x11 || vk = 0xA2 || vk = 0xA3))
        || (InStr(key, "!") && (vk = 0x12 || vk = 0xA4 || vk = 0xA5))
        || (InStr(key, "+") && (vk = 0x10 || vk = 0xA0 || vk = 0xA1))
}

IsRecordingControlKey(vk, ctrl := unset, alt := false, shift := false, win := false) {
    global ServiceKeys
    ; ServiceKeys is replaced, not mutated, when settings change. Cache the
    ; two terminal VKs and masks; ordinary recording requires no modifier
    ; queries, regex parsing or per-event array allocation.
    static cached := "", recordVk := 0, cancelVk := 0, recordMask := 0, cancelMask := 0
    if !IsObject(cached) || cached != ServiceKeys {
        recordVk := GetKeyVK(RegExReplace(ServiceKeys.record, "^[\^!+]+"))
        cancelVk := GetKeyVK(RegExReplace(ServiceKeys.cancel, "^[\^!+]+"))
        recordMask := ServiceModifierMask(ServiceKeys.record)
        cancelMask := ServiceModifierMask(ServiceKeys.cancel)
        cached := ServiceKeys
    }
    if (vk != recordVk && vk != cancelVk)
        return false
    if !IsSet(ctrl) {
        ctrl := GetKeyState("Ctrl", "P"), alt := GetKeyState("Alt", "P"), shift := GetKeyState("Shift", "P")
        win := GetKeyState("LWin", "P") || GetKeyState("RWin", "P")
    }
    if win
        return false
    mask := (ctrl ? 1 : 0) | (alt ? 2 : 0) | (shift ? 4 : 0)
    return (vk = recordVk && mask = recordMask) || (vk = cancelVk && mask = cancelMask)
}

ServiceModifierMask(key) {
    return (InStr(key, "^") ? 1 : 0) | (InStr(key, "!") ? 2 : 0) | (InStr(key, "+") ? 4 : 0)
}

RecordingControlHint(targetId := 0) {
    return (targetId ? UiText("Добавление шагов: ", "Adding steps: ") : UiText("Запись: ", "Recording: "))
        . ServiceKeyText("record") UiText(" — сохранить | ", " — save | ") ServiceKeyText("cancel") UiText(" — отменить", " — cancel")
}

; Match physical down/up pairs. Repeated down events preserve auto-repeat.
CaptureKeyboardStep(held, vk, sc, down, delay) {
    if !KeyboardCodesValid(vk, sc)
        return ""
    id := KeyboardIdentity(vk, sc)
    if down {
        if !held.Has(id)
            held[id] := {vk: vk, sc: sc}
    } else if !held.Has(id) {
        return "" ; Ignore release of a key held before the recording began.
    }
    original := held[id]
    event := {type: down ? "key_down" : "key_up", vk: original.vk, sc: original.sc, delay: delay}
    if !down
        held.Delete(id)
    return event
}

; Called only when recording is deliberately started. No text buffer, no
; suppression of typing, and no keyboard recording while the manager is idle.
StartKeyboardRecording() {
    global RecordingInput, RecordingHeldKeys
    try {
        RecordingHeldKeys := Map()
        hook := InputHook("V L0 I101")
        hook.KeyOpt("{All}", "NI")
        hook.OnKeyDown := RecordKeyboard.Bind(true)
        hook.OnKeyUp := RecordKeyboard.Bind(false)
        RecordingInput := hook
        hook.Start()
        return true
    } catch as err {
        LogAppError("recording.keyboard", "Could not start keyboard capture", err)
        CancelRecording()
        WebReport(UiText("Не удалось начать запись клавиатуры.", "Could not start keyboard recording."), "error")
        return false
    }
}

StopKeyboardRecording(*) {
    global RecordingInput
    hook := RecordingInput
    RecordingInput := ""
    if IsObject(hook)
        try hook.Stop()
}

RecordingAcceptWindow(hwnd) {
    global WebGui, Draft, RecordingWindowTarget
    if !hwnd
        return false
    try {
        if (WinGetPID("ahk_id " hwnd) = ProcessExist() && !IsManagerWindow(hwnd))
            return false
        windowClass := WinGetClass("ahk_id " hwnd)
        if (windowClass = "Shell_TrayWnd" || windowClass = "Shell_SecondaryTrayWnd")
            return false
    } catch {
        return false
    }
    if Draft.profileId = 1
        return true
    profile := FindProfile(Draft.profileId)
    context := WindowContext(hwnd)
    if (!IsObject(profile) || !IsObject(context) || context.path != NormalizeProfileExe(profile.exePath))
        return false
    if !IsObject(RecordingWindowTarget)
        RecordingWindowTarget := context
    return ProfileTargetMatches(RecordingWindowTarget, context)
}

; Read the input thread of the focused control, rather than the AHK thread.
KeyboardLayoutContext(hwnd := 0) {
    if !hwnd
        hwnd := DllCall("User32\GetForegroundWindow", "Ptr")
    if !hwnd
        return ""
    pid := 0
    tid := DllCall("User32\GetWindowThreadProcessId", "Ptr", hwnd, "UInt*", &pid, "UInt")
    if !tid
        return ""
    info := Buffer(8 + 6 * A_PtrSize + 16, 0)
    NumPut("UInt", info.Size, info)
    if DllCall("User32\GetGUIThreadInfo", "UInt", tid, "Ptr", info, "Int") {
        focus := NumGet(info, 8 + A_PtrSize, "Ptr")
        if focus {
            focusPid := 0
            focusTid := DllCall("User32\GetWindowThreadProcessId", "Ptr", focus, "UInt*", &focusPid, "UInt")
            if focusTid {
                hwnd := focus, tid := focusTid, pid := focusPid
            }
        }
    }
    hkl := DllCall("User32\GetKeyboardLayout", "UInt", tid, "Ptr")
    return hkl ? {hwnd: hwnd, tid: tid, pid: pid, hkl: hkl} : ""
}

KeyboardLayoutId(hkl) {
    return hkl ? Format("{:08X}", hkl & 0xFFFFFFFF) : ""
}

KeyboardStepLayout(event) {
    return HasProp(event, "layout") ? event.layout : ""
}

MacroUsesLayout(macro) {
    return HasProp(macro, "useLayout") ? macro.useLayout : 0
}

; Match an already available exact input locale identifier; never silently
; substitute a different layout or install one on the user's behalf.
FindKeyboardLayout(id) {
    count := DllCall("User32\GetKeyboardLayoutList", "Int", 0, "Ptr", 0, "Int")
    if count <= 0
        return 0
    list := Buffer(count * A_PtrSize, 0)
    actual := DllCall("User32\GetKeyboardLayoutList", "Int", count, "Ptr", list, "Int")
    Loop actual {
        hkl := NumGet(list, (A_Index - 1) * A_PtrSize, "Ptr")
        if KeyboardLayoutId(hkl) = id
            return hkl
    }
    return 0
}

RecordKeyboard(down, hook, vk, sc) {
    global RecordingInput, RecordingHeldKeys, IsRecording, Draft, LastRecordedAt, RecordingTargetId
    Critical()
    if !IsRecording || !IsObject(RecordingInput) || hook != RecordingInput || !IsObject(Draft)
        return
    if !KeyboardCodesValid(vk, sc)
        return
    id := KeyboardIdentity(vk, sc)
    ; The stop shortcut is inactive while recording, so F9 (and any other
    ; ordinary application key) can be recorded. Exclude only the active
    ; record/save and cancel chords; their final modifiers are handled below.
    if down && IsRecordingControlKey(vk)
        return
    hwnd := DllCall("User32\GetForegroundWindow", "Ptr")
    if down && !RecordingAcceptWindow(hwnd)
        return
    if !down && !RecordingHeldKeys.Has(id)
        return
    now := A_TickCount
    event := CaptureKeyboardStep(RecordingHeldKeys, vk, sc, down, RecordingStepDelay(Draft.events, now, LastRecordedAt, RecordingTargetId))
    if !IsObject(event)
        return
    context := KeyboardLayoutContext(hwnd)
    if IsObject(context)
        event.layout := KeyboardLayoutId(context.hkl)
    Draft.events.Push(event)
    LastRecordedAt := now
    if Draft.events.Length >= RemainingRecordingSteps(RecordingTargetId) {
        Critical("Off")
        FinishRecording()
    }
}

; Remove only the final unpaired presses belonging to the configured save shortcut. Keep any
; earlier modifier use (e.g. Ctrl+C), and close keys still held at the end.
FinalizeKeyboardEvents(events, limit, tailDelay, fromShortcut := false) {
    if fromShortcut {
        while events.Length {
            event := events[-1]
            if StepKind(event) != "key_down" || !IsRecordingControlModifier(event.vk)
                break
            tailDelay += event.delay
            events.Pop()
        }
    }
    held := Map()
    for event in events {
        kind := StepKind(event)
        if !KeyboardStepKind(kind)
            continue
        id := KeyboardIdentity(event.vk, event.sc)
        if kind = "key_down"
            held[id] := event
        else if held.Has(id)
            held.Delete(id)
    }
    ; If the maximum step count was reached, playback still releases any
    ; remaining injected keys in its finally block.
    for id, event in held {
        if events.Length >= limit
            break
        release := event.Clone()
        release.type := "key_up"
        release.delay := Max(0, tailDelay)
        events.Push(release)
        tailDelay := 0
    }
}

; Keep the recording hint fixed to the primary monitor's lower-left work area.
; Screen coordinates avoid moving the hint when the active window changes.
ShowRecordingHint(message) {
    CoordMode("ToolTip", "Screen")
    MonitorGetWorkArea(MonitorGetPrimary(), &left, &top, &right, &bottom)
    scale := A_ScreenDPI / 96
    return ToolTip(message, left + Round(16 * scale), Max(top, bottom - Round(80 * scale)))
}

BeginNewRecording(key, profileId := 0) {
    global WebGui
    global Draft, NextId, IsRecording, LastRecordedAt, Macros
    global RecordingTargetId, RecordingAfterStep, SelectedProfileId, RecordingWindowTarget, RecordingSourceHwnd
    if (Macros.Length >= 1000)
        return WebReport(UiText("Достигнут предел 1000 макросов.", "The 1,000-macro limit was reached."), "warning")
    profileId := profileId ? profileId : SelectedProfileId
    if !IsObject(FindProfile(profileId)) || !CheckKey(key, 0, profileId)
        return
    CancelPendingPlayback()
    RecordingWindowTarget := ""
    candidate := {id: NextId, profileId: profileId, enabled: true, name: UiText("Макрос ", "Macro ") NextId, key: key, repeat: 1, events: []}
    NextId += 1
    Draft := candidate
    RecordingTargetId := 0
    RecordingAfterStep := 0
    LastRecordedAt := A_TickCount
    IsRecording := true
    DiagnosticEvent("record_start", "mode=new")

    ShowRecordingHint(RecordingControlHint())
    keepEditor := RecordingKeepsEditor(profileId, RecordingSourceHwnd)
    RecordingSourceHwnd := 0
    if !keepEditor
        HideToTray()
    StartKeyboardRecording()
}

AddStepsToSelected(*) {
    global WebGui
    global IsRecording, IsPlaying, PickerOpen, Draft, LastRecordedAt
    global RecordingTargetId, RecordingAfterStep, RecordingWindowTarget
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return

    if (macro.events.Length >= 10000) {
        WebReport(UiText("Достигнут предел 10000 шагов.", "The 10,000-step limit was reached."), "warning")
        return
    }

    ; No change is made to the saved macro until recording is completed.
    rows := SelectedStepRows()
    if (rows.Length > 1 && (rows.Length != 2 || rows[2] != rows[1] + 1 || !KeyboardTapAt(macro.events, rows[1]))) {
        MsgBox(UiText("Для добавления действий выбери один шаг или сними выделение, чтобы добавить в конец.", "Select one step or clear the selection to append actions."), "MouseMacro")
        return
    }
    CancelPendingPlayback()
    RecordingWindowTarget := ""
    RecordingTargetId := macro.id
    RecordingAfterStep := rows.Length ? rows[rows.Length] : macro.events.Length
    Draft := {id: macro.id, profileId: macro.profileId, name: macro.name, key: macro.key, events: []}
    LastRecordedAt := A_TickCount
    IsRecording := true
    DiagnosticEvent("record_start", "mode=append")

    ShowRecordingHint(RecordingControlHint(RecordingTargetId))
    if !RecordingKeepsEditor(macro.profileId)
        HideToTray()
    StartKeyboardRecording()
}

RecordingStepDelay(events, now, previous, targetId) {
    return !targetId && events.Length = 0 ? 0 : Max(0, now - previous)
}

RecordingKeepsEditor(profileId, originHwnd := 0) {
    global WebGui
    if profileId = 1
        return IsManagerWindow(originHwnd)
    if !IsObject(WebGui)
        return false
    profile := FindProfile(profileId), context := WindowContext(WebGui.Hwnd)
    return IsObject(profile) && IsObject(context) && context.path = NormalizeProfileExe(profile.exePath)
}

RemainingRecordingSteps(targetId) {
    existing := targetId ? FindById(targetId) : ""
    return IsObject(existing) ? Max(0, 10000 - existing.events.Length) : 10000
}

RecordClick(button) {
    global WebGui
    global IsRecording, IsPlaying, Draft, LastRecordedAt, RecordingTargetId, RecordingWindowTarget
    ; Prevent the save/cancel hotkeys from changing Draft during this click handler.
    Critical()
    if (!IsRecording || IsPlaying || !IsObject(Draft))
        return

    MouseGetPos(&x, &y, &windowId)
    if !RecordingAcceptWindow(windowId)
        return
    now := A_TickCount
    delay := RecordingStepDelay(Draft.events, now, LastRecordedAt, RecordingTargetId)
    if (button = "WheelUp" || button = "WheelDown")
        Draft.events.Push({type: "wheel", delay: delay, button: button, x: x, y: y})
    else
        Draft.events.Push({delay: delay, button: button, x: x, y: y})
    LastRecordedAt := now
    maxNewSteps := RemainingRecordingSteps(RecordingTargetId)
    if (Draft.events.Length >= maxNewSteps) {
        Critical("Off")
        FinishRecording()
    }
}

; One linear pass instead of shifting the original tail for every inserted step.
MergeRecordedSteps(existing, added, insertIndex) {
    result := []
    result.Capacity := existing.Length + added.Length
    for index, event in existing {
        if index = insertIndex {
            for newEvent in added
                result.Push(newEvent)
        }
        result.Push(event)
    }
    if insertIndex = existing.Length + 1 {
        for newEvent in added
            result.Push(newEvent)
    }
    return result
}

FinishRecording(fromShortcut := false, *) {
    global WebGui
    global Draft, IsRecording, Macros, SelectedId, LastRecordedAt, RecordingHeldKeys
    global RecordingTargetId, RecordingAfterStep
    if !IsRecording
        return

    targetId := RecordingTargetId
    insertAfter := RecordingAfterStep
    IsRecording := false
    StopKeyboardRecording()
    FinalizeKeyboardEvents(Draft.events, RemainingRecordingSteps(targetId), Max(0, A_TickCount - LastRecordedAt), fromShortcut)
    RecordingHeldKeys := Map()
    ToolTip()
    if (Draft.events.Length = 0) {
        DiagnosticEvent("record_end", "outcome=empty")
        Draft := ""
        RecordingTargetId := 0
        RecordingAfterStep := 0

        ShowWindow()
        WebReport(targetId ? UiText("Макрос не изменён. Новых шагов нет.", "Macro unchanged. No new steps.") : UiText("Нет записанных шагов.", "No steps recorded."), "info")
        return true
    }

    savedId := Draft.id
    savedCount := Draft.events.Length
    before := ""
    if targetId {
        macro := FindById(targetId)
        if !IsObject(macro) {
            DiagnosticEvent("record_end", "outcome=target_missing")
            Draft := ""
            RecordingTargetId := 0
            RecordingAfterStep := 0

            ShowWindow()
            MsgBox(UiText("Макрос не найден.", "Macro not found."), "MouseMacro")
            return false
        }
        ; Insert added clicks after the step selected when recording began.
        ; Original steps, hotkey and any custom delays remain unchanged.
        before := CloneMacroSteps(macro.events)
        insertIndex := Min(insertAfter, macro.events.Length) + 1
        macro.events := MergeRecordedSteps(macro.events, Draft.events, insertIndex)
    } else {
        Macros.Push(Draft)
    }

    Draft := ""
    RecordingTargetId := 0
    RecordingAfterStep := 0
    SelectedId := savedId
    wasSaved := targetId ? CommitStepChange(FindById(targetId), before) : TrySaveAll()
    if (!wasSaved && !targetId) {
        ; The unsaved newly created hotkey must not stay registered.
        for index, entry in Macros {
            if (entry.id = savedId) {
                Macros.RemoveAt(index)
                break
            }
        }
    }
    RefreshList(wasSaved ? savedId : (targetId ? savedId : 0))
    if (targetId && insertAfter + 1 <= FindById(savedId).events.Length)
        SetSelectedRow(insertAfter + 1)

    DiagnosticEvent("record_end", "outcome=" (wasSaved ? "saved" : "save_failed") " | steps=" savedCount)
    ShowWindow()
    if wasSaved
        WebReport(targetId ? UiText("Шаги добавлены.", "Steps added.") : UiText("Макрос сохранён.", "Macro saved."), "success")
    else
        WebReport(UiText("Не удалось сохранить запись. Изменения отменены. Проверь доступ к MouseMacro.profiles.ini.", "Could not save recording. Changes reverted. Check access to MouseMacro.profiles.ini."), "error")
    return wasSaved
}

CancelRecording(*) {
    global WebGui
    global IsRecording, Draft, RecordingHeldKeys
    global RecordingTargetId, RecordingAfterStep
    if !IsRecording
        return
    wasAdding := RecordingTargetId != 0
    DiagnosticEvent("record_end", "outcome=canceled | steps=" Draft.events.Length)
    IsRecording := false
    StopKeyboardRecording()
    RecordingHeldKeys := Map()
    ToolTip()
    Draft := ""
    RecordingTargetId := 0
    RecordingAfterStep := 0
    ShowWindow()

    WebReport(wasAdding ? UiText("Запись отменена. Макрос не изменён.", "Recording canceled. Macro unchanged.") : UiText("Запись отменена.", "Recording canceled."), "info")
}

