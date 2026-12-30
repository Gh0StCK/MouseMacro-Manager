; Application profile domain model. ID 1 is the permanent common profile.
; No GUI, filesystem writes, hotkey registration or OS input side effects here.

NewProfileState() {
    return {profiles: [{id: 1, name: "", exePath: "", enabled: true, includeCommon: true}],
        macros: [], nextProfileId: 2, nextMacroId: 1, paused: false, selectedProfileId: 1}
}

NormalizeProfileExe(path) {
    path := StrReplace(Trim(String(path)), "/", "\")
    ; Normal drive-letter and UNC executable paths only; no relative/device paths.
    if !RegExMatch(path, "i)^(?:[a-z]:\\|\\\\[^\\?\.][^\\]*\\[^\\]+\\).+\.exe$")
        return ""
    if RegExMatch(path, '[\x00-\x1f"<>|?*]')
        return ""
    ; Ordinary executable paths need only a small buffer. Retry with the
    ; size reported by Windows for long paths, preserving the previous limit.
    pathBuffer := Buffer(520, 0)
    length := DllCall("Kernel32\GetFullPathNameW", "Str", path, "UInt", pathBuffer.Size // 2,
        "Ptr", pathBuffer, "Ptr", 0, "UInt")
    if length >= pathBuffer.Size // 2 {
        if length > 32768
            return ""
        pathBuffer := Buffer(length * 2, 0)
        length := DllCall("Kernel32\GetFullPathNameW", "Str", path, "UInt", pathBuffer.Size // 2,
            "Ptr", pathBuffer, "Ptr", 0, "UInt")
    }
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
            || ids.Has(profile.id) || !ProfileIntegerValid(profile.enabled, 0, 1)
            || !ProfileIntegerValid(profile.includeCommon, 0, 1))
            throw ValueError("Invalid or duplicate profile ID")
        if profile.HasOwnProp("guardSpec")
            ParseGuard(profile.guardSpec)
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
    if (!ProfileIntegerValid(state.selectedProfileId, 1, 2147483646) || !ids.Has(state.selectedProfileId))
        throw ValueError("Invalid selected profile")
    for macro in state.macros {
        if (!ProfileIntegerValid(macro.id, 1, 2147483646) || macroIds.Has(macro.id)
            || !ProfileIntegerValid(macro.profileId, 1, 2147483646) || !ids.Has(macro.profileId)
            || !ProfileIntegerValid(macro.enabled, 0, 1) || !ProfileNameValid(macro.name)
            || !ProfileIntegerValid(macro.repeat, 1, 1000)
            || !ProfileIntegerValid(MacroUsesLayout(macro), 0, 1)
            || !ProfileIntegerValid(macro.events.Length, 1, 10000))
            throw ValueError("Invalid macro or profile ownership")
        canonical := CanonicalMacroKey(macro.key)
        if (macro.key != "") {
            if (canonical = "")
                throw ValueError("Invalid or reserved macro hotkey: " macro.key)
            compound := macro.profileId ":" canonical
            if keys.Has(compound)
                throw ValueError("Duplicate hotkey within profile: " compound)
            keys[compound] := true
        }
        macroIds[macro.id] := true
        maxMacroId := Max(maxMacroId, macro.id)
    }
    if (!ProfileIntegerValid(state.nextProfileId, maxProfileId + 1, 2147483647)
        || !ProfileIntegerValid(state.nextMacroId, maxMacroId + 1, 2147483647))
        throw ValueError("Invalid next identifier")
    MacroCallGraph(state)
    return true
}

; Build one memoized graph per validation/snapshot. No expanded action arrays.
; Structural errors reject writes; runtime problems are reported before playback.
MacroCallGraph(state, rootId := 0) {
    macros := Map(), profiles := Map(), summaries := Map(), visiting := Map()
    for profile in state.profiles
        profiles[profile.id] := profile
    for macro in state.macros
        macros[macro.id] := macro
    if rootId
        MacroCallSummary(macros[rootId], macros, profiles, summaries, visiting)
    else {
        for macro in state.macros
            MacroCallSummary(macro, macros, profiles, summaries, visiting)
    }
    return summaries
}

