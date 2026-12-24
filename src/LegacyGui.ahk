; Window, tray and hotkey lifecycle. Historical filename retained for updater compatibility.
IsManagerWindow(hwnd) {
    global WebGui
    return hwnd && IsObject(WebGui) && hwnd = WebGui.Hwnd
}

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

PickerMouseCaptureActive() {
    global PickerOpen, EditorModalOpen
    if !PickerOpen || !EditorModalOpen || !WebWindowIsActive() || !WebWindowVisible()
        return false
    ; A middle click on another window need not activate that window.
    MouseGetPos(,, &under)
    return IsManagerWindow(under)
}

OnWebSideButton(button) {
    global WebGui
    if PickerMouseCaptureActive() {
        combo := MouseHotkeyModifiers() button
        try WebGui.PostWebMessageAsJson('{"type":"capturedHotkey","key":' WebJsonQuote(combo) '}')
    }
}

SetupTray() {
    global MacrosPaused, AvailableUpdateVersion
    A_TrayMenu.Delete()
    A_TrayMenu.Add(UiText("Открыть MouseMacro", "Open MouseMacro"), ShowWindow)
    A_TrayMenu.Add()
    A_TrayMenu.Add(MacrosPaused ? UiText("Возобновить макросы", "Resume macros") : UiText("Приостановить макросы", "Pause macros"), PauseMacrosFromTray)
    updateLabel := AvailableUpdateVersion != ""
        ? UiText("Доступно обновление: ", "Update available: ") AvailableUpdateVersion
        : UiText("Проверить обновления", "Check for updates")
    A_TrayMenu.Add(UiText("Сбросить защиту ввода", "Reset typing protection"), GuardReset)
    A_TrayMenu.Add(UiText("Отметить сбой ввода", "Mark typing issue"), GuardMark)
    A_TrayMenu.Add(UiText("Отчёт о вводе и журнал", "Typing report and log"), GuardReport)
    A_TrayMenu.Add(updateLabel, CheckUpdatesFromTray)
    A_TrayMenu.Add()
    A_TrayMenu.Add(UiText("Выход", "Exit"), ExitManager)
    A_TrayMenu.Default := UiText("Открыть MouseMacro", "Open MouseMacro")
    A_TrayMenu.ClickCount := 2
    A_IconTip := "MouseMacro"
    if AvailableUpdateVersion != ""
        A_IconTip := "MouseMacro — " updateLabel
}

; Shared runtime error log, created only when an error occurs.
; Logging is best-effort and must never affect the original error handling.
LogAppError(area, message, err := "") {
    global ErrorLogPath
    DiagnosticEvent("error", "area=" area)
    if (ErrorLogPath = "")
        return
    try {
        if FileExist(ErrorLogPath) && FileGetSize(ErrorLogPath) >= 262144 {
            FileMove(ErrorLogPath, ErrorLogPath ".1.log", 1)
        }
        if IsObject(err) {
            SplitPath(err.File, &source)
            message .= " | " err.Message " | extra=" err.Extra " | at=" source ":" err.Line " " err.What
        }
        message := StrReplace(StrReplace(message, "`r", " "), "`n", " ")
        FileAppend(FormatTime(, "yyyy-MM-dd HH:mm:ss") " | " AppVersion() " | " area " | "
            . SubStr(message, 1, 4096) "`n", ErrorLogPath, "UTF-8")
    }
}

LogUnhandledAppError(err, mode) {
    LogAppError("unhandled", "mode=" mode, err)
    return 0 ; Preserve AutoHotkey's normal error handling.
}

NextObservedProfile(previous, current) {
    ; Remember the last announced application profile across Alt+Tab,
    ; Common and unknown/blocked contexts.
    return current > 1 ? current : previous
}

UpdateProfileNotice(current) {
    global LastObservedProfile
    next := NextObservedProfile(LastObservedProfile, current)
    if (next = LastObservedProfile)
        return
    LastObservedProfile := next
    if (next > 1) {
        profile := FindProfile(next)
        if IsObject(profile) {
            try ShowProfileNotice(profile)
            catch as err
                LogAppError("notification", "Fallback failed", err)
        } else {
            LogAppError("notification", "Profile missing: id=" next)
        }
    }
}

