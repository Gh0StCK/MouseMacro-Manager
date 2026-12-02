OnMacroSelected(ctrl, row, selected) {
    global RefreshingList, Macros, SelectedId
    if (RefreshingList || !selected || row < 1 || row > Macros.Length)
        return
    SelectedId := Macros[row].id
    RefreshSteps()
    UpdateButtons()
    UpdateDashboard()
}

RefreshList(preferredId := 0) {
    global Macros, MacroLV, SelectedId, RefreshingList
    RefreshingList := true
    MacroLV.Opt("-Redraw")
    MacroLV.Delete()
    selectedRow := 0
    for index, macro in Macros {
        MacroLV.Add(, macro.name, macro.key, macro.events.Length)
        if (macro.id = preferredId || (preferredId = 0 && macro.id = SelectedId))
            selectedRow := index
    }
    if (selectedRow = 0 && Macros.Length > 0)
        selectedRow := 1
    if selectedRow {
        SelectedId := Macros[selectedRow].id
        MacroLV.Modify(selectedRow, "Select Focus Vis")
    } else {
        SelectedId := 0
    }
    MacroLV.Opt("+Redraw")
    RefreshingList := false
    RefreshSteps()
    UpdateButtons()
    UpdateDashboard()
}

RefreshSteps() {
    global StepLV
    InvalidateWebData()
    if !IsObject(StepLV)
        return
    StepLV.Opt("-Redraw")
    StepLV.Delete()
    macro := GetSelected()
    if IsObject(macro) {
        for index, event in macro.events {
            kind := StepKind(event)
            if (kind = "click") {
                StepLV.Add(, index, ButtonLabel(event.button) UiText(" кнопка: X=", " button: X=") event.x "  Y=" event.y, event.delay UiText(" мс", " ms"))
            } else if (kind = "wheel") {
                direction := (event.button = "WheelUp") ? UiText("вверх", "up") : UiText("вниз", "down")
                StepLV.Add(, index, UiText("Прокрутка ", "Scroll ") direction ": X=" event.x "  Y=" event.y, event.delay UiText(" мс", " ms"))
            } else {
                SplitPath(event.image, &imageName)
                actionName := (kind = "image_click") ? UiText("Картинка → ", "Image → ") ButtonLabel(event.button) : UiText("Ждать картинку", "Wait for image")
                StepLV.Add(, index, (kind = "image_click" ? UiText("Клик по изображению: ", "Image click: ") : UiText("Ждать изображение: ", "Wait for image: ")) imageName (kind = "wait_image" ? UiText(" (до ", " (up to ") event.timeout UiText(" мс)", " ms)") : ""), event.delay UiText(" мс", " ms"))
            }
        }
    }
    StepLV.Opt("+Redraw")
    UpdateDashboard()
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

UpdateButtons() {
    global IsRecording, IsPlaying, PickerOpen, SelectedId
    global BtnStart, BtnStop, BtnPlay, BtnRename, BtnRekey, BtnDelete, BtnDelay, BtnRemoveStep, BtnAddSteps, BtnSelectAllSteps
    global BtnImageClick, BtnWaitImage, BtnConfigureImage, BtnRepeat, BtnRecordDropdown, BtnCopy, BtnMoveUp, BtnMoveDown
    if !IsObject(BtnStart)
        return
    available := (SelectedId != 0 && !IsRecording && !IsPlaying && !PickerOpen)
    BtnStart.Enabled := (!IsRecording && !IsPlaying && !PickerOpen)
    BtnStop.Enabled := IsRecording
    BtnPlay.Enabled := available
    BtnRename.Enabled := available
    BtnRekey.Enabled := available
    BtnDelete.Enabled := available
    BtnDelay.Enabled := available
    BtnRemoveStep.Enabled := available
    BtnAddSteps.Enabled := available
    BtnSelectAllSteps.Enabled := available
    if IsObject(BtnImageClick)
        BtnImageClick.Enabled := available
    if IsObject(BtnWaitImage)
        BtnWaitImage.Enabled := available
    BtnConfigureImage.Enabled := available
    BtnRepeat.Enabled := available
    BtnRecordDropdown.Enabled := (!IsPlaying && !PickerOpen)
    BtnCopy.Enabled := available
    BtnMoveUp.Enabled := available
    BtnMoveDown.Enabled := available
    UpdateDashboard()
}

RenameSelected(*) {
    global IsRecording, IsPlaying, PickerOpen, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    answer := InputBox(UiText("Название действия:", "Macro name:"), UiText("Переименовать", "Rename"), "w400 h135", macro.name)
    if (answer.Result != "OK")
        return
    newName := Trim(answer.Value)
    if (newName = "") {
        MsgBox(UiText("Название не может быть пустым.", "Name cannot be empty."), "MouseMacro")
        return
    }
    macro.name := newName
    TrySaveAll()
    RefreshList(macro.id)
    StatusText.Text := UiText("Действие переименовано.", "Macro renamed.")
}

RebindSelected(*) {
    global IsRecording, IsPlaying, PickerOpen
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if IsObject(macro)
        ShowKeyPicker(UiText("Переназначить клавишу", "Change hotkey"), macro.id, macro.key)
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
    StatusText.Text := saved ? UiText("Новая клавиша действия «", "New hotkey for «") macro.name "»: " newKey
        : UiText("Клавиша не изменена: не удалось сохранить INI.", "Hotkey unchanged: could not save INI.")
}

DeleteSelected(*) {
    global IsRecording, IsPlaying, PickerOpen, Macros, SelectedId, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    if (MsgBox(UiText("Удалить действие «", "Delete macro «") macro.name UiText("» вместе со всеми шагами?", "» with all its steps?"), "MouseMacro", "YesNo Icon?") != "Yes")
        return
    removedAt := 0
    for index, item in Macros {
        if (item.id = macro.id) {
            removedAt := index
            break
        }
    }
    if !removedAt
        return
    try Hotkey(macro.key, "Off")
    Macros.RemoveAt(removedAt)
    SelectedId := 0
    saved := TrySaveAll()
    if !saved {
        Macros.InsertAt(removedAt, macro)
        SelectedId := macro.id
        try Hotkey(macro.key, "On")
    }
    RefreshList(saved ? 0 : macro.id)
    StatusText.Text := saved ? UiText("Действие удалено.", "Macro deleted.") : UiText("Удаление отменено: сохранить INI не удалось.", "Deletion canceled: could not save INI.")
}

CopySelected(*) {
    global IsRecording, IsPlaying, PickerOpen, PendingCopyId
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    PendingCopyId := macro.id
    ShowKeyPicker(UiText("Горячая клавиша для копии", "Hotkey for the copy"), -1)
}

CommitCopy(key) {
    global PendingCopyId, Macros, NextId, SelectedId, StatusText
    original := FindById(PendingCopyId)
    PendingCopyId := 0
    if !IsObject(original)
        return
    copiedEvents := []
    for event in original.events
        copiedEvents.Push(event.Clone())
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
    StatusText.Text := saved ? UiText("Создана копия макроса: ", "Macro copy created: ") copy.name : UiText("Копирование отменено: не удалось сохранить INI.", "Copy canceled: could not save INI.")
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
    global StepUndoHistory, IsRecording, IsPlaying, PickerOpen, SelectedId, StepLV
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
        if StepLV.GetCount()
            StepLV.Modify(1, "Select Focus Vis")
        WebReport(UiText("Последнее изменение шагов отменено.", "Last step edit undone."))
        return
    }
    WebReport(UiText("Нет изменений шагов для отмены.", "No step edits to undo."))
}