MacroCallSummary(macro, macros, profiles, summaries, visiting) {
    if summaries.Has(macro.id)
        return summaries[macro.id]
    if visiting.Has(macro.id)
        throw ValueError(UiText("Циклическая зависимость: ", "Circular macro dependency: ") macro.name)
    if visiting.Count >= 16
        throw ValueError(UiText("Слишком глубокая вложенность (максимум 16).", "Macro nesting is too deep (maximum 16)."))
    visiting[macro.id] := true
    info := {count: 0, duration: 0, depth: 1, hasKeyboard: false, calls: [], problem: ""}
    if !macro.enabled || !profiles[macro.profileId].enabled
        info.problem := UiText("Макрос или профиль отключён: ", "Macro or profile disabled: ") macro.name
    targetTick := 0, elapsed := 0, held := Map(), edges := Map()
    for event in macro.events {
        kind := StepKind(event)
        targetTick := Min(1000000000000, targetTick + event.delay)
        elapsed := Max(elapsed, targetTick)
        if kind = "macro_call" {
            if !ProfileIntegerValid(event.targetId, 1, 2147483646)
                || !ProfileIntegerValid(event.callRepeat, 1, 1000)
                || !ProfileIntegerValid(event.delay, 0, 2147483647)
                throw ValueError("Invalid macro call")
            if !macros.Has(event.targetId)
                throw ValueError(UiText("На удаляемый или отсутствующий макрос ссылается: ", "Missing or deleted macro is used by: ") macro.name)
            child := macros[event.targetId]
            if child.profileId != 1 && child.profileId != macro.profileId
                throw ValueError(UiText("Недопустимая связь между профилями: ", "Invalid link between profiles: ") macro.name " → " child.name)
            if !edges.Has(child.id) {
                edges[child.id] := true
                info.calls.Push(child.id)
            }
            nested := MacroCallSummary(child, macros, profiles, summaries, visiting)
            info.depth := Max(info.depth, nested.depth + 1)
            if info.depth > 16
                throw ValueError(UiText("Слишком глубокая вложенность (максимум 16).", "Macro nesting is too deep (maximum 16)."))
            info.count := Min(1000000000, info.count + nested.count * event.callRepeat)
            elapsed := Min(1000000000000, elapsed + nested.duration * event.callRepeat)
            targetTick := elapsed
            info.hasKeyboard := info.hasKeyboard || nested.hasKeyboard
            if info.problem = ""
                info.problem := held.Count ? UiText("Вызов макроса между нажатием и отпусканием клавиши: ", "Macro call while a key is held: ") macro.name : nested.problem
            continue
        }
        info.count := Min(1000000000, info.count + 1)
        if KeyboardStepKind(kind) {
            info.hasKeyboard := true
            if !KeyboardCodesValid(event.vk, event.sc) {
                if info.problem = ""
                    info.problem := UiText("Недопустимый код клавиши: ", "Invalid keyboard code: ") macro.name
                continue
            }
            id := KeyboardIdentity(event.vk, event.sc)
            if kind = "key_down"
                held[id] := true
            else if held.Has(id)
                held.Delete(id)
        } else if kind = "click" {
            elapsed += 50
        } else if kind != "wheel" && info.problem = "" {
            info.problem := UiText("Макрос содержит устаревшие шаги: ", "Macro contains obsolete steps: ") macro.name
        }
    }
    info.duration := elapsed
    visiting.Delete(macro.id)
    summaries[macro.id] := info
    return info
}

ProfileStateClone(state) {
    ; Copy collection ownership. Individual records are replaced, not mutated.
    return {profiles: state.profiles.Clone(), macros: state.macros.Clone(),
        nextProfileId: state.nextProfileId, nextMacroId: state.nextMacroId, paused: state.paused,
        selectedProfileId: state.selectedProfileId}
}

ProfileAdd(state, name, exePath) {
    candidate := ProfileStateClone(state)
    id := candidate.nextProfileId
    candidate.profiles.Push({id: id, name: Trim(name), exePath: exePath, enabled: true, includeCommon: true})
    candidate.nextProfileId += 1
    ValidateProfileState(candidate)
    return {state: candidate, id: id}
}

