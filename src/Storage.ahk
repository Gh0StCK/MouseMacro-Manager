TrySaveAll() {
    global ProfileMutationInProgress
    previous := ProfileMutationInProgress
    ProfileMutationInProgress := true
    try {
        SaveAll()
        return true
    } catch as err {
        LogAppError("storage.save", "Could not save macros", err)
        MsgBox(UiText("Не удалось сохранить макросы на диск:`n", "Could not save macros to disk:`n") err.Message, "MouseMacro", "Icon!")
        return false
    } finally {
        InvalidateWebData()
        ProfileMutationInProgress := previous
    }
}

SaveAll() {
    CommitProfileState(CurrentProfileState())
}

CommitProfileState(state) {
    global Profiles, Macros, NextId, NextProfileId, MacrosPaused, SelectedProfileId
    global ProfileStorePath, ProfileRuntimeReady, ProfileHotkeyIndex, ProfileMutationInProgress
    diagnosticStart := DiagnosticClock(), committed := false
    nextIndex := BuildProfileHotkeyIndex(state)
    previous := ProfileMutationInProgress
    ProfileMutationInProgress := true
    CancelPendingPlayback()
    try {
        ; Prepare new variants before committing data. They cannot dispatch until
        ; the validated index is installed. On failure retain the previous index.
        if ProfileRuntimeReady
            PrepareProfileHotkeys(nextIndex)
        WriteProfileStore(state, ProfileStorePath)
        Profiles := state.profiles
        Macros := state.macros
        NextId := state.nextMacroId
        NextProfileId := state.nextProfileId
        MacrosPaused := state.paused
        SelectedProfileId := state.selectedProfileId
        ProfileHotkeyIndex := nextIndex
        if ProfileRuntimeReady
            SyncGuard(nextIndex)
        InvalidateWebData()
        committed := true
    } finally {
        if ProfileRuntimeReady {
            if !committed
                DiscardPreparedGuard(nextIndex)
            PruneProfileHotkeys(ProfileHotkeyIndex)
        }
        ProfileMutationInProgress := previous
        DiagnosticEvent("store_commit", "ok=" committed " | elapsed_ms=" (DiagnosticClock() - diagnosticStart)
            " | profiles=" state.profiles.Length " | macros=" state.macros.Length)
    }
}

LoadAll() {
    global ProfileStorePath, IniPath, InterfaceSettingsPath
    global Profiles, Macros, NextId, NextProfileId, MacrosPaused, SelectedProfileId
    global ProfileHotkeyIndex, ProfileRuntimeReady
    state := OpenProfileStore(ProfileStorePath, IniPath, InterfaceSettingsPath)
    index := BuildProfileHotkeyIndex(state)
    PrepareProfileHotkeys(index)
    Profiles := state.profiles
    Macros := state.macros
    NextId := state.nextMacroId
    NextProfileId := state.nextProfileId
    MacrosPaused := state.paused
    SelectedProfileId := state.selectedProfileId
    ProfileHotkeyIndex := index
    SyncGuard(index)
    ProfileRuntimeReady := true
}