DuplicateSelectedSteps(*) {
    global IsRecording, IsPlaying, PickerOpen, StepLV
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    rows := []
    row := 0
    while (row := StepLV.GetNext(row))
        rows.Push(row)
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
    StepLV.Modify(0, "-Select")
    Loop rows.Length
        StepLV.Modify(rows[rows.Length] + A_Index, "Select" (A_Index = 1 ? " Focus Vis" : ""))
    WebReport(UiText("Дублировано шагов: ", "Duplicated steps: ") rows.Length UiText(". Копии добавлены после последнего выделенного шага.", ". Copies inserted after the last selected step."))
}

MoveStep(direction) {
    global IsRecording, IsPlaying, PickerOpen, StepLV, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    row := StepLV.GetNext()
    if (!row || StepLV.GetNext(row)) {
        MsgBox(UiText("Для перемещения выбери ровно один шаг.", "Select exactly one step to move."), "MouseMacro")
        return
    }
    targetRow := row + direction
    if (targetRow < 1 || targetRow > macro.events.Length)
        return
    before := CloneMacroSteps(macro.events)
    item := macro.events[row]
    macro.events[row] := macro.events[targetRow]
    macro.events[targetRow] := item
    saved := CommitStepChange(macro, before)
    RefreshSteps()
    StepLV.Modify(saved ? targetRow : row, "Select Focus Vis")
    StatusText.Text := saved ? UiText("Шаг перемещён. Его задержка перемещена вместе с ним.", "Step moved along with its delay.") : UiText("Не удалось сохранить перемещение — изменение отменено.", "Could not save the move — change reverted.")
}

