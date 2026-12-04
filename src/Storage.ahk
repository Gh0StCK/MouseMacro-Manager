TrySaveAll() {
    try {
        SaveAll()
        return true
    } catch as err {
        MsgBox(UiText("Не удалось сохранить макросы на диск:`n", "Could not save macros to disk:`n") err.Message, "MouseMacro", "Icon!")
        return false
    } finally {
        InvalidateWebData()
    }
}

SaveAll() {
    global IniPath, Macros, NextId
    temp := IniPath ".tmp"
    if FileExist(temp)
        FileDelete(temp)
    ; IniWrite automatically creates new INI files as UTF-16 for Unicode names.
    IniWrite(Macros.Length, temp, "Settings", "MacroCount")
    IniWrite(NextId, temp, "Settings", "NextId")
    for index, macro in Macros {
        section := "Macro" index
        IniWrite(macro.id, temp, section, "Id")
        IniWrite(macro.name, temp, section, "Name")
        IniWrite(macro.key, temp, section, "Hotkey")
        IniWrite(HasProp(macro, "repeat") ? macro.repeat : 1, temp, section, "Repeat")
        IniWrite(macro.events.Length, temp, section, "StepCount")
        for stepIndex, event in macro.events {
            encoded := SerializeStep(event)
            IniWrite(encoded, temp, section, "Step" stepIndex)
        }
    }
    ; Preserve the previous complete version in case saving is interrupted or corrupt.
    ; A failure to create this backup must not destroy the original INI.
    if FileExist(IniPath)
        FileCopy(IniPath, IniPath ".bak", 1)
    FileMove(temp, IniPath, true)
}

LoadAll() {
    global IniPath, Macros, NextId
    if !FileExist(IniPath)
        return

    countText := IniRead(IniPath, "Settings", "MacroCount", "")
    if (countText = "") {
        ImportLegacyMacro()
        return
    }
    count := SafeNonnegativeInt(countText, 0)
    if (count > 1000) {
        MsgBox(UiText("В файле настроек слишком много макросов.", "Too many macros in the settings file."), "MouseMacro")
        return
    }
    maxId := 0
    Loop count {
        section := "Macro" A_Index
        id := SafeNonnegativeInt(IniRead(IniPath, section, "Id", "0"), 0)
        name := IniRead(IniPath, section, "Name", UiText("Действие ", "Macro ") A_Index)
        key := Trim(IniRead(IniPath, section, "Hotkey", ""))
        total := SafeNonnegativeInt(IniRead(IniPath, section, "StepCount", "0"), 0)
        repeats := SafeNonnegativeInt(IniRead(IniPath, section, "Repeat", "1"), 1)
        if (id = 0 || key = "" || total > 10000)
            continue
        macro := {id: id, name: name, key: key, repeat: Max(1, Min(1000, repeats)), events: []}
        Loop total {
            encoded := IniRead(IniPath, section, "Step" A_Index, "")
            event := ParseStep(encoded)
            if IsObject(event)
                macro.events.Push(event)
        }
        if (macro.events.Length = 0 || !CheckKey(key))
            continue
        try {
            Hotkey(key, PlayById.Bind(id), "On")
            Macros.Push(macro)
            maxId := Max(maxId, id)
        } catch {
            ; An unavailable/invalid shortcut does not prevent loading the rest.
        }
    }
    NextId := Max(maxId + 1, SafeNonnegativeInt(IniRead(IniPath, "Settings", "NextId", "1"), 1))
}

