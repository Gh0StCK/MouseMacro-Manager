; Interface language is independent of the saved macros and event format.
UiText(ru, en) {
    global AppLanguage
    return AppLanguage = "en" ? en : ru
}

NormalizeInterfaceLanguage(value) {
    return StrLower(Trim(String(value))) = "en" ? "en" : "ru"
}

ReadInterfaceLanguage(path) {
    try return NormalizeInterfaceLanguage(IniRead(path, "Interface", "Language", "ru"))
    catch
        return "ru"
}

WriteInterfaceLanguage(path, language) {
    if (language != "ru" && language != "en")
        throw ValueError("Unsupported interface language")
    IniWrite(language, path, "Interface", "Language")
}

SetInterfaceLanguage(language) {
    global AppLanguage, InterfaceSettingsPath, IsRecording, IsPlaying, PickerOpen
    global WebGui, StatusText, WebLastState
    if (language != "ru" && language != "en")
        return
    if (IsRecording || IsPlaying || PickerOpen || language = AppLanguage)
        return
    try WriteInterfaceLanguage(InterfaceSettingsPath, language)
    catch as err {
        WebReport(UiText("Не удалось сохранить язык интерфейса: ", "Could not save interface language: ") err.Message)
        return
    }
    AppLanguage := language
    StatusText := UiText("Готово", "Ready")
    try SetupTray()
    WebLastState := ""
    PublishWebState()
}

ReadStartMinimized(path) {
    ; Older installations and invalid values retain the normal visible startup.
    try return IniRead(path, "Interface", "StartMinimized", "0") == "1"
    catch
        return false
}

ReadProfileNotifications(path) {
    try return IniRead(path, "Interface", "ProfileNotifications", "1") == "1"
    catch
        return true
}

WriteAppSettings(path, minimized, notifications) {
    if (!ProfileIntegerValid(minimized, 0, 1) || !ProfileIntegerValid(notifications, 0, 1))
        throw ValueError("Invalid interface preferences")
    ; Preserve language and any other interface keys; commit both preferences together.
    try pairs := IniRead(path, "Interface")
    catch
        pairs := ""
    pairs := RegExReplace(pairs, "im)^(StartMinimized|ProfileNotifications)=.*(?:\R|$)", "")
    pairs := RTrim(pairs, "`r`n")
    IniWrite((pairs != "" ? pairs "`n" : "") "StartMinimized=" minimized "`nProfileNotifications=" notifications, path, "Interface")
}

SetAppSettings(startValue, noticeValue) {
    global StartMinimized, ProfileNotifications, LastObservedProfile, InterfaceSettingsPath, WebGui
    global IsRecording, IsPlaying, PickerOpen, AppUpdatePending
    if (IsRecording || IsPlaying || PickerOpen || AppUpdatePending)
        return WebReport(UiText("Сначала заверши текущую операцию.", "Finish the current operation first."), "warning")
    if (!(startValue ~= "^[01]$") || !(noticeValue ~= "^[01]$"))
        throw ValueError("Invalid interface preferences")
    minimized := Integer(startValue), notifications := Integer(noticeValue)
    if (minimized != StartMinimized || notifications != ProfileNotifications) {
        ; Change runtime values only after the native settings write succeeds.
        WriteAppSettings(InterfaceSettingsPath, minimized, notifications)
        if (notifications != ProfileNotifications)
            LastObservedProfile := 0
        StartMinimized := minimized
        ProfileNotifications := notifications
    }
    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
}

ShowInitialWindow(gui, minimized) {
    ; Initialize geometry without briefly displaying or activating the window.
    gui.Show("w1100 h600 Center" (minimized ? " Hide" : ""))
}