; New image commands are implemented with native AutoHotkey v2 ImageSearch,
; not with code or binary components from Pulover's Macro Creator.
StepKind(event) {
    return HasProp(event, "type") ? event.type : "click"
}

ConfigureRepeats(*) {
    global IsRecording, IsPlaying, PickerOpen, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    oldCount := HasProp(macro, "repeat") ? macro.repeat : 1
    answer := InputBox(UiText("Сколько раз выполнять ВСЮ последовательность?`nОт 1 до 1000. F9 — досрочная остановка.", "How many times should the entire sequence run?`n1 to 1000. F9 stops playback."),
        UiText("Повторы действия", "Macro repeats"), "w410 h160", oldCount)
    if (answer.Result != "OK")
        return
    newCount := Trim(answer.Value)
    if (!RegExMatch(newCount, "^\d+$") || newCount + 0 < 1 || newCount + 0 > 1000) {
        MsgBox(UiText("Укажи целое число от 1 до 1000.", "Enter an integer from 1 to 1000."), "MouseMacro")
        return
    }
    macro.repeat := Floor(newCount + 0)
    saved := TrySaveAll()
    RefreshList(macro.id)
    StatusText.Text := saved ? UiText("Повторов для «", "Repeats for «") macro.name "»: " macro.repeat : UiText("Повторы изменены в памяти, но не сохранены.", "Repeats changed in memory but not saved.")
}

; Add a new image step immediately after the only selected row, or at the end.
; Existing event data and its timing remain unchanged.
OpenImageEditor(kind, row := 0) {
    global WebGui
    global MainGui, PickerOpen, IsRecording, IsPlaying, StepLV
    if (PickerOpen || IsRecording || IsPlaying)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    if (kind != "wait_image")
        return

    original := ""
    if row {
        if (row > macro.events.Length || StepKind(macro.events[row]) != kind)
            return
        original := macro.events[row]
    } else {
        selection := StepLV.GetNext()
        if (selection && StepLV.GetNext(selection)) {
            MsgBox(UiText("Выбери один шаг для вставки после него или сними выделение для вставки в конец.", "Select one step to insert after or clear selection to append."), "MouseMacro")
            return
        }
    }
    insertAfter := row ? 0 : StepLV.GetNext()
    PickerOpen := true
    UpdateButtons()

    title := kind = "image_click" ? UiText("Клик по изображению", "Image click") : UiText("Ожидание изображения", "Wait for image")
    dlg := Gui("+Owner" WebGui.Hwnd, title)
    dlg.BackColor := "F5F7FA"
    dlg.SetFont("s9 c17212C", "Segoe UI")
    dlg.AddText("x16 y14 w440 h19", UiText("Файл изображения:", "Image file:"))
    pathCtrl := dlg.AddEdit("x16 y39 w334 h25", IsObject(original) ? original.image : "")
    chooseBtn := dlg.AddButton("x358 y38 w96 h27", UiText("Обзор...", "Browse..."))

    dlg.AddText("x16 y75 w438 h64 BackgroundE8EDF4")
    previewText := dlg.AddText("x119 y94 w325 h30 BackgroundTrans c56657D",
        UiText("Предпросмотр выбранного образца PNG, BMP или JPG", "Preview the selected PNG, BMP or JPG template"))
    previewState := {picture: "", label: previewText}
    chooseBtn.OnEvent("Click", (*) => BrowseTemplate(pathCtrl, dlg, previewState))
    pathCtrl.OnEvent("LoseFocus", (*) => UpdateImagePreview(dlg, previewState, pathCtrl.Value))

    dlg.AddText("x16 y153 w215 h18", UiText("Максимальное ожидание, мс:", "Maximum wait, ms:"))
    timeoutCtrl := dlg.AddEdit("x16 y176 w116 h25 Number", IsObject(original) ? original.timeout : (kind = "image_click" ? 0 : 10000))
    dlg.AddText("x138 y181 w84 h18 c627087", "0–60000")
    dlg.AddText("x242 y153 w212 h18", UiText("Допуск различий цвета:", "Color tolerance:"))
    variationCtrl := dlg.AddEdit("x242 y176 w87 h25 Number", IsObject(original) ? original.variation : 0)
    dlg.AddText("x336 y181 w92 h18 c627087", "0–255")

    buttonCtrl := ""
    if (kind = "image_click") {
        dlg.AddText("x16 y213 w210 h18", UiText("Кнопка мыши:", "Mouse button:"))
        buttonCtrl := dlg.AddDropDownList("x16 y235 w185", [UiText("Левая", "Left"), UiText("Правая", "Right"), UiText("Средняя", "Middle")])
        oldButton := IsObject(original) ? original.button : "LButton"
        buttonCtrl.Choose(oldButton = "RButton" ? 2 : oldButton = "MButton" ? 3 : 1)
    }
    hint := kind = "image_click" ? UiText("Если образец не найден — пропустить клик.", "Skip the click if the template is not found.") : UiText("Если образец не появился вовремя — остановить макрос.", "Stop the macro if the template does not appear in time.")
    dlg.AddText("x16 y273 w438 h37 c42648A BackgroundEAF2FE", "  " hint)
    saveBtn := dlg.AddButton("x245 y323 w111 h29 Default", UiText("Сохранить", "Save"))
    cancelBtn := dlg.AddButton("x365 y323 w89 h29", UiText("Отмена", "Cancel"))
    saveBtn.OnEvent("Click", (*) => CommitImageStep(dlg, macro.id, kind, row, insertAfter,
        pathCtrl, timeoutCtrl, variationCtrl, buttonCtrl))
    cancelBtn.OnEvent("Click", (*) => CloseImageEditor(dlg))
    dlg.OnEvent("Close", (*) => CloseImageEditor(dlg))
    dlg.OnEvent("Escape", (*) => CloseImageEditor(dlg))
    dlg.Show("w470 h365 Center")
    if IsObject(original)
        UpdateImagePreview(dlg, previewState, original.image)
}

