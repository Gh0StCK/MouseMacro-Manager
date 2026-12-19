WebAction(view, command, a := "", b := "", c := "", d := "", e := "", f := "", g := "", h := "") {
    global SelectedId, Macros
    global IsRecording, IsPlaying, PickerOpen, WebGui, WebLastState
    global SelectedProfileId, EditorModalOpen, ProfileMutationInProgress, CompactStepView
    if ProfileMutationInProgress
        return
    try {
        switch command {
            case "modalState":
                EditorModalOpen := String(a) = "on"
                if EditorModalOpen
                    CancelPendingPlayback()
            case "stepView":
                CompactStepView := String(a) != "detailed"
            case "selectProfile":
                SelectApplicationProfile(Integer(a))
            case "showCommon":
                SetProfileCommon(String(a) = "1")
            case "profileSave":
                if ProfileOperationsAllowed() {
                    SaveApplicationProfile(Integer(a), String(b), String(c), Integer(d), String(e))
                    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
                }
            case "profileToggle":
                if ProfileOperationsAllowed() {
                    ToggleApplicationProfile(Integer(a))
                    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
                }
            case "profileDelete":
                if ProfileOperationsAllowed() {
                    DeleteApplicationProfile(Integer(a), String(b))
                    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
                }
            case "listApps":
                if ProfileOperationsAllowed()
                    ListProfileApplications()
            case "browseProfileExe":
                if ProfileOperationsAllowed() {
                    path := FileSelect(1,, UiText("Выбери программу", "Select application"), "Applications (*.exe)")
                    if path
                        WebGui.PostWebMessageAsJson('{"type":"profileExe","path":' WebJsonQuote(path) '}')
                }
            case "transferBatch":
                if ProfileOperationsAllowed()
                    TransferApplicationBatch(String(a), Integer(b), String(c))
            case "batchMacro":
                if ProfileOperationsAllowed()
                    BatchApplicationMacros(String(a), String(b))
            case "pauseMacros":
                ToggleMacroPause()
            case "setLanguage":
                SetInterfaceLanguage(String(a))
            case "setAppSettings":
                SetAppSettings(String(a), String(b), String(c), String(d), String(e))
            case "checkUpdate":
                CheckAppUpdates()
            case "applyUpdate":
                ApplyAppUpdate()
            case "ready":
                WebLastState := ""
                PublishWebState(true)
            case "picker":
                PickerOpen := (String(a) = "on")
                if PickerOpen {
                    CancelPendingPlayback()
                    StartPickerDiagnostics()
                } else {
                    DiagnosticEvent("picker_close", PickerFocusDetails())
                    StopPickerDiagnostics()
                }
            case "pickerTrace":
                PickerTrace(String(a), String(b))
                return
            case "selectMacro":
                id := Integer(a)
                if !ProfileMacroVisible(FindById(id))
                    return
                if SelectedId != id {
                    SelectedId := id
                    ; The selection is part of the snapshot key; the library is unchanged.
                    RefreshSteps(false)
                }
            case "selectSteps":
                rows := []
                for val in StrSplit(String(a), ",") {
                    if (val ~= "^\d+$")
                        rows.Push(Integer(val))
                }
                SetSelectedRows(rows)
            case "startRecording":
                DiagnosticEvent("picker_start_request", "blocked=" (IsRecording || IsPlaying || PickerOpen))
                if !IsRecording && !IsPlaying && !PickerOpen {
                    BeginNewRecording(String(a), String(b) = "" ? 0 : Integer(b))
                    DiagnosticEvent("picker_start_result", "recording=" IsRecording)
                }
            case "finishRecording":
                FinishRecording()
            case "cancelRecording":
                CancelRecording()
            case "recordExtra":
                AddStepsToSelected()
            case "insertMacro":
                if ProfileOperationsAllowed()
                    WebMacroCall(false, Integer(a), Integer(b), Integer(c), Integer(d), Integer(e))
            case "editMacroCall":
                if ProfileOperationsAllowed()
                    WebMacroCall(true, Integer(a), Integer(b), Integer(c), Integer(d), Integer(e))
            case "createComposite":
                if ProfileOperationsAllowed()
                    WebCreateComposite(Integer(a), String(b), Integer(c))
            case "openNested":
                if ProfileOperationsAllowed()
                    WebOpenNested(Integer(a), Integer(b))
            case "stop":
                StopPlayback()
            case "rename":
                if !IsRecording && !IsPlaying && !PickerOpen {
                    macro := GetSelected()
                    if IsObject(macro) && Trim(String(a)) != "" {
                        oldName := macro.name
                        macro.name := Trim(String(a))
                        saved := TrySaveAll()
                        if !saved
                            macro.name := oldName
                        RefreshList(macro.id)
                        WebReport(saved ? UiText("Макрос переименован.", "Macro renamed.") : UiText("Не удалось сохранить название.", "Could not save name."), saved ? "success" : "error")
                        if saved
                            WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
                    }
                }
            case "rekey":
                if !IsRecording && !IsPlaying && !PickerOpen && CheckKey(String(a), SelectedId)
                    ApplyNewKey(SelectedId, String(a))
            case "macroLayout":
                if !IsRecording && !IsPlaying && !PickerOpen && (String(a) = "0" || String(a) = "1") {
                    macro := GetSelected()
                    if IsObject(macro) {
                        previous := MacroUsesLayout(macro)
                        if Integer(a) = previous {
                            WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
                            return
                        }
                        macro.useLayout := Integer(a)
                        if !TrySaveAll() {
                            macro.useLayout := previous
                            RefreshList(macro.id)
                            WebReport(UiText("Настройка раскладки не сохранена.", "Layout preference not saved."), "error")
                        } else {
                            RefreshList(macro.id)
                            WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
                        }
                    }
                }
            case "repeat":
                if !IsRecording && !IsPlaying && !PickerOpen && String(a) ~= "^\d+$" {
                    count := Integer(a)
                    macro := GetSelected()
                    if IsObject(macro) && count >= 1 && count <= 1000 {
                        previousRepeat := macro.repeat
                        if count = previousRepeat
                            return
                        macro.repeat := count
                        saved := TrySaveAll()
                        if !saved
                            macro.repeat := previousRepeat
                        RefreshList(macro.id)
                        if !saved
                            WebReport(UiText("Не удалось сохранить число повторов.", "Could not save repeat count."), "error")
                    }
                }
            case "delay":
                if !IsRecording && !IsPlaying && !PickerOpen
                    WebSetDelay(String(a), String(b))
            case "editClick":
                if !IsRecording && !IsPlaying && !PickerOpen
                    WebEditClick(String(a), String(b), String(c), String(d), String(e))
            case "editKey":
                if !IsRecording && !IsPlaying && !PickerOpen
                    WebEditKey(String(a), String(b), String(c), String(d), String(e), String(f))
            case "deleteStep":
                if a != "" {
                    if SelectedId != Integer(a) || JoinSelectedRows() != String(b)
                        throw ValueError(UiText("Выбор изменился. Открой подтверждение заново.", "Selection changed. Reopen the confirmation."))
                    if RemoveStep()
                        WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
                } else
                    RemoveStep()
            case "duplicateStep":
                DuplicateSelectedSteps()
            case "undoStep":
                UndoStepChange()
            case "moveUp":
                MoveStep(-1, a = "" ? 1 : Integer(a), b = "" ? 0 : Integer(b))
            case "moveDown":
                MoveStep(1, a = "" ? 1 : Integer(a), b = "" ? 0 : Integer(b))
            case "exit":
                ExitManager()
            case "help":
                MsgBox(UiText("Запись: Ctrl+Alt+R. Отмена записи: Ctrl+Alt+Esc. Аварийная остановка воспроизведения: F9.`n`nЗаписываются клики, прокрутка колеса и нажатия/отпускания клавиш (VK и SC) с паузами. Не вводи пароли во время записи. «Редактировать» меняет действие и паузу одного шага или паузы нескольких выбранных шагов. Запуск макросов — назначенными горячими клавишами.", "Recording: Ctrl+Alt+R. Cancel recording: Ctrl+Alt+Esc. Emergency playback stop: F9.`n`nClicks, wheel scrolling and keyboard down/up events (VK and SC) are recorded with delays. Do not enter passwords during recording. Edit changes a single step or the delays of multiple selected steps. Run macros using their assigned hotkeys."), "MouseMacro")
        }
    } catch as err {
        WebReport(UiText("Ошибка: ", "Error: ") err.Message, "error", err)
    }
    PublishWebState()
}