; WebView2 is the only application interface; editor state is plain data.
InitWebInterface() {
    global WebGui, StartMinimized
    WebGui := WebViewGui("+Resize MinSize850x480", "MouseMacro")
    ; Icon extraction is non-fatal on read-only installations.
    try InstallAppIcon(WebGui)
    ; WebView2 is ONLY a renderer for the local UI, not a browser.
    ; Keep text editing and the JS<->AHK bridge operational.
    try WebGui.Control.AreBrowserAcceleratorKeysEnabled := false
    try WebGui.Control.AreDefaultContextMenusEnabled := false
    try WebGui.Control.AreDevToolsEnabled := false
    try WebGui.Control.IsStatusBarEnabled := false
    try WebGui.Control.IsZoomControlEnabled := false
    try WebGui.Control.IsSwipeNavigationEnabled := false
    try WebGui.Control.IsPinchZoomEnabled := false
    WebGui.Control.wv.add_NavigationStarting(GuardWebNavigation)
    OnMessage(0x0319, BlockWebAppCommand)  ; Windows APPCOMMAND_BROWSER_BACKWARD/FORWARD
    WebGui.OnEvent("Close", OnWindowClose)
    OnMessage(0x0112, OnWindowSystemCommand)
    WebGui.AddCallbackToScript("Action", WebAction)
    WebGui.BrowseFolder(A_ScriptDir "\web")
    WebGui.Navigate("index.html")
    ShowInitialWindow(WebGui, StartMinimized)
    SetTimer(PublishWebState, 450)
}

BlockWebAppCommand(wParam, lParam, msg, hwnd) {
    ; Some mouse drivers send browser back/forward as WM_APPCOMMAND rather
    ; than XBUTTON. Block only for our foreground application window.
    if !WebWindowIsActive()
        return
    command := (lParam >> 16) & 0x7FF
    if (command = 1 || command = 2)
        return 1
}

GuardWebNavigation(webview, args) {
    ; Prevent mouse-back/browser commands from navigating away from our app UI.
    uri := StrLower(String(args.Uri))
    if !RegExMatch(uri, "^https://ahk\.localhost/(?:index\.html)?(?:[?#].*)?$")
        args.Cancel := true
}

