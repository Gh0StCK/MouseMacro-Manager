; Window, tray and hotkey lifecycle. Historical filename retained for updater compatibility.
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
    OpenRecordingPicker()
}

; The global recording shortcut opens the same WebView picker as the toolbar.
OpenRecordingPicker() {
    global WebGui, PickerOpen
    if PickerOpen
        return
    try {
        ShowWindow()
        WebGui.PostWebMessageAsJson('{"type":"openHotkeyPicker","mode":"new"}')
    } catch as err {
        MsgBox(UiText("Не удалось открыть окно выбора клавиши. ", "Could not open the hotkey picker. ") err.Message, "MouseMacro")
    }
}

CheckKey(key, skipId := 0) {
    global Macros
    result := ValidateMacroKey(key)
    if (result.key = "") {
        MsgBox(result.problem, "MouseMacro")
        return false
    }
    for macro in Macros {
        if (macro.id != skipId && CanonicalMacroKey(macro.key) = result.key) {
            MsgBox(UiText("Клавиша уже назначена действию «", "This hotkey is already assigned to «") macro.name UiText("». Выбери другую.", "». Choose another."), "MouseMacro")
            return false
        }
    }
    return true
}
