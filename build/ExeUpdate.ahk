; A fixed HTTPS manifest binds each version to one binary. The manifest cannot
; redirect downloads to another publisher or supply a program path.
PortableManifest() => "https://raw.githubusercontent.com/Gh0StCK/MouseMacro-Manager/updates/portable.json"
PortableSource(version) => "https://github.com/Gh0StCK/MouseMacro-Manager/releases/download/v" version "/MouseMacro.exe"

PortableRelease(data := "") {
    static release := ""
    if data = "" && IsObject(release)
        return release
    if data = "" {
        ; The temporary worker independently checks the channel before handoff.
        req := ComObject("WinHttp.WinHttpRequest.5.1")
        req.SetTimeouts(3000, 3000, 4000, 5000)
        req.Open("GET", PortableManifest(), false)
        req.Option[6] := false
        req.SetRequestHeader("Cache-Control", "no-cache")
        req.Send()
        if req.Status != 200
            throw Error("Update metadata unavailable")
        data := req.ResponseText
    }
    if !RegExMatch(data, '^\s*\{\s*"channel"\s*:\s*"portable-x64"\s*,\s*"version"\s*:\s*"(\d+\.\d+\.\d+(?:-preview\.\d+)?)"\s*,\s*"sha256"\s*:\s*"([0-9a-f]{64})"\s*\}\s*$', &m)
        throw Error("Invalid portable release manifest")
    release := {version:m[1], sha:m[2]}
    return release
}

PortablePin() => PortableRelease().sha
PortableNextVersion() => PortableRelease().version

PortableDigest(bytes) {
    hash := Buffer(32), size := hash.Size
    if !DllCall("Crypt32\CryptHashCertificate2", "Str", "SHA256", "UInt", 0, "Ptr", 0,
        "Ptr", bytes, "UInt", bytes.Size, "Ptr", hash, "UInt*", &size) || size != 32
        throw Error("SHA-256 unavailable")
    result := ""
    Loop size
        result .= Format("{:02x}", NumGet(hash, A_Index - 1, "UChar"))
    return result
}

PortableBytes(req) {
    body := req.ResponseBody
    array := ComObjValue(body)
    DllCall("OleAut32\SafeArrayGetUBound", "Ptr", array, "UInt", 1, "Int*", &last := 0, "HRESULT")
    if last < 1 || last >= 16777216
        throw Error("Invalid EXE size")
    bytes := Buffer(last + 1)
    DllCall("OleAut32\SafeArrayAccessData", "Ptr", array, "Ptr*", &ptr := 0, "HRESULT")
    try DllCall("RtlMoveMemory", "Ptr", bytes, "Ptr", ptr, "UPtr", bytes.Size)
    finally DllCall("OleAut32\SafeArrayUnaccessData", "Ptr", array, "HRESULT")
    return bytes
}

PortableEvent(pid, create := false) {
    name := "Local\MouseMacro.Portable.Update." pid
    handle := create ? DllCall("CreateEventW", "Ptr", 0, "Int", 1, "Int", 0, "Str", name, "Ptr")
        : DllCall("OpenEventW", "UInt", 2, "Int", 0, "Str", name, "Ptr")
    if !handle || (create && A_LastError = 183)
        throw Error("Update handshake unavailable")
    return handle
}

PortableSignal(pid) {
    handle := PortableEvent(pid)
    try {
        if !DllCall("SetEvent", "Ptr", handle)
            throw OSError(A_LastError)
    } finally DllCall("CloseHandle", "Ptr", handle)
}

; Called only after rendering the first full snapshot, also when starting hidden.
PortableReady() {
    if A_Args.Length = 2 && A_Args[1] = "--migrate" && A_Args[2] ~= "^[1-9][0-9]*$" {
        PortableSignal(A_Args[2])
        return
    }
    if A_Args.Length != 3 || !RegExMatch(A_Args[1], "^--(after-auto-update|auto-update-failed)$")
        || !(A_Args[2] ~= "^[1-9][0-9]*$") || !(A_Args[3] ~= "^[1-9][0-9]*$")
        return
    worker := Integer(A_Args[2])
    path := A_ScriptFullPath ".mm-" A_Args[3] ".updater.exe"
    if ProcessGetPath(worker) != path
        return
    PortableSignal(worker)
    SetTimer(PortableClean.Bind(worker, path), -250)
}

