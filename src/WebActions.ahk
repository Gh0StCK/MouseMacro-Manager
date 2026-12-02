WebAction(view, command, a := "", b := "", c := "", d := "", e := "", f := "", g := "", h := "") {
    global SelectedId, Macros, MacroLV, StepLV, StatusText
    global IsRecording, IsPlaying, PickerOpen, PendingCopyId, WebGui, WebLastState
    try {
        switch command {
            case "setLanguage":
                SetInterfaceLanguage(String(a))
            case "checkUpdate":
                CheckAppUpdates()
            case "applyUpdate":
                ApplyAppUpdate()
            case "ready":
                WebLastState := ""
                PublishWebState()
            case "picker":
                PickerOpen := (String(a) = "on")
                for macro in Macros {
                    try Hotkey(macro.key, PickerOpen ? "Off" : "On")
                }
            case "selectMacro":
                id := Integer(a)
                if !IsObject(FindById(id))
                    return
                SelectedId := id
                for index, macro in Macros {
                    if (macro.id = id) {
                        MacroLV.Modify(0, "-Select")
                        MacroLV.Modify(index, "Select Focus Vis")
                        break
                    }
                }
                RefreshSteps()
            case "selectSteps":
                StepLV.Modify(0, "-Select")
                for val in StrSplit(String(a), ",") {
                    if (val ~= "^\d+$" && Integer(val) >= 1 && Integer(val) <= StepLV.GetCount())
                        StepLV.Modify(Integer(val), "Select")
                }
            case "startRecording":
                if !IsRecording && !IsPlaying && !PickerOpen {
                    if !CheckKey(String(a))
                        return
                    BeginNewRecording(String(a))
                }
            case "finishRecording":
                FinishRecording()
            case "cancelRecording":
                CancelRecording()
            case "recordExtra":
                AddStepsToSelected()
            case "play":
                ; Return the synchronous WebView2 bridge callback before executing
                ; a possibly long macro; F9 and UI state remain responsive.
                if !IsRecording && !IsPlaying && !PickerOpen
                    SetTimer(PlaySelected, -30)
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
                        WebReport(saved ? UiText("Макрос переименован.", "Macro renamed.") : UiText("Переименование отменено: не удалось сохранить INI.", "Rename canceled: could not save INI."))
                    }
                }
            case "rekey":
                if !IsRecording && !IsPlaying && !PickerOpen && CheckKey(String(a), SelectedId)
                    ApplyNewKey(SelectedId, String(a))
            case "copy":
                if !IsRecording && !IsPlaying && !PickerOpen && CheckKey(String(a)) {
                    PendingCopyId := SelectedId
                    CommitCopy(String(a))
                }
            case "deleteMacro":
                if !IsRecording && !IsPlaying && !PickerOpen {
                    macro := GetSelected()
                    if !IsObject(macro)
                        return
                    removedIndex := 0
                    for index, item in Macros {
                        if (item.id = macro.id) {
                            removedIndex := index
                            break
                        }
                    }
                    if !removedIndex
                        return
                    try Hotkey(macro.key, "Off")
                    Macros.RemoveAt(removedIndex)
                    SelectedId := 0
                    saved := TrySaveAll()
                    if !saved {
                        Macros.InsertAt(removedIndex, macro)
                        SelectedId := macro.id
                        try Hotkey(macro.key, "On")
                    }
                    RefreshList(saved ? 0 : macro.id)
                    WebReport(saved ? UiText("Макрос удалён.", "Macro deleted.") : UiText("Удаление отменено: не удалось сохранить INI.", "Deletion canceled: could not save INI."))
                }
            case "repeat":
                if !IsRecording && !IsPlaying && !PickerOpen && String(a) ~= "^\d+$" {
                    count := Integer(a)
                    macro := GetSelected()
                    if IsObject(macro) && count >= 1 && count <= 1000 {
                        previousRepeat := macro.repeat
                        macro.repeat := count
                        saved := TrySaveAll()
                        if !saved
                            macro.repeat := previousRepeat
                        RefreshList(macro.id)
                        if !saved
                            WebReport(UiText("Число повторов не изменено: сохранить INI не удалось.", "Repeat count unchanged: could not save INI."))
                    }
                }
            case "delay":
                if !IsRecording && !IsPlaying && !PickerOpen
                    WebSetDelay(String(a))
            case "editClick":
                if !IsRecording && !IsPlaying && !PickerOpen
                    WebEditClick(String(a), String(b), String(c), String(d), String(e))
            case "selectAll":
                SelectAllSteps()
            case "deleteStep":
                RemoveStep()
            case "duplicateStep":
                DuplicateSelectedSteps()
            case "undoStep":
                UndoStepChange()
            case "moveUp":
                MoveStep(-1)
            case "moveDown":
                MoveStep(1)
            case "browseImage":
                path := FileSelect(1,, UiText("Выбери файл образца", "Select template file"), UiText("Изображения (*.png; *.bmp; *.jpg; *.jpeg)", "Images (*.png; *.bmp; *.jpg; *.jpeg)"))
                if (path != "") {
                    photo := ""
                    try photo := WebImageDataUri(path)
                    WebGui.PostWebMessageAsJson('{"type":"imagePicked","path":' WebJsonQuote(path)
                        . ',"preview":' WebJsonQuote(photo) '}')
                }
            case "previewImage":
                path := ResolveTemplatePath(String(a))
                if FileExist(path) {
                    photo := ""
                    try photo := WebImageDataUri(path)
                    WebGui.PostWebMessageAsJson('{"type":"imagePicked","path":' WebJsonQuote(String(a))
                        . ',"preview":' WebJsonQuote(photo) '}')
                }
            case "imageSave":
                if !IsRecording && !IsPlaying && !PickerOpen
                    WebSaveImage(String(a), String(b), String(c), String(d), String(e), String(f), String(g))
            case "testImage":
                ; Do not hide WebView during a synchronous JS-to-AHK callback.
                ; Schedule the probe immediately after the bridge call returns.
                SetTimer(WebTestImage.Bind(String(a), String(b)), -30)
            case "exit":
                ExitManager()
            case "help":
                MsgBox(UiText("Запись: Ctrl+Alt+R. Отмена записи: Ctrl+Alt+Esc. Аварийная остановка воспроизведения: F9.`n`nЗаписываются клики и прокрутка колеса вверх/вниз (с координатами и паузами). «Редактировать шаг» меняет координаты и действие мыши. «Изменить паузы» работает сразу с несколькими шагами. Ожидание изображения останавливает макрос по тайм-ауту.", "Recording: Ctrl+Alt+R. Cancel recording: Ctrl+Alt+Esc. Emergency playback stop: F9.`n`nClicks and wheel scrolling up/down are recorded with coordinates and delays. Edit step changes coordinates and mouse action. Edit delays works on multiple steps. Wait for image stops the macro on timeout."), "MouseMacro")
        }
    } catch as err {
        WebReport(UiText("Ошибка: ", "Error: ") err.Message)
    }
    PublishWebState()
}