JoinSelectedRows() {
    joined := ""
    for row in SelectedStepRows()
        joined .= (A_Index > 1 ? "," : "") row
    return joined
}

WebEditClick(rowRaw, xRaw, yRaw, buttonRaw, delayRaw) {
    global WebGui
    macro := GetSelected()
    if !IsObject(macro)
        return
    if !(rowRaw ~= "^\d+$") || Integer(rowRaw) < 1 || Integer(rowRaw) > macro.events.Length
        return WebReport(UiText("Шаг не найден.", "Step not found."), "warning")
    row := Integer(rowRaw)
    if (StepKind(macro.events[row]) != "click" && StepKind(macro.events[row]) != "wheel")
        return WebReport(UiText("Редактировать координаты можно только у кликов и прокрутки.", "Coordinates can only be edited for clicks and scrolling."), "warning")
    if !(xRaw ~= "^-?\d+$") || !(yRaw ~= "^-?\d+$")
        return WebReport(UiText("Координаты должны быть целыми числами.", "Coordinates must be integers."), "warning")
    if Abs(Integer(xRaw)) > 100000 || Abs(Integer(yRaw)) > 100000
        return WebReport(UiText("Координаты должны находиться в диапазоне от -100000 до 100000.", "Coordinates must be between -100000 and 100000."), "warning")
    if !(delayRaw ~= "^\d+$") || Integer(delayRaw) > 600000
        return WebReport(UiText("Пауза: 0–600 000 мс.", "Delay: 0–600,000 ms."), "warning")
    if !InStr("|LButton|RButton|MButton|WheelUp|WheelDown|", "|" buttonRaw "|")
        return WebReport(UiText("Недопустимое действие мыши.", "Invalid mouse action."), "warning")

    before := CloneMacroSteps(macro.events)
    if (buttonRaw = "WheelUp" || buttonRaw = "WheelDown")
        macro.events[row] := {type: "wheel", delay: Integer(delayRaw), button: buttonRaw,
            x: Integer(xRaw), y: Integer(yRaw)}
    else
        macro.events[row] := {delay: Integer(delayRaw), button: buttonRaw,
            x: Integer(xRaw), y: Integer(yRaw)}
    if !CommitStepChange(macro, before) {
        SetSelectedRow(row)
        return WebReport(UiText("Изменение не сохранено.", "Change not saved."), "error")
    }
    RefreshSteps()
    SetSelectedRow(row)
    WebReport(UiText("Шаг обновлён.", "Step updated."), "success")
    try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

WebEditKey(rowRaw, vkRaw, scRaw, kind, delayRaw, holdRaw := "") {
    global WebGui
    macro := GetSelected()
    if !IsObject(macro)
        return
    if !(rowRaw ~= "^\d+$") || Integer(rowRaw) < 1 || Integer(rowRaw) > macro.events.Length
        return WebReport(UiText("Шаг не найден.", "Step not found."), "warning")
    row := Integer(rowRaw)
    pair := kind = "key_tap"
    if !KeyboardStepKind(StepKind(macro.events[row])) || (pair ? !KeyboardTapAt(macro.events, row) : !KeyboardStepKind(kind))
        return WebReport(UiText("Недопустимый шаг клавиатуры.", "Invalid keyboard step."), "warning")
    if !(vkRaw ~= "i)^[0-9a-f]{1,2}$") || !(scRaw ~= "i)^[0-9a-f]{1,3}$")
        return WebReport(UiText("Укажи коды VK и SC в шестнадцатеричном виде.", "Enter hexadecimal VK and SC codes."), "warning")
    vk := Integer("0x" vkRaw), sc := Integer("0x" scRaw)
    if !KeyboardCodesValid(vk, sc)
        return WebReport(UiText("Недопустимый код клавиши.", "Invalid keyboard code."), "warning")
    if !(delayRaw ~= "^\d+$") || Integer(delayRaw) > 600000
        return WebReport(UiText("Пауза: 0–600 000 мс.", "Delay: 0–600,000 ms."), "warning")
    if pair && (!(holdRaw ~= "^\d+$") || Integer(holdRaw) > 600000)
        return WebReport(UiText("Удержание: 0–600 000 мс.", "Hold: 0–600,000 ms."), "warning")
    before := CloneMacroSteps(macro.events)
    layout := KeyboardStepLayout(macro.events[row])
    macro.events[row] := {type: pair ? "key_down" : kind, delay: Integer(delayRaw), vk: vk, sc: sc}
    if layout != ""
        macro.events[row].layout := layout
    if pair {
        releaseLayout := KeyboardStepLayout(macro.events[row + 1])
        macro.events[row + 1] := {type: "key_up", delay: Integer(holdRaw), vk: vk, sc: sc}
        if releaseLayout != ""
            macro.events[row + 1].layout := releaseLayout
    }
    selected := pair ? [row, row + 1] : [row]
    if !CommitStepChange(macro, before) {
        SetSelectedRows(selected)
        return WebReport(UiText("Изменение не сохранено.", "Change not saved."), "error")
    }
    RefreshSteps()
    SetSelectedRows(selected)
    WebReport(UiText("Шаг обновлён.", "Step updated."), "success")
    try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

WebSetDelay(value, startsRaw := "") {
    global WebGui
    macro := GetSelected()
    if !IsObject(macro)
        return
    if !(value ~= "^\d+$") || Integer(value) > 600000 {
        WebReport(UiText("Пауза: 0–600 000 мс.", "Delay: 0–600,000 ms."), "warning")
        return
    }
    rows := SelectedStepRows()
    if (rows.Length = 0) {
        WebReport(UiText("Сначала выдели один или несколько шагов.", "Select one or more steps first."), "warning")
        return
    }
    for row in rows {
        kind := StepKind(macro.events[row])
        if (kind != "click" && kind != "wheel" && kind != "macro_call" && !KeyboardStepKind(kind))
            return WebReport(UiText("Устаревший шаг: удали его.", "Obsolete step: remove it."), "warning")
    }
    ; Compact bulk editing changes pauses before visible actions, not hold times.
    targets := rows
    if startsRaw != "" {
        targets := [], allowed := Map(), seen := Map()
        for row in rows
            allowed[row] := true
        for raw in StrSplit(startsRaw, ",") {
            if !(raw ~= "^\d+$")
                return
            row := Integer(raw)
            if !allowed.Has(row) || seen.Has(row)
                return
            seen[row] := true
            targets.Push(row)
        }
    }
    before := CloneMacroSteps(macro.events)
    for row in targets
        macro.events[row].delay := Integer(value)
    saved := CommitStepChange(macro, before)
    RefreshSteps()
    SetSelectedRows(rows)
    WebReport(saved ? UiText("Паузы обновлены.", "Delays updated.") : UiText("Паузы не изменены: сохранение INI не удалось.", "Delays unchanged: could not save INI."), saved ? "success" : "error")
    if saved
        try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

; A call is a single editable event. All writes use the same validated,
; transactional store and step undo history as ordinary steps.
WebMacroCall(editing, parentId, row, childId, count, delay) {
    global WebGui
    macro := GetSelected()
    if !IsObject(macro) || macro.id != parentId
        throw ValueError(UiText("Выбор макроса изменился.", "Macro selection changed."))
    if !ProfileIntegerValid(count, 1, 1000) || !ProfileIntegerValid(delay, 0, 600000)
        throw ValueError(UiText("Недопустимые повторы или пауза.", "Invalid call repeats or delay."))
    if !ProfileIntegerValid(childId, 1, 2147483646)
        throw ValueError("Invalid macro ID")
    if editing {
        if row < 1 || row > macro.events.Length || StepKind(macro.events[row]) != "macro_call"
            throw ValueError(UiText("Шаг не найден.", "Step not found."))
    } else {
        if row < 0 || row > macro.events.Length || macro.events.Length >= 10000
            throw ValueError(UiText("Недопустимая позиция или слишком много шагов.", "Invalid insertion position or too many steps."))
    }
    child := FindById(childId)
    if !IsObject(child)
        throw ValueError(UiText("Макрос не найден.", "Macro not found."))
    before := CloneMacroSteps(macro.events)
    event := {type: "macro_call", targetId: childId, callRepeat: count, delay: delay}
    if editing
        macro.events[row] := event
    else {
        row := row ? row + 1 : macro.events.Length + 1
        macro.events.InsertAt(row, event)
    }
    if !CommitStepChange(macro, before)
        return
    RefreshSteps()
    SetSelectedRow(row)
    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
    WebReport(UiText("Шаг сохранён.", "Step saved."), "success")
}

WebCreateComposite(profileId, name, childId) {
    global SelectedProfileId, WebGui
    if profileId != SelectedProfileId || !ProfileNameValid(Trim(name)) || !IsObject(FindById(childId))
        throw ValueError(UiText("Недопустимое название, профиль или макрос.", "Invalid name, profile or macro."))
    state := ProfileStateClone(CurrentProfileState())
    id := state.nextMacroId
    state.macros.Push({id: id, profileId: profileId, name: Trim(name), key: "", enabled: true, repeat: 1,
        events: [{type: "macro_call", targetId: childId, delay: 0, callRepeat: 1}]})
    state.nextMacroId += 1
    CommitProfileEdit(state, profileId, id)
    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
    WebReport(UiText("Макрос создан. При необходимости назначь клавишу.", "Macro created. Assign a hotkey if needed."), "success")
}

WebOpenNested(parentId, row) {
    global SelectedProfileId, SelectedId
    macro := GetSelected()
    if !IsObject(macro) || macro.id != parentId || row < 1 || row > macro.events.Length
        return
    event := macro.events[row]
    if StepKind(event) != "macro_call"
        return
    child := FindById(event.targetId)
    if !IsObject(child)
        return
    if !ProfileMacroVisible(child)
        SelectApplicationProfile(child.profileId)
    SelectedId := child.id
    RefreshSteps(false)
}