; Batch operations build one independent candidate, then validate once.
ProfileTransferBatch(state, requests, targetId, move := false) {
    if (!IsObject(ProfileFind(state, targetId)) || !requests.Length || requests.Length > 1000)
        throw ValueError("Invalid transfer destination or selection")
    if (!move && state.macros.Length + requests.Length > 1000)
        throw ValueError(UiText("Превышен предел 1000 макросов.", "The 1,000-macro limit would be exceeded."))
    candidate := ProfileStateClone(state)
    positions := Map(), seen := Map(), resultIds := []
    for i, macro in state.macros
        positions[macro.id] := i
    for request in requests {
        if (!positions.Has(request.id) || seen.Has(request.id))
            throw ValueError("Invalid or duplicate macro ID")
        seen[request.id] := true
        index := positions[request.id]
        original := state.macros[index]
        if (move && original.profileId = targetId)
            throw ValueError(UiText("Макрос уже находится в целевом профиле.", "A macro already belongs to the destination profile."))
        if (request.key != "" && CanonicalMacroKey(request.key) = "")
            throw ValueError(UiText("Недопустимая горячая клавиша: ", "Invalid hotkey: ") request.key)
        macro := original.Clone()
        macro.profileId := targetId
        macro.key := request.key
        if move {
            candidate.macros[index] := macro
        } else {
            macro.id := candidate.nextMacroId
            candidate.nextMacroId += 1
            macro.events := CloneMacroSteps(original.events)
            if (original.profileId = targetId) {
                suffix := UiText(" (копия)", " (copy)")
                macro.name := SubStr(original.name, 1, 1024 - StrLen(suffix)) suffix
            }
            candidate.macros.Push(macro)
        }
        resultIds.Push(macro.id)
    }
    ; Copying a batch creates independent internal links; other links stay shared.
    if !move {
        replacements := Map()
        for index, request in requests
            replacements[request.id] := resultIds[index]
        for id in resultIds {
            copy := ProfileFindMacro(candidate, id)
            for event in copy.events {
                if StepKind(event) = "macro_call" && replacements.Has(event.targetId)
                    event.targetId := replacements[event.targetId]
            }
        }
    }
    ValidateProfileState(candidate)
    return {state: candidate, ids: resultIds}
}

VisibleMacroIndex() {
    global Macros, SelectedProfileId
    includeCommon := SelectedIncludesCommon()
    index := Map()
    for macro in Macros {
        if (macro.profileId = SelectedProfileId || (macro.profileId = 1 && includeCommon))
            index[macro.id] := macro
    }
    return index
}

ParseVisibleMacroIds(raw, index := "") {
    if !IsObject(index)
        index := VisibleMacroIndex()
    ids := [], seen := Map()
    for part in StrSplit(raw, ",") {
        if !(part ~= "^\d{1,10}$")
            throw ValueError("Invalid macro selection")
        id := Integer(part)
        if (seen.Has(id) || !index.Has(id))
            throw ValueError(UiText("Выбор макросов изменился. Выбери их снова.", "Macro selection changed. Select the macros again."))
        seen[id] := true
        ids.Push(id)
    }
    if (!ids.Length || ids.Length > 1000)
        throw ValueError("Invalid macro selection size")
    return ids
}

TransferApplicationBatch(raw, targetId, mode) {
    global WebGui
    if !ProfileOperationsAllowed()
        return
    if (mode != "copy" && mode != "move")
        throw ValueError("Invalid transfer operation")
    requests := [], ids := ""
    for part in StrSplit(raw, ",") {
        pair := StrSplit(part, ":")
        if (pair.Length != 2 || !(pair[1] ~= "^\d{1,10}$"))
            throw ValueError("Invalid transfer request")
        ids .= (A_Index > 1 ? "," : "") pair[1]
        requests.Push({id: Integer(pair[1]), key: pair[2]})
    }
    ParseVisibleMacroIds(ids)
    result := ProfileTransferBatch(CurrentProfileState(), requests, targetId, mode = "move")
    preferred := 0
    if (targetId = result.state.selectedProfileId || (targetId = 1 && SelectedIncludesCommon()))
        preferred := result.ids[1]
    CommitProfileEdit(result.state, result.state.selectedProfileId, preferred)
    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
    WebReport((mode = "move" ? UiText("Перемещено макросов: ", "Macros moved: ") : UiText("Скопировано макросов: ", "Macros copied: ")) result.ids.Length, "success")
}

