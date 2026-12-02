; Editor state is independent of native Windows controls.
RefreshList(preferredId := 0) {
    global Macros, SelectedId
    if (preferredId && IsObject(FindById(preferredId)))
        SelectedId := preferredId
    else if !IsObject(FindById(SelectedId))
        SelectedId := Macros.Length ? Macros[1].id : 0
    RefreshSteps()
}

RefreshSteps() {
    global SelectedRows
    SelectedRows := []
    InvalidateWebData()
}

SelectedStepRows() {
    global SelectedRows
    return SelectedRows.Clone()
}

SetSelectedRows(rows) {
    global SelectedRows
    macro := GetSelected()
    count := IsObject(macro) ? macro.events.Length : 0
    valid := Map()
    for row in rows {
        if (row >= 1 && row <= count)
            valid[row] := true
    }
    ; Match previous ListView semantics: unique ascending row indices.
    selected := []
    Loop count {
        if valid.Has(A_Index)
            selected.Push(A_Index)
    }
    SelectedRows := selected
}

SetSelectedRow(row) {
    SetSelectedRows([row])
}

ButtonLabel(button) {
    if (button = "LButton")
        return UiText("Левая", "Left")
    if (button = "RButton")
        return UiText("Правая", "Right")
    return UiText("Средняя", "Middle")
}

GetSelected() {
    global Macros, SelectedId
    for macro in Macros {
        if (macro.id = SelectedId)
            return macro
    }
    return ""
}

FindById(id) {
    global Macros
    for macro in Macros {
        if (macro.id = id)
            return macro
    }
    return ""
}

ApplyNewKey(id, newKey) {
    global StatusText
    macro := FindById(id)
    if !IsObject(macro)
        return
    if (StrLower(newKey) = StrLower(macro.key))
        return
    try {
        Hotkey(newKey, PlayById.Bind(id), "On")
    } catch as err {
        MsgBox(UiText("Не удалось назначить «", "Could not assign «") newKey "».`n" err.Message, "MouseMacro")
        return
    }
    previousKey := macro.key
    try Hotkey(previousKey, "Off")
    macro.key := newKey
    saved := TrySaveAll()
    if !saved {
        macro.key := previousKey
        try Hotkey(newKey, "Off")
        try Hotkey(previousKey, "On")
    }
    RefreshList(id)
    StatusText := saved ? UiText("Новая клавиша действия «", "New hotkey for «") macro.name "»: " newKey
        : UiText("Клавиша не изменена: не удалось сохранить INI.", "Hotkey unchanged: could not save INI.")
}

CopyMacro(id, key) {
    global Macros, NextId, SelectedId, StatusText
    original := FindById(id)
    if !IsObject(original)
        return
    copiedEvents := CloneMacroSteps(original.events)
    copy := {id: NextId, name: original.name UiText(" (копия)", " (copy)"), key: key,
        repeat: (HasProp(original, "repeat") ? original.repeat : 1), events: copiedEvents}
    try {
        Hotkey(key, PlayById.Bind(copy.id), "On")
    } catch as err {
        MsgBox(UiText("Не удалось назначить клавишу «", "Could not assign hotkey «") key "».`n" err.Message, "MouseMacro")
        return
    }
    NextId += 1
    Macros.Push(copy)
    SelectedId := copy.id
    saved := TrySaveAll()
    if !saved {
        try Hotkey(key, "Off")
        Macros.Pop()
        NextId -= 1
        SelectedId := original.id
    }
    RefreshList(saved ? copy.id : original.id)
    StatusText := saved ? UiText("Создана копия макроса: ", "Macro copy created: ") copy.name : UiText("Копирование отменено: не удалось сохранить INI.", "Copy canceled: could not save INI.")
}


; Step snapshots are independent clones: editing a delay must never modify undo history.
CloneMacroSteps(events) {
    result := []
    for event in events
        result.Push(event.Clone())
    return result
}

CommitStepChange(macro, previousSteps) {
    global StepUndoHistory
    if !TrySaveAll() {
        ; Never keep an edit in memory if the INI write failed.
        macro.events := previousSteps
        RefreshSteps()
        return false
    }
    StepUndoHistory.Push({id: macro.id, events: previousSteps})
    ; Keep memory predictable even for lengthy recordings.
    if (StepUndoHistory.Length > 10)
        StepUndoHistory.RemoveAt(1)
    return true
}

