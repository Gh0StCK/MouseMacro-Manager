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
    global WebGui, WebLastState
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

ReadAutoRecordProfile(path) {
    try return IniRead(path, "Interface", "AutoRecordProfile", "1") != "0"
    catch
        return true
}

ReadAutoUpdate(path) {
    ; Installing a release without confirmation must always be opt-in.
    try return IniRead(path, "Interface", "AutoUpdate", "0") == "1"
    catch
        return false
}

ReadServiceKeys(path) {
    defaults := DefaultServiceKeys()
    try return ValidateServiceKeys(IniRead(path, "Interface", "ControlRecord", defaults.record),
        IniRead(path, "Interface", "ControlCancel", defaults.cancel), IniRead(path, "Interface", "ControlStop", defaults.stop))
    catch
        return defaults
}

WriteAppSettings(path, minimized, notifications, autoRecord := 1, language := "", autoUpdate := 0, keys := "") {
    if (!ProfileIntegerValid(minimized, 0, 1) || !ProfileIntegerValid(notifications, 0, 1)
        || !ProfileIntegerValid(autoRecord, 0, 1) || !ProfileIntegerValid(autoUpdate, 0, 1))
        throw ValueError("Invalid interface preferences")
    if (language != "" && language != "ru" && language != "en")
        throw ValueError("Unsupported interface language")
    ; Commit the preferences together, preserving other interface keys.
    try pairs := IniRead(path, "Interface")
    catch
        pairs := ""
    pairs := RegExReplace(pairs, "im)^(StartMinimized|ProfileNotifications|AutoRecordProfile|AutoUpdate)=.*(?:\R|$)", "")
    if language != ""
        pairs := RegExReplace(pairs, "im)^Language=.*(?:\R|$)", "")
    if IsObject(keys) {
        keys := ValidateServiceKeys(keys.record, keys.cancel, keys.stop)
        pairs := RegExReplace(pairs, "im)^(ControlRecord|ControlCancel|ControlStop)=.*(?:\R|$)", "")
    }
    pairs := RTrim(pairs, "`r`n")
    IniWrite((pairs != "" ? pairs "`n" : "") "StartMinimized=" minimized "`nProfileNotifications=" notifications "`nAutoRecordProfile=" autoRecord
        . "`nAutoUpdate=" autoUpdate . (language != "" ? "`nLanguage=" language : "")
        . (IsObject(keys) ? "`nControlRecord=" keys.record "`nControlCancel=" keys.cancel "`nControlStop=" keys.stop : ""), path, "Interface")
}

