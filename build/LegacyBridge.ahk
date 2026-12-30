; Injected ONLY into the 19-file legacy channel after release verification.
; Both .33 restart paths reach this entry before hotkeys or profile loading.
if !A_IsCompiled && !FileExist(A_ScriptDir "\.testing-channel") && !DirExist(A_ScriptDir "\.git")
    && !UpdateInstallerRunning(A_ScriptDir "\.mousemacro-update.lock")
    && (!A_Args.Length || A_Args[1] = "--after-auto-update") {
    try LegacyHandoff()
    catch as migrationError {
        ; Leave the source app usable if offline or if validation failed.
        try FileAppend("Portable migration: " migrationError.Message "`n", A_ScriptDir "\MouseMacro.errors.log", "UTF-8")
        try TrayTip("MouseMacro.exe", "Не удалось перейти на EXE. Старая версия доступна. / Could not migrate. The script remains available.", 0x34)
    }
}

LegacyHash(path) {
    bytes := FileRead(path, "RAW"), buf := Buffer(32), size := 32
    if !DllCall("Crypt32\CryptHashCertificate2", "Str", "SHA256", "UInt", 0, "Ptr", 0,
        "Ptr", bytes, "UInt", bytes.Size, "Ptr", buf, "UInt*", &size) || size != 32
        throw Error("Hash failed")
    out := ""
    Loop 32
        out .= Format("{:02x}", NumGet(buf, A_Index - 1, "UChar"))
    return out
}

LegacyHandoff() {
    version := "@VERSION@", pin := "@PIN@"
    target := A_ScriptDir "\MouseMacro.exe"
    backup := A_ScriptDir "\Backups\Portable-" A_Now "-" ProcessExist()
    tmp := target "." ProcessExist() ".part"
    if FileExist(target) && LegacyHash(target) != pin
        throw Error("Existing MouseMacro.exe left untouched")
    if !FileExist(target) {
        try {
            Download("https://github.com/Gh0StCK/MouseMacro-Manager/releases/download/v" version "/MouseMacro.exe", tmp)
            if LegacyHash(tmp) != pin
                throw Error("Invalid portable release checksum")
            FileMove(tmp, target)
        } finally {
            if FileExist(tmp)
                try FileDelete(tmp)
        }
    }
    DirCreate(backup "\data")
    for name in ["MouseMacro.profiles.ini", "MouseMacro.settings.ini", "MouseMacro.ini"] {
        if FileExist(A_ScriptDir "\" name)
            FileCopy(A_ScriptDir "\" name, backup "\data\" name)
    }
    event := DllCall("CreateEventW", "Ptr", 0, "Int", 1, "Int", 0, "Str",
        "Local\MouseMacro.Portable.Update." ProcessExist(), "Ptr")
    if !event || A_LastError = 183
        throw Error("Cannot monitor EXE startup")
    try {
        if LegacyHash(target) != pin
            throw Error("Portable executable changed")
        Run('"' target '" --migrate ' ProcessExist(), A_ScriptDir,, &child)
        Loop 450 {
            if !DllCall("WaitForSingleObject", "Ptr", event, "UInt", 100) {
                try LegacyArchive(backup)
                ExitApp()
            }
            if !ProcessExist(child)
                throw Error("EXE exited before UI acknowledgement")
        }
        ; Do not arm a second set of shortcuts if the child is still starting.
        if ProcessExist(child)
            ExitApp()
        throw Error("No response from EXE")
    } finally DllCall("CloseHandle", "Ptr", event)
}

LegacyArchive(backup) {
    ; Preserve old shortcuts. Archive only files from this exact channel build.
    ; Unknown files, custom library files and user data stay in place.
    hashes := Map(@HASHES@)
    hashes["MouseMacro_WebView.ahk"] := LegacyHash(A_ScriptFullPath)
    for name in ["Start_MouseMacro.ahk", "MouseMacro_WebView.ahk"] {
        path := A_ScriptDir "\" name
        if !FileExist(path) || LegacyHash(path) != hashes[name]
            return
        FileCopy(path, backup "\" name)
        tmp := path "." ProcessExist() ".tmp"
        try {
            FileAppend('#Requires AutoHotkey v2.0`nRun(Chr(34) A_ScriptDir "\MouseMacro.exe" Chr(34), A_ScriptDir)`n', tmp, "UTF-8")
            FileMove(tmp, path, true)
        } finally {
            if FileExist(tmp)
                try FileDelete(tmp)
        }
    }
    for name, hash in hashes {
        if name = "Start_MouseMacro.ahk" || name = "MouseMacro_WebView.ahk"
            continue
        path := A_ScriptDir "\" name
        if FileExist(path) && LegacyHash(path) = hash {
            SplitPath(backup "\" name,, &folder)
            DirCreate(folder)
            FileMove(path, backup "\" name)
        }
    }
}