ImportLegacyMacro() {
    global IniPath, Macros, NextId
    countText := IniRead(IniPath, "Events", "Count", "")
    if (countText = "")
        return
    count := SafeNonnegativeInt(countText, 0)
    if (count > 10000 || count = 0)
        return
    key := Trim(IniRead(IniPath, "Settings", "PlaybackHotkey", "F8"))
    if (key = "" || StrLower(key) = "f9" || StrLower(key) = "^!r" || StrLower(key) = "^!esc")
        key := "F8"
    macro := {id: 1, name: UiText("Импортированный макрос", "Imported macro"), key: key, repeat: 1, events: []}
    Loop count {
        encoded := IniRead(IniPath, "Events", A_Index, "")
        event := ParseStep(encoded)
        if IsObject(event)
            macro.events.Push(event)
    }
    if (macro.events.Length = 0)
        return
    try {
        Hotkey(key, PlayById.Bind(1), "On")
    } catch as err {
        MsgBox(UiText("Старый макрос найден, но горячая клавиша недоступна:`n", "Legacy macro found, but its hotkey is unavailable:`n") err.Message, "MouseMacro")
        return
    }
    Macros.Push(macro)
    NextId := 2
    try {
        FileCopy(IniPath, IniPath ".legacy.bak", true)
        SaveAll()
    } catch as err {
        MsgBox(UiText("Старый макрос импортирован в память, но не сохранён.`n", "Legacy macro imported into memory but not saved.`n") err.Message, "MouseMacro")
    }
}

ParseStep(encoded) {
    parts := StrSplit(encoded, "|")
    ; S = one mouse-wheel step; older four-field click records stay unchanged.
    if (parts.Length = 5 && parts[1] = "S") {
        if !(parts[2] ~= "^\d+$") || !(parts[4] ~= "^-?\d+$") || !(parts[5] ~= "^-?\d+$")
            return ""
        if (parts[3] != "WheelUp" && parts[3] != "WheelDown")
            return ""
        return {type: "wheel", delay: Floor(parts[2] + 0), button: parts[3],
            x: Floor(parts[4] + 0), y: Floor(parts[5] + 0)}
    }
    if (parts.Length = 6 && parts[1] = "I") {
        if !RegExMatch(parts[2], "^\d+$") || !RegExMatch(parts[4], "^\d+$") || !RegExMatch(parts[5], "^\d+$")
            return ""
        if (parts[3] != "LButton" && parts[3] != "RButton" && parts[3] != "MButton")
            return ""
        if (parts[2] + 0 > 600000 || parts[4] + 0 > 60000 || parts[5] + 0 > 255 || parts[6] = "")
            return ""
        return {type: "image_click", delay: Floor(parts[2] + 0), button: parts[3],
            timeout: Floor(parts[4] + 0), variation: Floor(parts[5] + 0), image: parts[6]}
    }
    if (parts.Length = 5 && parts[1] = "W") {
        if !RegExMatch(parts[2], "^\d+$") || !RegExMatch(parts[3], "^\d+$") || !RegExMatch(parts[4], "^\d+$")
            return ""
        if (parts[2] + 0 > 600000 || parts[3] + 0 > 60000 || parts[4] + 0 > 255 || parts[5] = "")
            return ""
        return {type: "wait_image", delay: Floor(parts[2] + 0),
            timeout: Floor(parts[3] + 0), variation: Floor(parts[4] + 0), image: parts[5]}
    }
    ; Previous releases used four fields; continue reading them unchanged.
    if (parts.Length != 4)
        return ""
    if !RegExMatch(parts[1], "^\d+$")
        return ""
    if !RegExMatch(parts[3], "^-?\d+$") || !RegExMatch(parts[4], "^-?\d+$")
        return ""
    if (parts[2] != "LButton" && parts[2] != "RButton" && parts[2] != "MButton")
        return ""
    return {delay: Floor(parts[1] + 0), button: parts[2], x: Floor(parts[3] + 0), y: Floor(parts[4] + 0)}
}

SafeNonnegativeInt(value, fallback := 0) {
    if !RegExMatch(Trim(value), "^\d+$")
        return fallback
    return Floor(value + 0)
}




; Shared event encoding for the legacy and profile stores.
SerializeStep(event) {
    kind := StepKind(event)
    if (kind = "image_click")
        return "I|" event.delay "|" event.button "|" event.timeout "|" event.variation "|" event.image
    if (kind = "wait_image")
        return "W|" event.delay "|" event.timeout "|" event.variation "|" event.image
    if (kind = "wheel")
        return "S|" event.delay "|" event.button "|" event.x "|" event.y
    if (kind = "click")
        return event.delay "|" event.button "|" event.x "|" event.y
    throw ValueError("Unknown step type: " kind)
}