WebEditClick(rowRaw, xRaw, yRaw, buttonRaw, delayRaw) {
    global StepLV, WebGui
    macro := GetSelected()
    if !IsObject(macro)
        return
    if !(rowRaw ~= "^\d+$") || Integer(rowRaw) < 1 || Integer(rowRaw) > macro.events.Length
        return WebReport(UiText("Шаг не найден.", "Step not found."))
    row := Integer(rowRaw)
    if (StepKind(macro.events[row]) != "click" && StepKind(macro.events[row]) != "wheel")
        return WebReport(UiText("Редактировать координаты можно только у кликов и прокрутки.", "Coordinates can only be edited for clicks and scrolling."))
    if !(xRaw ~= "^-?\d+$") || !(yRaw ~= "^-?\d+$")
        return WebReport(UiText("Координаты должны быть целыми числами.", "Coordinates must be integers."))
    if Abs(Integer(xRaw)) > 100000 || Abs(Integer(yRaw)) > 100000
        return WebReport(UiText("Координаты должны находиться в диапазоне от -100000 до 100000.", "Coordinates must be between -100000 and 100000."))
    if !(delayRaw ~= "^\d+$") || Integer(delayRaw) > 600000
        return WebReport(UiText("Пауза должна быть в диапазоне от 0 до 600000 мс.", "Delay must be between 0 and 600000 ms."))
    if !InStr("|LButton|RButton|MButton|WheelUp|WheelDown|", "|" buttonRaw "|")
        return WebReport(UiText("Недопустимое действие мыши.", "Invalid mouse action."))

    before := CloneMacroSteps(macro.events)
    if (buttonRaw = "WheelUp" || buttonRaw = "WheelDown")
        macro.events[row] := {type: "wheel", delay: Integer(delayRaw), button: buttonRaw,
            x: Integer(xRaw), y: Integer(yRaw)}
    else
        macro.events[row] := {delay: Integer(delayRaw), button: buttonRaw,
            x: Integer(xRaw), y: Integer(yRaw)}
    if !CommitStepChange(macro, before) {
        StepLV.Modify(row, "Select Focus Vis")
        return WebReport(UiText("Изменение не сохранено; прежние значения восстановлены.", "Change not saved; previous values restored."))
    }
    RefreshSteps()
    StepLV.Modify(row, "Select Focus Vis")
    WebReport(UiText("Шаг №", "Step #") row UiText(" обновлён: ", " updated: ") buttonRaw " (" xRaw ", " yRaw UiText("), пауза ", "), delay ") delayRaw UiText(" мс.", " ms."))
    try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

WebSetDelay(value) {
    global StepLV
    macro := GetSelected()
    if !IsObject(macro)
        return
    if !(value ~= "^\d+$") || Integer(value) > 600000 {
        WebReport(UiText("Пауза должна быть числом от 0 до 600000 мс.", "Delay must be a number from 0 to 600000 ms."))
        return
    }
    rows := []
    row := 0
    while (row := StepLV.GetNext(row))
        rows.Push(row)
    if (rows.Length = 0) {
        WebReport(UiText("Сначала выдели один или несколько шагов.", "Select one or more steps first."))
        return
    }
    before := CloneMacroSteps(macro.events)
    for row in rows
        macro.events[row].delay := Integer(value)
    saved := CommitStepChange(macro, before)
    RefreshSteps()
    for row in rows
        StepLV.Modify(row, "Select")
    WebReport(saved ? UiText("Задержка обновлена для ", "Delay updated for ") rows.Length UiText(" шаг(ов).", " step(s).") : UiText("Паузы не изменены: сохранение INI не удалось.", "Delays unchanged: could not save INI."))
}

WebSaveImage(kind, rawPath, timeoutRaw, variationRaw, mouseButton, delayRaw, editRowRaw) {
    global StepLV, WebGui
    macro := GetSelected()
    if !IsObject(macro)
        return
    if (kind != "wait_image") {
        WebReport(UiText("Клик по изображению удалён. Доступно только ожидание изображения.", "Image clicking was removed. Only Wait for image is available."))
        return
    }
    if !(timeoutRaw ~= "^\d+$") || Integer(timeoutRaw) > 60000
        return WebReport(UiText("Ожидание: от 0 до 60000 мс.", "Wait: 0 to 60000 ms."))
    if !(variationRaw ~= "^\d+$") || Integer(variationRaw) > 255
        return WebReport(UiText("Допуск цвета: от 0 до 255.", "Color tolerance: 0 to 255."))
    if !(delayRaw ~= "^\d+$") || Integer(delayRaw) > 600000
        return WebReport(UiText("Пауза: от 0 до 600000 мс.", "Delay: 0 to 600000 ms."))
    path := ResolveTemplatePath(Trim(rawPath, ' "'))
    if !FileExist(path)
        return WebReport(UiText("Файл образца не найден.", "Template file not found."))
    SplitPath(path, , , &ext)
    if !InStr("|png|bmp|jpg|jpeg|", "|" StrLower(ext) "|")
        return WebReport(UiText("Допустимы только PNG, BMP, JPG.", "Only PNG, BMP and JPG are supported."))
    try {
        size := GetTemplateSize(path)
        if (size.w < 1 || size.h < 1)
            throw Error(UiText("Файл не является изображением.", "The file is not an image."))
    } catch as err {
        return WebReport(UiText("Не удалось прочитать изображение: ", "Could not read the image: ") err.Message)
    }
    row := (editRowRaw ~= "^\d+$") ? Integer(editRowRaw) : 0
    if (row < 1 || row > macro.events.Length)
        row := 0
    if !row {
        if (macro.events.Length >= 10000)
            return WebReport(UiText("Нельзя добавить шаг: достигнут предел 10000 шагов.", "Cannot add a step: the 10,000-step limit was reached."))
        selectedRow := StepLV.GetNext()
        if (selectedRow && StepLV.GetNext(selectedRow))
            return WebReport(UiText("Для вставки выбери один шаг или сними выделение.", "Select one step for insertion or clear the selection."))
    }
    if row {
        prev := macro.events[row]
        if (StepKind(prev) = "click" || StepKind(prev) = "wheel")
            return WebReport(UiText("Редактирование образца доступно только шагам с изображением.", "Template editing is only available for image steps."))
        stored := (ResolveTemplatePath(prev.image) = path) ? prev.image : StoreTemplate(path)
    } else {
        stored := StoreTemplate(path)
    }
    before := CloneMacroSteps(macro.events)
    action := {type: kind, image: stored, timeout: Integer(timeoutRaw), variation: Integer(variationRaw), delay: Integer(delayRaw)}
    if (kind = "image_click")
        action.button := InStr("|LButton|RButton|MButton|", "|" mouseButton "|") ? mouseButton : "LButton"
    if row {
        macro.events[row] := action
    } else {
        row := selectedRow ? selectedRow + 1 : macro.events.Length + 1
        macro.events.InsertAt(row, action)
    }
    saved := CommitStepChange(macro, before)
    RefreshList(macro.id)
    StepLV.Modify(Min(row, macro.events.Length), "Select Focus Vis")
    WebReport(saved ? UiText("Шаг ожидания изображения сохранён.", "Wait for image step saved.") : UiText("Шаг не изменён: сохранить INI не удалось.", "Step unchanged: could not save INI."))
    if saved
        try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

WebTestImage(rawPath, rawVariation) {
    global WebGui, IsRecording, IsPlaying, PickerOpen
    if (IsRecording || IsPlaying || PickerOpen)
        return WebReport(UiText("Проверка доступна только когда макрос не выполняется.", "Testing is only available while no macro is running."))
    if !(rawVariation ~= "^\d+$") || Integer(rawVariation) > 255
        return WebReport(UiText("Допуск цвета: от 0 до 255.", "Color tolerance: 0 to 255."))
    path := ResolveTemplatePath(Trim(rawPath, ' "'))
    if !FileExist(path)
        return WebReport(UiText("Сначала выбери существующий файл изображения.", "Select an existing image file first."))
    SplitPath(path, , , &ext)
    if !InStr("|png|bmp|jpg|jpeg|", "|" StrLower(ext) "|")
        return WebReport(UiText("Для проверки поддерживаются PNG, BMP и JPG.", "PNG, BMP and JPG are supported for testing."))
    wasFound := false
    errText := ""
    foundX := 0
    foundY := 0
    try {
        ; The browser preview must not be included in the image-search area.
        WinHide("ahk_id " WebGui.Hwnd)
        Sleep(200)
        event := {image: path, variation: Integer(rawVariation), timeout: 0}
        wasFound := FindImageWithTimeout(event, &foundX, &foundY)
    } catch as err {
        errText := err.Message
    } finally {
        WebGui.Show()
    }
    if (errText != "")
        WebReport(UiText("Ошибка проверки изображения: ", "Image test error: ") errText)
    else if wasFound
        WebReport(UiText("Образец найден на экране: X=", "Template found on screen: X=") foundX ", Y=" foundY UiText(". Клик не выполнялся.", ". No click was performed."))
    else
        WebReport(UiText("Образец на экране не найден. Проверь масштаб и допуск цвета.", "Template not found on screen. Check scaling and color tolerance."))
}

WebImageDataUri(path) {
    SplitPath(path, , , &ext)
    format := StrLower(ext) = "png" ? "image/png" : (StrLower(ext) = "bmp" ? "image/bmp" : "image/jpeg")
    bytes := FileRead(path, "RAW")
    ; Preview cap protects the bridge from enormous multi-megabyte resources.
    if bytes.Size > 1500000
        return ""
    flags := 0x40000001 ; CRYPT_STRING_BASE64 | CRYPT_STRING_NOCRLF
    chars := 0
    if !DllCall("Crypt32\CryptBinaryToStringW", "ptr", bytes.Ptr, "uint", bytes.Size, "uint", flags, "ptr", 0, "uint*", &chars)
        return ""
    output := Buffer(chars * 2, 0)
    if !DllCall("Crypt32\CryptBinaryToStringW", "ptr", bytes.Ptr, "uint", bytes.Size, "uint", flags, "ptr", output.Ptr, "uint*", &chars)
        return ""
    return "data:" format ";base64," StrGet(output.Ptr, "UTF-16")
}