UpdateImagePreview(dlg, previewState, candidate) {
    full := ResolveTemplatePath(Trim(candidate, ' "'))
    if (full = "" || !FileExist(full)) {
        previewState.label.Text := UiText("Файл не выбран или не найден", "File not selected or not found")
        if IsObject(previewState.picture)
            previewState.picture.Visible := false
        return
    }
    SplitPath(full, &filename, , &ext)
    if !InStr("|png|bmp|jpg|jpeg|", "|" StrLower(ext) "|") {
        previewState.label.Text := UiText("Поддерживаются PNG, BMP и JPG", "PNG, BMP and JPG supported")
        if IsObject(previewState.picture)
            previewState.picture.Visible := false
        return
    }
    previewState.label.Text := filename UiText("`nОбразец будет сохранён рядом со скриптом", "`nTemplate will be saved next to the script")
    try {
        if IsObject(previewState.picture) {
            previewState.picture.Value := "*w86 *h50 " full
            previewState.picture.Visible := true
        } else {
            previewState.picture := dlg.AddPicture("x24 y81 w86 h50", full)
        }
    }
}

EditImageStep(*) {
    global IsRecording, IsPlaying, PickerOpen, StepLV
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    row := StepLV.GetNext()
    if (!row || StepLV.GetNext(row)) {
        MsgBox(UiText("Выбери ровно один шаг с картинкой, чтобы изменить его настройки.", "Select exactly one image step to edit its settings."), "MouseMacro")
        return
    }
    kind := StepKind(macro.events[row])
    if (kind = "click" || kind = "wheel") {
        MsgBox(UiText("Для кликов и прокрутки используй редактор шага в главном окне.", "Use the main window's step editor for clicks and scrolling."), "MouseMacro")
        return
    }
    OpenImageEditor(kind, row)
}

BrowseTemplate(pathCtrl, dlg := "", previewState := "") {
    ; 1 = existing file, single selection; 3 would allow multiple files.
    chosen := FileSelect(1, , UiText("Выбрать изображение кнопки", "Select button image"), UiText("Изображения (*.png; *.bmp; *.jpg; *.jpeg)", "Images (*.png; *.bmp; *.jpg; *.jpeg)"))
    if (chosen != "") {
        pathCtrl.Value := chosen
        if IsObject(dlg) && IsObject(previewState)
            UpdateImagePreview(dlg, previewState, chosen)
    }
}

CloseImageEditor(dlg) {
    global PickerOpen
    if !PickerOpen
        return
    PickerOpen := false
    dlg.Destroy()
    UpdateButtons()
}

