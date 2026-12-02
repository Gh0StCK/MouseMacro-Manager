WebWindowIsActive() {
    global WebGui
    return IsObject(WebGui) && WinActive("ahk_id " WebGui.Hwnd)
}

MouseHotkeyModifiers() {
    ; Include Win in captured combinations so protected Win+mouse shortcuts
    ; are rejected instead of silently being saved as a plain mouse button.
    return ((GetKeyState("LWin", "P") || GetKeyState("RWin", "P")) ? "#" : "")
        . (GetKeyState("Ctrl", "P") ? "^" : "")
        . (GetKeyState("Alt", "P") ? "!" : "")
        . (GetKeyState("Shift", "P") ? "+" : "")
}

OnWebSideButton(button) {
    global PickerOpen, IsRecording, IsPlaying, Macros, WebGui
    combo := MouseHotkeyModifiers() button
    if PickerOpen {
        ; Native AHK intercepts XButton before Chromium; send it to the key picker.
        try WebGui.PostWebMessageAsJson('{"type":"capturedHotkey","key":' WebJsonQuote(combo) '}')
        return
    }
    if (IsRecording || IsPlaying)
        return
    for macro in Macros {
        if (StrLower(macro.key) = StrLower(combo)) {
            PlayById(macro.id)
            return
        }
    }
    ; Without an assignment, pressing a side button INSIDE our window does nothing.
}