; Versioned profile store. Kept separate from MouseMacro.ini so a rollback to
; older application code cannot interpret scoped hotkeys as global hotkeys.
ProfileReadInt(path, section, key, minimum, maximum, defaultValue := "") {
    raw := IniRead(path, section, key, defaultValue)
    if !RegExMatch(raw, "^\d+$")
        throw ValueError("Invalid integer: " section "." key)
    value := Integer(raw)
    if !ProfileIntegerValid(value, minimum, maximum)
        throw ValueError("Out-of-range integer: " section "." key)
    return value
}

ProfileReadText(path, section, key) {
    value := IniRead(path, section, key, Chr(1))
    if (value = Chr(1))
        throw ValueError("Missing field: " section "." key)
    return value
}

ProfileReadSteps(path, section, count, legacy := false) {
    events := []
    Loop count {
        key := legacy ? String(A_Index) : "Step" A_Index
        event := ParseStep(ProfileReadText(path, section, key))
        if !IsObject(event)
            throw ValueError("Invalid step: " section "." key)
        events.Push(event)
    }
    return events
}

ReadProfileStore(path) {
    if !FileExist(path)
        throw ValueError("Profile store missing")
    if (ProfileReadInt(path, "Settings", "SchemaVersion", 2, 2) != 2)
        throw ValueError("Unsupported profile schema")
    state := NewProfileState()
    state.profiles := []
    state.paused := ProfileReadInt(path, "Settings", "Paused", 0, 1)
    state.nextProfileId := ProfileReadInt(path, "Settings", "NextProfileId", 2, 2147483647)
    state.nextMacroId := ProfileReadInt(path, "Settings", "NextMacroId", 1, 2147483647)
    count := ProfileReadInt(path, "Settings", "ProfileCount", 1, 1000)
    Loop count {
        section := "Profile" A_Index
        state.profiles.Push({id: ProfileReadInt(path, section, "Id", 1, 2147483646),
            name: ProfileReadText(path, section, "Name"), exePath: ProfileReadText(path, section, "ExePath"),
            enabled: ProfileReadInt(path, section, "Enabled", 0, 1)})
    }
    count := ProfileReadInt(path, "Settings", "MacroCount", 0, 1000)
    Loop count {
        section := "Macro" A_Index
        state.macros.Push({id: ProfileReadInt(path, section, "Id", 1, 2147483646),
            profileId: ProfileReadInt(path, section, "ProfileId", 1, 2147483646),
            enabled: ProfileReadInt(path, section, "Enabled", 0, 1),
            name: ProfileReadText(path, section, "Name"), key: ProfileReadText(path, section, "Hotkey"),
            repeat: ProfileReadInt(path, section, "Repeat", 1, 1000),
            events: ProfileReadSteps(path, section, ProfileReadInt(path, section, "StepCount", 1, 10000))})
    }
    ValidateProfileState(state)
    return state
}

ReadLegacyProfileState(path) {
    ; No hotkeys are registered and the old file is never rewritten.
    state := NewProfileState()
    if !FileExist(path)
        return state
    if (IniRead(path, "Settings", "MacroCount", "") = "") {
        count := ProfileReadInt(path, "Events", "Count", 1, 10000)
        key := IniRead(path, "Settings", "PlaybackHotkey", "F8")
        state.macros.Push({id: 1, profileId: 1, enabled: true,
            name: UiText("Импортированный макрос", "Imported macro"), key: key, repeat: 1,
            events: ProfileReadSteps(path, "Events", count, true)})
        state.nextMacroId := 2
    } else {
        count := ProfileReadInt(path, "Settings", "MacroCount", 0, 1000)
        maxId := 0
        Loop count {
            section := "Macro" A_Index
            id := ProfileReadInt(path, section, "Id", 1, 2147483646)
            state.macros.Push({id: id, profileId: 1, enabled: true,
                name: ProfileReadText(path, section, "Name"), key: ProfileReadText(path, section, "Hotkey"),
                repeat: ProfileReadInt(path, section, "Repeat", 1, 1000, "1"),
                events: ProfileReadSteps(path, section, ProfileReadInt(path, section, "StepCount", 1, 10000))})
            maxId := Max(maxId, id)
        }
        state.nextMacroId := Max(maxId + 1, ProfileReadInt(path, "Settings", "NextId", 1, 2147483647, "1"))
    }
    ; A corrupt legacy file must not be partially migrated or silently drop a macro.
    ValidateProfileState(state)
    return state
}

