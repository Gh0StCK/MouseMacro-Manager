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

RefreshSteps(invalidate := true) {
    global SelectedRows
    SelectedRows := []
    if invalidate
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
    valid := Map(), selected := [], ordered := true, last := 0
    for row in rows {
        if (row < 1 || row > count)
            continue
        valid[row] := true
        ; Browser selection is already sorted. Avoid a full macro scan for
        ; ordinary clicks; retain the normalization path for other callers.
        if (!IsInteger(row) || row < last)
            ordered := false
        if row > last && IsInteger(row)
            selected.Push(row)
        last := row
    }
    if !ordered {
        selected := []
        Loop count {
            if valid.Has(A_Index)
                selected.Push(A_Index)
        }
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
    WebReport(saved ? UiText("Клавиша изменена.", "Hotkey changed.") : UiText("Не удалось сохранить клавишу.", "Could not save hotkey."), saved ? "success" : "error")
}

; Step snapshots are independent clones: editing a delay must never modify undo history.
CloneMacroSteps(events) {
    result := []
    result.Capacity := events.Length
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

CanUndoMacro(id) {
    global StepUndoHistory
    if !id || !ProfileMacroVisible(FindById(id))
        return false
    for change in StepUndoHistory {
        if change.id = id
            return true
    }
    return false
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
        if (change.id != SelectedId || !ProfileMacroVisible(macro)) {
            pos -= 1
            continue
        }
        current := CloneMacroSteps(macro.events)
        macro.events := CloneMacroSteps(change.events)
        if !TrySaveAll() {
            macro.events := current
            RefreshSteps()
            WebReport(UiText("Не удалось отменить изменение.", "Could not undo change."), "error")
            return
        }
        StepUndoHistory.RemoveAt(pos)
        SelectedId := macro.id
        RefreshList(macro.id)
        SetSelectedRow(1)
        WebReport(UiText("Изменение отменено.", "Change undone."), "success")
        return
    }
    WebReport(UiText("Нет изменений для отмены.", "No changes to undo."), "warning")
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
        WebReport(UiText("Выбери шаги.", "Select steps."), "warning")
        return
    }
    if (macro.events.Length + rows.Length > 10000) {
        WebReport(UiText("Превышено ограничение 10000 шагов на макрос.", "The 10,000-step limit per macro was exceeded."), "warning")
        return
    }
    before := CloneMacroSteps(macro.events)
    macro.events := DuplicateStepRows(macro.events, rows)
    if !CommitStepChange(macro, before) {
        WebReport(UiText("Не удалось дублировать шаги. Изменения отменены.", "Could not duplicate steps. Changes reverted."), "error")
        return
    }
    RefreshList(macro.id)
    copies := []
    Loop rows.Length
        copies.Push(rows[rows.Length] + A_Index)
    SetSelectedRows(copies)
    WebReport(UiText("Шаги дублированы.", "Steps duplicated."), "success")
}

; Build the new array once, rather than shifting its tail for every inserted row.
DuplicateStepRows(events, rows) {
    result := [], result.Capacity := events.Length + rows.Length
    insertion := rows[rows.Length]
    for index, event in events {
        result.Push(event)
        if index = insertion {
            for row in rows
                result.Push(events[row].Clone())
        }
    }
    return result
}

MoveStep(direction, adjacentLength := 1) {
    global IsRecording, IsPlaying, PickerOpen
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    rows := SelectedStepRows()
    if !rows.Length || rows.Length > 2 || (rows.Length = 2 && (rows[2] != rows[1] + 1 || !KeyboardTapAt(macro.events, rows[1]))) {
        MsgBox(UiText("Для перемещения выбери ровно один шаг.", "Select exactly one step to move."), "MouseMacro")
        return
    }
    if (adjacentLength != 1 && adjacentLength != 2)
        return
    row := rows[1], length := rows.Length
    adjacent := direction < 0 ? row - adjacentLength : row + length
    if (adjacent < 1 || adjacent + adjacentLength - 1 > macro.events.Length)
        return
    if adjacentLength = 2 && !KeyboardTapAt(macro.events, adjacent)
        return
    before := CloneMacroSteps(macro.events)
    original := macro.events.Clone()
    start := Min(row, adjacent)
    if direction < 0 {
        Loop length
            macro.events[start + A_Index - 1] := original[row + A_Index - 1]
        Loop adjacentLength
            macro.events[start + length + A_Index - 1] := original[adjacent + A_Index - 1]
    } else {
        Loop adjacentLength
            macro.events[start + A_Index - 1] := original[adjacent + A_Index - 1]
        Loop length
            macro.events[start + adjacentLength + A_Index - 1] := original[row + A_Index - 1]
    }
    saved := CommitStepChange(macro, before)
    RefreshSteps()
    targetRow := saved ? row + direction * adjacentLength : row
    selected := []
    Loop length
        selected.Push(targetRow + A_Index - 1)
    SetSelectedRows(selected)
    WebReport(saved ? UiText("Шаг перемещён.", "Step moved.") : UiText("Не удалось сохранить перемещение — изменение отменено.", "Could not save the move — change reverted."), saved ? "success" : "error")
}