BuildGui() {
    global MainGui, MacroLV, StepLV, StatusText
    global BtnStart, BtnStop, BtnPlay, BtnRename, BtnRekey, BtnDelete, BtnDelay, BtnRemoveStep, BtnAddSteps, BtnSelectAllSteps
    global BtnImageClick, BtnWaitImage, BtnConfigureImage, BtnRepeat
    global MacroPanelTitle, TitleText, MacroInfoText, SelectionSummaryText, AddStepMenu
    global RecordMenu, BtnRecordDropdown, BtnCopy, BtnMoveUp, BtnMoveDown, RepeatEdit, RepeatSpin

    ; Native Windows controls are intentional: this light GUI follows the
    ; updated mockup without shipping a custom renderer or other dependencies.
    MainGui := Gui("-Resize", UiText("MouseMacro — менеджер действий", "MouseMacro — macro manager"))
    MainGui.BackColor := "F5F7FA"
    MainGui.SetFont("s9 c17212C", "Segoe UI")

    fileMenu := Menu()
    fileMenu.Add(UiText("Новая запись", "New recording"), (*) => StartRecordingPrompt())
    fileMenu.Add(UiText("Сохранить запись", "Save recording"), (*) => FinishRecording())
    fileMenu.Add(UiText("Отменить запись", "Cancel recording"), (*) => CancelRecording())
    fileMenu.Add()
    fileMenu.Add(UiText("Выход", "Exit"), (*) => ExitManager())

    macroMenu := Menu()
    macroMenu.Add(UiText("Воспроизвести", "Play"), (*) => PlaySelected())
    macroMenu.Add(UiText("Переименовать", "Rename"), (*) => RenameSelected())
    macroMenu.Add(UiText("Изменить горячую клавишу", "Change hotkey"), (*) => RebindSelected())
    macroMenu.Add(UiText("Копировать макрос", "Copy macro"), (*) => CopySelected())
    macroMenu.Add(UiText("Удалить макрос", "Delete macro"), (*) => DeleteSelected())

    AddStepMenu := Menu()
    AddStepMenu.Add(UiText("Добавить записанные клики", "Add recorded clicks"), (*) => AddStepsToSelected())
    AddStepMenu.Add(UiText("Ожидание изображения...", "Wait for image..."), (*) => OpenImageEditor("wait_image"))

    serviceMenu := Menu()
    serviceMenu.Add(UiText("Добавить шаг...", "Add step..."), (*) => ShowAddStepMenu())
    serviceMenu.Add(UiText("Изменить паузы...", "Edit delays..."), (*) => EditDelay())
    serviceMenu.Add(UiText("Выделить все шаги", "Select all steps"), (*) => SelectAllSteps())
    serviceMenu.Add(UiText("Шаг вверх", "Move step up"), (*) => MoveStep(-1))
    serviceMenu.Add(UiText("Шаг вниз", "Move step down"), (*) => MoveStep(1))
    serviceMenu.Add(UiText("Настроить изображение...", "Configure image..."), (*) => EditImageStep())

    helpMenu := Menu()
    helpMenu.Add(UiText("Управление и подсказки", "Controls and tips"), (*) => ShowHelp())
    bar := MenuBar()
    bar.Add(UiText("Файл", "File"), fileMenu)
    bar.Add(UiText("Макрос", "Macro"), macroMenu)
    bar.Add(UiText("Сервис", "Tools"), serviceMenu)
    bar.Add(UiText("Справка", "Help"), helpMenu)
    MainGui.MenuBar := bar

    ; Toolbar: a compact 1:1 structural match for the reference.
    MainGui.AddText("x0 y0 w800 h51 BackgroundECF0F5")
    BtnStart := MainGui.AddButton("x14 y11 w131 h28", UiText("🔴 Новая запись", "🔴 New recording"))
    BtnRecordDropdown := MainGui.AddButton("x145 y11 w25 h28", "▾")
    BtnPlay := MainGui.AddButton("x182 y11 w126 h28", UiText("▶ Воспроизвести", "▶ Play"))
    MainGui.AddText("x321 y14 w1 h21 BackgroundCBD2DD")
    BtnRename := MainGui.AddButton("x332 y11 w116 h28", UiText("✎ Переименовать", "✎ Rename"))
    BtnRekey := MainGui.AddButton("x457 y11 w133 h28", UiText("⌨ Сменить клавишу", "⌨ Change hotkey"))
    MainGui.AddText("x604 y18 w70 h18 BackgroundTrans", UiText("Повторы:", "Repeats:"))
    RepeatEdit := MainGui.AddEdit("x668 y12 w59 h25 Number Right", "1")
    RepeatSpin := MainGui.AddUpDown("Range1-1000", 1)
    BtnRepeat := RepeatSpin
    BtnStop := MainGui.AddButton("x0 y0 w1 h1 Hidden", UiText("Сохранить запись", "Save recording"))

    RecordMenu := Menu()
    RecordMenu.Add(UiText("Новая запись", "New recording"), (*) => StartRecordingPrompt())
    RecordMenu.Add(UiText("Добавить клики в выбранный макрос", "Add clicks to selected macro"), (*) => AddStepsToSelected())
    RecordMenu.Add()
    RecordMenu.Add(UiText("Остановить и сохранить запись", "Stop and save recording"), (*) => FinishRecording())
    RecordMenu.Add(UiText("Отменить запись", "Cancel recording"), (*) => CancelRecording())

    BtnStart.OnEvent("Click", (*) => StartRecordingPrompt())
    BtnRecordDropdown.OnEvent("Click", (*) => RecordMenu.Show())
    BtnPlay.OnEvent("Click", (*) => PlaySelected())
    BtnRename.OnEvent("Click", (*) => RenameSelected())
    BtnRekey.OnEvent("Click", (*) => RebindSelected())
    BtnStop.OnEvent("Click", (*) => FinishRecording())
    RepeatSpin.OnEvent("Change", OnRepeatChanged)
    RepeatEdit.OnEvent("LoseFocus", (*) => CommitRepeatEdit())

    ; Left side: saved macros and exactly three practical actions.
    MainGui.SetFont("s9 bold c19283A", "Segoe UI")
    MacroPanelTitle := MainGui.AddText("x14 y65 w265 h20 BackgroundTrans", UiText("Макросы (0)", "Macros (0)"))
    MainGui.SetFont("s9 c17212C", "Segoe UI")
    MacroLV := MainGui.AddListView("x14 y89 w283 h176 Grid -Multi NoSortHdr LV0x10000 BackgroundFFFFFF c142238", [UiText("Название", "Name"), UiText("Клавиша", "Hotkey"), UiText("Шагов", "Steps")])
    MacroLV.ModifyCol(1, 158)
    MacroLV.ModifyCol(2, 72)
    MacroLV.ModifyCol(3, 50)
    MacroLV.OnEvent("ItemSelect", OnMacroSelected)
    MacroLV.OnEvent("DoubleClick", (*) => RenameSelected())
    TryStyleList(MacroLV)
    BtnMacroNew := MainGui.AddButton("x14 y276 w87 h27", UiText("+ Добавить", "+ Add"))
    BtnCopy := MainGui.AddButton("x108 y276 w87 h27", UiText("⧉ Копировать", "⧉ Copy"))
    BtnDelete := MainGui.AddButton("x202 y276 w95 h27", UiText("✕ Удалить", "✕ Delete"))
    BtnMacroNew.OnEvent("Click", (*) => StartRecordingPrompt())
    BtnCopy.OnEvent("Click", (*) => CopySelected())
    BtnDelete.OnEvent("Click", (*) => DeleteSelected())

    ; Right side: actions, timing, and reorder arrows.
    MainGui.AddText("x314 y61 w1 h247 BackgroundD5DCE6")
    MainGui.SetFont("s9 bold c19283A", "Segoe UI")
    TitleText := MainGui.AddText("x327 y65 w440 h20 BackgroundTrans", UiText("Шаги макроса: выбери макрос", "Macro steps: select a macro"))
    MainGui.SetFont("s9 c17212C", "Segoe UI")
    MacroInfoText := MainGui.AddText("x327 y0 w1 h1 Hidden", "")
    StepLV := MainGui.AddListView("x327 y89 w438 h176 Grid NoSortHdr LV0x10000 BackgroundFFFFFF c142238", ["№", UiText("Действие", "Action"), UiText("Пауза перед", "Delay before")])
    StepLV.ModifyCol(1, 38)
    StepLV.ModifyCol(2, 288)
    StepLV.ModifyCol(3, 108)
    StepLV.OnEvent("DoubleClick", (ctrl, row) => row ? EditDelay(row) : 0)
    TryStyleList(StepLV)
    BtnMoveUp := MainGui.AddButton("x771 y128 w25 h27", "▲")
    BtnMoveDown := MainGui.AddButton("x771 y160 w25 h27", "▼")
    BtnMoveUp.OnEvent("Click", (*) => MoveStep(-1))
    BtnMoveDown.OnEvent("Click", (*) => MoveStep(1))

    BtnAddSteps := MainGui.AddButton("x327 y276 w133 h27", UiText("➤ Добавить клики", "➤ Add clicks"))
    BtnWaitImage := MainGui.AddButton("x635 y276 w161 h27", UiText("◷ Ждать изображение...", "◷ Wait for image..."))
    BtnDelay := MainGui.AddButton("x327 y310 w140 h27", UiText("◷ Изменить паузы...", "◷ Edit delays..."))
    BtnRemoveStep := MainGui.AddButton("x476 y310 w114 h27", UiText("✕ Удалить шаг", "✕ Delete step"))
    BtnSelectAllSteps := MainGui.AddButton("x598 y310 w88 h27", UiText("Все шаги", "All steps"))
    BtnConfigureImage := MainGui.AddButton("x693 y310 w103 h27", UiText("Настроить...", "Configure..."))
    BtnAddSteps.OnEvent("Click", (*) => AddStepsToSelected())
    BtnWaitImage.OnEvent("Click", (*) => OpenImageEditor("wait_image"))
    BtnDelay.OnEvent("Click", (*) => EditDelay())
    BtnRemoveStep.OnEvent("Click", (*) => RemoveStep())
    BtnSelectAllSteps.OnEvent("Click", (*) => SelectAllSteps())
    BtnConfigureImage.OnEvent("Click", (*) => EditImageStep())
    SelectionSummaryText := MainGui.AddText("x15 y0 w1 h1 Hidden", "")

    ; Status bar: keep the existing status messages from the playback engine.
    MainGui.AddText("x0 y348 w800 h1 BackgroundD0D7E1")
    MainGui.AddText("x15 y359 w15 h20 c2DA44E BackgroundTrans", "●")
    StatusText := MainGui.AddText("x34 y358 w605 h23 BackgroundTrans", UiText("Готово", "Ready"))
    MainGui.AddText("x645 y358 w145 h23 Right c5B6678 BackgroundTrans", UiText("F9 — остановить", "F9 — stop"))

    MainGui.OnEvent("Close", OnWindowClose)
    RefreshList()
    UpdateButtons()
    UpdateDashboard()
    MainGui.Show("Hide w810 h382")
}