WebJsonQuote(s) {
    s := String(s)
    s := StrReplace(s, "\", "\\")
    s := StrReplace(s, '"', '\"')
    s := StrReplace(s, "`r", "\r")
    s := StrReplace(s, "`n", "\n")
    s := StrReplace(s, "`t", "\t")
    ; Most strings need no further escaping.
    if !RegExMatch(s, "[\x00-\x1F]")
        return '"' s '"'
    clean := ""
    Loop Parse, s {
        ch := A_LoopField
        clean .= Ord(ch) < 32 ? "\u" Format("{:04X}", Ord(ch)) : ch
    }
    return '"' clean '"'
}

; Invalidate cached table data whenever the persisted model or selected list changes.
InvalidateWebData() {
    global WebDataRevision
    WebDataRevision += 1
}

WebDataSnapshot() {
    global Macros, SelectedId, AppLanguage, WebDataRevision, Profiles
    static cachedKey := "", cachedData := ""
    key := WebDataRevision "|" SelectedId "|" AppLanguage
    if (key = cachedKey)
        return {key: key, json: cachedData}
    result := ',"profiles":['
    for profile in Profiles {
        if (A_Index > 1)
            result .= ","
        result .= '{"id":' profile.id ',"name":' WebJsonQuote(profile.id = 1 ? UiText("Общий", "Common") : profile.name)
            . ',"exePath":' WebJsonQuote(profile.exePath) ',"enabled":' (profile.enabled ? 'true' : 'false')
            . ',"includeCommon":' (profile.includeCommon ? 'true' : 'false') '}'
    }
    result .= '],"macros":['
    for macro in Macros {
        if (A_Index > 1)
            result .= ","
        repeats := HasProp(macro, "repeat") ? macro.repeat : 1
        result .= '{"id":' macro.id ',"name":' WebJsonQuote(macro.name)
            . ',"key":' WebJsonQuote(macro.key) ',"count":' macro.events.Length
            . ',"repeat":' repeats ',"profileId":' macro.profileId ',"enabled":' (macro.enabled ? 'true' : 'false') '}'
    }
    result .= '],"steps":['
    macro := GetSelected()
    if IsObject(macro) {
        for index, event in macro.events {
            if (index > 1)
                result .= ","
            kind := StepKind(event)
            name := ""
            if (kind = "click") {
                detail := ButtonLabel(event.button) UiText(" кнопка: X=", " button: X=") event.x " Y=" event.y
                name := UiText("Клик мышью", "Mouse click")
                extra := '"x":' event.x ',"y":' event.y ',"button":' WebJsonQuote(event.button)
            } else if (kind = "wheel") {
                name := UiText("Прокрутка колеса", "Mouse wheel")
                detail := (event.button = "WheelUp" ? UiText("Колесо вверх", "Scroll up") : UiText("Колесо вниз", "Scroll down")) " — X=" event.x " Y=" event.y
                extra := '"x":' event.x ',"y":' event.y ',"button":' WebJsonQuote(event.button)
            } else {
                SplitPath(event.image, &name)
                detail := UiText("УСТАРЕВШИЙ шаг — удали: ", "OBSOLETE step — delete: ") name
                extra := '"legacy":true'
            }
            result .= '{"n":' index ',"type":' WebJsonQuote(kind)
                . ',"name":' WebJsonQuote(name) ',"detail":' WebJsonQuote(detail)
                . ',"delay":' event.delay ',' extra '}'
        }
    }
    result .= "]"
    cachedData := result
    cachedKey := key
    return {key: key, json: result}
}

WebWindowVisible() {
    global WebGui
    return IsObject(WebGui) && DllCall("User32\IsWindowVisible", "Ptr", WebGui.Hwnd, "Int")
}

PublishWebState(force := false, *) {
    global WebGui, WebLastState, SelectedId, IsRecording, IsPlaying
    global StatusText, AppLanguage, StepUndoHistory, SelectedProfileId, MacrosPaused, ProfileMutationInProgress
    global StartMinimized, ProfileNotifications
    if !IsObject(WebGui) || ProfileMutationInProgress
        return
    visible := force || WebWindowVisible()
    ; Reuse the existing timer and one foreground lookup; skip it when hidden and notifications are off.
    activeProfile := (visible || ProfileNotifications) ? ProfileForegroundId(-1) : 0
    if ProfileNotifications
        UpdateProfileNotice(activeProfile)
    ; Hidden editors still skip full state serialization.
    if !visible {
        if IsRecording
            PublishWebActivity()
        return
    }
    forceActivity := WebLastState = ""
    canUndo := false
    for change in StepUndoHistory {
        if ProfileMacroVisible(FindById(change.id)) {
            canUndo := true
            break
        }
    }
    tables := WebDataSnapshot()
    result := '{"type":"state","selected":' SelectedId
        . ',"selectedProfile":' SelectedProfileId
        . ',"showCommon":' (SelectedIncludesCommon() ? 'true' : 'false')
        . ',"paused":' (MacrosPaused ? 'true' : 'false')
        . ',"activeProfile":' Max(0, activeProfile)
        . ',"editorActive":' (WebWindowIsActive() ? 'true' : 'false')
        . ',"recording":' (IsRecording ? 'true' : 'false')
        . ',"playing":' (IsPlaying ? 'true' : 'false')
        . ',"canUndo":' (canUndo ? 'true' : 'false')
        . ',"status":' WebJsonQuote(StatusText)
        . ',"version":' WebJsonQuote(AppVersion())
        . ',"language":' WebJsonQuote(AppLanguage)
        . ',"startMinimized":' (StartMinimized ? 'true' : 'false')
        . ',"profileNotifications":' (ProfileNotifications ? 'true' : 'false')
        . ',"dataKey":' WebJsonQuote(tables.key)
    header := result
    result := ',"rows":['
    for index, row in SelectedStepRows()
        result .= (index > 1 ? "," : "") row
    result .= ']}'
    ; Compare the small mutable portion before concatenating cached table JSON.
    stateKey := header result
    if (stateKey != WebLastState) {
        try {
            WebGui.PostWebMessageAsJson(header tables.json result)
            WebLastState := stateKey
        }
    }
    PublishWebActivity(forceActivity)
}

; Independent small messages: progress updates do not resend table data.
PublishWebActivity(force := false) {
    global WebGui, IsRecording, IsPlaying, Draft, PlaybackProgress, RecordingTargetId
    static lastActivity := ""
    if (IsRecording && IsObject(Draft)) {
        result := '{"type":"activity","mode":"recording","name":' WebJsonQuote(Draft.name)
            . ',"count":' Draft.events.Length '}'
    } else if (IsPlaying && IsObject(PlaybackProgress)) {
        p := PlaybackProgress
        result := '{"type":"activity","mode":"playing","name":' WebJsonQuote(p.name)
            . ',"step":' p.step ',"steps":' p.steps ',"repeat":' p.repeat ',"repeats":' p.repeats '}'
    } else {
        result := '{"type":"activity","mode":"idle"}'
    }
    if (!force && result = lastActivity)
        return
    if (IsRecording && IsObject(Draft)) {
        hint := RecordingTargetId
            ? UiText("Добавление действий мыши: Ctrl+Alt+R — сохранить | Ctrl+Alt+Esc — отменить", "Adding mouse actions: Ctrl+Alt+R — save | Ctrl+Alt+Esc — cancel")
            : UiText("Запись мыши: Ctrl+Alt+R — сохранить | Ctrl+Alt+Esc — отменить", "Mouse recording: Ctrl+Alt+R — save | Ctrl+Alt+Esc — cancel")
        ToolTip(hint "`n" UiText("Записано: ", "Recorded: ") Draft.events.Length, 16, 16)
    }
    try {
        WebGui.PostWebMessageAsJson(result)
        lastActivity := result
    }
}

WebReport(message, kind := "info", err := "") {
    global WebGui, StatusText
    if (kind = "error")
        LogAppError("interface", message, err)
    StatusText := message
    try WebGui.PostWebMessageAsJson('{"type":"toast","text":' WebJsonQuote(message) ',"kind":' WebJsonQuote(kind) '}')
}

NormalizeAppVersion(version) {
    ; Trim whitespace and an optional Unicode BOM before comparing versions.
    return Trim(String(version), " `t`r`n" Chr(0xFEFF))
}

AppVersion() {
    ; Read the version once per process, not every 450 ms on UI refresh.
    static version := ""
    if (version != "")
        return version
    try {
        version := NormalizeAppVersion(FileRead(A_ScriptDir "\VERSION.txt", "UTF-8"))
    } catch {
        version := UiText("неизвестна", "unknown")
    }
    return version
}

AppUpdateState(available, installed) {
    available := NormalizeAppVersion(available)
    installed := NormalizeAppVersion(installed)
    ; Do not install on unknown or malformed version information.
    pattern := "i)^\d+\.\d+\.\d+(?:-[a-z0-9.-]+)?$"
    if !RegExMatch(available, pattern) || !RegExMatch(installed, pattern)
        return "error"
    if (VerCompare(available, installed) > 0)
        return "available"
    return "latest"
}

WebUpdateMessage(status, version := "", message := "") {
    global WebGui
    if (status = "error")
        LogAppError("update", message)
    if !IsObject(WebGui)
        return
    try WebGui.PostWebMessageAsJson('{"type":"updateCheck","status":' WebJsonQuote(status)
        . ',"version":' WebJsonQuote(version) ',"installed":' WebJsonQuote(AppVersion())
        . ',"message":' WebJsonQuote(message) '}')
}

CheckAppUpdates() {
    global UpdateCheckRequest, UpdateCheckStartedAt, IsRecording, IsPlaying
    if (IsRecording || IsPlaying) {
        WebUpdateMessage("error", "", UiText("Сначала останови запись или воспроизведение.", "Stop recording or playback first."))
        return
    }
    if FileExist(A_ScriptDir "\.testing-channel") {
        ApplyAppUpdate()
        return
    }
    if IsObject(UpdateCheckRequest)
        return
    try {
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.SetTimeouts(4000, 4000, 7000, 7000)
        req.Open("GET", "https://raw.githubusercontent.com/Gh0StCK/MouseMacro-Manager/updates/update.json", true)
        req.SetRequestHeader("Cache-Control", "no-cache")
        req.Send()
        UpdateCheckRequest := req
        UpdateCheckStartedAt := A_TickCount
        SetTimer(PollAppUpdates, 150)
    } catch as err {
        UpdateCheckRequest := ""
        WebUpdateMessage("error", "", err.Message)
    }
}

PollAppUpdates(*) {
    global UpdateCheckRequest, UpdateCheckStartedAt
    if !IsObject(UpdateCheckRequest) {
        SetTimer(PollAppUpdates, 0)
        return
    }
    try {
        if !UpdateCheckRequest.WaitForResponse(0) {
            if (A_TickCount - UpdateCheckStartedAt > 15000)
                throw Error(UiText("Превышено время ожидания ответа GitHub.", "GitHub response timed out."))
            return
        }
        if (UpdateCheckRequest.Status != 200)
            throw Error(UiText("GitHub вернул HTTP ", "GitHub returned HTTP ") UpdateCheckRequest.Status)
        data := UpdateCheckRequest.ResponseText
        if !RegExMatch(data, 'i)"version"\s*:\s*"([0-9a-z.\-]+)"', &match)
            throw Error(UiText("Некорректная версия в update.json.", "Invalid version in update.json."))
        if !RegExMatch(data, 'i)"channel"\s*:\s*"updates"')
            throw Error(UiText("Неверный канал обновлений.", "Invalid update channel."))
        version := match[1]
        state := AppUpdateState(version, AppVersion())
        if (state = "error")
            throw Error(UiText("Не удалось сравнить номера версий.", "Could not compare versions."))
        WebUpdateMessage(state, version)
    } catch as err {
        WebUpdateMessage("error", "", err.Message)
    }
    try UpdateCheckRequest.Abort()
    UpdateCheckRequest := ""
    SetTimer(PollAppUpdates, 0)
}

ApplyAppUpdate() {
    global IsRecording, IsPlaying, AppUpdatePending
    if (IsRecording || IsPlaying) {
        WebUpdateMessage("error", "", UiText("Сначала останови запись или воспроизведение.", "Stop recording or playback first."))
        return
    }
    if AppUpdatePending
        return
    if FileExist(A_ScriptDir "\.testing-channel") {
        if !FileExist(A_ScriptDir "\Update_MouseMacro_Test.cmd")
            return WebUpdateMessage("error", "", UiText("Не найден Update_MouseMacro_Test.cmd рядом с программой.", "Update_MouseMacro_Test.cmd was not found next to the application."))
        CancelPendingPlayback()
        AppUpdatePending := true
        SetTimer(LaunchAppUpdateAfterWebCallback, -250)
        return
    }
    if !FileExist(A_ScriptDir "\Update_MouseMacro.cmd")
        return WebUpdateMessage("error", "", UiText("Не найден Update_MouseMacro.cmd рядом с программой.", "Update_MouseMacro.cmd was not found next to the application."))
    if !FileExist(A_ScriptDir "\Update_MouseMacro.ps1")
        return WebUpdateMessage("error", "", UiText("Не найден Update_MouseMacro.ps1 рядом с программой.", "Update_MouseMacro.ps1 was not found next to the application."))
    ; The WebView2 host-object call is synchronous. ExitApp must NOT run inside
    ; that callback; let the HTML handler return first.
    AppUpdatePending := true
    SetTimer(LaunchAppUpdateAfterWebCallback, -250)
}

LaunchAppUpdateAfterWebCallback(*) {
    global AppUpdatePending, IsRecording, IsPlaying
    if !AppUpdatePending
        return
    if (IsRecording || IsPlaying) {
        AppUpdatePending := false
        return WebUpdateMessage("error", "", UiText("Сначала останови запись или воспроизведение.", "Stop recording or playback first."))
    }
    testing := FileExist(A_ScriptDir "\.testing-channel")
    updater := A_ScriptDir (testing ? "\Update_MouseMacro_Test.cmd" : "\Update_MouseMacro.cmd")
    try {
        ; In testing, give the loader the current process ID so it can wait
        ; for graceful exit before reading or replacing any program files.
        if !FileExist(updater)
            throw Error("Updater is missing: " updater)
        command := '"' A_ComSpec '" /d /c ""' updater '"' (testing ? " " ProcessExist() : "") '"'
        Run(command, A_ScriptDir)
        ExitApp()
    } catch as err {
        AppUpdatePending := false
        WebUpdateMessage("error", "", UiText("Не удалось запустить обновление: ", "Could not start the update: ") err.Message)
    }
}