BatchApplicationMacros(raw, operation) {
    global SelectedProfileId, StepUndoHistory, WebGui, Macros
    if !ProfileOperationsAllowed()
        return
    if (operation != "delete" && operation != "enable" && operation != "disable")
        throw ValueError("Invalid macro operation")
    index := VisibleMacroIndex()
    ids := ParseVisibleMacroIds(raw, index)
    wanted := Map()
    for id in ids {
        macro := index[id]
        if (operation != "delete" && macro.enabled = (operation = "enable"))
            continue
        if (operation = "enable" && !FindProfile(macro.profileId).enabled)
            return WebReport(UiText("Сначала включи профиль.", "Enable the profile first."), "warning")
        wanted[id] := true
    }
    if !wanted.Count
        return
    candidate := ProfileStateClone(CurrentProfileState())
    candidate.macros := []
    for macro in Macros {
        if !wanted.Has(macro.id) {
            candidate.macros.Push(macro)
        } else if (operation != "delete") {
            changed := macro.Clone()
            changed.enabled := operation = "enable"
            candidate.macros.Push(changed)
        }
    }
    CommitProfileEdit(candidate, SelectedProfileId, operation = "delete" ? 0 : ids[1])
    if (operation = "delete") {
        kept := []
        for change in StepUndoHistory {
            if !wanted.Has(change.id)
                kept.Push(change)
        }
        StepUndoHistory := kept
    }
    WebGui.PostWebMessageAsJson('{"type":"closeModal"}')
    WebReport(MacroBatchResultText(operation, wanted.Count), "success")
}

MacroBatchResultText(operation, count) {
    if operation = "delete"
        return count = 1 ? UiText("Макрос удалён.", "Macro deleted.") : UiText("Удалено макросов: ", "Macros deleted: ") count
    if operation = "enable"
        return count = 1 ? UiText("Макрос включён.", "Macro enabled.") : UiText("Включено макросов: ", "Macros enabled: ") count
    return count = 1 ? UiText("Макрос отключён.", "Macro disabled.") : UiText("Отключено макросов: ", "Macros disabled: ") count
}

CurrentProfileState() {
    global Profiles, Macros, NextProfileId, NextId, MacrosPaused, SelectedProfileId
    return {profiles: Profiles, macros: Macros, nextProfileId: NextProfileId,
        nextMacroId: NextId, paused: MacrosPaused, selectedProfileId: SelectedProfileId}
}

FindProfile(id) {
    global Profiles
    for profile in Profiles {
        if (profile.id = id)
            return profile
    }
    return ""
}

ProfileLabel(id) {
    profile := FindProfile(id)
    return id = 1 ? UiText("Общий", "Common") : IsObject(profile) ? profile.name : "?"
}

ActiveWindowContext() {
    hwnd := DllCall("User32\GetForegroundWindow", "Ptr")
    return WindowContext(hwnd)
}

WindowContext(hwnd) {
    if !hwnd
        return ""
    try {
        pid := WinGetPID("ahk_id " hwnd)
        ; The main manager window is an ordinary target. Internal native
        ; dialogs and tool windows are not independently routable apps.
        if (pid = ProcessExist() && !IsManagerWindow(hwnd))
            return ""
        path := NormalizeProfileExe(WinGetProcessPath("ahk_id " hwnd))
        if (path = "")
            return ""
        return {hwnd: hwnd, pid: pid, path: path}
    } catch {
        return ""
    }
}

ProfileTargetMatches(target, current) {
    return IsObject(target) && IsObject(current) && target.hwnd = current.hwnd
        && target.pid = current.pid && target.path = current.path
}

ProfileWindowActive(target) {
    ; Empty target is a common macro, which retains its original behavior.
    if !IsObject(target)
        return true
    if (DllCall("User32\GetForegroundWindow", "Ptr") != target.hwnd)
        return false
    try return WinGetPID("ahk_id " target.hwnd) = target.pid
    catch
        return false
}

SelectedIncludesCommon() {
    global SelectedProfileId
    profile := FindProfile(SelectedProfileId)
    return SelectedProfileId = 1 || (IsObject(profile) && profile.includeCommon)
}

