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

