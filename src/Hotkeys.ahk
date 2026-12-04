; Shared hotkey validation and deterministic, side-effect-free profile dispatch.
; OS registration is integrated only after the profile model and migration pass tests.
ValidateMacroKey(key) {
    key := Trim(String(key))
    if (key = "" || InStr(key, "#")) {
        return {key: "", problem: UiText("Выбери клавишу или сочетание без Win. Системные клавиши Windows не переназначаются.", "Choose a key or combination without Win. Windows system keys cannot be reassigned.")}
    }
    ; Canonical modifier prefix (^ Ctrl, ! Alt, + Shift). Raw keys cannot
    ; contain AHK wildcard, pass-through, custom combo or key-up syntax.
    if !RegExMatch(key, "i)^([\^!+]*)([a-z0-9_]+)$", &parts) {
        return {key: "", problem: UiText("Неизвестная клавиша или формат сочетания.", "Unknown key or invalid hotkey format.")}
    }
    mods := parts[1], base := parts[2]
    if (StrLen(mods) != (InStr(mods, "^") ? 1 : 0) + (InStr(mods, "!") ? 1 : 0) + (InStr(mods, "+") ? 1 : 0)) {
        return {key: "", problem: UiText("Модификаторы Ctrl, Alt и Shift не должны повторяться.", "Ctrl, Alt and Shift modifiers must not be repeated.")}
    }
    ctrl := InStr(mods, "^") != 0
    alt := InStr(mods, "!") != 0
    shift := InStr(mods, "+") != 0
    b := StrLower(base)
    allowed := RegExMatch(base, "i)^(?:F(?:[1-9]|1[0-9]|2[0-4])|[a-z0-9]|sc(?:0(?:0[CD]|1[AB]|27|28|29|2B|33|34|35|56))|Numpad(?:[0-9]|Add|Sub|Mult|Div|Dot|Enter|Del|Ins|Up|Down|Left|Right|Home|End|PgUp|PgDn|Clear)|XButton[12]|MButton|Wheel(?:Up|Down|Left|Right)|LButton|RButton|Space|Esc|Up|Down|Left|Right|Delete|Insert|Backspace|PgUp|PgDn|Home|End|Enter|Tab|CapsLock|ScrollLock|Pause|PrintScreen|AppsKey|Volume_(?:Up|Down|Mute)|Media_(?:Play_Pause|Stop|Prev|Next)|Browser_(?:Back|Forward|Refresh|Stop|Search|Favorites|Home))$")
    if !allowed {
        return {key: "", problem: UiText("Эта клавиша не поддерживается для макросов.", "This key is not supported for macros.")}
    }
    ; Reserve emergency controls, Windows shortcuts, application editing keys,
    ; and bare essential keys needed for normal mouse/keyboard use.
    protected := (b = "f9")
        || (ctrl && alt && (b = "r" || b = "esc" || b = "delete"))
        || (ctrl && shift && b = "esc")
        || (alt && (b = "tab" || b = "f4" || b = "esc" || b = "space"))
        || (ctrl && !alt && !shift && (b = "d" || b = "z"))
        || (!ctrl && !alt && !shift && (b = "esc" || b = "tab" || b = "enter" || b = "backspace" || b = "delete" || b = "space" || b = "capslock" || b = "scrolllock" || b = "printscreen" || b = "appskey" || b = "pause"))
        || (b = "lbutton" || b = "rbutton" || (InStr(b, "wheel") && !ctrl && !alt && !shift))
        || InStr(b, "browser_")
    if protected {
        return {key: "", problem: UiText("Комбинация зарезервирована или помешает обычному управлению Windows. Выбери другую.", "This hotkey is reserved or would interfere with normal Windows controls. Choose another.")}
    }
    canonical := (ctrl ? "^" : "") (alt ? "!" : "") (shift ? "+" : "") b
    return {key: canonical, problem: ""}
}

CanonicalMacroKey(key) {
    return ValidateMacroKey(key).key
}


BuildProfileHotkeyIndex(state) {
    ; Build only when the model changes, not when a foreground window changes.
    ValidateProfileState(state)
    paths := Map()
    byProfile := Map()
    for profile in state.profiles {
        if profile.enabled {
            byProfile[profile.id] := Map()
            if (profile.id != 1)
                paths[NormalizeProfileExe(profile.exePath)] := profile.id
        }
    }
    for macro in state.macros {
        if (macro.enabled && byProfile.Has(macro.profileId))
            byProfile[macro.profileId][CanonicalMacroKey(macro.key)] := macro.id
    }
    return {paths: paths, byProfile: byProfile, paused: state.paused}
}

ResolveProfileHotkey(index, key, exePath, blocked := false) {
    ; Never fall back to a global action when foreground identity is unknown.
    if (blocked || index.paused)
        return 0
    key := CanonicalMacroKey(key)
    path := NormalizeProfileExe(exePath)
    if (key = "" || path = "")
        return 0
    profileId := index.paths.Get(path, 0)
    if (profileId && index.byProfile[profileId].Has(key))
        return index.byProfile[profileId][key]
    return index.byProfile.Has(1) ? index.byProfile[1].Get(key, 0) : 0
}