ProfileMacroVisible(macro) {
    global SelectedProfileId
    return IsObject(macro) && (macro.profileId = SelectedProfileId
        || (macro.profileId = 1 && SelectedIncludesCommon()))
}

ProfileForegroundId(unmatched := 0) {
    global ProfileHotkeyIndex
    if ProfileDispatchBlocked() || !IsObject(ProfileHotkeyIndex)
        return 0
    context := ActiveWindowContext()
    if !IsObject(context)
        return 0
    return ResolveForegroundProfile(ProfileHotkeyIndex, context.path, unmatched)
}

; A recording destination includes disabled profiles: never create a duplicate
; or implicitly enable a profile merely because a recording starts.
RecordingProfileForContext(profiles, context, enabled, selectedId) {
    if !enabled || !IsObject(context) || context.path = ""
        return selectedId
    for profile in profiles {
        if profile.id != 1 && NormalizeProfileExe(profile.exePath) = context.path
            return profile.id
    }
    return 0 ; Unknown application: ask before creating a profile.
}

SelectApplicationProfile(id) {
    global SelectedProfileId
    if !ProfileOperationsAllowed() || id = SelectedProfileId || !IsObject(FindProfile(id))
        return
    diagnosticStart := DiagnosticClock()
    candidate := ProfileStateClone(CurrentProfileState())
    CommitProfileEdit(candidate, id)
    DiagnosticEvent("editor_profile", "id=" id " | elapsed_ms=" (DiagnosticClock() - diagnosticStart))
}

SetProfileCommon(enabled) {
    global SelectedProfileId, SelectedId
    if !ProfileOperationsAllowed() || SelectedProfileId = 1
        return
    candidate := ProfileStateClone(CurrentProfileState())
    for i, profile in candidate.profiles {
        if profile.id = SelectedProfileId {
            if profile.includeCommon = enabled
                return
            changed := profile.Clone()
            changed.includeCommon := enabled
            candidate.profiles[i] := changed
            CommitProfileEdit(candidate, SelectedProfileId, SelectedId)
            return
        }
    }
}

ProfileOperationsAllowed() {
    global IsRecording, IsPlaying, PickerOpen, ProfileMutationInProgress
    return !IsRecording && !IsPlaying && !PickerOpen && !ProfileMutationInProgress
}

CommitProfileEdit(candidate, profileId, macroId := 0) {
    candidate.selectedProfileId := profileId
    CommitProfileState(candidate)
    RefreshList(macroId)
}

SaveApplicationProfile(id, name, exePath, duplicateId := 0, includeCommon := "", guardSpecValue := "") {
    current := CurrentProfileState()
    name := Trim(name), exePath := Trim(exePath)
    normalized := NormalizeProfileExe(exePath)
    if (!ProfileNameValid(name) || normalized = "")
        throw ValueError(UiText("Укажи название и полный путь к EXE.", "Enter a name and a full EXE path."))
    original := ProfileFind(current, id)
    if (!IsObject(original) || original.exePath != exePath) {
        attrs := FileExist(exePath)
        if (!attrs || InStr(attrs, "D"))
            throw ValueError(UiText("Исполняемый файл не найден.", "Executable file not found."))
    }
    for profile in current.profiles {
        if (profile.id != id && profile.id != 1 && NormalizeProfileExe(profile.exePath) = normalized)
            throw ValueError(UiText("Для этого приложения уже существует профиль.", "A profile already exists for this application."))
    }
    if id {
        if (id = 1 || !IsObject(original))
            throw ValueError(UiText("Этот профиль нельзя изменить.", "This profile cannot be edited."))
        candidate := ProfileStateClone(current)
        for index, profile in candidate.profiles {
            if (profile.id = id) {
                candidate.profiles[index] := {id: id, name: name, exePath: exePath, enabled: profile.enabled, includeCommon: profile.includeCommon, guardSpec: GuardSpec(profile)}
                break
            }
        }
    } else {
        added := ProfileAdd(current, name, exePath)
        candidate := added.state, id := added.id
        if duplicateId {
            source := ProfileFind(current, duplicateId)
            if !IsObject(source)
                throw ValueError("Unknown source profile")
            candidate.profiles[candidate.profiles.Length].includeCommon := source.includeCommon
            candidate.profiles[candidate.profiles.Length].guardSpec := GuardSpec(source)
            requests := []
            for macro in current.macros {
                if (macro.profileId = duplicateId)
                    requests.Push({id: macro.id, key: macro.key})
            }
            if requests.Length
                candidate := ProfileTransferBatch(candidate, requests, id).state
        }
    }
    if includeCommon != "" {
        if !(includeCommon ~= "^[01]$")
            throw ValueError("Invalid common macro preference")
        for profile in candidate.profiles {
            if profile.id = id {
                profile.includeCommon := Integer(includeCommon)
                if guardSpecValue != "" {
                    settings := ParseGuard(guardSpecValue)
                    if settings.enabled
                        for combo in settings.keys
                            if IsServiceHotkey(combo)
                                throw ValueError(UiText("Совпадение со служебной клавишей", "Control shortcut conflict"))
                    profile.guardSpec := guardSpecValue
                }
                break
            }
        }
    }
    CommitProfileEdit(candidate, id)
    WebReport(UiText("Профиль сохранён.", "Profile saved."), "success")
}

