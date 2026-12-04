; Application profile domain model. ID 1 is the permanent common profile.
; No GUI, filesystem writes, hotkey registration or OS input side effects here.

NewProfileState() {
    return {profiles: [{id: 1, name: "", exePath: "", enabled: true}],
        macros: [], nextProfileId: 2, nextMacroId: 1, paused: false}
}

NormalizeProfileExe(path) {
    path := StrReplace(Trim(String(path)), "/", "\")
    ; Normal drive-letter and UNC executable paths only; no relative/device paths.
    if !RegExMatch(path, "i)^(?:[a-z]:\\|\\\\[^\\?\.][^\\]*\\[^\\]+\\).+\.exe$")
        return ""
    if RegExMatch(path, '[\x00-\x1f"<>|?*]')
        return ""
    pathBuffer := Buffer(65536, 0)
    length := DllCall("Kernel32\GetFullPathNameW", "Str", path, "UInt", pathBuffer.Size // 2,
        "Ptr", pathBuffer, "Ptr", 0, "UInt")
    if (!length || length >= pathBuffer.Size // 2)
        return ""
    return StrLower(StrGet(pathBuffer, length, "UTF-16"))
}

ProfileFind(state, id) {
    for profile in state.profiles {
        if (profile.id = id)
            return profile
    }
    return ""
}

ProfileFindMacro(state, id) {
    for macro in state.macros {
        if (macro.id = id)
            return macro
    }
    return ""
}

ProfileNameValid(name) {
    return Trim(name) != "" && StrLen(name) <= 1024 && !RegExMatch(name, "[\x00-\x1f]")
}

ProfileIntegerValid(value, minimum, maximum) {
    return Type(value) = "Integer" && value >= minimum && value <= maximum
}

ValidateProfileState(state) {
    ; Reject malformed or ambiguous state before any registrations or persistence.
    if (!ProfileIntegerValid(state.profiles.Length, 1, 1000)
        || state.macros.Length > 1000 || !ProfileIntegerValid(state.paused, 0, 1))
        throw ValueError("Invalid profile store counts or pause state")
    ids := Map(), paths := Map(), macroIds := Map(), keys := Map()
    maxProfileId := 0, maxMacroId := 0
    for profile in state.profiles {
        if (!ProfileIntegerValid(profile.id, 1, 2147483646)
            || ids.Has(profile.id) || !ProfileIntegerValid(profile.enabled, 0, 1))
            throw ValueError("Invalid or duplicate profile ID")
        ids[profile.id] := true
        maxProfileId := Max(maxProfileId, profile.id)
        if (profile.id = 1) {
            if (profile.exePath != "" || profile.name != "")
                throw ValueError("Common profile cannot have an application or custom name")
            continue
        }
        normalized := NormalizeProfileExe(profile.exePath)
        if (!ProfileNameValid(profile.name) || normalized = "" || paths.Has(normalized))
            throw ValueError("Invalid or duplicate application profile")
        paths[normalized] := profile.id
    }
    if !ids.Has(1)
        throw ValueError("Common profile missing")
    for macro in state.macros {
        if (!ProfileIntegerValid(macro.id, 1, 2147483646) || macroIds.Has(macro.id)
            || !ProfileIntegerValid(macro.profileId, 1, 2147483646) || !ids.Has(macro.profileId)
            || !ProfileIntegerValid(macro.enabled, 0, 1) || !ProfileNameValid(macro.name)
            || !ProfileIntegerValid(macro.repeat, 1, 1000)
            || !ProfileIntegerValid(macro.events.Length, 1, 10000))
            throw ValueError("Invalid macro or profile ownership")
        canonical := CanonicalMacroKey(macro.key)
        if (canonical = "")
            throw ValueError("Invalid or reserved macro hotkey: " macro.key)
        compound := macro.profileId ":" canonical
        if keys.Has(compound)
            throw ValueError("Duplicate hotkey within profile: " compound)
        keys[compound] := true
        macroIds[macro.id] := true
        maxMacroId := Max(maxMacroId, macro.id)
    }
    if (!ProfileIntegerValid(state.nextProfileId, maxProfileId + 1, 2147483647)
        || !ProfileIntegerValid(state.nextMacroId, maxMacroId + 1, 2147483647))
        throw ValueError("Invalid next identifier")
    return true
}

ProfileStateClone(state) {
    ; Copy collection ownership. Individual records are replaced, not mutated.
    return {profiles: state.profiles.Clone(), macros: state.macros.Clone(),
        nextProfileId: state.nextProfileId, nextMacroId: state.nextMacroId, paused: state.paused}
}

ProfileAdd(state, name, exePath) {
    candidate := ProfileStateClone(state)
    id := candidate.nextProfileId
    candidate.profiles.Push({id: id, name: Trim(name), exePath: exePath, enabled: true})
    candidate.nextProfileId += 1
    ValidateProfileState(candidate)
    return {state: candidate, id: id}
}

ProfileTransferMacro(state, macroId, targetProfileId, newKey := "", move := false) {
    original := ProfileFindMacro(state, macroId)
    if (!IsObject(original) || !IsObject(ProfileFind(state, targetProfileId)))
        throw ValueError("Unknown source macro or destination profile")
    candidate := ProfileStateClone(state)
    macro := original.Clone()
    macro.profileId := targetProfileId
    macro.key := newKey = "" ? original.key : newKey
    if move {
        for index, item in candidate.macros {
            if (item.id = macroId) {
                candidate.macros[index] := macro
                break
            }
        }
    } else {
        macro.id := candidate.nextMacroId
        candidate.nextMacroId += 1
        macro.events := []
        for event in original.events
            macro.events.Push(event.Clone())
        candidate.macros.Push(macro)
    }
    ; Conflicts abort before the caller can replace the current state.
    ValidateProfileState(candidate)
    return {state: candidate, id: macro.id}
}