; Use native WinRT ToastGeneric notifications, not a custom overlay or a
; PowerShell process. The sender is registered per user only on first use.
ShowProfileNotice(profile) {
    DiagnosticEvent("notice_attempt", "profile=" profile.id)
    stage := "identity"
    try {
        identity := NoticeIdentity()
        stage := "icon"
        image := NoticeProfileImage(profile, identity)
        stage := "xml"
        xml := BuildProfileToastXml(profile.name, UiText("Профиль активирован", "Profile activated"), image)
        stage := "winrt"
        WithNoticeRuntime(SendProfileToast, identity.id, xml)
    } catch as err {
        LogAppError("notification." stage, "Native toast failed", err)
        ; Preserve a silent native notification if registration/WinRT is unavailable.
        TrayTip(UiText("Профиль активирован", "Profile activated"), profile.name, 0x34)
        DiagnosticEvent("notice_fallback", "submitted")
    }
}

NoticeGuid(value) {
    guid := Buffer(16, 0)
    if DllCall("Ole32\CLSIDFromString", "Str", value, "Ptr", guid, "Int") != 0
        throw Error("Invalid notification interface GUID")
    return guid
}

; IPropertyStore + IPersistFile: official desktop-toast AppUserModelID shortcut.
SaveNoticeShortcut(path, appId, iconPath) {
    link := ComObject("{00021401-0000-0000-C000-000000000046}", "{000214F9-0000-0000-C000-000000000046}")
    ComCall(20, link, "Str", A_AhkPath)
    ComCall(11, link, "Str", '"' A_ScriptDir '\Start_MouseMacro.ahk"')
    ComCall(9, link, "Str", A_ScriptDir)
    ComCall(17, link, "Str", iconPath, "Int", 0)
    store := ComObjQuery(link, "{886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99}")
    key := Buffer(20, 0)
    DllCall("Ole32\CLSIDFromString", "Str", "{9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3}", "Ptr", key)
    NumPut("UInt", 5, key, 16) ; System.AppUserModel.ID
    value := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
    NumPut("UShort", 31, value, 0) ; VT_LPWSTR, borrowed for synchronous SetValue
    NumPut("Ptr", StrPtr(appId), value, 8)
    ComCall(6, store, "Ptr", key, "Ptr", value)
    ComCall(7, store)
    persist := ComObjQuery(link, "{0000010B-0000-0000-C000-000000000046}")
    ComCall(6, persist, "Str", path, "Int", true)
}

NoticeIdentity() {
    static identity := ""
    if IsObject(identity)
        return identity
    appId := "Gh0StCK.MouseMacro"
    folder := EnvGet("LOCALAPPDATA") "\MouseMacro\Notifications"
    if (EnvGet("LOCALAPPDATA") = "")
        throw Error("Local notification cache unavailable")
    DirCreate(folder)
    ico := A_ScriptDir "\MouseMacro.ico"
    logo := folder "\MouseMacro.png"
    ExportNoticeIcon(ico, logo, true)
    ; A dedicated shortcut provides the display name for unpackaged Win32 toasts.
    ; Never replace an unrelated existing shortcut.
    shortcutDir := A_Programs "\MouseMacro"
    DirCreate(shortcutDir)
    shortcut := shortcutDir "\MouseMacro.lnk"
    if FileExist(shortcut) {
        existing := ComObject("WScript.Shell").CreateShortcut(shortcut)
        if !InStr(existing.Arguments, "\Start_MouseMacro.ahk")
            throw Error("MouseMacro notification shortcut already belongs to another application")
    }
    SaveNoticeShortcut(shortcut, appId, ico)
    key := "HKCU\Software\Classes\AppUserModelId\" appId
    RegWrite("MouseMacro", "REG_SZ", key, "DisplayName")
    RegWrite(logo, "REG_SZ", key, "IconUri")
    identity := {id: appId, folder: folder, logo: logo}
    return identity
}

