BeginNewRecording(key) {
    global WebGui
    global Draft, NextId, IsRecording, LastRecordedAt, StatusText, Macros
    global RecordingTargetId, RecordingAfterStep
    if (Macros.Length >= 1000)
        return WebReport(UiText("Достигнут предел 1000 макросов.", "The 1,000-macro limit was reached."), "warning")
    if !CheckKey(key)
        return
    candidate := {id: NextId, name: UiText("Действие ", "Macro ") NextId, key: key, repeat: 1, events: []}
    try {
        Hotkey(key, PlayById.Bind(candidate.id), "On")
    } catch as err {
        MsgBox(UiText("Не удалось назначить клавишу «", "Could not assign hotkey «") key "».`n" err.Message, "MouseMacro")
        return
    }
    NextId += 1
    Draft := candidate
    RecordingTargetId := 0
    RecordingAfterStep := 0
    LastRecordedAt := A_TickCount
    IsRecording := true

    StatusText := UiText("ИДЁТ ЗАПИСЬ: ", "RECORDING: ") candidate.name " [" key UiText("]. Нажимай мышью за пределами окна.", "]. Click outside the window.")
    ToolTip(UiText("Запись мыши: Ctrl+Alt+R — сохранить | Ctrl+Alt+Esc — отменить", "Mouse recording: Ctrl+Alt+R — save | Ctrl+Alt+Esc — cancel"), 16, 16)
    WinMinimize("ahk_id " WebGui.Hwnd)
}

AddStepsToSelected(*) {
    global WebGui
    global IsRecording, IsPlaying, PickerOpen, Draft, LastRecordedAt
    global RecordingTargetId, RecordingAfterStep, StatusText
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
    if (rows.Length > 1) {
        MsgBox(UiText("Для добавления действий выбери один шаг или сними выделение, чтобы добавить в конец.", "Select one step or clear the selection to append actions."), "MouseMacro")
        return
    }
    RecordingTargetId := macro.id
    RecordingAfterStep := rows.Length ? rows[1] : macro.events.Length
    Draft := {id: macro.id, name: macro.name, key: macro.key, events: []}
    LastRecordedAt := A_TickCount
    IsRecording := true

    insertHint := (RecordingAfterStep = macro.events.Length) ? UiText("в конец", "at the end") : UiText("после шага №", "after step #") RecordingAfterStep
    StatusText := UiText("ДОЗАПИСЬ «", "ADDING TO «") macro.name "» (" insertHint UiText("). Ctrl+Alt+R — сохранить.", "). Ctrl+Alt+R — save.")
    ToolTip(UiText("Добавление действий мыши: Ctrl+Alt+R — сохранить | Ctrl+Alt+Esc — отменить", "Adding mouse actions: Ctrl+Alt+R — save | Ctrl+Alt+Esc — cancel"), 16, 16)
    WinMinimize("ahk_id " WebGui.Hwnd)
}

RemainingRecordingSteps(targetId) {
    existing := targetId ? FindById(targetId) : ""
    return IsObject(existing) ? Max(0, 10000 - existing.events.Length) : 10000
}

RecordClick(button) {
    global WebGui
    global IsRecording, IsPlaying, Draft, LastRecordedAt, RecordingTargetId
    ; Prevent the save/cancel hotkeys from changing Draft during this click handler.
    Critical()
    if (!IsRecording || IsPlaying || !IsObject(Draft))
        return

    MouseGetPos(&x, &y, &windowId)
    if (windowId = WebGui.Hwnd)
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
    maxNewSteps := RemainingRecordingSteps(RecordingTargetId)
    if (Draft.events.Length >= maxNewSteps) {
        Critical("Off")
        FinishRecording()
    }
}

FinishRecording(*) {
    global WebGui
    global Draft, IsRecording, Macros, StatusText, SelectedId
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

        StatusText := targetId ? UiText("Новых действий мыши нет — макрос не изменился.", "No new mouse actions — macro unchanged.") : UiText("Запись пустая — действие не создано.", "Recording is empty — no macro was created.")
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

            WebGui.Show()
            MsgBox(UiText("Действие для дозаписи больше не найдено.", "The macro to append to was not found."), "MouseMacro")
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
        SetSelectedRow(insertAfter + 1)

    if wasSaved {
        if targetId
            StatusText := UiText("Добавлено ", "Added ") savedCount UiText(" шагов в «", " step(s) to «") FindById(savedId).name UiText("». Старые шаги сохранены.", "». Existing steps preserved.")
        else
            StatusText := UiText("Сохранено действие с ", "Saved macro with ") savedCount UiText(" шагами. Можно менять название, клавишу и паузы.", " step(s). You can edit its name, hotkey and delays.")
    } else {
        StatusText := UiText("Не удалось сохранить запись. Изменения отменены, проверь доступность MouseMacro.ini.", "Could not save recording. Changes reverted; check MouseMacro.ini access.")
    }
    WebGui.Show()
    return wasSaved
}

CancelRecording(*) {
    global WebGui
    global IsRecording, Draft, StatusText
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

    if wasAdding
        StatusText := UiText("Дозапись отменена — существующее действие не изменилось.", "Recording additional steps canceled — existing macro unchanged.")
    else
        StatusText := UiText("Запись отменена, сохранённые действия не изменились.", "Recording canceled; saved macros unchanged.")
}