ToggleApplicationProfile(id) {
    state := ProfileStateClone(CurrentProfileState())
    for i, profile in state.profiles {
        if (profile.id = id) {
            changed := profile.Clone()
            changed.enabled := !profile.enabled
            state.profiles[i] := changed
            CommitProfileEdit(state, state.selectedProfileId)
            return
        }
    }
}

DeleteApplicationProfile(id, mode) {
    global StepUndoHistory
    state := CurrentProfileState()
    if (id = 1 || !IsObject(ProfileFind(state, id)) || (mode != "move" && mode != "delete"))
        throw ValueError(UiText("Недопустимое удаление профиля.", "Invalid profile deletion."))
    candidate := ProfileStateClone(state)
    candidate.profiles := [], candidate.macros := []
    removed := Map(), commonKeys := Map()
    for profile in state.profiles {
        if (profile.id != id)
            candidate.profiles.Push(profile)
    }
    for macro in state.macros {
        if (macro.profileId = 1 && macro.key != "")
            commonKeys[CanonicalMacroKey(macro.key)] := true
    }
    for macro in state.macros {
        if (macro.profileId != id) {
            candidate.macros.Push(macro)
            continue
        }
        if (mode = "delete") {
            removed[macro.id] := true
        } else {
            if macro.key != "" && commonKeys.Has(CanonicalMacroKey(macro.key))
                throw ValueError(UiText("Конфликт клавиш при переносе в общий профиль: ", "Hotkey conflict when moving to Common: ") macro.key)
            moved := macro.Clone()
            moved.profileId := 1
            candidate.macros.Push(moved)
        }
    }
    CommitProfileEdit(candidate, state.selectedProfileId = id ? 1 : state.selectedProfileId)
    kept := []
    for change in StepUndoHistory {
        if !removed.Has(change.id)
            kept.Push(change)
    }
    StepUndoHistory := kept
    WebReport(UiText("Профиль удалён.", "Profile deleted."), "success")
}

ToggleMacroPause() {
    global SelectedProfileId, SelectedId
    if !ProfileOperationsAllowed()
        return
    state := ProfileStateClone(CurrentProfileState())
    state.paused := !state.paused
    CommitProfileEdit(state, SelectedProfileId, SelectedId)
    try SetupTray()
}

ListProfileApplications() {
    global WebGui
    seen := Map(), json := '[', count := 0
    for hwnd in WinGetList() {
        try {
            title := WinGetTitle("ahk_id " hwnd)
            if !title
                continue
            context := WindowContext(hwnd)
            if !IsObject(context) || seen.Has(context.path)
                continue
            cloaked := 0
            if (DllCall("Dwmapi\DwmGetWindowAttribute", "Ptr", hwnd, "UInt", 14, "UInt*", &cloaked, "UInt", 4, "Int") = 0 && cloaked)
                continue
            seen[context.path] := true
            SplitPath(context.path, &exe)
            if IsManagerWindow(hwnd)
                exe := "MouseMacro"
            json .= (count++ ? "," : "") '{"path":' WebJsonQuote(context.path) ',"name":' WebJsonQuote(exe) ',"title":' WebJsonQuote(title) '}'
        }
    }
    WebGui.PostWebMessageAsJson('{"type":"profileApplications","items":' json ']}')
}