PortableClean(worker, path, attempts := 40) {
    if !ProcessExist(worker) {
        try {
            FileDelete(path)
            return
        }
    }
    if attempts > 1
        SetTimer(PortableClean.Bind(worker, path, attempts - 1), -250)
}

ApplyAppUpdate(automaticVersion := "") {
    global AppUpdatePending, AvailableUpdateVersion, PendingAutoUpdateVersion, AutoUpdate
    global IsRecording, IsPlaying, PickerOpen, PendingPlaybackId, ProfileMutationInProgress, UpdateCheckRequest
    if AppUpdatePending || IsObject(UpdateCheckRequest) || IsRecording || IsPlaying || PickerOpen
        || PendingPlaybackId || ProfileMutationInProgress || AvailableUpdateVersion != PortableNextVersion()
        || AppUpdateState(AvailableUpdateVersion, AppVersion()) != "available"
        || (automaticVersion != "" && (!AutoUpdate || automaticVersion != AvailableUpdateVersion || UpdateOperationBusy()))
        return false
    ; Let the synchronous modal confirmation return to JS before initiating I/O.
    AppUpdatePending := true
    PendingAutoUpdateVersion := automaticVersion
    SetTimer(PortableDownload, -250)
    return true
}

PortableDownload() {
    global AppUpdatePending, PendingAutoUpdateVersion, AutoUpdate
    static req := "", started := 0
    if !AppUpdatePending
        return
    automatic := PendingAutoUpdateVersion != ""
    try {
        if UpdateOperationBusy() || (automatic && !AutoUpdate)
            throw Error("Update deferred: busy or auto-install disabled")
        if !IsObject(req) {
            req := ComObject("WinHttp.WinHttpRequest.5.1")
            req.SetTimeouts(4000, 4000, 8000, 8000)
            req.Open("GET", PortableSource(PortableNextVersion()), true)
            req.Send()
            started := A_TickCount
        }
        if !req.WaitForResponse(0) {
            if A_TickCount - started > 20000
                throw Error("Download timed out")
            SetTimer(PortableDownload, -100)
            return
        }
        if req.Status != 200
            throw Error("HTTP " req.Status)
        bytes := PortableBytes(req)
        req := ""
        if PortableDigest(bytes) != PortablePin()
            throw Error("EXE SHA-256 mismatch")
        if UpdateOperationBusy() || (automatic && !AutoUpdate)
            throw Error("Update deferred")
        PortableStage(bytes)
    } catch as err {
        if IsObject(req)
            try req.Abort()
        req := ""
        PendingAutoUpdateVersion := ""
        AppUpdatePending := false
        if automatic
            LogAppError("update", "Kept current EXE: " err.Message)
        else
            WebUpdateMessage("error", "", UiText("Не удалось обновить программу. ", "Update failed. ") err.Message)
    }
}

PortableStage(bytes) {
    id := ProcessExist(), prefix := A_ScriptFullPath ".mm-" id
    pending := prefix ".new", worker := prefix ".updater.exe"
    ready := PortableEvent(id, true)
    wrote := false, copied := false
    try {
        if FileExist(pending) || FileExist(worker) || FileExist(prefix ".bak")
            throw Error("Update files already exist")
        output := FileOpen(pending, "w", "CP0")
        wrote := true
        try {
            if output.RawWrite(bytes) != bytes.Size || !DllCall("FlushFileBuffers", "Ptr", output.Handle)
                throw Error("Incomplete EXE write")
        } finally output.Close()
        ; An independent copy of the running, trusted build performs the swap.
        FileCopy(A_ScriptFullPath, worker)
        copied := true
        if PortableDigest(FileRead(worker, "RAW")) != PortableDigest(FileRead(A_ScriptFullPath, "RAW"))
            throw Error("Updater copy mismatch")
        Run('"' worker '" --portable-swap ' id, A_ScriptDir,, &helper)
        if DllCall("WaitForSingleObject", "Ptr", ready, "UInt", 20000) || !ProcessExist(helper)
            throw Error("Updater could not prepare")
    } catch as err {
        if wrote
            try FileDelete(pending)
        if copied && (!IsSet(helper) || !ProcessExist(helper))
            try FileDelete(worker)
        throw err
    } finally DllCall("CloseHandle", "Ptr", ready)
    ExitApp()
}