NoticeProfileImage(profile, identity) {
    static cached := Map()
    ; Cache only within this process. A changed EXE for the same profile is
    ; re-extracted, and icon failures always fall back to the MouseMacro logo.
    signature := profile.exePath
    if cached.Has(profile.id) && cached[profile.id].signature = signature
        return cached[profile.id].path
    path := identity.folder "\profile-" profile.id ".png"
    try ExportNoticeIcon(profile.exePath, path)
    catch as err {
        LogAppError("notification.icon", "Using MouseMacro icon", err)
        path := identity.logo
    }
    cached[profile.id] := {signature: signature, path: path}
    return path
}

ExportNoticeIcon(source, destination, ico := false) {
    if !FileExist(source)
        throw Error("Icon source missing")
    icon := 0, image := 0, token := 0
    module := DllCall("Kernel32\LoadLibraryW", "Str", "gdiplus.dll", "Ptr")
    if !module
        throw Error("GDI+ unavailable")
    try {
        if ico {
            icon := DllCall("User32\LoadImageW", "Ptr", 0, "Str", source, "UInt", 1,
                "Int", 96, "Int", 96, "UInt", 0x10, "Ptr")
        } else {
            count := DllCall("User32\PrivateExtractIconsW", "Str", source, "Int", 0,
                "Int", 96, "Int", 96, "Ptr*", &icon, "Ptr", 0, "UInt", 1, "UInt", 0, "UInt")
            if count != 1
                throw Error("Application icon missing")
        }
        if !icon
            throw Error("Application icon missing")
        input := Buffer(A_PtrSize = 8 ? 24 : 16, 0)
        NumPut("UInt", 1, input)
        if DllCall("Gdiplus\GdiplusStartup", "UPtr*", &token, "Ptr", input, "Ptr", 0, "Int")
            throw Error("Could not initialize icon conversion")
        if DllCall("Gdiplus\GdipCreateBitmapFromHICON", "Ptr", icon, "Ptr*", &image, "Int")
            throw Error("Could not convert application icon")
        encoder := NoticeGuid("{557CF406-1A04-11D3-9A73-0000F81EF32E}") ; PNG encoder
        if DllCall("Gdiplus\GdipSaveImageToFile", "Ptr", image, "Str", destination, "Ptr", encoder, "Ptr", 0, "Int")
            throw Error("Could not save notification icon")
    } finally {
        if image
            DllCall("Gdiplus\GdipDisposeImage", "Ptr", image)
        if token
            DllCall("Gdiplus\GdiplusShutdown", "UPtr", token)
        if icon
            DllCall("User32\DestroyIcon", "Ptr", icon)
        DllCall("Kernel32\FreeLibrary", "Ptr", module)
    }
}

NoticeXmlText(value) {
    value := RegExReplace(String(value), "[\x00-\x08\x0B\x0C\x0E-\x1F]", "")
    for pair in [["&", "&amp;"], ["<", "&lt;"], [">", "&gt;"], ['"', "&quot;"], ["'", "&apos;"]]
        value := StrReplace(value, pair[1], pair[2])
    return value
}

NoticeFileUri(path) {
    uriBuffer := Buffer(65536, 0), length := uriBuffer.Size // 2
    if DllCall("Shlwapi\UrlCreateFromPathW", "Str", path, "Ptr", uriBuffer, "UInt*", &length, "UInt", 0, "Int") < 0
        throw Error("Could not construct local icon URI")
    return StrGet(uriBuffer, "UTF-16")
}

BuildProfileToastXml(name, message, imagePath) {
    return '<toast duration="short"><visual><binding template="ToastGeneric">'
        . '<image placement="appLogoOverride" src="' NoticeXmlText(NoticeFileUri(imagePath)) '"/>'
        . '<text>' NoticeXmlText(name) '</text><text>' NoticeXmlText(message) '</text>'
        . '</binding></visual><audio silent="true"/></toast>'
}