ShowHelp(*) {
    MsgBox(UiText("Запись: Ctrl+Alt+R — начать/сохранить, Ctrl+Alt+Esc — отменить.`n", "Recording: Ctrl+Alt+R to start/save, Ctrl+Alt+Esc to cancel.`n")
        . UiText("F9 — аварийная остановка макроса.`n`n", "F9 — emergency stop.`n`n")
        . UiText("Щёлкай по строкам с Ctrl или Shift, чтобы выбрать несколько шагов; кнопка «Все шаги» выделяет все.`n", "Use Ctrl or Shift to select multiple rows; All steps selects every step.`n")
        . UiText("«Клик по изображению» ищет образец и нажимает на него, «Ждать изображение» ожидает появления образца.`n", "Wait for image waits for the template to appear.`n")
        . UiText("Все макросы хранятся в MouseMacro.ini рядом со скриптом.", "All macros are stored in MouseMacro.ini next to the script."),
        UiText("MouseMacro — справка", "MouseMacro — help"), "Iconi")
}

ShowAddStepMenu(*) {
    global AddStepMenu
    AddStepMenu.Show()
}

TryStyleList(ctrl) {
    ; Keep native Explorer appearance, as in the reference screenshot.
    try DllCall("uxtheme\SetWindowTheme", "ptr", ctrl.Hwnd, "str", "Explorer", "ptr", 0)
}