SetAppSettings(startValue, noticeValue, autoValue, language := "", updateValue := "0", recordKey := "", cancelKey := "", stopKey := "") {
    global StartMinimized, ProfileNotifications, AutoRecordProfile, AutoUpdate, LastObservedProfile, InterfaceSettingsPath, WebGui
    global IsRecording, IsPlaying, PickerOpen, AppUpdatePending, AppLanguage, WebLastState, ServiceKeys
    if (IsRecording || IsPlaying || PickerOpen || AppUpdatePending)
        return WebReport(UiText("Сначала заверши текущую операцию.", "Finish the current operation first."), "warning")
    if (!(startValue ~= "^[01]$") || !(noticeValue ~= "^[01]$") || !(autoValue ~= "^[01]$") || !(updateValue ~= "^[01]$"))
        throw ValueError("Invalid interface preferences")
    minimized := Integer(startValue), notifications := Integer(noticeValue), autoRecord := Integer(autoValue), autoUpdate := Integer(updateValue)
    if language = ""
        language := AppLanguage
    if (language != "ru" && language != "en")
        throw ValueError("Unsupported interface language")
    keys := recordKey = "" && cancelKey = "" && stopKey = "" ? ServiceKeys : ValidateServiceKeys(recordKey, cancelKey, stopKey)
    keysChanged := !ServiceKeysEqual(keys, ServiceKeys)
    if keysChanged && IsObject(ProfileHotkeyIndex) {
        for _, cfg in ProfileHotkeyIndex.guards
            for control in [keys.record, keys.cancel, keys.stop]
                if cfg.keys.Has(control)
                    throw ValueError(UiText("Совпадение с защитой ввода.", "Typing protection shortcut conflict."))
    }
    if (minimized != StartMinimized || notifications != ProfileNotifications || autoRecord != AutoRecordProfile || autoUpdate != AutoUpdate || language != AppLanguage || keysChanged) {
        ; Stage new variants first. The context predicate keeps them dormant
        ; until the settings are saved; failures leave the prior controls active.
        try {
            if keysChanged
                PrepareServiceHotkeys(keys)
            WriteAppSettings(InterfaceSettingsPath, minimized, notifications, autoRecord, language, autoUpdate, keys)
        } catch as err {
            PruneServiceHotkeys(ServiceKeys)
            throw err
        }
        if keysChanged {
            ServiceKeys := keys
            PruneServiceHotkeys(ServiceKeys)
            InvalidateWebData()
            WebLastState := ""
        }
        if (notifications != ProfileNotifications)
            LastObservedProfile := 0
        StartMinimized := minimized
        ProfileNotifications := notifications
        AutoRecordProfile := autoRecord
        AutoUpdate := autoUpdate
        if language != AppLanguage {
            AppLanguage := language
            try SetupTray()
            WebLastState := ""
        }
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
    SetTimer(DiagnosticPoll, 450)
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
    ; Most strings need no further escaping. Keep the original slow path
    ; only for the remaining control characters.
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
    static cachedKey := "", cachedData := "", libraryKey := "", libraryData := ""
    key := WebDataRevision "|" SelectedId "|" AppLanguage
    if (key = cachedKey)
        return {key: key, json: cachedData}
    nextLibraryKey := WebDataRevision "|" AppLanguage
    if (nextLibraryKey != libraryKey) {
        result := ',"profiles":['
        for profile in Profiles {
            if (A_Index > 1)
                result .= ","
            result .= '{"id":' profile.id ',"name":' WebJsonQuote(profile.id = 1 ? UiText("Общий", "Common") : profile.name)
                . ',"exePath":' WebJsonQuote(profile.exePath) ',"enabled":' (profile.enabled ? 'true' : 'false')
                . ',"guardSpec":' WebJsonQuote(GuardSpec(profile))
                . ',"includeCommon":' (profile.includeCommon ? 'true' : 'false') '}'
        }
        result .= '],"macros":['
        graph := MacroCallGraph(CurrentProfileState())
        for macro in Macros {
            if (A_Index > 1)
                result .= ","
            repeats := HasProp(macro, "repeat") ? macro.repeat : 1
            info := graph[macro.id]
            calls := ""
            for id in info.calls
                calls .= (A_Index > 1 ? "," : "") id
            result .= '{"id":' macro.id ',"name":' WebJsonQuote(macro.name)
                . ',"calls":[' calls '],"duration":' info.duration
                . ',"key":' WebJsonQuote(macro.key) ',"count":' macro.events.Length ',"compactCount":' CompactStepCount(macro.events)
                . ',"useLayout":' (MacroUsesLayout(macro) ? 'true' : 'false')
                . ',"repeat":' repeats ',"profileId":' macro.profileId ',"enabled":' (macro.enabled ? 'true' : 'false') '}'
        }
        libraryData := result "]"
        libraryKey := nextLibraryKey
    }
    result := libraryData ',"steps":['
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
            } else if kind = "macro_call" {
                child := FindById(event.targetId)
                name := UiText("Макрос", "Macro")
                detail := name ": " (IsObject(child) ? child.name : "?") (event.callRepeat > 1 ? " ×" event.callRepeat : "")
                ; Resolve duration in JS from the cached macro library metadata.
                extra := '"targetId":' event.targetId ',"callRepeat":' event.callRepeat
            } else if KeyboardStepKind(kind) {
                name := kind = "key_down" ? UiText("Нажать клавишу", "Key down") : UiText("Отпустить клавишу", "Key up")
                detail := name ": " KeyboardLabel(event.vk, event.sc)
                layout := KeyboardStepLayout(event)
                if layout != ""
                    detail .= " — HKL " layout
                extra := '"vk":' event.vk ',"sc":' event.sc ',"layout":' WebJsonQuote(layout)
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

; Temporary pre-release runtime measurements. No data leaves this computer.
; Event records are buffered in RAM and written only during idle sampling.
DiagnosticClock() {
    return DllCall("Kernel32\GetTickCount64", "UInt64")
}

DiagnosticQpc() {
    value := 0
    DllCall("Kernel32\QueryPerformanceCounter", "Int64*", &value)
    return value
}

StartDiagnostics(path, schedule := true) {
    global Diagnostics, Profiles, Macros, RegisteredProfileKeys, StartMinimized, ProfileNotifications
    frequency := 0
    DllCall("Kernel32\QueryPerformanceFrequency", "Int64*", &frequency)
    Diagnostics := {path: path, start: DiagnosticClock(), pending: [], dropped: 0,
        previous: Map(), lastSample: 0, lastProfile: -999, frequency: Max(1, frequency),
        cpuCount: Max(1, DllCall("Kernel32\GetActiveProcessorCount", "UShort", 0xFFFF, "UInt")),
        polls: 0, pollTicks: 0, maxPollTicks: 0, lastPoll: 0, maxPollGap: 0}
    DiagnosticEvent("session", "version=" AppVersion() " | windows=" A_OSVersion
        " | ahk=" A_AhkVersion " | logical_cpus=" Diagnostics.cpuCount
        " | profiles=" Profiles.Length " | macros=" Macros.Length " | hotkeys=" RegisteredProfileKeys.Count
        " | minimized=" StartMinimized " | notices=" ProfileNotifications)
    DiagnosticSample()
    if schedule {
        SetTimer(DiagnosticSample, 60000)
        OnExit(StopDiagnostics)
    }
}

DiagnosticEvent(event, details := "") {
    global Diagnostics
    if !IsObject(Diagnostics)
        return
    try {
        d := Diagnostics
        if d.pending.Length >= 1024 {
            d.dropped += 1
            return
        }
        d.pending.Push(FormatTime(, "yyyy-MM-dd HH:mm:ss") " | " event " | " SubStr(details, 1, 512))
    }
}


; Temporary diagnostic probe for the explicit hotkey picker only.
PickerFocusDetails() {
    global Diagnostics
    if !IsObject(Diagnostics)
        return ""
    global WebGui
    context := KeyboardLayoutContext()
    active := WebWindowIsActive()
    childFocused := IsObject(context) && IsObject(WebGui) && (context.hwnd = WebGui.Hwnd || DllCall("User32\IsChild", "Ptr", WebGui.Hwnd, "Ptr", context.hwnd, "Int"))
    layout := active && IsObject(context) ? KeyboardLayoutId(context.hkl) : "n/a"
    return "active=" active " | visible=" WebWindowVisible() " | focus_child=" (childFocused ? 1 : 0) " | hkl=" layout
}

ResetPickerCapture() {
    global PickerOpen
    if !PickerOpen
        return
    PickerOpen := false
    StopPickerDiagnostics()
    DiagnosticEvent("picker_close", PickerFocusDetails())
}

StartPickerDiagnostics() {
    global PickerProbe, PickerTraceCount, Diagnostics
    StopPickerDiagnostics()
    PickerTraceCount := 0
    DiagnosticEvent("picker_open", PickerFocusDetails())
    if IsObject(Diagnostics) {
        try {
            hook := InputHook("V L0 I101")
            hook.KeyOpt("{All}", "NI")
            hook.OnKeyDown := PickerProbeKey
            PickerProbe := hook
            hook.Start()
        } catch as err {
            DiagnosticEvent("picker_probe_error", err.What)
        }
    }
    ; Do not reenter WebView COM during a synchronous bridge callback.
    SetTimer(FocusHotkeyPicker, -1)
}

FocusHotkeyPicker() {
    global PickerOpen, WebGui
    if !PickerOpen || !IsObject(WebGui)
        return
    DiagnosticEvent("picker_focus_before", PickerFocusDetails())
    if WebWindowIsActive() {
        try {
            WebGui.Control.MoveFocus(0)
            DiagnosticEvent("picker_focus_after", PickerFocusDetails())
        } catch as err {
            DiagnosticEvent("picker_focus_error", err.What ":" err.Line)
        }
    }
}

PickerProbeKey(hook, vk, sc) {
    global PickerOpen, PickerProbe
    if !PickerOpen || !IsObject(PickerProbe) || hook != PickerProbe || !WebWindowIsActive()
        return
    detail := Format("vk={:02X} sc={:03X}", vk, sc)
    detail .= " ctrl=" GetKeyState("Ctrl", "P") " alt=" GetKeyState("Alt", "P") " shift=" GetKeyState("Shift", "P")
    PickerTrace("native_down", detail)
}

PickerTrace(stage, detail := "") {
    global PickerOpen, PickerTraceCount, Diagnostics
    if !IsObject(Diagnostics) || !PickerOpen || PickerTraceCount >= 96
        return
    if !(stage ~= "^(native_down|opened|dom_key|accepted|rejected|confirm|focus|mouse)$")
        return
    PickerTraceCount += 1
    DiagnosticEvent("picker_" stage, SubStr(RegExReplace(detail, "[^a-zA-Z0-9 _=+^!.-]", "?"), 1, 180))
}

StopPickerDiagnostics(*) {
    global PickerProbe
    SetTimer(FocusHotkeyPicker, 0)
    hook := PickerProbe
    PickerProbe := ""
    if IsObject(hook)
        try hook.Stop()
}

DiagnosticProfile(id) {
    global Diagnostics
    if !IsObject(Diagnostics) || id <= 0 || id = Diagnostics.lastProfile
        return
    Diagnostics.lastProfile := id
    DiagnosticEvent("profile", "id=" id)
}

DiagnosticPoll(*) {
    global Diagnostics
    if !IsObject(Diagnostics)
        return PublishWebState()
    d := Diagnostics
    start := DiagnosticQpc()
    now := DiagnosticClock()
    if d.lastPoll
        d.maxPollGap := Max(d.maxPollGap, now - d.lastPoll)
    d.lastPoll := now
    try PublishWebState()
    finally {
        elapsed := DiagnosticQpc() - start
        d.polls += 1
        d.pollTicks += elapsed
        d.maxPollTicks := Max(d.maxPollTicks, elapsed)
    }
}

; Obtain the current engine and its WebView2 descendants, not unrelated
; browser processes. One native snapshot per minute, no WMI or shell process.
DiagnosticProcessIds() {
    root := ProcessExist(), entries := Map(), selected := Map(root, true)
    snapshot := DllCall("Kernel32\CreateToolhelp32Snapshot", "UInt", 2, "UInt", 0, "Ptr")
    if (snapshot = -1 || !snapshot)
        throw OSError(A_LastError)
    try {
        entry := Buffer(A_PtrSize = 8 ? 568 : 556, 0)
        NumPut("UInt", entry.Size, entry)
        ok := DllCall("Kernel32\Process32FirstW", "Ptr", snapshot, "Ptr", entry, "Int")
        if !ok
            throw OSError(A_LastError)
        while ok {
            pid := NumGet(entry, 8, "UInt")
            parent := NumGet(entry, A_PtrSize = 8 ? 32 : 24, "UInt")
            exe := StrGet(entry.Ptr + (A_PtrSize = 8 ? 44 : 36), "UTF-16")
            entries[pid] := {parent: parent, web: StrLower(exe) = "msedgewebview2.exe"}
            ok := DllCall("Kernel32\Process32NextW", "Ptr", snapshot, "Ptr", entry, "Int")
        }
    } finally DllCall("Kernel32\CloseHandle", "Ptr", snapshot)
    ; Resolve the descendant tree even when process enumeration is unordered.
    changed := true
    while changed {
        changed := false
        for pid, row in entries {
            if (row.web && !selected.Has(pid) && selected.Has(row.parent)) {
                selected[pid] := true
                changed := true
            }
        }
    }
    return selected
}

DiagnosticReadProcess(pid) {
    handle := DllCall("Kernel32\OpenProcess", "UInt", 0x1000, "Int", false, "UInt", pid, "Ptr")
    if !handle
        return ""
    try {
        times := Buffer(32, 0)
        if !DllCall("Kernel32\GetProcessTimes", "Ptr", handle, "Ptr", times.Ptr, "Ptr", times.Ptr + 8,
            "Ptr", times.Ptr + 16, "Ptr", times.Ptr + 24, "Int")
            return ""
        memory := Buffer(A_PtrSize = 8 ? 80 : 44, 0)
        NumPut("UInt", memory.Size, memory)
        if !DllCall("Kernel32\K32GetProcessMemoryInfo", "Ptr", handle, "Ptr", memory, "UInt", memory.Size, "Int")
            return ""
        return {created: NumGet(times, 0, "Int64"),
            cpu: NumGet(times, 16, "Int64") + NumGet(times, 24, "Int64"),
            working: NumGet(memory, A_PtrSize = 8 ? 16 : 12, "UPtr"),
            private: NumGet(memory, A_PtrSize = 8 ? 72 : 40, "UPtr")}
    } finally DllCall("Kernel32\CloseHandle", "Ptr", handle)
}

DiagnosticSample(*) {
    global Diagnostics, IsPlaying, IsRecording, PickerOpen, PendingPlaybackId, ProfileMutationInProgress
    global RegisteredProfileKeys, ProfileHotkeyIndex, Macros, Profiles, ProfileRuntimeReady
    if !IsObject(Diagnostics) || IsPlaying || IsRecording || PickerOpen || PendingPlaybackId || ProfileMutationInProgress
        return
    d := Diagnostics
    try {
        now := DiagnosticClock(), root := ProcessExist(), current := Map()
        span := d.lastSample ? now - d.lastSample : 0
        engineWs := 0, enginePrivate := 0, engineCpu := 0, webWs := 0, webPrivate := 0, webCpu := 0
        engineOk := false, engineDelta := false, webCount := 0, webDeltas := 0, missed := 0
        for pid in DiagnosticProcessIds() {
            info := DiagnosticReadProcess(pid)
            if !IsObject(info) {
                missed += 1
                continue
            }
            current[pid] := info
            old := d.previous.Get(pid, "")
            comparable := span > 0 && IsObject(old) && old.created = info.created
            delta := comparable ? Max(0, info.cpu - old.cpu) : 0
            if (pid = root) {
                engineOk := true, engineDelta := comparable
                engineWs := info.working, enginePrivate := info.private, engineCpu := delta
            } else {
                webCount += 1
                webWs += info.working, webPrivate += info.private, webCpu += delta
                if comparable
                    webDeltas += 1
            }
        }
        ; CPU is percent of all logical processors over the actual interval.
        ; New/exited WebView processes can make the sampled CPU a lower bound.
        divisor := Max(1, span) * 10000 * d.cpuCount
        enginePct := engineDelta ? Round(engineCpu * 100 / divisor, 3) : "n/a"
        webPct := span > 0 && webDeltas = webCount && missed = 0 ? Round(webCpu * 100 / divisor, 3) : "n/a"
        avgPoll := d.polls ? Round(d.pollTicks * 1000 / d.frequency / d.polls, 3) : 0
        maxPoll := Round(d.maxPollTicks * 1000 / d.frequency, 3)
        DiagnosticEvent("sample", "uptime_ms=" (now - d.start) " | interval_ms=" span
            " | engine_ok=" engineOk " | engine_cpu_pct=" enginePct " | engine_ws_mib=" Round(engineWs / 1048576, 2)
            " | engine_private_mib=" Round(enginePrivate / 1048576, 2)
            " | web_count=" webCount " | web_cpu_pct=" webPct " | web_ws_sum_mib=" Round(webWs / 1048576, 2)
            " | web_private_mib=" Round(webPrivate / 1048576, 2) " | unreadable=" missed)
        DiagnosticEvent("health", "visible=" WebWindowVisible() " | profiles=" Profiles.Length " | macros=" Macros.Length
            " | registered=" RegisteredProfileKeys.Count " | expected=" ProfileIndexKeys(ProfileHotkeyIndex).Count
            " | runtime_ready=" ProfileRuntimeReady " | polls=" d.polls " | poll_avg_ms=" avgPoll
            " | poll_max_ms=" maxPoll " | poll_gap_max_ms=" d.maxPollGap)
        d.previous := current, d.lastSample := now
        d.polls := 0, d.pollTicks := 0, d.maxPollTicks := 0, d.maxPollGap := 0
    } catch as err {
        DiagnosticEvent("sample_error", err.What ":" err.Line " | " err.Message)
    }
    FlushDiagnostics()
}

FlushDiagnostics() {
    global Diagnostics
    if !IsObject(Diagnostics)
        return
    d := Diagnostics
    if (!d.pending.Length && !d.dropped)
        return
    ; A single append per sample; no per-click or per-timer disk writes.
    try {
        if FileExist(d.path) && FileGetSize(d.path) >= 1048576
            FileMove(d.path, d.path ".1.log", true)
        batch := d.pending, d.pending := []
        dropped := d.dropped, d.dropped := 0
        text := ""
        for line in batch
            text .= line "`n"
        if dropped
            text .= FormatTime(, "yyyy-MM-dd HH:mm:ss") " | dropped | count=" dropped "`n"
        FileAppend(text, d.path, "UTF-8")
    } catch as err {
        LogAppError("diagnostics", "Could not write diagnostic log", err)
    }
}

StopDiagnostics(*) {
    global Diagnostics
    if !IsObject(Diagnostics)
        return
    SetTimer(DiagnosticSample, 0)
    if FileExist(A_ScriptDir "\CHAT-TEST.txt")
        GuardExitSummary()
    DiagnosticEvent("session_end", "uptime_ms=" (DiagnosticClock() - Diagnostics.start))
    FlushDiagnostics()
    Diagnostics := ""
}

WebWindowVisible() {
    global WebGui
    return IsObject(WebGui) && DllCall("User32\IsWindowVisible", "Ptr", WebGui.Hwnd, "Int")
}

PublishWebState(force := false, *) {
    global WebGui, WebLastState, SelectedId, IsRecording, IsPlaying
    global AppLanguage, SelectedProfileId, MacrosPaused, ProfileMutationInProgress
    global PendingPlaybackId, ProfileRuntimeReady, AppUpdatePending, UpdateCheckRequest, UpdateCheckInteractive, AvailableUpdateVersion
    global StartMinimized, ProfileNotifications, AutoRecordProfile, AutoUpdate, Diagnostics, ServiceKeys
    if !IsObject(WebGui) || ProfileMutationInProgress
        return
    visible := force || WebWindowVisible()
    ; Reuse one foreground lookup; normally skip it when hidden and notifications are off.
    ; The temporary diagnostic build also measures context while hidden.
    activeProfile := (visible || ProfileNotifications || IsObject(Diagnostics)) ? ProfileForegroundId(-1) : 0
    GuardCleanup()
    DiagnosticProfile(activeProfile)
    if ProfileNotifications
        UpdateProfileNotice(activeProfile)
    ; Hidden editors still skip full state serialization.
    if !visible {
        if IsRecording
            PublishWebActivity()
        return
    }
    static lastSentTableKey := ""
    forceActivity := force || WebLastState = ""
    canUndo := CanUndoMacro(SelectedId)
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
        . ',"pendingPlayback":' (PendingPlaybackId ? 'true' : 'false')
        . ',"guardCount":' Guard.sessions.Count
        . ',"runtimeReady":' (ProfileRuntimeReady ? 'true' : 'false')
        . ',"updating":' (AppUpdatePending ? 'true' : 'false')
        . ',"checkingUpdate":' (IsObject(UpdateCheckRequest) && UpdateCheckInteractive ? 'true' : 'false')
        . ',"updateAvailable":' WebJsonQuote(AvailableUpdateVersion)
        . ',"version":' WebJsonQuote(AppVersion())
        . ',"language":' WebJsonQuote(AppLanguage)
        . ',"startMinimized":' (StartMinimized ? 'true' : 'false')
        . ',"profileNotifications":' (ProfileNotifications ? 'true' : 'false')
        . ',"autoRecordProfile":' (AutoRecordProfile ? 'true' : 'false')
        . ',"autoUpdate":' (AutoUpdate ? 'true' : 'false')
        . ',"serviceKeys":{"record":' WebJsonQuote(ServiceKeys.record) ',"cancel":' WebJsonQuote(ServiceKeys.cancel) ',"stop":' WebJsonQuote(ServiceKeys.stop) '}'
        . ',"dataKey":' WebJsonQuote(tables.key)
    header := result
    result := ',"rows":['
    for index, row in SelectedStepRows()
        result .= (index > 1 ? "," : "") row
    result .= ']}'
    ; Compare the small mutable portion before concatenating cached table JSON.
    stateKey := header result
    if (forceActivity || stateKey != WebLastState) {
        ; A state-only update never serializes or transfers unchanged rows.
        ; Ready/restore and new data revisions always send a full snapshot.
        includeTables := forceActivity || tables.key != lastSentTableKey
        try {
            WebGui.PostWebMessageAsJson(header (includeTables ? tables.json : "") result)
            WebLastState := stateKey
            lastSentTableKey := tables.key
        }
    }
    PublishWebActivity(forceActivity)
    if WebWindowVisible()
        FlushDeferredWebNotice()
}

; Independent small messages: progress updates do not resend table data.
PublishWebActivity(force := false) {
    global WebGui, IsRecording, IsPlaying, Draft, PlaybackProgress, RecordingTargetId, CompactStepView
    static lastActivity := "", previousRecordCount := -1, compactCount := 0, previousDraft := ""
    if (IsRecording && IsObject(Draft)) {
        draftSnapshot := Draft
        eventCount := draftSnapshot.events.Length
        if (!IsObject(previousDraft) || previousDraft != draftSnapshot || previousRecordCount > eventCount || previousRecordCount < 0) {
            previousDraft := draftSnapshot
            previousRecordCount := 0
            compactCount := 0
        }
        if eventCount != previousRecordCount {
            compactCount := CountAppendedCompactSteps(draftSnapshot.events, previousRecordCount, compactCount, eventCount)
            previousRecordCount := eventCount
        }
        result := '{"type":"activity","mode":"recording","name":' WebJsonQuote(draftSnapshot.name)
            . ',"count":' eventCount ',"compactCount":' compactCount '}'
    } else if (IsPlaying && IsObject(PlaybackProgress)) {
        previousDraft := ""
        previousRecordCount := -1
        p := PlaybackProgress
        result := '{"type":"activity","mode":"playing","name":' WebJsonQuote(p.name)
            . ',"step":' p.step ',"steps":' p.steps ',"repeat":' p.repeat ',"repeats":' p.repeats
            . ',"compactStep":' p.compactMap[p.step] ',"compactSteps":' p.compactMap[p.steps]
            . ',"completed":' p.completed ',"compactCompleted":' CompactPlaybackCompleted(p.compactMap, p.completed) '}'
    } else {
        previousRecordCount := -1
        previousDraft := ""
        result := '{"type":"activity","mode":"idle"}'
    }
    if (!force && result = lastActivity)
        return
    if (IsRecording && IsObject(Draft)) {
        hint := RecordingControlHint(RecordingTargetId)
        ShowRecordingHint(hint "`n" UiText("Записано: ", "Recorded: ") (CompactStepView ? compactCount : eventCount))
    }
    try {
        WebGui.PostWebMessageAsJson(result)
        lastActivity := result
    }
}

WebReport(message, kind := "info", err := "") {
    global WebGui, DeferredWebNotice
    if (kind = "error")
        LogAppError("interface", message, err)
    ; A hidden editor cannot show a toast. Keep only the most recent
    ; warning/error for its next opening; ordinary successes never accumulate.
    if !WebWindowVisible() {
        if ((kind = "warning" || kind = "error") && PreferDeferredNotice(DeferredWebNotice, kind))
            DeferredWebNotice := {message: message, kind: kind}
        return
    }
    try WebGui.PostWebMessageAsJson('{"type":"toast","text":' WebJsonQuote(message) ',"kind":' WebJsonQuote(kind) '}')
}

PreferDeferredNotice(existing, kind) {
    return !IsObject(existing) || existing.kind != "error" || kind = "error"
}

FlushDeferredWebNotice() {
    global DeferredWebNotice
    if !IsObject(DeferredWebNotice)
        return
    notice := DeferredWebNotice
    ; Post directly: a previously logged error must not be logged again.
    global WebGui
    prefix := notice.kind = "error" ? UiText("Последняя ошибка: ", "Last error: ") : UiText("Последнее предупреждение: ", "Last warning: ")
    try {
        WebGui.PostWebMessageAsJson('{"type":"toast","text":' WebJsonQuote(prefix notice.message) ',"kind":' WebJsonQuote(notice.kind) '}')
        if DeferredWebNotice = notice
            DeferredWebNotice := ""
    }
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

NextAvailableUpdate(current, status, version) {
    return status = "available" ? version : status = "latest" ? "" : current
}

; Mark a release once per session and persist the marker across restarts.
; A read-only settings directory must not prevent checking for updates.
MarkUpdateNotice(path, version) {
    global LastUpdateNoticeVersion
    if version = "" || version = LastUpdateNoticeVersion
        return false
    LastUpdateNoticeVersion := version
    try {
        if IniRead(path, "Updates", "LastNotifiedVersion", "") = version
            return false
        IniWrite(version, path, "Updates", "LastNotifiedVersion")
    }
    return true
}

ScheduleBackgroundUpdate(delay) {
    ; Test installations use a different updater. Never start it automatically.
    if !FileExist(A_ScriptDir "\.testing-channel")
        SetTimer(BackgroundUpdateTick, -delay)
}

BackgroundUpdateTick(*) {
    CheckAppUpdates(true)
}

UpdateInstallerRunning(path) {
    ; A leftover lock file is harmless; only an active exclusive handle
    ; indicates installation. Never open or truncate the file ourselves.
    if !FileExist(path)
        return false
    handle := DllCall("Kernel32\CreateFileW", "Str", path, "UInt", 0x80000000, "UInt", 7,
        "Ptr", 0, "UInt", 3, "UInt", 0x80, "Ptr", 0, "Ptr")
    if handle = -1
        return A_LastError = 32 || A_LastError = 33
    DllCall("Kernel32\CloseHandle", "Ptr", handle)
    return false
}

UpdateOperationBusy() {
    global IsRecording, IsPlaying, PickerOpen, EditorModalOpen, PendingPlaybackId, ProfileMutationInProgress
    return IsRecording || IsPlaying || PickerOpen || EditorModalOpen || PendingPlaybackId || ProfileMutationInProgress
}

BackgroundUpdateBlocked() {
    global AppUpdatePending
    return AppUpdatePending || UpdateOperationBusy()
}

ShouldAutoInstall(status, interactive, optedIn, busy, testing) {
    return status = "available" && !interactive && optedIn && !busy && !testing
}

CheckAppUpdates(background := false) {
    global UpdateCheckRequest, UpdateCheckStartedAt, UpdateCheckInteractive, IsRecording, IsPlaying
    if FileExist(A_ScriptDir "\.testing-channel") {
        if !background
            ApplyAppUpdate()
        return
    }
    ; A manual request already counts as the startup check.
    if background && IsObject(UpdateCheckRequest)
        return
    if background && BackgroundUpdateBlocked() {
        ; Defer the single startup request until safe; no periodic network check.
        ScheduleBackgroundUpdate(60000)
        return
    }
    if (IsRecording || IsPlaying) {
        WebUpdateMessage("error", "", UiText("Сначала останови запись или воспроизведение.", "Stop recording or playback first."))
        return
    }
    ; Manual checks supersede any startup check that has not started yet.
    if !background
        SetTimer(BackgroundUpdateTick, 0)
    if IsObject(UpdateCheckRequest) {
        ; A manual request can join a background request instead of being lost.
        if !background
            UpdateCheckInteractive := true
        return
    }
    UpdateCheckInteractive := !background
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
        FinishAppUpdateCheck("error", "", err.Message)
    }
}

FinishAppUpdateCheck(status, version := "", message := "") {
    global UpdateCheckRequest, UpdateCheckInteractive, AvailableUpdateVersion, InterfaceSettingsPath, AutoUpdate
    interactive := UpdateCheckInteractive
    if IsObject(UpdateCheckRequest)
        try UpdateCheckRequest.Abort()
    UpdateCheckRequest := ""
    UpdateCheckInteractive := false
    SetTimer(PollAppUpdates, 0)
    nextVersion := NextAvailableUpdate(AvailableUpdateVersion, status, version)
    if (nextVersion != AvailableUpdateVersion) {
        AvailableUpdateVersion := nextVersion
        try SetupTray()
    }
    ; Startup checks alone can trigger opt-in installation. Manual checks
    ; always preserve their existing explicit confirmation dialog.
    if ShouldAutoInstall(status, interactive, AutoUpdate, BackgroundUpdateBlocked(), FileExist(A_ScriptDir "\.testing-channel")) {
        if ApplyAppUpdate(version)
            return
    }
    ; A manual check already shows the version, so it also marks it as seen.
    if status = "available" && MarkUpdateNotice(InterfaceSettingsPath, version) && !interactive {
        text := UiText("Доступно обновление: ", "Update available: ") version
        if WebWindowIsActive()
            WebReport(text, "info")
        else
            try TrayTip(text, "MouseMacro", 0x34)
    }
    ; One check per startup, even after a silent network failure.
    if interactive
        WebUpdateMessage(status, version, message)
}

PollAppUpdates(*) {
    global UpdateCheckRequest, UpdateCheckStartedAt, UpdateCheckInteractive
    if !IsObject(UpdateCheckRequest) {
        SetTimer(PollAppUpdates, 0)
        return
    }
    ; An asynchronous request may finish during a macro: defer processing
    ; and any notice until the protected operation is over.
    if !UpdateCheckInteractive && BackgroundUpdateBlocked()
        return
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
        FinishAppUpdateCheck(state, version)
    } catch as err {
        FinishAppUpdateCheck("error", "", err.Message)
    }
}

ApplyAppUpdate(automaticVersion := "") {
    global IsRecording, IsPlaying, AppUpdatePending, PendingAutoUpdateVersion
    if (IsRecording || IsPlaying || (automaticVersion != "" && BackgroundUpdateBlocked())) {
        if automaticVersion = ""
            WebUpdateMessage("error", "", UiText("Сначала останови запись или воспроизведение.", "Stop recording or playback first."))
        return false
    }
    if AppUpdatePending
        return false
    if FileExist(A_ScriptDir "\.testing-channel") {
        if automaticVersion != ""
            return false
        if !FileExist(A_ScriptDir "\Update_MouseMacro_Test.cmd")
            return UpdateLaunchError("Не найден Update_MouseMacro_Test.cmd рядом с программой.", "Update_MouseMacro_Test.cmd was not found next to the application.", false)
        CancelPendingPlayback()
    } else {
        if !FileExist(A_ScriptDir "\Update_MouseMacro.cmd")
            return UpdateLaunchError("Не найден Update_MouseMacro.cmd рядом с программой.", "Update_MouseMacro.cmd was not found next to the application.", automaticVersion != "")
        if !FileExist(A_ScriptDir "\Update_MouseMacro.ps1")
            return UpdateLaunchError("Не найден Update_MouseMacro.ps1 рядом с программой.", "Update_MouseMacro.ps1 was not found next to the application.", automaticVersion != "")
    }
    ; Do not exit inside the synchronous WebView2 host callback.
    PendingAutoUpdateVersion := automaticVersion
    AppUpdatePending := true
    SetTimer(LaunchAppUpdateAfterWebCallback, -250)
    return true
}

UpdateLaunchError(ru, en, automatic, detail := "") {
    message := UiText(ru, en) detail
    if automatic {
        LogAppError("update", message)
        try TrayTip(message, "MouseMacro", 0x34)
    } else
        WebUpdateMessage("error", "", message)
    return false
}

LaunchAppUpdateAfterWebCallback(*) {
    global AppUpdatePending, PendingAutoUpdateVersion, IsRecording, IsPlaying, AutoUpdate
    if !AppUpdatePending
        return
    version := PendingAutoUpdateVersion
    PendingAutoUpdateVersion := ""
    automatic := version != ""
    ; Recheck after the short handoff delay; do not interrupt a newly
    ; opened editor or macro operation, nor install after opt-out.
    if automatic && (!AutoUpdate || UpdateOperationBusy() || FileExist(A_ScriptDir "\.testing-channel")
        || UpdateInstallerRunning(A_ScriptDir "\.mousemacro-update.lock")) {
        AppUpdatePending := false
        return
    }
    if (IsRecording || IsPlaying) {
        AppUpdatePending := false
        return WebUpdateMessage("error", "", UiText("Сначала останови запись или воспроизведение.", "Stop recording or playback first."))
    }
    testing := FileExist(A_ScriptDir "\.testing-channel")
    updater := A_ScriptDir (testing ? "\Update_MouseMacro_Test.cmd" : "\Update_MouseMacro.cmd")
    try {
        if !FileExist(updater)
            throw Error("Updater is missing: " updater)
        if automatic {
            script := A_ScriptDir "\Update_MouseMacro.ps1"
            if !FileExist(script) || !RegExMatch(version, "i)^\d+\.\d+\.\d+(?:-[a-z0-9.-]+)?$")
                throw Error("Invalid automatic update request")
            ; Use the existing updater with an explicit target version and
            ; recover/restart without running a second automatic check.
            command := '"' A_WinDir '\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' script '" -AutomaticVersion "' version '" -PreviousProcessId ' ProcessExist() ' -AutoHotkeyPath "' A_AhkPath '"'
            Run(command, A_ScriptDir, "Hide")
            try TrayTip(UiText("Установка обновления: ", "Installing update: ") version, "MouseMacro", 0x34)
        } else {
            ; The private test loader waits for the current process to exit.
            command := '"' A_ComSpec '" /d /c ""' updater '"' (testing ? " " ProcessExist() : "") '"'
            Run(command, A_ScriptDir)
        }
        ExitApp()
    } catch as err {
        AppUpdatePending := false
        UpdateLaunchError("Не удалось запустить обновление: ", "Could not start the update: ", automatic, err.Message)
    }
}
