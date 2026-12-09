; Editor state is independent of native Windows controls.
RefreshList(preferredId := 0) {
    global Macros, SelectedId, SelectedProfileId
    preferred := FindById(preferredId)
    if ProfileMacroVisible(preferred) {
        SelectedId := preferredId
    } else if !ProfileMacroVisible(FindById(SelectedId)) {
        SelectedId := 0
        for macro in Macros {
            if (macro.profileId = SelectedProfileId) {
                SelectedId := macro.id
                break
            }
        }
        if !SelectedId {
            for macro in Macros {
                if ProfileMacroVisible(macro) {
                    SelectedId := macro.id
                    break
                }
            }
        }
    }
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
    global SelectedId
    return FindById(SelectedId)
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
    if !CheckKey(newKey, id)
        return
    previousKey := macro.key
    macro.key := newKey
    saved := TrySaveAll()
    if !saved
        macro.key := previousKey
    RefreshList(id)
    StatusText := saved ? UiText("Новая клавиша действия «", "New hotkey for «") macro.name "»: " newKey
        : UiText("Клавиша не изменена: не удалось сохранить INI.", "Hotkey unchanged: could not save INI.")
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
    pos := StepUndoHistory.Length
    while pos > 0 {
        change := StepUndoHistory[pos]
        macro := FindById(change.id)
        if !IsObject(macro) {
            StepUndoHistory.RemoveAt(pos)
            pos -= 1
            continue
        }
        if !ProfileMacroVisible(macro) {
            pos -= 1
            continue
        }
        current := CloneMacroSteps(macro.events)
        macro.events := CloneMacroSteps(change.events)
        if !TrySaveAll() {
            macro.events := current
            RefreshSteps()
            WebReport(UiText("Не удалось отменить действие: сохранение INI завершилось ошибкой.", "Could not undo the action: INI save failed."), "error")
            return
        }
        StepUndoHistory.RemoveAt(pos)
        SelectedId := macro.id
        RefreshList(macro.id)
        SetSelectedRow(1)
        WebReport(UiText("Последнее изменение шагов отменено.", "Last step edit undone."), "success")
        return
    }
    WebReport(UiText("Нет изменений шагов для отмены.", "No step edits to undo."), "warning")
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
        WebReport(UiText("Сначала выдели один или несколько шагов для дублирования.", "Select one or more steps to duplicate first."), "warning")
        return
    }
    if (macro.events.Length + rows.Length > 10000) {
        WebReport(UiText("Превышено ограничение 10000 шагов на макрос.", "The 10,000-step limit per macro was exceeded."), "warning")
        return
    }
    before := CloneMacroSteps(macro.events)
    insertion := rows[rows.Length] + 1
    for row in rows {
        macro.events.InsertAt(insertion, macro.events[row].Clone())
        insertion += 1
    }
    if !CommitStepChange(macro, before) {
        WebReport(UiText("Не удалось сохранить копии шагов. Изменения отменены.", "Could not save duplicate steps. Changes reverted."), "error")
        return
    }
    RefreshList(macro.id)
    copies := []
    Loop rows.Length
        copies.Push(rows[rows.Length] + A_Index)
    SetSelectedRows(copies)
    WebReport(UiText("Дублировано шагов: ", "Duplicated steps: ") rows.Length UiText(". Копии добавлены после последнего выделенного шага.", ". Copies inserted after the last selected step."), "success")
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

StepKind(event) {
    return HasProp(event, "type") ? event.type : "click"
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
        : UiText("Удаление отменено: изменения не удалось сохранить в MouseMacro.profiles.ini.", "Deletion canceled: could not save changes to MouseMacro.profiles.ini.")
}