UndoStepChange(*) {
    global StepUndoHistory, IsRecording, IsPlaying, PickerOpen, SelectedId
    if (IsRecording || IsPlaying || PickerOpen)
        return
    while StepUndoHistory.Length {
        change := StepUndoHistory[StepUndoHistory.Length]
        macro := FindById(change.id)
        if !IsObject(macro) {
            StepUndoHistory.Pop()
            continue
        }
        current := CloneMacroSteps(macro.events)
        macro.events := CloneMacroSteps(change.events)
        if !TrySaveAll() {
            macro.events := current
            RefreshSteps()
            WebReport(UiText("Не удалось отменить действие: сохранение INI завершилось ошибкой.", "Could not undo the action: INI save failed."))
            return
        }
        StepUndoHistory.Pop()
        SelectedId := macro.id
        RefreshList(macro.id)
        SetSelectedRow(1)
        WebReport(UiText("Последнее изменение шагов отменено.", "Last step edit undone."))
        return
    }
    WebReport(UiText("Нет изменений шагов для отмены.", "No step edits to undo."))
}

DuplicateSelectedSteps(*) {
    global IsRecording, IsPlaying, PickerOpen
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    rows := SelectedStepRows()
    if !rows.Length {
        WebReport(UiText("Сначала выдели один или несколько шагов для дублирования.", "Select one or more steps to duplicate first."))
        return
    }
    if (macro.events.Length + rows.Length > 10000) {
        WebReport(UiText("Превышено ограничение 10000 шагов на макрос.", "The 10,000-step limit per macro was exceeded."))
        return
    }
    before := CloneMacroSteps(macro.events)
    insertion := rows[rows.Length] + 1
    for row in rows {
        macro.events.InsertAt(insertion, macro.events[row].Clone())
        insertion += 1
    }
    if !CommitStepChange(macro, before) {
        WebReport(UiText("Не удалось сохранить копии шагов. Изменения отменены.", "Could not save duplicate steps. Changes reverted."))
        return
    }
    RefreshList(macro.id)
    copies := []
    Loop rows.Length
        copies.Push(rows[rows.Length] + A_Index)
    SetSelectedRows(copies)
    WebReport(UiText("Дублировано шагов: ", "Duplicated steps: ") rows.Length UiText(". Копии добавлены после последнего выделенного шага.", ". Copies inserted after the last selected step."))
}

MoveStep(direction) {
    global IsRecording, IsPlaying, PickerOpen, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    rows := SelectedStepRows()
    if (rows.Length != 1) {
        MsgBox(UiText("Для перемещения выбери ровно один шаг.", "Select exactly one step to move."), "MouseMacro")
        return
    }
    row := rows[1]
    targetRow := row + direction
    if (targetRow < 1 || targetRow > macro.events.Length)
        return
    before := CloneMacroSteps(macro.events)
    item := macro.events[row]
    macro.events[row] := macro.events[targetRow]
    macro.events[targetRow] := item
    saved := CommitStepChange(macro, before)
    RefreshSteps()
    SetSelectedRow(saved ? targetRow : row)
    StatusText := saved ? UiText("Шаг перемещён. Его задержка перемещена вместе с ним.", "Step moved along with its delay.") : UiText("Не удалось сохранить перемещение — изменение отменено.", "Could not save the move — change reverted.")
}

; New image commands are implemented with native AutoHotkey v2 ImageSearch,
; not with code or binary components from Pulover's Macro Creator.
StepKind(event) {
    return HasProp(event, "type") ? event.type : "click"
}

ResolveTemplatePath(path) {
    if (path = "")
        return ""
    ; Absolute Windows paths (including UNC) are supported for legacy and manual input.
    if RegExMatch(path, "i)^[a-z]:\\|^\\\\")
        return path
    return A_ScriptDir "\" path
}