PortableReplace(target, source, backup := "") {
    ; Same-volume replacement and backup. Never rename a running application
    ; out of the way, and never touch profiles, settings or browser data.
    Loop 30 {
        if DllCall("ReplaceFileW", "Str", target, "Str", source, "Ptr", backup = "" ? 0 : StrPtr(backup),
            "UInt", 0, "Ptr", 0, "Ptr", 0)
            return
        code := A_LastError
        if (code != 32 && code != 5)
            break
        Sleep(100)
    }
    throw OSError(code)
}

PortableRestart(target, parent, flag) {
    ready := PortableEvent(ProcessExist(), true)
    try {
        try Run('"' target '" ' flag ' ' ProcessExist() ' ' parent, A_ScriptDir,, &child)
        catch as err {
            if flag = "--after-auto-update"
                return false
            throw err
        }
        Loop 450 {
            if !DllCall("WaitForSingleObject", "Ptr", ready, "UInt", 100)
                return true
            if !ProcessExist(child)
                return false
        }
        ; Do not forcibly close a still-running app or replace it underneath a user.
        if ProcessExist(child)
            throw Error("UI readiness unconfirmed, backup retained")
        return false
    } finally DllCall("CloseHandle", "Ptr", ready)
}

PortableSwap(parent) {
    suffix := ".mm-" parent ".updater.exe"
    if !(parent ~= "^[1-9][0-9]*$") || SubStr(A_ScriptFullPath, -StrLen(suffix)) != suffix
        throw Error("Invalid update worker")
    target := SubStr(A_ScriptFullPath, 1, -StrLen(suffix))
    if ProcessGetPath(Integer(parent)) != target || !(target ~= "i)\.exe$")
        throw Error("Parent mismatch")
    prefix := target ".mm-" parent
    pending := prefix ".new", backup := prefix ".bak"
    lock := DllCall("CreateFileW", "Str", PortableLock(), "UInt", 0xC0000000, "UInt", 0,
        "Ptr", 0, "UInt", 1, "UInt", 0x04000100, "Ptr", 0, "Ptr")
    if lock = -1
        throw Error("Update already in progress")
    try {
        old := PortableDigest(FileRead(target, "RAW"))
        if AppUpdateState(PortableNextVersion(), AppVersion()) != "available"
            || old != PortableDigest(FileRead(A_ScriptFullPath, "RAW")) || FileExist(backup)
            || PortableDigest(FileRead(pending, "RAW")) != PortablePin()
            throw Error("Invalid staging files")
        PortableSignal(parent)
        if ProcessWaitClose(Integer(parent), 20)
            throw Error("Original app still running")
        try {
            PortableReplace(target, pending, backup)
            if PortableDigest(FileRead(target, "RAW")) != PortablePin()
                throw Error("Installed EXE verification failed")
        } catch as err {
            if FileExist(pending)
                try FileDelete(pending)
            if !FileExist(target) && FileExist(backup)
                FileMove(backup, target)
            if FileExist(backup) && PortableDigest(FileRead(backup, "RAW")) = old
                PortableReplace(target, backup)
            if FileExist(target) && PortableDigest(FileRead(target, "RAW")) = old
                PortableRestart(target, parent, "--auto-update-failed")
            return
        }
        if PortableRestart(target, parent, "--after-auto-update") {
            FileDelete(backup)
            return
        }
        if PortableDigest(FileRead(backup, "RAW")) != old
            throw Error("Invalid rollback file")
        PortableReplace(target, backup)
        PortableRestart(target, parent, "--auto-update-failed")
    } finally DllCall("CloseHandle", "Ptr", lock)
}

PortableLock() => A_ScriptDir "\.MouseMacro.update.lock"