OnRepeatChanged(ctrl, *) {
    global UpdatingRepeat, IsRecording, IsPlaying, PickerOpen, StatusText
    if (UpdatingRepeat || IsRecording || IsPlaying || PickerOpen)
        return
    macro := GetSelected()
    if !IsObject(macro)
        return
    value := ctrl.Value
    if (value < 1 || value > 1000)
        return
    if (macro.repeat = value)
        return
    macro.repeat := value
    saved := TrySaveAll()
    StatusText.Text := saved ? UiText("Повторов для «", "Repeats for «") macro.name "»: " value : UiText("Не удалось сохранить повторы в файл.", "Could not save repeats to file.")
}

CommitRepeatEdit(*) {
    global RepeatEdit, RepeatSpin, UpdatingRepeat
    if !IsObject(RepeatEdit)
        return
    raw := Trim(RepeatEdit.Value)
    if (RegExMatch(raw, "^\d+$") && (raw + 0) >= 1 && (raw + 0) <= 1000) {
        UpdatingRepeat := true
        RepeatSpin.Value := Floor(raw + 0)
        UpdatingRepeat := false
        OnRepeatChanged(RepeatSpin)
    } else {
        UpdateDashboard()
    }
}

UpdateDashboard() {
    global Macros, MacroPanelTitle, TitleText, MacroInfoText, SelectionSummaryText
    global RepeatSpin, RepeatEdit, UpdatingRepeat
    if IsObject(MacroPanelTitle)
        MacroPanelTitle.Text := UiText("Макросы (", "Macros (") Macros.Length ")"
    macro := GetSelected()
    if !IsObject(macro) {
        if IsObject(TitleText)
            TitleText.Text := UiText("Шаги макроса: выбери макрос", "Macro steps: select a macro")
        if IsObject(RepeatSpin) {
            UpdatingRepeat := true
            RepeatSpin.Value := 1
            UpdatingRepeat := false
        }
        return
    }
    repeatCount := HasProp(macro, "repeat") ? macro.repeat : 1
    if IsObject(TitleText)
        TitleText.Text := UiText("Шаги макроса: ", "Macro steps: ") macro.name
    if IsObject(RepeatSpin) {
        UpdatingRepeat := true
        RepeatSpin.Value := repeatCount
        UpdatingRepeat := false
    }
}

