BeginNewRecording(key) {
    global WebGui
    global Draft, NextId, IsRecording, LastRecordedAt, StatusText
    global RecordingTargetId, RecordingAfterStep
    global MainGui, PickerOpen
    if !CheckKey(key)
        return
    candidate := {id: NextId, name: "Действие " NextId, key: key, repeat: 1, events: []}
    try {
        Hotkey(key, PlayById.Bind(candidate.id), "On")
    } catch as err {
        MsgBox("Не удалось назначить клавишу «" key "».`n" err.Message, "MouseMacro")
        return
    }
    NextId += 1
    Draft := candidate
    RecordingTargetId := 0
    RecordingAfterStep := 0
    LastRecordedAt := A_TickCount
    IsRecording := true
    UpdateButtons()
    StatusText.Text := "ИДЁТ ЗАПИСЬ: " candidate.name " [" key "]. Нажимай мышью за пределами окна."
    ToolTip("Запись мыши: Ctrl+Alt+R — сохранить | Ctrl+Alt+Esc — отменить", 16, 16)
    WinMinimize("ahk_id " WebGui.Hwnd)
}

AddStepsToSelected(*) {
    global WebGui
    global IsRecording, IsPlaying, PickerOpen, Draft, LastRecordedAt
    global RecordingTargetId, RecordingAfterStep, StatusText, MainGui, StepLV
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return

    ; No change is made to the saved macro until recording is completed.
    selectedRow := StepLV.GetNext()
    if (selectedRow && StepLV.GetNext(selectedRow)) {
        MsgBox("Для добавления действий выбери один шаг или сними выделение, чтобы добавить в конец.", "MouseMacro")
        return
    }
    RecordingTargetId := macro.id
    RecordingAfterStep := selectedRow ? selectedRow : macro.events.Length
    Draft := {id: macro.id, name: macro.name, key: macro.key, events: []}
    LastRecordedAt := A_TickCount
    IsRecording := true
    UpdateButtons()
    insertHint := (RecordingAfterStep = macro.events.Length) ? "в конец" : "после шага №" RecordingAfterStep
    StatusText.Text := "ДОЗАПИСЬ «" macro.name "» (" insertHint "). Ctrl+Alt+R — сохранить."
    ToolTip("Добавление действий мыши: Ctrl+Alt+R — сохранить | Ctrl+Alt+Esc — отменить", 16, 16)
    WinMinimize("ahk_id " WebGui.Hwnd)
}

RecordClick(button) {
    global WebGui
    global IsRecording, IsPlaying, Draft, LastRecordedAt, MainGui
    ; Prevent the save/cancel hotkeys from changing Draft during this click handler.
    Critical()
    if (!IsRecording || IsPlaying || !IsObject(Draft))
        return
    ; Repair a missing event list rather than crashing on Draft.events.Push().
    if !HasProp(Draft, "events")
        Draft.events := []

    MouseGetPos(&x, &y, &windowId)
    if (windowId = MainGui.Hwnd || windowId = WebGui.Hwnd)
        return
    ; Restoring the minimized manager from the Windows taskbar is not a macro step.
    if windowId {
        try {
            windowClass := WinGetClass("ahk_id " windowId)
            if (windowClass = "Shell_TrayWnd" || windowClass = "Shell_SecondaryTrayWnd")
                return
        }
    }

    now := A_TickCount
    delay := Max(0, now - LastRecordedAt)
    if (button = "WheelUp" || button = "WheelDown")
        Draft.events.Push({type: "wheel", delay: delay, button: button, x: x, y: y})
    else
        Draft.events.Push({delay: delay, button: button, x: x, y: y})
    LastRecordedAt := now
    if (Draft.events.Length >= 10000) {
        Critical("Off")
        FinishRecording()
    }
}

FinishRecording(*) {
    global WebGui
    global Draft, IsRecording, Macros, MainGui, StatusText, SelectedId, StepLV
    global RecordingTargetId, RecordingAfterStep
    if !IsRecording
        return

    targetId := RecordingTargetId
    insertAfter := RecordingAfterStep
    IsRecording := false
    ToolTip()
    WinRestore("ahk_id " WebGui.Hwnd)
    if (Draft.events.Length = 0) {
        if (targetId = 0)
            try Hotkey(Draft.key, "Off")
        Draft := ""
        RecordingTargetId := 0
        RecordingAfterStep := 0
        UpdateButtons()
        StatusText.Text := targetId ? "Новых действий мыши нет — макрос не изменился." : "Запись пустая — действие не создано."
        WebGui.Show()
        return true
    }

    savedId := Draft.id
    savedCount := Draft.events.Length
    before := ""
    if targetId {
        macro := FindById(targetId)
        if !IsObject(macro) {
            Draft := ""
            RecordingTargetId := 0
            RecordingAfterStep := 0
            UpdateButtons()
            WebGui.Show()
            MsgBox("Действие для дозаписи больше не найдено.", "MouseMacro")
            return false
        }
        ; Insert added clicks after the step selected when recording began.
        ; Original steps, hotkey and any custom delays remain unchanged.
        before := CloneMacroSteps(macro.events)
        insertIndex := Min(insertAfter, macro.events.Length) + 1
        for event in Draft.events {
            macro.events.InsertAt(insertIndex, event)
            insertIndex += 1
        }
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
                try Hotkey(entry.key, "Off")
                Macros.RemoveAt(index)
                break
            }
        }
    }
    RefreshList(wasSaved ? savedId : (targetId ? savedId : 0))
    if (targetId && insertAfter + 1 <= FindById(savedId).events.Length)
        StepLV.Modify(insertAfter + 1, "Select Focus Vis")
    UpdateButtons()
    if wasSaved {
        if targetId
            StatusText.Text := "Добавлено " savedCount " шагов в «" FindById(savedId).name "». Старые шаги сохранены."
        else
            StatusText.Text := "Сохранено действие с " savedCount " шагами. Можно менять название, клавишу и паузы."
    } else {
        StatusText.Text := "Не удалось сохранить запись. Изменения отменены, проверь доступность MouseMacro.ini."
    }
    WebGui.Show()
    return wasSaved
}

CancelRecording(*) {
    global WebGui
    global IsRecording, Draft, MainGui, StatusText
    global RecordingTargetId, RecordingAfterStep
    if !IsRecording
        return
    wasAdding := RecordingTargetId != 0
    IsRecording := false
    ToolTip()
    if !wasAdding
        try Hotkey(Draft.key, "Off")
    Draft := ""
    RecordingTargetId := 0
    RecordingAfterStep := 0
    WinRestore("ahk_id " WebGui.Hwnd)
    WebGui.Show()
    UpdateButtons()
    if wasAdding
        StatusText.Text := "Дозапись отменена — существующее действие не изменилось."
    else
        StatusText.Text := "Запись отменена, сохранённые действия не изменились."
}