class NoticeHString {
    __New(value) {
        this.ptr := 0
        handle := 0
        if DllCall("Combase\WindowsCreateString", "Str", value, "UInt", StrLen(value), "Ptr*", &handle, "Int") < 0
            throw Error("Could not create Windows string")
        this.ptr := handle
    }
    __Delete() {
        if this.ptr
            DllCall("Combase\WindowsDeleteString", "Ptr", this.ptr)
    }
}

NoticeFactory(className, interfaceId) {
    name := NoticeHString(className), guid := NoticeGuid(interfaceId), pointer := 0
    if DllCall("Combase\RoGetActivationFactory", "Ptr", name.ptr, "Ptr", guid, "Ptr*", &pointer, "Int") < 0
        throw Error("Windows notification factory unavailable")
    return ComValue(13, pointer, 1)
}

WithNoticeRuntime(callback, args*) {
    hr := DllCall("Combase\RoInitialize", "UInt", 0, "Int")
    if (hr = -2147417850) ; RPC_E_CHANGED_MODE: thread is already MTA
        hr := DllCall("Combase\RoInitialize", "UInt", 1, "Int")
    if hr < 0
        throw Error("Windows notification runtime unavailable")
    try return callback(args*)
    finally DllCall("Combase\RoUninitialize")
}

CreateProfileToast(xml) {
    name := NoticeHString("Windows.Data.Xml.Dom.XmlDocument"), pointer := 0
    if DllCall("Combase\RoActivateInstance", "Ptr", name.ptr, "Ptr*", &pointer, "Int") < 0
        throw Error("Could not create toast XML document")
    inspectable := ComValue(13, pointer, 1)
    document := ComObjQuery(inspectable, "{F7F3A506-1E87-42D6-BCFB-B8C809FA5494}")
    io := ComObjQuery(document, "{6CD0E74E-EE65-4489-9EBF-CA43E87BA637}")
    content := NoticeHString(xml)
    ComCall(6, io, "Ptr", content.ptr) ; IXmlDocumentIO.LoadXml
    factory := NoticeFactory("Windows.UI.Notifications.ToastNotification", "{04124B20-82C6-4229-B109-FD9ED4662B53}")
    toastPointer := 0
    ComCall(6, factory, "Ptr", document, "Ptr*", &toastPointer)
    toast := ComValue(13, toastPointer, 1)
    ; One current profile notice instead of accumulating notification history.
    tag := NoticeHString("profile")
    tagged := ComObjQuery(toast, "{9DFB9FD1-143A-490E-90BF-B9FBA7132DE7}")
    ComCall(6, tagged, "Ptr", tag.ptr)
    return toast
}

SendProfileToast(appId, xml) {
    manager := NoticeFactory("Windows.UI.Notifications.ToastNotificationManager", "{50AC103F-D235-4598-BBEF-98FE4D1A3AD4}")
    id := NoticeHString(appId), pointer := 0
    ComCall(7, manager, "Ptr", id.ptr, "Ptr*", &pointer)
    notifier := ComValue(13, pointer, 1)
    setting := 0
    ; Setting is informational and may fail (0x80070490 on some desktop
    ; registrations). Do not abandon Show solely because the query failed.
    ; Windows itself still enforces the user's notification permissions.
    hr := ComCall(8, notifier, "Int*", &setting, "Int")
    if hr < 0
        LogAppError("notification.setting", Format("HRESULT=0x{:08X}", hr & 0xFFFFFFFF))
    if !NoticeMaySubmit(hr, setting) {
        DiagnosticEvent("notice_skipped", "windows_setting=" setting)
        return ; Respect an explicit denial; do not use fallback.
    }
    toast := CreateProfileToast(xml)
    ComCall(6, notifier, "Ptr", toast)
    DiagnosticEvent("notice_submitted", "native")
}

NoticeMaySubmit(hr, setting) {
    return hr < 0 || setting = 0
}

TestProfileToastXml(xml) {
    toast := CreateProfileToast(xml)
    if !toast.Ptr
        throw Error("Windows toast construction failed")
}

PauseMacrosFromTray(*) {
    if !ProfileOperationsAllowed()
        return WebReport(UiText("Сначала заверши запись или воспроизведение.", "Finish recording or playback first."), "warning")
    try ToggleMacroPause()
    catch as err {
        WebReport(UiText("Не удалось изменить паузу: ", "Could not change pause: ") err.Message, "error")
    }
}