ParseStep(encoded) {
    parts := StrSplit(encoded, "|")
    if parts.Length = 4 && parts[1] = "M" {
        if !(parts[2] ~= "^\d{1,10}$") || !(parts[3] ~= "^\d{1,10}$") || !(parts[4] ~= "^\d{1,4}$")
            return ""
        delay := Integer(parts[2]), id := Integer(parts[3]), count := Integer(parts[4])
        if !ProfileIntegerValid(delay, 0, 2147483647) || !ProfileIntegerValid(id, 1, 2147483646) || !ProfileIntegerValid(count, 1, 1000)
            return ""
        return {type: "macro_call", delay: delay, targetId: id, callRepeat: count}
    }
    ; K = physical keyboard action: delay, VK, SC, D/U. Legacy mouse
    ; records are unchanged and remain readable.
    if ((parts.Length = 5 || parts.Length = 6) && parts[1] = "K") {
        if !(parts[2] ~= "^\d+$") || !(parts[3] ~= "^\d+$") || !(parts[4] ~= "^\d+$")
            return ""
        vk := Integer(parts[3]), sc := Integer(parts[4]), delay := Integer(parts[2])
        if !KeyboardCodesValid(vk, sc) || !ProfileIntegerValid(delay, 0, 2147483647) || (parts[5] != "D" && parts[5] != "U")
            return ""
        event := {type: parts[5] = "D" ? "key_down" : "key_up", vk: vk, sc: sc, delay: delay}
        if parts.Length = 6 {
            if !(parts[6] ~= "i)^[0-9a-f]{8}$") || parts[6] = "00000000"
                return ""
            event.layout := StrUpper(parts[6])
        }
        return event
    }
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

; Shared event encoding for the legacy and profile stores.
SerializeStep(event) {
    kind := StepKind(event)
    if kind = "macro_call" {
        if !ProfileIntegerValid(event.delay, 0, 2147483647) || !ProfileIntegerValid(event.targetId, 1, 2147483646) || !ProfileIntegerValid(event.callRepeat, 1, 1000)
            throw ValueError("Invalid macro call")
        return "M|" event.delay "|" event.targetId "|" event.callRepeat
    }
    if KeyboardStepKind(kind) {
        if !KeyboardCodesValid(event.vk, event.sc) || !ProfileIntegerValid(event.delay, 0, 2147483647)
            throw ValueError("Invalid keyboard event")
        layout := KeyboardStepLayout(event)
        if layout != "" && (!(layout ~= "i)^[0-9a-f]{8}$") || layout = "00000000")
            throw ValueError("Invalid keyboard layout")
        return "K|" event.delay "|" event.vk "|" event.sc "|" (kind = "key_down" ? "D" : "U")
            . (layout != "" ? "|" StrUpper(layout) : "")
    }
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
    schema := ProfileReadInt(path, "Settings", "SchemaVersion", 2, 3)
    state := NewProfileState()
    state.profiles := []
    state.paused := ProfileReadInt(path, "Settings", "Paused", 0, 1)
    state.selectedProfileId := ProfileReadInt(path, "Settings", "SelectedProfileId", 1, 2147483646, "1")
    state.nextProfileId := ProfileReadInt(path, "Settings", "NextProfileId", 2, 2147483647)
    state.nextMacroId := ProfileReadInt(path, "Settings", "NextMacroId", 1, 2147483647)
    count := ProfileReadInt(path, "Settings", "ProfileCount", 1, 1000)
    Loop count {
        section := "Profile" A_Index
        state.profiles.Push({id: ProfileReadInt(path, section, "Id", 1, 2147483646),
            name: ProfileReadText(path, section, "Name"), exePath: ProfileReadText(path, section, "ExePath"),
            enabled: ProfileReadInt(path, section, "Enabled", 0, 1),
            guardSpec: NormalizeGuardSpec(IniRead(path, section, "ChatGuard", DefaultGuardSpec())),
            includeCommon: ProfileReadInt(path, section, "IncludeCommon", 0, 1, "1")})
    }
    count := ProfileReadInt(path, "Settings", "MacroCount", 0, 1000)
    Loop count {
        section := "Macro" A_Index
        state.macros.Push({id: ProfileReadInt(path, section, "Id", 1, 2147483646),
            profileId: ProfileReadInt(path, section, "ProfileId", 1, 2147483646),
            enabled: ProfileReadInt(path, section, "Enabled", 0, 1),
            name: ProfileReadText(path, section, "Name"), key: ProfileReadText(path, section, "Hotkey"),
            repeat: ProfileReadInt(path, section, "Repeat", 1, 1000),
            useLayout: ProfileReadInt(path, section, "UseLayout", 0, 1, "0"),
            events: ProfileReadSteps(path, section, ProfileReadInt(path, section, "StepCount", 1, 10000))})
    }
    ValidateProfileState(state)
    if schema = 2 && ProfileStoreSchema(state) = 3
        throw ValueError("Nested macro data requires profile schema 3")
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

ProfileIniText(value, section, key) {
    if RegExMatch(value, "[\x00-\x1f]")
        throw ValueError("Unsupported control character in " section "." key)
    ; Match IniWrite quoting so the native reader preserves enclosed spaces.
    return '"' value '"'
}

ProfileStoreSchema(state) {
    for macro in state.macros {
        if macro.key = ""
            return 3
        for event in macro.events {
            if StepKind(event) = "macro_call"
                return 3
        }
    }
    return 2
}

WriteProfileStore(state, path) {
    ValidateProfileState(state)
    schema := ProfileStoreSchema(state)
    temp := path ".tmp"
    try {
        if FileExist(temp)
            FileDelete(temp)
        ; Stream one section at a time through a single UTF-16 file handle.
        ; Avoid the per-key Windows INI write/cache flush overhead.
        file := FileOpen(temp, "w", "UTF-16")
        try {
            text := "[Settings]`r`nSchemaVersion=" schema "`r`nPaused=" (state.paused ? 1 : 0)
                . "`r`nSelectedProfileId=" state.selectedProfileId "`r`nProfileCount=" state.profiles.Length
                . "`r`nMacroCount=" state.macros.Length "`r`nNextProfileId=" state.nextProfileId
                . "`r`nNextMacroId=" state.nextMacroId "`r`n"
            WriteProfileSection(file, text)
            for index, profile in state.profiles {
                section := "Profile" index
                text := "`r`n[" section "]`r`nId=" profile.id "`r`nEnabled=" (profile.enabled ? 1 : 0)
                    . "`r`nChatGuard=" GuardSpec(profile)
                    . "`r`nIncludeCommon=" (profile.includeCommon ? 1 : 0)
                    . "`r`nName=" ProfileIniText(profile.name, section, "Name")
                    . "`r`nExePath=" ProfileIniText(profile.exePath, section, "ExePath") "`r`n"
                WriteProfileSection(file, text)
            }
            for index, macro in state.macros {
                section := "Macro" index
                text := "`r`n[" section "]`r`nId=" macro.id "`r`nProfileId=" macro.profileId
                    . "`r`nEnabled=" (macro.enabled ? 1 : 0)
                    . "`r`nName=" ProfileIniText(macro.name, section, "Name")
                    . "`r`nHotkey=" ProfileIniText(macro.key, section, "Hotkey")
                    . "`r`nRepeat=" macro.repeat "`r`nUseLayout=" MacroUsesLayout(macro)
                    . "`r`nStepCount=" macro.events.Length "`r`n"
                for stepIndex, event in macro.events
                    text .= "Step" stepIndex "=" ProfileIniText(SerializeStep(event), section, "Step" stepIndex) "`r`n"
                WriteProfileSection(file, text)
            }
            ; Flush the AHK buffer and the underlying file before verification.
            if !DllCall("Kernel32\FlushFileBuffers", "Ptr", file.Handle, "Int")
                throw OSError(A_LastError)
        } finally file.Close()
        ; Verify the complete new file before replacing anything.
        saved := ReadProfileStore(temp)
        if (saved.profiles.Length != state.profiles.Length || saved.macros.Length != state.macros.Length
            || saved.nextMacroId != state.nextMacroId || saved.nextProfileId != state.nextProfileId || saved.paused != state.paused
            || saved.selectedProfileId != state.selectedProfileId)
            throw Error("Profile store verification failed")
        for index, profile in state.profiles {
            read := saved.profiles[index]
            if (GuardSpec(read) != GuardSpec(profile) || read.id != profile.id || read.enabled != profile.enabled || read.includeCommon != profile.includeCommon
                || !(read.name == profile.name) || !(read.exePath == profile.exePath))
                throw Error("Profile round-trip mismatch")
        }
        for index, macro in state.macros {
            read := saved.macros[index]
            if (read.id != macro.id || read.profileId != macro.profileId
                || read.enabled != macro.enabled || !(read.name == macro.name)
                || !(read.key == macro.key) || read.repeat != macro.repeat || MacroUsesLayout(read) != MacroUsesLayout(macro)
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
            if schema = 3 && IniRead(path, "Settings", "SchemaVersion") = "2" && !FileExist(path ".pre-nested.bak")
                FileCopy(path, path ".pre-nested.bak")
            FileCopy(path, path ".bak", true)
        }
        if !DllCall("Kernel32\MoveFileExW", "Str", temp, "Str", path, "UInt", 9, "Int")
            throw OSError(A_LastError)
    } finally {
        if FileExist(temp)
            try FileDelete(temp)
    }
}

WriteProfileSection(file, text) {
    ; File.Write returns bytes written; UTF-16 uses two bytes per code unit.
    if file.Write(text) != StrPut(text, "UTF-16") - 2
        throw Error("Incomplete profile store write")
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