SetupTray() {
    A_TrayMenu.Delete()
    A_TrayMenu.Add(UiText("Открыть MouseMacro", "Open MouseMacro"), ShowWindow)
    A_TrayMenu.Add()
    A_TrayMenu.Add(UiText("Выйти", "Exit"), ExitManager)
    A_TrayMenu.Default := UiText("Открыть MouseMacro", "Open MouseMacro")
    A_TrayMenu.ClickCount := 2
    A_IconTip := UiText("MouseMacro — действия мыши", "MouseMacro — mouse actions")
}

ShowWindow(*) {
    global WebGui
    global MainGui
    WebGui.Show()
    WinActivate("ahk_id " WebGui.Hwnd)
}

OnWindowClose(*) {
    ; GUI close callbacks must explicitly veto the default destroy when exit is refused.
    ExitManager()
    return 1
}

ExitManager(*) {
    global IsRecording, IsPlaying
    if IsPlaying {
        MsgBox(UiText("Сначала останови воспроизведение клавишей F9.", "Stop playback with F9 first."), "MouseMacro")
        return
    }
    if IsRecording {
        result := MsgBox(UiText("Текущая запись не сохранена. Сохранить перед выходом?", "The current recording is unsaved. Save before exiting?"), "MouseMacro", "YesNoCancel Icon?")
        if (result = "Cancel")
            return
        if (result = "Yes") {
            if !FinishRecording()
                return
        } else {
            CancelRecording()
        }
    }
    ExitApp()
}

ToggleRecording(*) {
    global IsRecording
    if IsRecording
        FinishRecording()
    else
        StartRecordingPrompt()
}

StartRecordingPrompt(*) {
    global IsRecording, IsPlaying, PickerOpen
    if (IsRecording || IsPlaying || PickerOpen)
        return
    ShowKeyPicker(UiText("Выбери клавишу для нового действия", "Choose a hotkey for the new macro"), 0)
}

; Route native-menu and Ctrl+Alt+R commands into the same HTML hotkey picker.
; Gui.AddHotkey does not support XButton1/XButton2/MButton or many media keys.
PickerModeForTarget(targetId) {
    return targetId = 0 ? "new" : targetId = -1 ? "copy" : "rekey"
}

ShowKeyPicker(title, targetId, initialKey := "") {
    global WebGui, PickerOpen
    if PickerOpen
        return
    try {
        ShowWindow()
        ; The HTML picker calls WebAction("picker","on") and temporarily
        ; disables assigned hotkeys until the user confirms or cancels.
        WebGui.PostWebMessageAsJson('{"type":"openHotkeyPicker","mode":'
            . WebJsonQuote(PickerModeForTarget(targetId)) '}')
    } catch as err {
        MsgBox(UiText("Не удалось открыть окно выбора клавиши. ", "Could not open the hotkey picker. ") err.Message, "MouseMacro")
    }
}