CommitImageStep(dlg, macroId, kind, row, insertAfter, pathCtrl, timeoutCtrl, variationCtrl, buttonCtrl) {
    global StatusText, StepLV
    macro := FindById(macroId)
    if !IsObject(macro)
        return
    rawPath := Trim(pathCtrl.Value, ' "')
    timeoutText := Trim(timeoutCtrl.Value)
    variationText := Trim(variationCtrl.Value)
    if (!RegExMatch(timeoutText, "^\d+$") || (timeoutText + 0) > 60000) {
        MsgBox(UiText("Ожидание должно быть целым числом от 0 до 60000 мс.", "Wait must be an integer from 0 to 60000 ms."), "MouseMacro")
        return
    }
    if (!RegExMatch(variationText, "^\d+$") || (variationText + 0) > 255) {
        MsgBox(UiText("Допуск цвета должен быть целым числом от 0 до 255.", "Color tolerance must be an integer from 0 to 255."), "MouseMacro")
        return
    }
    sourcePath := ResolveTemplatePath(rawPath)
    if (sourcePath = "" || !FileExist(sourcePath)) {
        MsgBox(UiText("Файл картинки не найден. Выбери существующий PNG, BMP или JPG.", "Image file not found. Select an existing PNG, BMP or JPG."), "MouseMacro")
        return
    }
    SplitPath(sourcePath, , , &ext)
    if !InStr("|png|bmp|jpg|jpeg|", "|" StrLower(ext) "|") {
        MsgBox(UiText("Для образца выбери PNG, BMP или JPG.", "Choose a PNG, BMP or JPG template."), "MouseMacro")
        return
    }
    ; Validate the image before copying it or modifying the saved macro.
    try {
        imageSize := GetTemplateSize(sourcePath)
    } catch as err {
        MsgBox(UiText("Не удалось прочитать изображение:`n", "Could not read the image:`n") err.Message, "MouseMacro")
        return
    }
    if (imageSize.w < 1 || imageSize.h < 1) {
        MsgBox(UiText("Неверный размер изображения.", "Invalid image dimensions."), "MouseMacro")
        return
    }
    original := row ? macro.events[row] : ""
    if (IsObject(original) && ResolveTemplatePath(original.image) = sourcePath) {
        storedPath := original.image
    } else {
        try storedPath := StoreTemplate(sourcePath)
        catch as err {
            MsgBox(UiText("Не удалось сохранить образец рядом со скриптом:`n", "Could not save the template next to the script:`n") err.Message, "MouseMacro")
            return
        }
    }
    delay := row ? original.delay : 0
    action := {type: kind, delay: delay, image: storedPath,
        timeout: Floor(timeoutText + 0), variation: Floor(variationText + 0)}
    if (kind = "image_click")
        action.button := ["LButton", "RButton", "MButton"][buttonCtrl.Value]
    if row {
        macro.events[row] := action
        modifiedRow := row
    } else {
        modifiedRow := insertAfter ? insertAfter + 1 : macro.events.Length + 1
        macro.events.InsertAt(modifiedRow, action)
    }
    CloseImageEditor(dlg)
    saved := TrySaveAll()
    RefreshList(macro.id)
    StepLV.Modify(modifiedRow, "Select Focus Vis")
    StatusText.Text := saved ? UiText("Шаг с поиском изображения сохранён. F9 — остановка макроса.", "Image search step saved. F9 — stop macro.")
        : UiText("Шаг добавлен в память, но не сохранён на диск.", "Step added in memory but not saved to disk.")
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
    global IsRecording, IsPlaying, PickerOpen, StepLV, StatusText
    if (IsRecording || IsPlaying || PickerOpen || StepLV.GetCount() = 0)
        return
    StepLV.Modify(0, "Select")
    StatusText.Text := UiText("Выделены все шаги. Нажми «Изменить паузы», чтобы установить общую задержку.", "All steps selected. Click Edit delays to set a common delay.")
}