ShowWindow(*) {
    global WebGui, WebLastState
    if !IsObject(WebGui)
        return
    hwnd := WebGui.Hwnd
    ; Restore minimized windows without changing normal or maximized geometry.
    DllCall("User32\ShowWindow", "Ptr", hwnd, "Int", DllCall("User32\IsIconic", "Ptr", hwnd) ? 9 : 5)
    try WinActivate("ahk_id " hwnd)
    ; Force a fresh snapshot after hidden-window updates were skipped.
    WebLastState := ""
}

OnWindowClose(*) {
    global AppUpdatePending
    if !AppUpdatePending
        ExitManager()
    ; If exit was refused, keep the existing window alive.
    return 1
}

OnWindowSystemCommand(wParam, lParam, msg, hwnd) {
    global WebGui, EditorModalOpen, PickerOpen, AppUpdatePending
    ; WM_SYSCOMMAND / SC_MINIMIZE: hide only the MouseMacro window.
    if (!IsObject(WebGui) || hwnd != WebGui.Hwnd || (wParam & 0xFFF0) != 0xF020)
        return
    ; Do not hide a dialog that captures keyboard/mouse input.
    if (!EditorModalOpen && !PickerOpen && !AppUpdatePending)
        HideToTray()
    return 0
}

HideToTray() {
    global WebGui, PickerOpen, EditorModalOpen
    if PickerOpen {
        ResetPickerCapture()
        EditorModalOpen := false
        try WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
    }
    if IsObject(WebGui)
        WebGui.Hide()
}

CheckUpdatesFromTray(*) {
    global WebGui, EditorModalOpen, PickerOpen, AppUpdatePending, IsRecording, IsPlaying
    ShowWindow()
    if (EditorModalOpen || PickerOpen || AppUpdatePending)
        return
    if (IsRecording || IsPlaying)
        return WebReport(UiText("Сначала заверши запись или воспроизведение.", "Finish recording or playback first."), "warning")
    PublishWebState()
    WebGui.PostWebMessageAsJson('{"type":"trayCheckUpdate"}')
}

InstallAppIcon(gui, iconPath := "") {
    ; The ICO is also the HTML favicon. Extract it locally instead of changing
    ; the fixed update-file list, so existing public and private loaders work.
    if (iconPath = "")
        iconPath := A_ScriptDir "\MouseMacro.ico"
    html := FileRead(A_ScriptDir "\web\index.html", "UTF-8")
    if !RegExMatch(html, 'data:image/x-icon;base64,([A-Za-z0-9+/=]+)"', &encoded)
        throw Error("MouseMacro icon resource missing")
    size := 0
    if !DllCall("Crypt32\CryptStringToBinaryW", "Str", encoded[1], "UInt", 0, "UInt", 1,
        "Ptr", 0, "UInt*", &size, "Ptr", 0, "Ptr", 0)
        throw Error("Could not decode icon size")
    bytes := Buffer(size)
    if !DllCall("Crypt32\CryptStringToBinaryW", "Str", encoded[1], "UInt", 0, "UInt", 1,
        "Ptr", bytes, "UInt*", &size, "Ptr", 0, "Ptr", 0)
        throw Error("Could not decode icon")
    file := FileOpen(iconPath, "w", "CP0")
    try {
        if (file.RawWrite(bytes, size) != size)
            throw Error("Could not write icon")
    } finally {
        file.Close()
    }
    TraySetIcon(iconPath)
    ; Native HICONs are retained for the lifetime of the process.
    for spec in [[0, 49, 50], [1, 11, 12]] {
        w := DllCall("User32\GetSystemMetrics", "Int", spec[2])
        h := DllCall("User32\GetSystemMetrics", "Int", spec[3])
        icon := DllCall("User32\LoadImageW", "Ptr", 0, "Str", iconPath, "UInt", 1,
            "Int", w, "Int", h, "UInt", 0x10, "Ptr")
        if !icon
            throw Error("Could not load native application icon")
        DllCall("User32\SendMessageW", "Ptr", gui.Hwnd, "UInt", 0x80, "UPtr", spec[1], "Ptr", icon, "Ptr")
    }
}

