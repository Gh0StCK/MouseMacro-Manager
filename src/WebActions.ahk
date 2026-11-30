WebAction(view, command, a := "", b := "", c := "", d := "", e := "", f := "", g := "", h := "") {
    global SelectedId, Macros, MacroLV, StepLV, StatusText
    global IsRecording, IsPlaying, PickerOpen, PendingCopyId, WebGui, WebLastState
    try {
        switch command {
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
                        WebReport(saved ? "Макрос переименован." : "Переименование отменено: не удалось сохранить INI.")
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
                    WebReport(saved ? "Макрос удалён." : "Удаление отменено: не удалось сохранить INI.")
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
                            WebReport("Число повторов не изменено: сохранить INI не удалось.")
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
                path := FileSelect(1,, "Выбери файл образца", "Изображения (*.png; *.bmp; *.jpg; *.jpeg)")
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
                MsgBox("Запись: Ctrl+Alt+R. Отмена записи: Ctrl+Alt+Esc. Аварийная остановка воспроизведения: F9.`n`nЗаписываются клики и прокрутка колеса вверх/вниз (с координатами и паузами). «Редактировать шаг» меняет координаты и действие мыши. «Изменить паузы» работает сразу с несколькими шагами. Ожидание изображения останавливает макрос по тайм-ауту.", "MouseMacro")
        }
    } catch as err {
        WebReport("Ошибка: " err.Message)
    }
    PublishWebState()
}