StoreTemplate(sourcePath) {
    targetDir := A_ScriptDir "\MouseMacro_Images"
    if !DirExist(targetDir)
        DirCreate(targetDir)
    SplitPath(sourcePath, , , &ext)
    ; Keep a local copy so the original picture may be deleted or moved later.
    Loop 100 {
        name := "sample_" A_NowUTC "_" A_TickCount "_" A_Index "." StrLower(ext)
        targetPath := targetDir "\" name
        if !FileExist(targetPath) {
            FileCopy(sourcePath, targetPath)
            return "MouseMacro_Images\" name
        }
    }
    throw Error(UiText("Не удалось подобрать уникальное имя файла изображения.", "Could not find a unique image filename."))
}

; LoadPicture returns an HBITMAP when no OutImageType is supplied.
GetTemplateSize(path) {
    hBitmap := LoadPicture(path)
    if !hBitmap
        throw Error(UiText("Не удалось загрузить ", "Could not load ") path)
    try {
        bm := Buffer(32, 0)
        if !DllCall("GetObjectW", "Ptr", hBitmap, "Int", bm.Size, "Ptr", bm, "Int")
            throw Error(UiText("Не удалось получить размер картинки.", "Could not get image dimensions."))
        return {w: NumGet(bm, 4, "Int"), h: NumGet(bm, 8, "Int")}
    } finally {
        DllCall("DeleteObject", "Ptr", hBitmap)
    }
}

SelectAllSteps(*) {
    global IsRecording, IsPlaying, PickerOpen, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    rows := []
    Loop macro.events.Length
        rows.Push(A_Index)
    SetSelectedRows(rows)
    StatusText := UiText("Выделены все шаги. Нажми «Изменить паузы», чтобы установить общую задержку.", "All steps selected. Click Edit delays to set a common delay.")
}

RemoveStep(*) {
    global IsRecording, IsPlaying, PickerOpen, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return

    ; Multi-selection is supported: delete from the end to avoid shifting indices.
    rows := SelectedStepRows()
    if (rows.Length = 0) {
        MsgBox(UiText("Сначала выдели один или несколько шагов.", "Select one or more steps first."), "MouseMacro")
        return
    }
    ; Empty macros are ignored by LoadAll(), so the final step must remain.
    if (rows.Length >= macro.events.Length) {
        MsgBox(UiText("Нельзя удалить все шаги макроса. Если он больше не нужен, удали макрос целиком.", "Cannot delete all steps. Delete the entire macro if no longer needed."), "MouseMacro")
        return
    }

    ; Keep the original timing rule: transfer each removed pause to the next step.
    ; A large transfer must not exceed the 600000 ms limit of image-based steps.
    pending := Map()
    for removedRow in rows
        pending[removedRow] := true
    delayToCarry := 0
    for i, event in macro.events {
        if pending.Has(i) {
            delayToCarry += event.delay
        } else if (delayToCarry > 0) {
            if ((StepKind(event) = "image_click" || StepKind(event) = "wait_image") && event.delay + delayToCarry > 600000) {
                MsgBox(UiText("После удаления пауза шага с изображением превысит 600000 мс. Уменьши задержки перед удалением.", "Removing these steps would make the image step delay exceed 600000 ms. Reduce delays before deleting."), "MouseMacro")
                return
            }
            delayToCarry := 0
        }
    }

    before := CloneMacroSteps(macro.events)
    Loop rows.Length {
        row := rows[rows.Length - A_Index + 1]
        if (row < macro.events.Length)
            macro.events[row + 1].delay += macro.events[row].delay
        macro.events.RemoveAt(row)
    }
    saved := CommitStepChange(macro, before)
    RefreshList(macro.id)
    SetSelectedRow(Min(rows[1], macro.events.Length))
    StatusText := saved
        ? (rows.Length = 1 ? UiText("Шаг удалён.", "Step deleted.") : UiText("Удалено шагов: ", "Deleted steps: ") rows.Length ".") UiText(" Паузы до следующих шагов сохранены.", " Delays before remaining steps preserved.")
        : UiText("Удаление отменено: изменения не удалось сохранить в MouseMacro.ini.", "Deletion canceled: could not save changes to MouseMacro.ini.")
}

PlaySelected(*) {
    global SelectedId
    if SelectedId
        PlayById(SelectedId)
}