StepKind(event) {
    return HasProp(event, "type") ? event.type : "click"
}

; An adjacent, matching down/up pair can be presented as one logical step.
; Never change the actual recording or collapse events separated by other actions.
KeyboardTapAt(events, row) {
    if row < 1 || row >= events.Length
        return false
    down := events[row], up := events[row + 1]
    return StepKind(down) = "key_down" && StepKind(up) = "key_up"
        && down.vk = up.vk && down.sc = up.sc
        && KeyboardStepLayout(down) = KeyboardStepLayout(up)
}

CompactStepCount(events) {
    return CountAppendedCompactSteps(events, 0, 0, events.Length)
}

; Active recordings append immutable events. Count only the new suffix and the
; possible pair crossing its boundary. The last row of the previous prefix
; already contributed one group; a matching release adds no new group.
CountAppendedCompactSteps(events, previousLength, previousCount, endRow) {
    row := previousLength + 1, count := previousCount
    if previousLength && row <= endRow && KeyboardTapAt(events, previousLength)
        row += 1
    while row <= endRow {
        count += 1
        row += (row < endRow && KeyboardTapAt(events, row)) ? 2 : 1
    }
    return count
}

CompactStepMap(events) {
    result := [], row := 1, group := 0
    while row <= events.Length {
        group += 1
        result.Push(group)
        if KeyboardTapAt(events, row) {
            result.Push(group)
            row += 2
        } else
            row += 1
    }
    return result
}

CompactPlaybackCompleted(indices, executed) {
    if !indices.Length
        return 0
    groups := indices[indices.Length]
    rounds := executed // indices.Length
    rest := Mod(executed, indices.Length)
    return rounds * groups + (rest ? indices[rest] - (indices[rest] = indices[rest + 1] ? 1 : 0) : 0)
}

; Preserve all pauses before surviving steps, discard only trailing pauses.
; Do not mutate the source array even if a legacy step fails validation.
RemainingStepRows(events, rows) {
    pending := Map(), result := [], delayToCarry := 0
    result.Capacity := events.Length - rows.Length
    for row in rows
        pending[row] := true
    for index, event in events {
        if pending.Has(index) {
            delayToCarry += event.delay
            continue
        }
        if delayToCarry > 0 {
            kind := StepKind(event)
            if ((kind = "image_click" || kind = "wait_image") && event.delay + delayToCarry > 600000)
                return false
            event := event.Clone()
            event.delay += delayToCarry
            delayToCarry := 0
        }
        result.Push(event)
    }
    return result
}

RemoveStep(*) {
    global IsRecording, IsPlaying, PickerOpen
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return

    ; Multi-selection is supported; build the remaining steps in a single pass.
    rows := SelectedStepRows()
    if (rows.Length = 0) {
        MsgBox(UiText("Сначала выдели один или несколько шагов.", "Select one or more steps first."), "MouseMacro")
        return
    }
    ; Empty macros are ignored by LoadAll(), so the final step must remain.
    if (rows.Length >= macro.events.Length) {
        MsgBox(UiText("Чтобы удалить все шаги, удали макрос.", "To delete all steps, delete the macro."), "MouseMacro")
        return
    }

    remaining := RemainingStepRows(macro.events, rows)
    if !IsObject(remaining) {
        MsgBox(UiText("После удаления пауза шага с изображением превысит 600000 мс. Уменьши задержки перед удалением.", "Removing these steps would make the image step delay exceed 600000 ms. Reduce delays before deleting."), "MouseMacro")
        return
    }
    before := CloneMacroSteps(macro.events)
    macro.events := remaining
    saved := CommitStepChange(macro, before)
    RefreshList(macro.id)
    SetSelectedRow(Min(rows[1], macro.events.Length))
    WebReport(saved ? UiText("Шаги удалены.", "Steps deleted.") : UiText("Удаление отменено: изменения не удалось сохранить в MouseMacro.profiles.ini.", "Deletion canceled: could not save changes to MouseMacro.profiles.ini."), saved ? "success" : "error")
    return saved
}