CheckKey(key, skipId := 0) {
    global Macros
    key := Trim(String(key))
    if (key = "" || InStr(key, "#")) {
        MsgBox(UiText("Выбери клавишу или сочетание без Win. Системные клавиши Windows не переназначаются.", "Choose a key or combination without Win. Windows system keys cannot be reassigned."), "MouseMacro")
        return false
    }
    ; Canonical modifier prefix (^ Ctrl, ! Alt, + Shift). Raw keys cannot
    ; contain AHK wildcard, pass-through, custom combo or key-up syntax.
    if !RegExMatch(key, "i)^([\^!+]*)([a-z0-9_]+)$", &parts) {
        MsgBox(UiText("Неизвестная клавиша или формат сочетания.", "Unknown key or invalid hotkey format."), "MouseMacro")
        return false
    }
    mods := parts[1], base := parts[2]
    if (StrLen(mods) != (InStr(mods, "^") ? 1 : 0) + (InStr(mods, "!") ? 1 : 0) + (InStr(mods, "+") ? 1 : 0)) {
        MsgBox(UiText("Модификаторы Ctrl, Alt и Shift не должны повторяться.", "Ctrl, Alt and Shift modifiers must not be repeated."), "MouseMacro")
        return false
    }
    ctrl := InStr(mods, "^") != 0
    alt := InStr(mods, "!") != 0
    shift := InStr(mods, "+") != 0
    b := StrLower(base)
    allowed := RegExMatch(base, "i)^(?:F(?:[1-9]|1[0-9]|2[0-4])|[a-z0-9]|sc(?:0(?:0[CD]|1[AB]|27|28|29|2B|33|34|35|56))|Numpad(?:[0-9]|Add|Sub|Mult|Div|Dot|Enter|Del|Ins|Up|Down|Left|Right|Home|End|PgUp|PgDn|Clear)|XButton[12]|MButton|Wheel(?:Up|Down|Left|Right)|LButton|RButton|Space|Esc|Up|Down|Left|Right|Delete|Insert|Backspace|PgUp|PgDn|Home|End|Enter|Tab|CapsLock|ScrollLock|Pause|PrintScreen|AppsKey|Volume_(?:Up|Down|Mute)|Media_(?:Play_Pause|Stop|Prev|Next)|Browser_(?:Back|Forward|Refresh|Stop|Search|Favorites|Home))$")
    if !allowed {
        MsgBox(UiText("Эта клавиша не поддерживается для макросов.", "This key is not supported for macros."), "MouseMacro")
        return false
    }
    ; Reserve emergency controls, Windows shortcuts, application editing keys,
    ; and bare essential keys needed for normal mouse/keyboard use.
    protected := (b = "f9")
        || (ctrl && alt && (b = "r" || b = "esc" || b = "delete"))
        || (ctrl && shift && b = "esc")
        || (alt && (b = "tab" || b = "f4" || b = "esc" || b = "space"))
        || (ctrl && !alt && !shift && (b = "d" || b = "z"))
        || (!ctrl && !alt && !shift && (b = "esc" || b = "tab" || b = "enter" || b = "backspace" || b = "delete" || b = "space" || b = "capslock" || b = "scrolllock" || b = "printscreen" || b = "appskey" || b = "pause"))
        || (b = "lbutton" || b = "rbutton" || (InStr(b, "wheel") && !ctrl && !alt && !shift))
        || InStr(b, "browser_")
    if protected {
        MsgBox(UiText("Комбинация зарезервирована или помешает обычному управлению Windows. Выбери другую.", "This hotkey is reserved or would interfere with normal Windows controls. Choose another."), "MouseMacro")
        return false
    }
    for macro in Macros {
        if (macro.id != skipId && StrLower(macro.key) = StrLower(key)) {
            MsgBox(UiText("Клавиша уже назначена действию «", "This hotkey is already assigned to «") macro.name UiText("». Выбери другую.", "». Choose another."), "MouseMacro")
            return false
        }
    }
    return true
}

