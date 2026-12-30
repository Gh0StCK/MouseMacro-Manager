; Private x64 test build. All resources are in this EXE. The signed WebView2
; loader needs a real file path. Compare it to the embedded bytes before use.
;@Ahk2Exe-SetName MouseMacro Manager
;@Ahk2Exe-SetDescription MouseMacro Manager - Standalone Test
;@Ahk2Exe-SetVersion 0.1.0.33
;@Ahk2Exe-AddResource index.html
;@Ahk2Exe-AddResource styles.css
;@Ahk2Exe-AddResource app.js
;@Ahk2Exe-AddResource WebView2Loader.dll
;@Ahk2Exe-AddResource Notices.txt

StandaloneLoader(root) {
    dll := root "\WebView2Loader.dll"
    mod := DllCall("GetModuleHandleW", "Ptr", 0, "Ptr")
    res := DllCall("FindResourceW", "Ptr", mod, "Str", "WEBVIEW2LOADER.DLL", "Ptr", 10, "Ptr")
    size := DllCall("SizeofResource", "Ptr", mod, "Ptr", res, "UInt")
    ptr := DllCall("LockResource", "Ptr", DllCall("LoadResource", "Ptr", mod, "Ptr", res, "Ptr"), "Ptr")
    if !size || !ptr
        throw Error("WebView2Loader.dll")
    if FileExist(dll) && FileGetSize(dll) = size {
        raw := FileRead(dll, "RAW")
        if DllCall("ntdll\RtlCompareMemory", "Ptr", ptr, "Ptr", raw, "UPtr", size, "UPtr") = size
            return dll
    }
    tmp := dll "." ProcessExist() ".tmp"
    try {
        file := FileOpen(tmp, "w", "CP0")
        try {
            if file.RawWrite(ptr, size) != size
                throw Error("Could not write WebView2Loader.dll")
        } finally {
            file.Close()
        }
        if !DllCall("MoveFileExW", "Str", tmp, "Str", dll, "UInt", 9)
            throw OSError(A_LastError)
    } finally {
        if FileExist(tmp)
            try FileDelete(tmp)
    }
    return dll
}

StandaloneStart() {
    static lock := 0
    lock := DllCall("CreateMutexW", "Ptr", 0, "Int", 0, "Str", "Local\MouseMacro.StandaloneTest.33", "Ptr")
    if !lock
        throw OSError(A_LastError)
    if A_LastError = 183 {
        DetectHiddenWindows(true)
        if hwnd := WinExist("MouseMacro — EXE Test ahk_class AutoHotkeyGUI") {
            try {
                WinShow("ahk_id " hwnd)
                WinActivate("ahk_id " hwnd)
            }
        }
        ExitApp()
    }
    DetectHiddenWindows(true)
    try {
        for hwnd in WinGetList("ahk_class AutoHotkey") {
            if (hwnd != A_ScriptHwnd && InStr(WinGetTitle("ahk_id " hwnd), "\MouseMacro_WebView.ahk - AutoHotkey")) {
                MsgBox("Сначала закрой другую копию MouseMacro через трей, чтобы горячие клавиши не конфликтовали.", "MouseMacro — EXE Test", "Iconi")
                ExitApp()
            }
        }
    } finally {
        DetectHiddenWindows(false)
    }
    root := A_ScriptDir
    SetWorkingDir(root)
    ; CREATE_NEW plus delete-on-close checks the actual folder without opening
    ; an existing file or redirecting a write to any user profile directory.
    probe := root "\.MouseMacro-Test." ProcessExist() ".tmp"
    handle := DllCall("CreateFileW", "Str", probe, "UInt", 0x40000000, "UInt", 0,
        "Ptr", 0, "UInt", 1, "UInt", 0x04000100, "Ptr", 0, "Ptr")
    if handle = -1
        throw Error("Нет доступа к записи рядом с EXE. Перемести программу в отдельную папку, где можно сохранять файлы.")
    DllCall("CloseHandle", "Ptr", handle)
    cache := root "\MouseMacro-Test.WebView2"
    DirCreate(cache)
    loader := StandaloneLoader(cache)
    version := 0
    hr := DllCall(loader "\GetAvailableCoreWebView2BrowserVersionString", "Ptr", 0, "Ptr*", &version, "Int")
    if version
        DllCall("ole32\CoTaskMemFree", "Ptr", version)
    if hr < 0 || !version {
        MsgBox("Для интерфейса нужен Microsoft Edge WebView2 Runtime. Установи его с сайта Microsoft и повтори запуск.", "MouseMacro — EXE Test", "Icon!")
        ExitApp(2)
    }
    ; Only offer a one-time copy when explicitly placed in a classic install.
    ; Never take unrelated INIs from the Downloads folder or touch the originals.
    profiles := "\MouseMacro-Test.profiles.ini"
    source := root "\MouseMacro.profiles.ini"
    if !FileExist(root profiles) && !FileExist(root profiles ".bak") && !FileExist(root "\MouseMacro-Test.settings.ini")
        && FileExist(A_ScriptDir "\MouseMacro_WebView.ahk") && FileExist(source) {
        answer := MsgBox("Скопировать профили и макросы из этой папки в тестовую версию? Исходный файл останется на месте.", "MouseMacro — EXE Test", "YesNoCancel Icon?")
        if answer = "Cancel"
            ExitApp()
        if answer = "Yes" {
            tmp := root profiles "." ProcessExist() ".tmp"
            try {
                FileCopy(source, tmp)
                ReadProfileStore(tmp)
                FileMove(tmp, root profiles)
            } finally {
                if FileExist(tmp)
                    try FileDelete(tmp)
            }
        }
    }
    return root
}

AppVersion() {
    return "0.1.0-preview.33 EXE Test"
}

ShowProfileNotice(profile) {
    ; A test copy must never replace the installed program's Start menu link.
    TrayTip(UiText("Профиль активирован", "Profile activated"), profile.name, 0x34)
}