ProfileWriteText(value, path, section, key) {
    if RegExMatch(value, "[\x00-\x1f]")
        throw ValueError("Unsupported control character in " section "." key)
    ; IniRead strips the surrounding quotes and preserves the enclosed spaces.
    IniWrite('"' value '"', path, section, key)
}

WriteProfileStore(state, path) {
    ValidateProfileState(state)
    temp := path ".tmp"
    try {
        if FileExist(temp)
            FileDelete(temp)
        IniWrite(2, temp, "Settings", "SchemaVersion")
        IniWrite(state.paused ? 1 : 0, temp, "Settings", "Paused")
        IniWrite(state.profiles.Length, temp, "Settings", "ProfileCount")
        IniWrite(state.macros.Length, temp, "Settings", "MacroCount")
        IniWrite(state.nextProfileId, temp, "Settings", "NextProfileId")
        IniWrite(state.nextMacroId, temp, "Settings", "NextMacroId")
        for index, profile in state.profiles {
            section := "Profile" index
            IniWrite(profile.id, temp, section, "Id")
            IniWrite(profile.enabled ? 1 : 0, temp, section, "Enabled")
            ProfileWriteText(profile.name, temp, section, "Name")
            ProfileWriteText(profile.exePath, temp, section, "ExePath")
        }
        for index, macro in state.macros {
            section := "Macro" index
            IniWrite(macro.id, temp, section, "Id")
            IniWrite(macro.profileId, temp, section, "ProfileId")
            IniWrite(macro.enabled ? 1 : 0, temp, section, "Enabled")
            ProfileWriteText(macro.name, temp, section, "Name")
            ProfileWriteText(macro.key, temp, section, "Hotkey")
            IniWrite(macro.repeat, temp, section, "Repeat")
            IniWrite(macro.events.Length, temp, section, "StepCount")
            for stepIndex, event in macro.events
                ProfileWriteText(SerializeStep(event), temp, section, "Step" stepIndex)
        }
        ; Verify the complete new file before replacing anything.
        saved := ReadProfileStore(temp)
        if (saved.profiles.Length != state.profiles.Length || saved.macros.Length != state.macros.Length)
            throw Error("Profile store verification failed")
        for index, profile in state.profiles {
            read := saved.profiles[index]
            if (read.id != profile.id || read.enabled != profile.enabled
                || !(read.name == profile.name) || !(read.exePath == profile.exePath))
                throw Error("Profile round-trip mismatch")
        }
        for index, macro in state.macros {
            read := saved.macros[index]
            if (read.id != macro.id || read.profileId != macro.profileId
                || read.enabled != macro.enabled || !(read.name == macro.name)
                || !(read.key == macro.key) || read.repeat != macro.repeat
                || read.events.Length != macro.events.Length)
                throw Error("Macro round-trip mismatch")
            for n, event in macro.events {
                if !(SerializeStep(read.events[n]) == SerializeStep(event))
                    throw Error("Step round-trip mismatch")
            }
        }
        if FileExist(path) {
            ; Do not overwrite a known-good backup with a corrupt store.
            ReadProfileStore(path)
            FileCopy(path, path ".bak", true)
        }
        if !DllCall("Kernel32\MoveFileExW", "Str", temp, "Str", path, "UInt", 9, "Int")
            throw OSError(A_LastError)
    } finally {
        if FileExist(temp)
            try FileDelete(temp)
    }
}

OpenProfileStore(path, legacyPath, settingsPath) {
    ; Once migrated, a missing/corrupt new store is an error, not a reason to
    ; re-import stale legacy global hotkeys. The original INI is kept intact.
    if FileExist(path) {
        state := ReadProfileStore(path)
    } else {
        if (IniRead(settingsPath, "Storage", "ProfilesMigrated", "0") != "0"
            || FileExist(path ".bak"))
            throw Error("Profile store missing; restore it from backup")
        state := ReadLegacyProfileState(legacyPath)
        WriteProfileStore(state, path)
    }
    if (IniRead(settingsPath, "Storage", "ProfilesMigrated", "0") != "1")
        IniWrite(1, settingsPath, "Storage", "ProfilesMigrated")
    return state
}