ExitManager(*) {
    global IsRecording, IsPlaying
    if IsPlaying {
        MsgBox(UiText("Сначала останови воспроизведение сочетанием ", "Stop playback first using ") ServiceKeyText("stop") ".", "MouseMacro")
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
        FinishRecording(true)
    else
        StartRecordingPrompt()
}

StartRecordingPrompt(*) {
    global IsRecording, IsPlaying, PickerOpen, EditorModalOpen, AppUpdatePending, ProfileMutationInProgress
    if (IsRecording || IsPlaying || PickerOpen || EditorModalOpen || AppUpdatePending || ProfileMutationInProgress)
        return
    OpenRecordingPicker()
}

; The global recording shortcut opens the hotkey picker.
OpenRecordingPicker() {
    global WebGui, PickerOpen, AutoRecordProfile, Profiles, SelectedProfileId, RecordingSourceHwnd
    static prompting := false
    if PickerOpen || prompting
        return
    prompting := true
    try {
        ; Capture the source BEFORE showing the manager or its prompt.
        RecordingSourceHwnd := DllCall("User32\GetForegroundWindow", "Ptr")
        context := AutoRecordProfile ? WindowContext(RecordingSourceHwnd) : ""
        destination := RecordingProfileForContext(Profiles, context, AutoRecordProfile, SelectedProfileId)
        if !destination {
            SplitPath(context.path, &exeName,,, &baseName)
            if IsManagerWindow(context.hwnd)
                baseName := "MouseMacro", exeName := "MouseMacro"
            ; Native modal prompt avoids an additional WebView dialog state/bridge.
            answer := MsgBox(UiText("Для приложения ", "No profile exists for ") exeName
                UiText(" ещё нет профиля.", ".") "`n`n"
                context.path "`n`n"
                UiText("Да — создать профиль и записать в него.`nНет — записать в общий профиль.`nОтмена — не начинать запись.",
                    "Yes — create a profile and record into it.`nNo — record into Common.`nCancel — do not start recording."),
                "MouseMacro", "YesNoCancel Icon? Default3")
            if answer = "Cancel"
                return
            if answer = "Yes" {
                SaveApplicationProfile(0, baseName, context.path)
                destination := SelectedProfileId
            } else
                destination := 1
        }
        if destination != SelectedProfileId {
            SelectApplicationProfile(destination)
            if SelectedProfileId != destination
                return
        }
        ShowWindow()
        RefreshList()
        PublishWebState()
        WebGui.PostWebMessageAsJson('{"type":"openHotkeyPicker","mode":"new","profileId":' destination '}')
    } catch as err {
        LogAppError("recording.picker", "Could not open hotkey picker", err)
        MsgBox(UiText("Не удалось открыть окно выбора клавиши. ", "Could not open the hotkey picker. ") err.Message, "MouseMacro")
    } finally prompting := false
}

CheckKey(key, skipId := 0, profileId := 0) {
    global Macros, SelectedProfileId
    original := FindById(skipId)
    if !profileId
        profileId := IsObject(original) ? original.profileId : SelectedProfileId
    if key = ""
        return true ; Optional binding; an enabled reusable macro is still callable.
    result := ValidateMacroKey(key)
    if (result.key = "") {
        DiagnosticEvent("picker_validation", "result=invalid | profile=" profileId)
        MsgBox(result.problem, "MouseMacro")
        return false
    }
    for macro in Macros {
        if (macro.id != skipId && macro.profileId = profileId && CanonicalMacroKey(macro.key) = result.key) {
            DiagnosticEvent("picker_validation", "result=duplicate | profile=" profileId)
            MsgBox(UiText("Клавиша уже назначена действию «", "This hotkey is already assigned to «") macro.name UiText("». Выбери другую.", "». Choose another."), "MouseMacro")
            return false
        }
    }
    DiagnosticEvent("picker_validation", "result=accepted | profile=" profileId)
    return true
}
