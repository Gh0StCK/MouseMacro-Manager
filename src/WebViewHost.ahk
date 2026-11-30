; =========================================================
; WebView2 front-end. The previous AHK GUI is kept hidden
; solely as a compatibility adapter for the mature editor
; and recording/playback engine. No macro format changes.
; =========================================================
InitWebInterface() {
    global WebGui
    WebGui := WebViewGui("+Resize MinSize850x480", "MouseMacro — менеджер действий")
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
    WebGui.AddCallbackToScript("Action", WebAction)
    WebGui.BrowseFolder(A_ScriptDir "\web")
    WebGui.Navigate("index.html")
    WebGui.Show("w1100 h600 Center")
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
    ; JSON forbids all other unescaped control characters U+0000..U+001F.
    clean := ""
    Loop Parse, s {
        ch := A_LoopField
        clean .= Ord(ch) < 32 ? "\u" Format("{:04X}", Ord(ch)) : ch
    }
    return '"' clean '"'
}

PublishWebState(*) {
    global WebGui, WebLastState, Macros, SelectedId, IsRecording, IsPlaying
    global StatusText, StepLV
    if !IsObject(WebGui)
        return
    result := '{"type":"state","selected":' SelectedId
        . ',"recording":' (IsRecording ? 'true' : 'false')
        . ',"playing":' (IsPlaying ? 'true' : 'false')
        . ',"status":' WebJsonQuote(StatusText.Text)
        . ',"version":' WebJsonQuote(AppVersion())
        . ',"macros":['
    for macro in Macros {
        if (A_Index > 1)
            result .= ","
        repeats := HasProp(macro, "repeat") ? macro.repeat : 1
        result .= '{"id":' macro.id ',"name":' WebJsonQuote(macro.name)
            . ',"key":' WebJsonQuote(macro.key) ',"count":' macro.events.Length
            . ',"repeat":' repeats '}'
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
                detail := ButtonLabel(event.button) " кнопка: X=" event.x " Y=" event.y
                name := "Клик мышью"
                extra := '"x":' event.x ',"y":' event.y ',"button":' WebJsonQuote(event.button)
            } else if (kind = "wheel") {
                name := "Прокрутка колеса"
                detail := (event.button = "WheelUp" ? "Колесо вверх" : "Колесо вниз") " — X=" event.x " Y=" event.y
                extra := '"x":' event.x ',"y":' event.y ',"button":' WebJsonQuote(event.button)
            } else {
                SplitPath(event.image, &name)
                detail := kind = "image_click" ? "УСТАРЕВШИЙ шаг — удали: " name : "Ждать изображение: " name " (до " event.timeout " мс)"
                extra := '"image":' WebJsonQuote(event.image) ',"timeout":' event.timeout
                    . ',"variation":' event.variation ',"button":' WebJsonQuote(HasProp(event, "button") ? event.button : "LButton")
            }
            result .= '{"n":' index ',"type":' WebJsonQuote(kind)
                . ',"name":' WebJsonQuote(name) ',"detail":' WebJsonQuote(detail)
                . ',"delay":' event.delay ',' extra '}'
        }
    }
    result .= '],"rows":['
    row := 0
    commas := 0
    while (row := StepLV.GetNext(row)) {
        result .= (commas ? "," : "") row
        commas++
    }
    result .= ']}'
    if (result = WebLastState)
        return
    try {
        WebGui.PostWebMessageAsJson(result)
        WebLastState := result
    }
}

WebReport(message) {
    global WebGui, StatusText
    StatusText.Text := message
    try WebGui.PostWebMessageAsJson('{"type":"toast","text":' WebJsonQuote(message) '}')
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
        version := "неизвестна"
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
    if !IsObject(WebGui)
        return
    try WebGui.PostWebMessageAsJson('{"type":"updateCheck","status":' WebJsonQuote(status)
        . ',"version":' WebJsonQuote(version) ',"installed":' WebJsonQuote(AppVersion())
        . ',"message":' WebJsonQuote(message) '}')
}

CheckAppUpdates() {
    global UpdateCheckRequest, UpdateCheckStartedAt, IsRecording, IsPlaying
    if (IsRecording || IsPlaying) {
        WebUpdateMessage("error", "", "Сначала останови запись или воспроизведение.")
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
                throw Error("Превышено время ожидания ответа GitHub.")
            return
        }
        if (UpdateCheckRequest.Status != 200)
            throw Error("GitHub вернул HTTP " UpdateCheckRequest.Status)
        data := UpdateCheckRequest.ResponseText
        if !RegExMatch(data, 'i)"version"\s*:\s*"([0-9a-z.\-]+)"', &match)
            throw Error("Некорректная версия в update.json.")
        if !RegExMatch(data, 'i)"channel"\s*:\s*"updates"')
            throw Error("Неверный канал обновлений.")
        version := match[1]
        state := AppUpdateState(version, AppVersion())
        if (state = "error")
            throw Error("Не удалось сравнить номера версий.")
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
        WebUpdateMessage("error", "", "Сначала останови запись или воспроизведение.")
        return
    }
    if AppUpdatePending
        return
    if !FileExist(A_ScriptDir "\Update_MouseMacro.cmd")
        return WebUpdateMessage("error", "", "Не найден Update_MouseMacro.cmd рядом с программой.")
    if !FileExist(A_ScriptDir "\Update_MouseMacro.ps1")
        return WebUpdateMessage("error", "", "Не найден Update_MouseMacro.ps1 рядом с программой.")
    ; The WebView2 host-object call is synchronous. ExitApp must NOT run inside
    ; that callback; let the HTML handler return first.
    AppUpdatePending := true
    SetTimer(LaunchAppUpdateAfterWebCallback, -250)
}

LaunchAppUpdateAfterWebCallback(*) {
    global AppUpdatePending
    if !AppUpdatePending
        return
    AppUpdatePending := false
    updater := A_ScriptDir "\Update_MouseMacro.cmd"
    try {
        ; Use exactly the same CMD/PowerShell updater as the working manual path.
        ; A new console displays errors and pauses, instead of failing silently.
        command := '"' A_ComSpec '" /c ""' updater '""'
        Run(command, A_ScriptDir)
        ExitApp()
    } catch as err {
        WebUpdateMessage("error", "", "Не удалось запустить обновление: " err.Message)
    }
}

