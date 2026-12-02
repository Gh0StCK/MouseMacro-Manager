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
            kind := StepKind(event)
            if (kind = "image_click")
                encoded := "I|" event.delay "|" event.button "|" event.timeout "|" event.variation "|" event.image
            else if (kind = "wait_image")
                encoded := "W|" event.delay "|" event.timeout "|" event.variation "|" event.image
            else if (kind = "wheel")
                encoded := "S|" event.delay "|" event.button "|" event.x "|" event.y
            else
                encoded := event.delay "|" event.button "|" event.x "|" event.y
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