WebEditClick(rowRaw, xRaw, yRaw, buttonRaw, delayRaw) {
    global StepLV, WebGui
    macro := GetSelected()
    if !IsObject(macro)
        return
    if !(rowRaw ~= "^\d+$") || Integer(rowRaw) < 1 || Integer(rowRaw) > macro.events.Length
        return WebReport("Шаг не найден.")
    row := Integer(rowRaw)
    if (StepKind(macro.events[row]) != "click" && StepKind(macro.events[row]) != "wheel")
        return WebReport("Редактировать координаты можно только у кликов и прокрутки.")
    if !(xRaw ~= "^-?\d+$") || !(yRaw ~= "^-?\d+$")
        return WebReport("Координаты должны быть целыми числами.")
    if Abs(Integer(xRaw)) > 100000 || Abs(Integer(yRaw)) > 100000
        return WebReport("Координаты должны находиться в диапазоне от -100000 до 100000.")
    if !(delayRaw ~= "^\d+$") || Integer(delayRaw) > 600000
        return WebReport("Пауза должна быть в диапазоне от 0 до 600000 мс.")
    if !InStr("|LButton|RButton|MButton|WheelUp|WheelDown|", "|" buttonRaw "|")
        return WebReport("Недопустимое действие мыши.")

    before := CloneMacroSteps(macro.events)
    if (buttonRaw = "WheelUp" || buttonRaw = "WheelDown")
        macro.events[row] := {type: "wheel", delay: Integer(delayRaw), button: buttonRaw,
            x: Integer(xRaw), y: Integer(yRaw)}
    else
        macro.events[row] := {delay: Integer(delayRaw), button: buttonRaw,
            x: Integer(xRaw), y: Integer(yRaw)}
    if !CommitStepChange(macro, before) {
        StepLV.Modify(row, "Select Focus Vis")
        return WebReport("Изменение не сохранено; прежние значения восстановлены.")
    }
    RefreshSteps()
    StepLV.Modify(row, "Select Focus Vis")
    WebReport("Шаг №" row " обновлён: " buttonRaw " (" xRaw ", " yRaw "), пауза " delayRaw " мс.")
    try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

WebSetDelay(value) {
    global StepLV
    macro := GetSelected()
    if !IsObject(macro)
        return
    if !(value ~= "^\d+$") || Integer(value) > 600000 {
        WebReport("Пауза должна быть числом от 0 до 600000 мс.")
        return
    }
    rows := []
    row := 0
    while (row := StepLV.GetNext(row))
        rows.Push(row)
    if (rows.Length = 0) {
        WebReport("Сначала выдели один или несколько шагов.")
        return
    }
    before := CloneMacroSteps(macro.events)
    for row in rows
        macro.events[row].delay := Integer(value)
    saved := CommitStepChange(macro, before)
    RefreshSteps()
    for row in rows
        StepLV.Modify(row, "Select")
    WebReport(saved ? "Задержка обновлена для " rows.Length " шаг(ов)." : "Паузы не изменены: сохранение INI не удалось.")
}

WebSaveImage(kind, rawPath, timeoutRaw, variationRaw, mouseButton, delayRaw, editRowRaw) {
    global StepLV, WebGui
    macro := GetSelected()
    if !IsObject(macro)
        return
    if (kind != "wait_image") {
        WebReport("Клик по изображению удалён. Доступно только ожидание изображения.")
        return
    }
    if !(timeoutRaw ~= "^\d+$") || Integer(timeoutRaw) > 60000
        return WebReport("Ожидание: от 0 до 60000 мс.")
    if !(variationRaw ~= "^\d+$") || Integer(variationRaw) > 255
        return WebReport("Допуск цвета: от 0 до 255.")
    if !(delayRaw ~= "^\d+$") || Integer(delayRaw) > 600000
        return WebReport("Пауза: от 0 до 600000 мс.")
    path := ResolveTemplatePath(Trim(rawPath, ' "'))
    if !FileExist(path)
        return WebReport("Файл образца не найден.")
    SplitPath(path, , , &ext)
    if !InStr("|png|bmp|jpg|jpeg|", "|" StrLower(ext) "|")
        return WebReport("Допустимы только PNG, BMP, JPG.")
    try {
        size := GetTemplateSize(path)
        if (size.w < 1 || size.h < 1)
            throw Error("Файл не является изображением.")
    } catch as err {
        return WebReport("Не удалось прочитать изображение: " err.Message)
    }
    row := (editRowRaw ~= "^\d+$") ? Integer(editRowRaw) : 0
    if (row < 1 || row > macro.events.Length)
        row := 0
    if !row {
        if (macro.events.Length >= 10000)
            return WebReport("Нельзя добавить шаг: достигнут предел 10000 шагов.")
        selectedRow := StepLV.GetNext()
        if (selectedRow && StepLV.GetNext(selectedRow))
            return WebReport("Для вставки выбери один шаг или сними выделение.")
    }
    if row {
        prev := macro.events[row]
        if (StepKind(prev) = "click" || StepKind(prev) = "wheel")
            return WebReport("Редактирование образца доступно только шагам с изображением.")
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
    WebReport(saved ? "Шаг ожидания изображения сохранён." : "Шаг не изменён: сохранить INI не удалось.")
    if saved
        try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

WebTestImage(rawPath, rawVariation) {
    global WebGui, IsRecording, IsPlaying, PickerOpen
    if (IsRecording || IsPlaying || PickerOpen)
        return WebReport("Проверка доступна только когда макрос не выполняется.")
    if !(rawVariation ~= "^\d+$") || Integer(rawVariation) > 255
        return WebReport("Допуск цвета: от 0 до 255.")
    path := ResolveTemplatePath(Trim(rawPath, ' "'))
    if !FileExist(path)
        return WebReport("Сначала выбери существующий файл изображения.")
    SplitPath(path, , , &ext)
    if !InStr("|png|bmp|jpg|jpeg|", "|" StrLower(ext) "|")
        return WebReport("Для проверки поддерживаются PNG, BMP и JPG.")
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
        WebReport("Ошибка проверки изображения: " errText)
    else if wasFound
        WebReport("Образец найден на экране: X=" foundX ", Y=" foundY ". Клик не выполнялся.")
    else
        WebReport("Образец на экране не найден. Проверь масштаб и допуск цвета.")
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