EditDelay(row := 0) {
    global WebGui
    global IsRecording, IsPlaying, PickerOpen, StepLV
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return

    rows := []
    if (row > 0) {
        if (row > macro.events.Length)
            return
        rows.Push(row)
    } else {
        selectedRow := 0
        while (selectedRow := StepLV.GetNext(selectedRow))
            rows.Push(selectedRow)
    }
    if (rows.Length = 0) {
        MsgBox(UiText("Выбери один или несколько шагов в таблице. Можно использовать Ctrl или Shift.", "Select one or more steps in the table. Use Ctrl or Shift."), "MouseMacro")
        return
    }

    firstDelay := macro.events[rows[1]].delay
    shared := true
    for selectedRow in rows {
        if (macro.events[selectedRow].delay != firstDelay) {
            shared := false
            break
        }
    }
    PickerOpen := true
    UpdateButtons()
    dlg := Gui("+Owner" WebGui.Hwnd, UiText("Изменить паузу", "Edit delay"))
    dlg.BackColor := "F5F7FA"
    dlg.SetFont("s9 c17212C", "Segoe UI")
    dlg.AddText("x18 y17 w335 h22", rows.Length = 1
        ? UiText("Пауза ПЕРЕД шагом №", "Delay BEFORE step #") rows[1] ":" : UiText("Общая пауза ПЕРЕД ", "Common delay BEFORE ") rows.Length UiText(" выбранными шагами:", " selected steps:"))
    delayInput := dlg.AddEdit("x18 y47 w130 h27 Number", shared ? firstDelay : "")
    dlg.AddUpDown("Range0-600000", shared ? firstDelay : 0)
    dlg.AddText("x166 y52 w45 h18", UiText("мс", "ms"))
    dlg.AddText("x18 y85 w336 h36 c627087", UiText("1000 мс = 1 секунда. Допустимые значения: 0–600000.", "1000 ms = 1 second. Allowed range: 0–600000."))
    if !shared
        dlg.AddText("x18 y116 w336 h22 c42648A", UiText("У выделенных шагов разные паузы. Введи новое значение.", "Selected steps have different delays. Enter a new value."))
    apply := dlg.AddButton("x162 y153 w96 h28 Default", UiText("Применить", "Apply"))
    cancel := dlg.AddButton("x267 y153 w86 h28", UiText("Отмена", "Cancel"))
    apply.OnEvent("Click", (*) => ApplyDelayEditor(dlg, macro.id, rows, delayInput))
    cancel.OnEvent("Click", (*) => CloseDelayEditor(dlg))
    dlg.OnEvent("Close", (*) => CloseDelayEditor(dlg))
    dlg.OnEvent("Escape", (*) => CloseDelayEditor(dlg))
    dlg.Show("w370 h197 Center")
}

CloseDelayEditor(dlg) {
    global PickerOpen
    if !PickerOpen
        return
    PickerOpen := false
    dlg.Destroy()
    UpdateButtons()
}

ApplyDelayEditor(dlg, macroId, rows, input) {
    global StatusText, StepLV
    macro := FindById(macroId)
    if !IsObject(macro)
        return
    raw := Trim(input.Value)
    if (!RegExMatch(raw, "^\d+$") || (raw + 0) > 600000) {
        MsgBox(UiText("Введи целое число от 0 до 600000 миллисекунд.", "Enter an integer from 0 to 600000 milliseconds."), "MouseMacro")
        return
    }
    newDelay := Floor(raw + 0)
    for row in rows {
        macro.events[row].delay := newDelay
        StepLV.Modify(row, "Col3", newDelay UiText(" мс", " ms"))
    }
    CloseDelayEditor(dlg)
    saved := TrySaveAll()
    StatusText.Text := saved
        ? UiText("Пауза перед ", "Delay before ") rows.Length UiText(" шаг(ами) установлена на ", " step(s) set to ") newDelay UiText(" мс.", " ms.")
        : UiText("Паузы изменены в памяти, но не сохранены в MouseMacro.ini.", "Delays changed in memory but not saved to MouseMacro.ini.")
}

RemoveStep(*) {
    global IsRecording, IsPlaying, PickerOpen, StepLV, StatusText
    if (IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return

    ; Multi-selection is supported: delete from the end to avoid shifting indices.
    rows := []
    row := 0
    while (row := StepLV.GetNext(row))
        rows.Push(row)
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
    StepLV.Modify(Min(rows[1], macro.events.Length), "Select Focus Vis")
    StatusText.Text := saved
        ? (rows.Length = 1 ? UiText("Шаг удалён.", "Step deleted.") : UiText("Удалено шагов: ", "Deleted steps: ") rows.Length ".") UiText(" Паузы до следующих шагов сохранены.", " Delays before remaining steps preserved.")
        : UiText("Удаление отменено: изменения не удалось сохранить в MouseMacro.ini.", "Deletion canceled: could not save changes to MouseMacro.ini.")
}

PlaySelected(*) {
    global SelectedId
    if SelectedId
        PlayById(SelectedId)
}

