#Requires AutoHotkey v2.0
#SingleInstance Force
#Warn VarUnset, StdOut
#Include Lib\WebViewToo.ahk

; MouseMacro - multiple mouse-click macros, AutoHotkey v2 / Windows.
; Ctrl+Alt+R   Start a new recording / stop and save current recording.
; Ctrl+Alt+Esc Cancel current recording.
; Ctrl+F9      Default emergency stop during playback; all three controls are configurable.
; Each saved macro has its own configurable playback hotkey.
; Recorded: left/right/middle mouse clicks and wheel up/down + screen coordinates + timing.
; Keyboard: physical VK/SC down/up events only during explicit recording.
; Not recorded: drags, horizontal/precision wheel deltas, plain mouse moves.

CoordMode("Mouse", "Screen")
CoordMode("Pixel", "Screen")
SendMode("Event")
SetMouseDelay(-1)

global IniPath := A_ScriptDir "\MouseMacro.ini"
global InterfaceSettingsPath := A_ScriptDir "\MouseMacro.settings.ini"
global AppLanguage := "ru"
global StartMinimized := false
global ProfileNotifications := true
global AutoRecordProfile := true
global AutoUpdate := false
global LastObservedProfile := 0
global ErrorLogPath := ""
global Diagnostics := ""
global Macros := []
global NextId := 1
global ProfileStorePath := A_ScriptDir "\MouseMacro.profiles.ini"
global Profiles := NewProfileState().profiles
global NextProfileId := 2
global SelectedProfileId := 1
global EditorModalOpen := false
global RecordingWindowTarget := ""
global RecordingSourceHwnd := 0
global RecordingInput := ""
global RecordingHeldKeys := Map()
global PlaybackHeldKeys := Map()
global MacrosPaused := false
global Guard := {hook: "", keys: "", sessions: Map(), held: Map()}
global ProfileHotkeyIndex := ""
global RegisteredProfileKeys := Map()
global ServiceKeys := DefaultServiceKeys()
global RegisteredServiceKeys := Map()
global ProfileRuntimeReady := false
global ProfileMutationInProgress := false
global PendingPlaybackTarget := ""
global PendingPlaybackKeyboardKey := ""
global Draft := ""
; 0 means a new macro; a nonzero ID means record extra steps for an existing one.
global RecordingTargetId := 0
global RecordingAfterStep := 0
global SelectedId := 0
global IsRecording := false
global IsPlaying := false
global PlaybackProgress := ""
global CompactStepView := true
global StopRequested := false
global PlaybackStopCause := ""
global PendingPlaybackId := 0
global PendingPlaybackDeadline := 0
global PickerOpen := false
global LastRecordedAt := 0
global MouseGuardHook := 0
global MouseGuardCallback := 0
global MouseGuardActive := false
; Give the active application time to register the final mouse-up before restoring cursor.
global CursorRestoreDelayMs := 50

global SelectedRows := []
global WebGui := ""
global DeferredWebNotice := ""
global WebLastState := ""
global WebDataRevision := 0
global StepUndoHistory := []
global UpdateCheckRequest := ""
global UpdateCheckStartedAt := 0
global UpdateCheckInteractive := false
global AvailableUpdateVersion := ""
global LastUpdateNoticeVersion := ""
global AppUpdatePending := false
global PendingAutoUpdateVersion := ""


; Automated version-check regression test; exits before opening GUI.
if (A_Args.Length > 0 && A_Args[1] = "--test-versions") {
    samples := [
        ["0.1.0-preview.4", "0.1.0-preview.4", "latest"],
        ["0.1.0-preview.4", Chr(0xFEFF) "0.1.0-preview.4`r`n", "latest"],
        ["0.1.0-preview.5", "0.1.0-preview.4", "available"],
        ["0.1.0-preview.3", "0.1.0-preview.4", "latest"],
        ["bad-version", "0.1.0-preview.4", "error"]
    ]
    for sample in samples {
        actual := AppUpdateState(sample[1], sample[2])
        if (actual != sample[3])
            throw Error("Version check failed: " sample[1] " vs " sample[2] " => " actual)
    }
    ; The notice marker is local, independent of macros and survives restart.
    noticePath := A_Temp "\MouseMacro_update_notice_test_" ProcessExist() "_" A_TickCount ".ini"
    try {
        lockPath := noticePath ".lock"
        if UpdateInstallerRunning(lockPath)
            throw Error("Missing update lock must not block startup")
        handle := DllCall("Kernel32\CreateFileW", "Str", lockPath, "UInt", 0xC0000000, "UInt", 0,
            "Ptr", 0, "UInt", 2, "UInt", 0x80, "Ptr", 0, "Ptr")
        if handle = -1
            throw Error("Could not create update lock test")
        try {
            if !UpdateInstallerRunning(lockPath)
                throw Error("Active updater lock was not detected")
        } finally {
            DllCall("Kernel32\CloseHandle", "Ptr", handle)
        }
        try {
            if UpdateInstallerRunning(lockPath)
                throw Error("Released update lock blocked startup")
        } finally {
            try FileDelete(lockPath)
        }
        if BackgroundUpdateBlocked()
            throw Error("Idle update check is blocked")
        IsRecording := true
        if !BackgroundUpdateBlocked()
            throw Error("Background check did not defer during recording")
        IsRecording := false
        IsPlaying := true
        if !BackgroundUpdateBlocked()
            throw Error("Background check did not defer during playback")
        IsPlaying := false
        EditorModalOpen := true
        if !BackgroundUpdateBlocked()
            throw Error("Update must not interrupt an editor dialog")
        EditorModalOpen := false
        ProfileMutationInProgress := true
        if !BackgroundUpdateBlocked()
            throw Error("Update must not interrupt storage mutation")
        ProfileMutationInProgress := false
        for status in ["available", "latest", "error"] {
            for interactive in [false, true] {
                for optedIn in [false, true] {
                    for busy in [false, true] {
                        for testing in [false, true] {
                            expected := status = "available" && !interactive && optedIn && !busy && !testing
                            if ShouldAutoInstall(status, interactive, optedIn, busy, testing) != expected
                                throw Error("Invalid automatic installation decision")
                        }
                    }
                }
            }
        }
        if NextAvailableUpdate("", "available", "0.1.0-preview.9") != "0.1.0-preview.9"
            || NextAvailableUpdate("0.1.0-preview.9", "error", "") != "0.1.0-preview.9"
            || NextAvailableUpdate("0.1.0-preview.9", "latest", "0.1.0-preview.8") != ""
            throw Error("Update availability state failed")
        if !MarkUpdateNotice(noticePath, "0.1.0-preview.9") || MarkUpdateNotice(noticePath, "0.1.0-preview.9")
            throw Error("Duplicate update notices are not suppressed")
        LastUpdateNoticeVersion := ""
        if MarkUpdateNotice(noticePath, "0.1.0-preview.9") || !MarkUpdateNotice(noticePath, "0.1.0-preview.10")
            throw Error("Update notice did not survive restart or a new release")
    } finally {
        try FileDelete(noticePath)
    }
    ExitApp(0)
}


; Core data regression tests run with AHK v2 without opening Windows GUI.
if (A_Args.Length > 0 && A_Args[1] = "--test-core") {
    try {
        cases := [
            ["100|LButton|40|55", "click", 100],
            ["25|RButton|-30|122", "click", 25],
            ["15|MButton|0|0", "click", 15],
            ["S|18|WheelDown|-120|900", "wheel", 18],
            ["S|22|WheelUp|10|20", "wheel", 22],
            ["K|15|13|28|D", "key_down", 15],
            ["K|120|13|284|U", "key_up", 120],
            ["W|500|10000|5|example.png", "wait_image", 500]
        ]
        for test in cases {
            ; Historical click format has no explicit kind prefix.
            record := ParseStep(test[1])
            if !IsObject(record)
                throw Error("Could not parse event: " test[1])
            if (StepKind(record) != test[2] || record.delay != test[3])
                throw Error("Incorrect parsed event: " test[1])
        }
        for invalid in ["", "bad-data", "S|10|WheelLeft|0|0", "W|12|bad|0|x.png", "3|Invalid|2|3"] {
            if IsObject(ParseStep(invalid))
                throw Error("Unexpectedly accepted invalid event: " invalid)
        }
        ; Recording auto-routing uses all profiles, not the enabled playback index.
        routeProfiles := [{id: 1, exePath: "", enabled: true},
            {id: 2, exePath: "C:\Tools\A.exe", enabled: true},
            {id: 3, exePath: "C:\Other\A.exe", enabled: false}]
        origin := {pid: 123, path: NormalizeProfileExe("C:\Other\A.exe")}
        if RecordingProfileForContext(routeProfiles, origin, true, 1) != 3
            || RecordingProfileForContext(routeProfiles, origin, false, 2) != 2
            || RecordingProfileForContext(routeProfiles, {pid: ProcessExist(), path: origin.path}, true, 2) != 3
            || RecordingProfileForContext(routeProfiles, "", true, 2) != 2
            || RecordingProfileForContext(routeProfiles, {pid: 123, path: "c:\missing.exe"}, true, 2) != 0
            throw Error("Automatic recording profile routing regression")
        ; A new macro starts immediately; appended steps keep their interval.
        if RecordingStepDelay([], 1500, 1000, 0) != 0
            || RecordingStepDelay([{delay: 0}], 1500, 1000, 0) != 500
            || RecordingStepDelay([], 1500, 1000, 7) != 500
            || RecordingStepDelay([], 900, 1000, 7) != 0
            throw Error("Initial recording delay regression")
        ; Physical key identity: Enter and NumpadEnter share VK 0D but not SC.
        ; Common macros must remain unrestricted by foreground window changes.
        scope := {hwnd: 123, pid: 456, path: "C:\Tools\A.exe"}
        if IsObject(PlaybackScopeTarget(1, scope)) || !ProfileWindowActive(PlaybackScopeTarget(1, scope))
            throw Error("Common macro unexpectedly scoped to a window")
        if PlaybackScopeTarget(2, scope) != scope
            throw Error("Application macro lost its window constraint")
        held := Map()
        keys := [CaptureKeyboardStep(held, 13, 28, true, 0), CaptureKeyboardStep(held, 13, 284, true, 10),
            CaptureKeyboardStep(held, 13, 28, false, 20), CaptureKeyboardStep(held, 13, 284, false, 30)]
        if held.Count || keys[1].sc = keys[2].sc || KeyboardToken(13, 28) = KeyboardToken(13, 284)
            throw Error("Keyboard physical identity regression")
        for event in keys {
            restored := ParseStep(SerializeStep(event))
            if !IsObject(restored) || restored.vk != event.vk || restored.sc != event.sc || restored.type != event.type
                throw Error("Keyboard round-trip failed")
        }
        for invalid in ["K|0|0|28|D", "K|0|13|512|U", "K|0|13|28|X", "K|-1|13|28|D", "K|0|231|0|D"] {
            if IsObject(ParseStep(invalid))
                throw Error("Invalid keyboard event accepted")
        }
        layoutEvent := ParseStep("K|15|65|30|D|04090409")
        if !IsObject(layoutEvent) || KeyboardStepLayout(layoutEvent) != "04090409"
            || SerializeStep(layoutEvent) != "K|15|65|30|D|04090409"
            || KeyboardStepLayout(ParseStep("K|15|65|30|D")) != ""
            || IsObject(ParseStep("K|15|65|30|D|bad"))
            || MacroUsesLayout({}) != 0
            throw Error("Keyboard layout metadata regression")
        if IsObject(CaptureKeyboardStep(held, 13, 28, false, 0))
            throw Error("Orphan keyboard release recorded")
        keys := [CaptureKeyboardStep(held, 162, 29, true, 0), CaptureKeyboardStep(held, 67, 46, true, 20),
            CaptureKeyboardStep(held, 67, 46, false, 30), CaptureKeyboardStep(held, 162, 29, false, 10),
            CaptureKeyboardStep(held, 163, 285, true, 40), CaptureKeyboardStep(held, 164, 56, true, 20)]
        FinalizeKeyboardEvents(keys, 100, 10, true)
        if keys.Length != 4 || keys[1].vk != 162 || keys[4].type != "key_up"
            throw Error("Recording control chord leaked or earlier Ctrl+C was lost")
        keys := [CaptureKeyboardStep(Map(), 160, 42, true, 0)]
        FinalizeKeyboardEvents(keys, 100, 80)
        if keys.Length != 2 || keys[2].type != "key_up" || keys[2].delay != 80
            throw Error("Held key was not closed at recording end")
        held := Map(), sent := []
        sender := (value) => sent.Push(value)
        KeyboardPlaybackStep(ParseStep("K|0|13|28|D"), held, sender)
        KeyboardPlaybackStep(ParseStep("K|0|13|284|D"), held, sender)
        KeyboardPlaybackStep(ParseStep("K|0|13|28|U"), held, sender)
        KeyboardPlaybackStep(ParseStep("K|0|13|28|U"), held, sender)
        ReleaseKeyboardKeys(held, sender)
        if held.Count || sent.Length != 4 || !InStr(sent[2], "sc11C") || !InStr(sent[4], "sc11C up")
            throw Error("Playback physical key cleanup failed")
        original := [{delay: 250, button: "LButton", x: 2, y: 3}, {type: "wheel", delay: 20, button: "WheelUp", x: 4, y: 5}]
        merged := MergeRecordedSteps(original, [ParseStep("K|5|65|30|D")], 2)
        if merged.Length != 3 || StepKind(merged[2]) != "key_down" || merged[3].delay != 20
            throw Error("Linear recording insertion changed step order")
        if MergeRecordedSteps(original, [original[1]], 3)[3] != original[1]
            throw Error("Linear recording append failed")
        if original.Length != 2
            throw Error("Recording merge mutated original array")
        cloned := CloneMacroSteps(original)
        cloned[1].delay := 999
        cloned[2].x := 900
        if (original[1].delay != 250 || original[2].x != 4)
            throw Error("Cloned steps unexpectedly mutated source data.")
        ; Mouse buttons and their modifier combinations must be valid macro hotkeys.
        for key in ["XButton1", "XButton2", "MButton", "^XButton1", "!XButton2", "+MButton", "F6", "Numpad1"] {
            if !CheckKey(key)
                throw Error("Valid hotkey rejected: " key)
        }

        ; Language preferences must round-trip without modifying the macro INI.
        languageTestPath := A_Temp "\MouseMacro_language_test_" ProcessExist() ".ini"
        try {
            try FileDelete(languageTestPath)
            if (ReadInterfaceLanguage(languageTestPath) != "ru")
                throw Error("Missing language preference must default to Russian.")
            if ReadStartMinimized(languageTestPath)
                throw Error("Missing startup preference must default to visible")
            WriteInterfaceLanguage(languageTestPath, "en")
            IniWrite(1, languageTestPath, "Storage", "ProfilesMigrated")
            if !ReadProfileNotifications(languageTestPath)
                throw Error("Missing notification preference must default to enabled")
            IniWrite("retained", languageTestPath, "Interface", "OtherSetting")
            if !ReadAutoRecordProfile(languageTestPath)
                throw Error("Automatic recording profile must default to enabled")
            if ReadAutoUpdate(languageTestPath)
                throw Error("Automatic updates must default to disabled")
            IniWrite("invalid", languageTestPath, "Interface", "AutoUpdate")
            if ReadAutoUpdate(languageTestPath)
                throw Error("Invalid automatic update setting must default to disabled")
            WriteAppSettings(languageTestPath, 1, 0, 0, "", 1)
            if !ReadAutoUpdate(languageTestPath)
                throw Error("Enabled automatic updates did not round-trip")
            if (!ReadStartMinimized(languageTestPath) || ReadProfileNotifications(languageTestPath) || ReadAutoRecordProfile(languageTestPath)
                || ReadInterfaceLanguage(languageTestPath) != "en"
                || IniRead(languageTestPath, "Storage", "ProfilesMigrated", "0") != "1"
                || IniRead(languageTestPath, "Interface", "OtherSetting", "") != "retained")
                throw Error("Interface preferences did not round-trip or modified other settings")
            WriteAppSettings(languageTestPath, 0, 1)
            if ReadAutoUpdate(languageTestPath)
                throw Error("Disabled automatic updates did not round-trip")
            if (ReadStartMinimized(languageTestPath) || !ReadProfileNotifications(languageTestPath) || !ReadAutoRecordProfile(languageTestPath))
                throw Error("Visible startup or enabled notification preference did not round-trip")
            IniWrite("invalid", languageTestPath, "Interface", "StartMinimized")
            if ReadStartMinimized(languageTestPath)
                throw Error("Invalid startup preference must default to visible")
            WriteAppSettings(languageTestPath, 1, 0)
            if (ReadInterfaceLanguage(languageTestPath) != "en")
                throw Error("English language preference did not round-trip.")
            AppLanguage := "en"
            if (UiText("Готово", "Ready") != "Ready")
                throw Error("English native localization failed.")
            WriteAppSettings(languageTestPath, 1, 0, 1, "ru")
            if (!ReadStartMinimized(languageTestPath) || ReadProfileNotifications(languageTestPath))
                throw Error("Changing language overwrote interface preferences")
            AppLanguage := "ru"
            if (ReadInterfaceLanguage(languageTestPath) != "ru" || UiText("Готово", "Ready") != "Готово")
                throw Error("Russian language preference or native localization failed.")
            if (NormalizeInterfaceLanguage("invalid") != "ru")
                throw Error("Invalid language preference did not fall back.")
        } finally {
            AppLanguage := "ru"
            try FileDelete(languageTestPath)
        }

        ; Cached table data must be refreshed after a model edit or language change.
        NextId := 43
        Macros := [{id: 42, profileId: 1, enabled: true, name: "Макрос", key: "F8", repeat: 1, events: [{delay: 10, button: "LButton", x: 1, y: 2}]}]
        SelectedId := 42
        firstSnapshot := WebDataSnapshot()
        if (firstSnapshot.key != WebDataSnapshot().key || firstSnapshot.json != WebDataSnapshot().json)
            throw Error("Unchanged table snapshot was not reused.")
        Macros[1].events[1].delay := 25
        InvalidateWebData()
        secondSnapshot := WebDataSnapshot()
        if (firstSnapshot.key = secondSnapshot.key || firstSnapshot.json = secondSnapshot.json)
            throw Error("Edited table snapshot was not refreshed.")
        AppLanguage := "en"
        englishSnapshot := WebDataSnapshot()
        if (englishSnapshot.key = secondSnapshot.key || !InStr(englishSnapshot.json, "Left button"))
            throw Error("Language switch did not invalidate table snapshot.")
        AppLanguage := "ru"
        SelectedId := 0
        if (WebDataSnapshot().key = firstSnapshot.key || InStr(WebDataSnapshot().json, '"n":1'))
            throw Error("Changing macro selection did not refresh table snapshot.")
        ; Plain editor selection is sorted, unique and bounded by the current macro.
        Macros[1].events.Push({delay: 20, button: "RButton", x: 2, y: 3})
        SelectedId := 42
        SetSelectedRows([2, 1, 2, 0, 3])
        selected := SelectedStepRows()
        if (selected.Length != 2 || selected[1] != 1 || selected[2] != 2)
            throw Error("Invalid selection normalization.")
        selected[1] := 999
        if (SelectedStepRows()[1] != 1)
            throw Error("Selection snapshot is not independent.")
        SetSelectedRow(2)
        if (SelectedStepRows().Length != 1 || SelectedStepRows()[1] != 2)
            throw Error("Single selection failed.")
        RefreshSteps()
        if SelectedStepRows().Length
            throw Error("Refresh did not clear obsolete selection.")
        ; Exercise the real editor and INI writer with isolated temporary data.
        previousIniPath := ProfileStorePath
        testDir := A_Temp "\MouseMacro_editor_test_" ProcessExist() "_" A_TickCount
        DirCreate(testDir)
        ProfileStorePath := testDir "\test.ini"
        try {
            SelectedId := 42
            macro := GetSelected()
            macro.events := [{delay: 10, button: "LButton", x: 1, y: 2},
                {delay: 20, button: "RButton", x: 3, y: 4},
                {type: "wheel", delay: 30, button: "WheelUp", x: 5, y: 6}]
            if (RemainingRecordingSteps(0) != 10000 || RemainingRecordingSteps(42) != 9997)
                throw Error("Recording capacity calculation failed.")
            SetSelectedRows([3, 1])
            DuplicateSelectedSteps()
            if (macro.events.Length != 5 || SelectedStepRows()[1] != 4 || macro.events[5].button != "WheelUp")
                throw Error("Multi-row duplication failed.")
            WebSetDelay("55")
            if (macro.events[4].delay != 55 || macro.events[5].delay != 55 || macro.events[1].delay != 10)
                throw Error("Bulk delay editing failed.")
            SetSelectedRow(4)
            MoveStep(-1)
            if (macro.events[3].delay != 55 || SelectedStepRows()[1] != 3)
                throw Error("Move selection failed.")
            RemoveStep()
            if (macro.events.Length != 4 || macro.events[3].delay != 30)
                throw Error("Deleting a step changed the surviving step's own delay.")
            UndoStepChange()
            if (macro.events.Length != 5 || macro.events[3].delay != 55)
                throw Error("Undo after deletion failed.")
            fixtureEvents := CloneMacroSteps(macro.events)
            fixtureHistory := StepUndoHistory.Clone()
            other := {id: 41, profileId: 1, enabled: true, name: "Other", key: "F7", repeat: 1,
                events: [{delay: 123, button: "LButton", x: 1, y: 1}]}
            Macros.Push(other)
            StepUndoHistory.Push({id: 41, events: [{delay: 99, button: "LButton", x: 1, y: 1}]})
            if !CanUndoMacro(42) || !CanUndoMacro(41)
                throw Error("Scoped undo availability failed.")
            UndoStepChange()
            if (SelectedId != 42 || macro.events[3].delay != 30 || other.events[1].delay != 123 || StepUndoHistory[StepUndoHistory.Length].id != 41)
                throw Error("Undo did not change only the selected macro.")
            Macros.Pop()
            StepUndoHistory := fixtureHistory
            macro.events := fixtureEvents
            SaveAll()
            if (IniRead(ProfileStorePath, "Macro1", "StepCount", "") != "5" || !FileExist(ProfileStorePath ".bak"))
                throw Error("INI persistence or backup failed.")
            ; Historical image-click data must remain readable and writable.
            macro.events.Push(ParseStep("I|100|LButton|500|0|old.png"))
            SaveAll()
            if (IniRead(ProfileStorePath, "Macro1", "Step6", "") != "I|100|LButton|500|0|old.png")
                throw Error("Legacy image-click data was not preserved.")
            macro.events := [ParseStep("K|10|13|28|D"), ParseStep("K|80|13|28|U"),
                {delay: 25, button: "LButton", x: 1, y: 2},
                ParseStep("K|5|71|34|D"), ParseStep("K|40|71|34|U")]
            if CompactStepCount(macro.events) != 3 || !KeyboardTapAt(macro.events, 1)
                throw Error("Compact key pair count failed.")
            count := 0
            Loop macro.events.Length {
                count := CountAppendedCompactSteps(macro.events, A_Index - 1, count, A_Index)
                expected := [1, 1, 2, 3, 3][A_Index]
                if count != expected
                    throw Error("Incremental recording count differs from full prefix")
            }
            if CountAppendedCompactSteps(macro.events, 1, 1, 5) != 3
                throw Error("Incremental multi-event recording count failed")
            largeRows := [], largeEvents := []
            Loop 5000 {
                largeEvents.Push({delay: 1, button: "LButton", x: A_Index, y: 1})
                if Mod(A_Index, 2)
                    largeRows.Push(A_Index)
            }
            doubled := DuplicateStepRows(largeEvents, largeRows)
            if doubled.Length != 7500 || doubled[5000].x != 1 || doubled[7499].x != 4999 || doubled[7500].x != 5000
                throw Error("Large batch duplication order incorrect")
            doubled[5000].delay := 99
            remaining := RemainingStepRows(largeEvents, largeRows)
            if remaining.Length != 2500 || remaining[1].x != 2 || remaining[2500].x != 5000
                || remaining[1].delay != 1 || remaining[2500].delay != 1 || largeEvents[1].delay != 1 || largeEvents[2].delay != 1
                throw Error("Large batch deletion timing or source isolation failed")
            legacyRemaining := RemainingStepRows([{delay: 1}, ParseStep("I|600000|LButton|500|0|old.png")], [1])
            if legacyRemaining.Length != 1 || legacyRemaining[1].delay != 600000
                throw Error("Legacy step delay changed during deletion")
            mixed := RemainingStepRows([{delay: 0}, {delay: 50}, {delay: 75}, {delay: 100}], [2, 3])
            if mixed.Length != 2 || mixed[1].delay != 0 || mixed[2].delay != 100
                throw Error("Contiguous deletion carried removed delays")
            indices := CompactStepMap(macro.events)
            if (indices.Length != 5 || indices[1] != 1 || indices[2] != 1 || indices[3] != 2 || indices[4] != 3 || indices[5] != 3
                || CompactPlaybackCompleted(indices, 0) != 0 || CompactPlaybackCompleted(indices, 1) != 0
                || CompactPlaybackCompleted(indices, 2) != 1 || CompactPlaybackCompleted(indices, 4) != 2
                || CompactPlaybackCompleted(indices, 5) != 3 || CompactPlaybackCompleted(indices, 7) != 4)
                throw Error("Logical playback progress failed.")
            if PreferDeferredNotice({kind: "error"}, "warning") || !PreferDeferredNotice({kind: "warning"}, "error")
                || !PreferDeferredNotice({kind: "error"}, "error")
                throw Error("Deferred notification priority failed.")
            SetSelectedRows([1, 2])
            MoveStep(1, 1)
            if StepKind(macro.events[1]) != "click" || !KeyboardTapAt(macro.events, 2) || macro.events[3].delay != 80
                throw Error("Moving a key pair changed its timing or order.")
            MoveStep(1, 2)
            if !KeyboardTapAt(macro.events, 4) || macro.events[5].delay != 80
                throw Error("Moving a key pair across another pair failed.")
            WebEditKey("4", "47", "022", "key_tap", "15", "95")
            if !KeyboardTapAt(macro.events, 4) || macro.events[4].vk != 71 || macro.events[5].delay != 95
                throw Error("Atomic key pair editing failed.")
            SetSelectedRows([2, 3, 4, 5])
            WebSetDelay("55", "2,4")
            if macro.events[2].delay != 55 || macro.events[3].delay != 40 || macro.events[4].delay != 55 || macro.events[5].delay != 95
                throw Error("Compact bulk delay changed hold times.")
            ; Moving a folded run is an ordinary contiguous event-block swap.
            macro.events := [{type: "wheel", delay: 10, button: "WheelDown", x: 1, y: 1},
                {type: "wheel", delay: 20, button: "WheelDown", x: 1, y: 1},
                {type: "wheel", delay: 30, button: "WheelDown", x: 1, y: 1},
                ParseStep("K|40|13|28|D"), ParseStep("K|50|13|28|U")]
            SetSelectedRows([1, 2, 3])
            MoveStep(1, 2, 3)
            if macro.events[1].delay != 40 || macro.events[2].delay != 50 || macro.events[3].delay != 10
                || macro.events[4].delay != 20 || macro.events[5].delay != 30 || SelectedStepRows()[1] != 3
                throw Error("Moving a repeated wheel group changed order or timing.")
            MoveStep(-1, 2, 3)
            if macro.events[1].delay != 10 || macro.events[5].delay != 50 || SelectedStepRows().Length != 3
                throw Error("Moving a repeated wheel group back failed.")
            SetSelectedRows([1, 3])
            MoveStep(1, 2, 2)
            if macro.events[1].delay != 10 || macro.events[3].delay != 30
                throw Error("Noncontiguous block movement must be rejected.")
            SetSelectedRows([4, 5])
            MoveStep(-1, 3, 2)
            if !KeyboardTapAt(macro.events, 1) || macro.events[3].delay != 10
                throw Error("Moving a keyboard pair across a repeated group failed.")

        } finally {
            ProfileStorePath := previousIniPath
            try DirDelete(testDir, true)
        }
        Macros := []
        StepUndoHistory := []
        RefreshList()
        if SelectedId
            throw Error("Empty macro list retained an invalid selection.")

        RunProfileFoundationTests()
        TestChatGuard()
        RunNestedMacroTests()
        RunServiceHotkeyTests()

        ; The configured stop shortcut must cancel a pending mouse-hotkey launch.
        PendingPlaybackId := 42
        PendingPlaybackDeadline := A_TickCount + 5000
        StopPlayback()
        if (PendingPlaybackId != 0 || PendingPlaybackDeadline != 0)
            throw Error("Stop control failed to cancel queued mouse-hotkey playback.")
    } catch as err {
        FileAppend(err.Message "`n" err.Stack, A_Temp "\MouseMacro_core_test_error.log", "UTF-8")
        ExitApp(1)
    }
    ExitApp(0)
}

; Native window and icon smoke test; no user storage or WebView startup.
if (A_Args.Length > 0 && A_Args[1] = "--test-tray") {
    testIcon := A_Temp "\MouseMacro-test-" ProcessExist() ".ico"
    try {
        WebGui := Gui("+Resize", "MouseMacro")
        WebGui.OnEvent("Close", OnWindowClose)
        OnMessage(0x0112, OnWindowSystemCommand)
        SetupTray()
        if (A_IconTip != "MouseMacro" || A_TrayMenu.ClickCount != 2)
            throw Error("Tray identity or double-click behavior is incorrect")
        AvailableUpdateVersion := "0.1.0-preview.99"
        SetupTray()
        if !InStr(A_IconTip, AvailableUpdateVersion) || A_TrayMenu.ClickCount != 2
            throw Error("Available release is not visible in the tray")
        AvailableUpdateVersion := ""
        SetupTray()
        if A_IconTip != "MouseMacro"
            throw Error("Tray update indicator did not clear")
        InstallAppIcon(WebGui, testIcon)
        ErrorLogPath := testIcon ".log"
        if FileExist(ErrorLogPath)
            FileDelete(ErrorLogPath)
        WebReport("normal status", "info")
        WebReport("normal warning", "warning")
        if FileExist(ErrorLogPath)
            throw Error("Non-error reports must not create an error log")
        LogAppError("test_event", "first")
        LogAppError("test_event", "second", Error("sample exception"))
        errorLog := FileRead(ErrorLogPath, "UTF-8")
        if !InStr(errorLog, "test_event | first") || !InStr(errorLog, "sample exception")
            throw Error("Error log did not append")
        FileAppend(Format("{:262144}", ""), ErrorLogPath, "UTF-8")
        LogAppError("test_event", "after rotation")
        if !FileExist(ErrorLogPath ".1.log") || !InStr(FileRead(ErrorLogPath, "UTF-8"), "after rotation")
            throw Error("Error log rotation failed")
        ErrorLogPath := ""
        diagnosticPath := testIcon ".diag.log"
        StartDiagnostics(diagnosticPath, false)
        processInfo := DiagnosticReadProcess(ProcessExist())
        if !IsObject(processInfo) || processInfo.working <= 0 || processInfo.private <= 0
            throw Error("Native process metrics missing")
        DiagnosticProfile(2)
        DiagnosticProfile(2)
        DiagnosticProfile(0)
        DiagnosticEvent("test_event", "sample")
        StopDiagnostics()
        diagnosticText := FileRead(diagnosticPath, "UTF-8")
        if !InStr(diagnosticText, "engine_ok=1") || !InStr(diagnosticText, "test_event | sample")
            || !InStr(diagnosticText, "session_end") || InStr(diagnosticText, "sample_error")
            throw Error("Diagnostic snapshot or flush failed")
        if (StrSplit(diagnosticText, " | profile | id=2").Length != 2)
            throw Error("Diagnostic profile deduplication failed")
        if WebJsonQuote("plain") != '"plain"' || WebJsonQuote(Chr(1)) != '"\u0001"'
            throw Error("JSON escaping regression")
        ; The floating recording hint must use screen coordinates in the lower work area.
        hintHwnd := ShowRecordingHint("Recording test")
        try {
            MonitorGetWorkArea(MonitorGetPrimary(), &left, &top, &right, &bottom)
            WinGetPos(&hintX, &hintY, &hintW, &hintH, "ahk_id " hintHwnd)
            if hintX < left || hintY < top + (bottom - top) / 2 || hintX + hintW > right || hintY + hintH > bottom
                throw Error("Recording hint is outside the lower monitor work area")
        } finally ToolTip()
        ; Verify that native keyboard capture can be armed/disarmed without retaining text.
        if !StartKeyboardRecording() || !IsObject(RecordingInput) || !RecordingInput.InProgress
            throw Error("Keyboard InputHook could not start")
        StopKeyboardRecording()
        if IsObject(RecordingInput)
            throw Error("Keyboard InputHook was not disarmed")
        testPng := testIcon ".png", testExePng := testIcon ".exe.png", testLink := testIcon ".lnk"
        ExportNoticeIcon(testIcon, testPng, true)
        ExportNoticeIcon(A_AhkPath, testExePng)
        for png in [testPng, testExePng] {
            raw := FileRead(png, "RAW")
            if (raw.Size < 24 || NumGet(raw, 0, "UInt") != 0x474E5089
                || NumGet(raw, 16, "UInt") != 0x60000000 || NumGet(raw, 20, "UInt") != 0x60000000)
                throw Error("Notification icon PNG is invalid or not 96x96")
        }
        SaveNoticeShortcut(testLink, "Gh0StCK.MouseMacro.Test", testIcon)
        if !FileExist(testLink)
            throw Error("Notification shortcut could not be saved")
        xml := BuildProfileToastXml("App & <test>", "Profile activated", testPng)
        if !InStr(xml, "App &amp; &lt;test&gt;") || !InStr(xml, 'silent="true"')
            throw Error("Notification XML escaped text or silent audio missing")
        WithNoticeRuntime(TestProfileToastXml, xml)
        if (!NoticeMaySubmit(-2147023728, 0) || !NoticeMaySubmit(0, 0)
            || NoticeMaySubmit(0, 1) || NoticeMaySubmit(0, 2)
            || NoticeMaySubmit(0, 3) || NoticeMaySubmit(0, 4) || NoticeMaySubmit(0, 5))
            throw Error("Notification setting lookup failure or explicit denial handling is incorrect")
        hwnd := WebGui.Hwnd
        if !DllCall("User32\SendMessageW", "Ptr", hwnd, "UInt", 0x7F, "UPtr", 0, "Ptr", 0, "Ptr")
            || !DllCall("User32\SendMessageW", "Ptr", hwnd, "UInt", 0x7F, "UPtr", 1, "Ptr", 0, "Ptr")
            throw Error("Window icon not installed")
        ShowInitialWindow(WebGui, true)
        if WebWindowVisible()
            throw Error("Minimized startup displayed the window")
        WebLastState := "test-hidden-state"
        PublishWebState()
        if (WebLastState != "test-hidden-state")
            throw Error("Hidden editor state must not be published")
        ShowWindow()
        if !WebWindowVisible() || WebLastState != ""
            throw Error("Minimized startup could not restore or invalidate editor state")
        HideToTray()
        ShowInitialWindow(WebGui, false)
        if !DllCall("User32\IsWindowVisible", "Ptr", hwnd)
            throw Error("Normal startup did not display the window")
        ; Exercise the same native system command as the minimize button.
        DllCall("User32\PostMessageW", "Ptr", hwnd, "UInt", 0x0112, "UPtr", 0xF020, "Ptr", 0)
        Sleep(150)
        if DllCall("User32\IsWindowVisible", "Ptr", hwnd)
            throw Error("Minimize did not hide the window")
        ShowWindow()
        if !DllCall("User32\IsWindowVisible", "Ptr", hwnd)
            throw Error("Tray restore did not show the original window")
        EditorModalOpen := true
        if (OnWindowSystemCommand(0xF020, 0, 0x0112, hwnd) != 0
            || !DllCall("User32\IsWindowVisible", "Ptr", hwnd))
            throw Error("Minimize hid an active dialog")
        EditorModalOpen := false
        HideToTray()
        if DllCall("User32\IsWindowVisible", "Ptr", hwnd)
            throw Error("Recording hide failed")
        ShowWindow()
        DllCall("User32\ShowWindow", "Ptr", hwnd, "Int", 6)
        ShowWindow()
        if DllCall("User32\IsIconic", "Ptr", hwnd)
            throw Error("Tray restore left the window minimized")
        if EnvGet("GITHUB_ACTIONS") = "true"
            TestPickerMouseScope()
        AppLanguage := "en"
        SetupTray()
        if (A_TrayMenu.Default != "Open MouseMacro" || A_IconTip != "MouseMacro")
            throw Error("English tray identity is incorrect")
    } catch as err {
        FileAppend(err.Message "`n" err.Extra "`n" err.Stack "`n" err.File ":" err.Line, "*", "UTF-8")
        ExitApp(1)
    } finally {
        if IsObject(WebGui)
            WebGui.Destroy()
        try FileDelete(testIcon)
        try FileDelete(testIcon ".png")
        try FileDelete(testIcon ".exe.png")
        try FileDelete(testIcon ".lnk")
        try FileDelete(testIcon ".log")
        try FileDelete(testIcon ".log.1.log")
        try FileDelete(testIcon ".diag.log")
        try FileDelete(testIcon ".diag.log.1.log")
    }
    ; The actual close callback must terminate this process, not hide it.
    OnWindowClose()
    FileAppend("Close callback returned instead of exiting", "*", "UTF-8")
    ExitApp(1)
}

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
    version := "0.1.0-preview.34", pin := "6ebfaa7c7913910a1d435aadddafae0fa756e5c51ba14dd5391900e348509dc1"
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
    hashes := Map("Start_MouseMacro.ahk", "bb403564399bbb1730f0bb64e365328fd7df424ba80460013c6922d914952ef2",
        "web\index.html", "d8ac33bb8e53525e5aa973519bce65540c7588c9d33cb1e5825c2b9caf4f8512",
        "README.txt", "1677e5a181c1d3ab114e379096fb7ceaf8c66f39482a42c2d3309ee46e9bd87d",
        "TEST_REPORT.txt", "eea19ffd3984ae06420e8ba61cff7279040b20c1282562d7cb42307f10a90355",
        "Update_MouseMacro.cmd", "9932dd426af6c13ff6c74855aef7c8dd0c1631c82af9e8817018af82b7c6cc22",
        "Update_MouseMacro.ps1", "e2232a1def6e1d444053386799e0d80b76e302cbc32bf7c35aa80a177000c5d4",
        "VERSION.txt", "64833f497680d73f38f48cd8362b6a8a5eb3b5e6868a1aa0d72c805dd68a912a",
        "src\LegacyGui.ahk", "c1c986accc691e25e731f8b4e7b277534b73c96314e8dcb6a2b8a8bf763b117c",
        "src\Recording.ahk", "2c0a151600789e8cfb7161b315649b2a2834da7f12e830d2c52dab046f3c2e33",
        "src\MacroEditor.ahk", "57aad72696ac40f7e91611e427fdc46c52b7e4c393df3f1b4984c4db0aa71754",
        "src\Playback.ahk", "e2f9407a408d8a32fa18db1d6dc1203b0efe8cc0733c7ef0a41400f415828fa9",
        "src\Storage.ahk", "9b7b71772d54c7e99f663d7399d69700e1d109a232b467208e7b814881bdc5d4",
        "src\WebViewHost.ahk", "b63ac5ac7313da00ed472c47425c51aa4370233c46950648a5372adedec70bf9",
        "src\WebActions.ahk", "a1409c98886ffacfbc5871200e1ab2e496e4007b53e0b73d06c3ffeff6fed631",
        "web\styles.css", "81c11f005e417bb1c72d2c9355e57888cdebba4bbfa3e6b98d180e4380535d7b",
        "web\app.js", "438e9840e00c33667079fa2d8ab1b2701cba62d3919165142bbdca2dc921cc03",
        "src\Profiles.ahk", "04ae497a2ac4bf88274ee9454e851d88788789e96339d6ddc6ddd5b145e8bc14",
        "src\Hotkeys.ahk", "12a8c9288cd21cd05a9ad89d0927b21bbf27f62912e42edf7c366a2b84e7bb00")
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

ErrorLogPath := A_ScriptDir "\MouseMacro.errors.log"
; Remove only the obsolete temporary diagnostic file from older test builds.
try FileDelete(A_ScriptDir "\MouseMacro.notifications.log")
OnError(LogUnhandledAppError)
OnExit(ReleaseMouseGuard)
OnExit((*) => (ReleasePlaybackKeys(), 0))
OnExit(StopKeyboardRecording)
OnExit(StopPickerDiagnostics)
AppLanguage := ReadInterfaceLanguage(InterfaceSettingsPath)
StartMinimized := ReadStartMinimized(InterfaceSettingsPath)
ProfileNotifications := ReadProfileNotifications(InterfaceSettingsPath)
AutoRecordProfile := ReadAutoRecordProfile(InterfaceSettingsPath)
AutoUpdate := ReadAutoUpdate(InterfaceSettingsPath)
if UpdateInstallerRunning(A_ScriptDir "\.mousemacro-update.lock") {
    MsgBox(UiText("Выполняется обновление MouseMacro. Дождись его завершения.", "MouseMacro is being updated. Wait for it to finish."), "MouseMacro", "Iconi")
    ExitApp()
}
try InitServiceHotkeys()
catch as err {
    LogAppError("controls.register", "Could not register control hotkeys", err)
    MsgBox(UiText("Не удалось зарегистрировать служебные сочетания. Макросы не активированы.", "Could not register control hotkeys. Macros were not activated.") "`n`n" err.Message, "MouseMacro", "Icon!")
    ExitApp(1)
}
try LoadAll()
catch as err {
    LogAppError("storage.load", "Could not open profile store", err)
    MsgBox(UiText("Не удалось открыть хранилище профилей. Макросы не активированы. Исходные данные не изменялись. Проверь MouseMacro.profiles.ini и резервную копию.`n`n", "Could not open profile storage. Macros were not activated. Original data was not modified. Check MouseMacro.profiles.ini and its backup.`n`n") err.Message, "MouseMacro", "Icon!")
    ExitApp(1)
}
RefreshList()
SetupTray()
InitWebInterface()
; An updater-initiated restart is part of the same startup. Never retry
; automatically after a failed installation, or check twice on success.
if (A_Args.Length && A_Args[1] = "--auto-update-failed") {
    LogAppError("update", "Automatic installation did not complete; see updater log.")
    try TrayTip(UiText("Автообновление не установлено. Можно повторить вручную.", "Automatic update failed. You can retry manually."), "MouseMacro", 0x34)
} else if !(A_Args.Length && A_Args[1] = "--after-auto-update")
    ScheduleBackgroundUpdate(5000)
 ; Public release: temporary runtime measurements remain disabled.

#HotIf IsRecording && !PickerOpen
~*LButton::RecordClick("LButton")
~*RButton::RecordClick("RButton")
~*MButton::RecordClick("MButton")
~*WheelUp::RecordClick("WheelUp")
~*WheelDown::RecordClick("WheelDown")
#HotIf

; Decide before dispatch: returning from a non-tilde hotkey cannot restore the click.
#HotIf PickerMouseCaptureActive()
*XButton1::OnWebSideButton("XButton1")
*XButton2::OnWebSideButton("XButton2")
*MButton::OnWebSideButton("MButton")
#HotIf

; Outside the picker, assigned profile hotkeys also work in the manager.
; WebView suppresses browser navigation without swallowing macro triggers.

; Some mouse utilities generate browser-navigation keys rather than XButtons.
#HotIf WebWindowIsActive()
*Browser_Back::Return
*Browser_Forward::Return
#HotIf


; Implementation modules; leave this entry point and hotkeys stable.
#Include src\LegacyGui.ahk
#Include src\Recording.ahk
#Include src\MacroEditor.ahk
#Include src\Playback.ahk
#Include src\Storage.ahk
#Include src\WebViewHost.ahk
#Include src\WebActions.ahk
#Include src\Profiles.ahk
#Include src\Hotkeys.ahk


; Only on the disposable Windows runner. No clicks or profile edits.
TestPickerMouseScope() {
    global WebGui, EditorModalOpen, PickerOpen, MacrosPaused
    global MouseGuardHook, MouseGuardCallback, MouseGuardActive
    other := Gui("+ToolWindow", "MouseMacro focus test")
    MouseGetPos(&originalX, &originalY)
    oldPause := MacrosPaused
    try {
        ShowWindow()
        WinGetPos(&x, &y, &w, &h, "ahk_id " WebGui.Hwnd)
        MouseMove(x + w // 2, y + h // 2, 0)
        Sleep(50)
        for paused in [false, true] {
            MacrosPaused := paused
            EditorModalOpen := true
            PickerOpen := true
            if !PickerMouseCaptureActive()
                throw Error("Active picker did not capture inside the editor")
            other.Show("x0 y0 w120 h80")
            if !WinWaitActive("ahk_id " other.Hwnd, , 2) || PickerMouseCaptureActive()
                throw Error("Picker captured after focus moved to another window")
            other.Hide()
            ShowWindow()
            ResetPickerCapture()
            if PickerMouseCaptureActive()
                throw Error("Canceled picker still captures")
            PickerOpen := true
            HideToTray()
            ShowWindow()
            if PickerOpen || EditorModalOpen || PickerMouseCaptureActive()
                throw Error("Hidden picker rearmed after tray restore")
        }
        TestGuardEvents()
        Loop 3 {
            try {
                StartMouseGuard()
                firstHook := MouseGuardHook
                StartMouseGuard()
                if !MouseGuardActive || !firstHook || firstHook != MouseGuardHook
                    throw Error("Duplicate mouse guard")
            } finally {
                ReleaseMouseGuard()
            }
            ReleaseMouseGuard()
            if MouseGuardActive || MouseGuardCallback || MouseGuardHook
                throw Error("Mouse guard failed to detach")
        }
    } finally {
        ReleaseMouseGuard()
        ResetPickerCapture()
        EditorModalOpen := false
        MacrosPaused := oldPause
        other.Destroy()
        MouseMove(originalX, originalY, 0)
    }
}

; Phase-one profile regression suite, isolated from the real user INI and input hooks.
RunServiceHotkeyTests() {
    global ServiceKeys, RegisteredServiceKeys, ProfileRuntimeReady, IsRecording, IsPlaying, EditorModalOpen
    global PendingPlaybackId, PendingPlaybackDeadline, PickerOpen, AppUpdatePending, ProfileMutationInProgress
    previous := ServiceKeys
    flags := [ProfileRuntimeReady, IsRecording, IsPlaying, EditorModalOpen, PickerOpen, AppUpdatePending, ProfileMutationInProgress]
    path := A_Temp "\MouseMacro-controls-" ProcessExist() ".ini"
    defaults := DefaultServiceKeys()
    custom := ValidateServiceKeys("+^F10", "!^G", "^F8")
    try {
        if !ServiceKeysEqual(ReadServiceKeys(path), defaults) || CanonicalServiceKey("F9") != ""
            || CanonicalServiceKey("#F9") != "" || CanonicalServiceKey("!F4") != ""
            throw Error("Control defaults or reserved keyboard combinations are incorrect")
        duplicateAccepted := false
        try {
            ValidateServiceKeys("^F9", "^f9", "^F8")
            duplicateAccepted := true
        }
        if duplicateAccepted
            throw Error("Duplicate control shortcuts accepted")
        IniWrite("retained", path, "Interface", "OtherSetting")
        WriteAppSettings(path, 0, 1, 1, "ru", 0, custom)
        if !ServiceKeysEqual(ReadServiceKeys(path), custom) || IniRead(path, "Interface", "OtherSetting") != "retained"
            throw Error("Control shortcut settings round-trip failed")
        WriteAppSettings(path, 1, 0)
        if !ServiceKeysEqual(ReadServiceKeys(path), custom)
            throw Error("Unrelated preference change erased control shortcuts")
        IniWrite("^F8", path, "Interface", "ControlRecord")
        if !ServiceKeysEqual(ReadServiceKeys(path), defaults)
            throw Error("Invalid saved control shortcuts must fall back to defaults")

        PrepareServiceHotkeys(defaults)
        if RegisteredServiceKeys.Count != 3
            throw Error("Default control registration failed")
        PrepareServiceHotkeys(custom)
        ServiceKeys := custom
        PruneServiceHotkeys(custom)
        if (RegisteredServiceKeys.Count != 3 || !RegisteredServiceKeys.Has("*^f8") || RegisteredServiceKeys.Has("*^f9")
            || ServiceKeyText("record") != "Ctrl+Shift+F10")
            throw Error("Changing control shortcut registration failed")
        ProfileRuntimeReady := true
        IsRecording := false, IsPlaying := false, EditorModalOpen := false, PickerOpen := false
        AppUpdatePending := false, ProfileMutationInProgress := false
        if !ServiceHotkeyAllowed("^+f10") || ServiceHotkeyAllowed("*^f8") || ServiceHotkeyAllowed("^!g")
            throw Error("Idle control gating failed")
        EditorModalOpen := true
        if ServiceHotkeyAllowed("^+f10")
            throw Error("Settings capture must not start a recording")
        EditorModalOpen := false
        IsRecording := true
        if !ServiceHotkeyAllowed("^!g") || !ServiceHotkeyAllowed("^+f10") || ServiceHotkeyAllowed("*^f8")
            throw Error("Recording control gating failed")
        if !IsRecordingControlKey(0x79, true, false, true) || !IsRecordingControlKey(0x47, true, true, false)
            || IsRecordingControlKey(0x78, false, false, false) || IsRecordingControlKey(0x52, true, true, false)
            || IsRecordingControlKey(0x79, true, true, true) || !IsRecordingControlModifier(0x10) || IsRecordingControlModifier(0x12)
            throw Error("Recording filter did not follow the custom control keys")
        if IsRecordingControlKey(0x41) || IsRecordingControlKey(0x79, true, false, true, true)
            throw Error("Ordinary or Win-modified keys were incorrectly filtered")
        ; A settings change must invalidate the cached VKs and masks, even
        ; when both actions share one terminal key with different modifiers.
        ServiceKeys := ValidateServiceKeys("^F10", "!F10", "^F8")
        if !IsRecordingControlKey(0x79, true, false, false) || !IsRecordingControlKey(0x79, false, true, false)
            || IsRecordingControlKey(0x79, true, false, true) || IsRecordingControlKey(0x47, true, true, false)
            throw Error("Cached recording filter failed to follow changed modifiers")
        ServiceKeys := custom
        if !IsRecordingControlKey(0x79, true, false, true)
            throw Error("Restoring a previous control configuration failed")
        IsRecording := false
        IsPlaying := true
        if !ServiceHotkeyAllowed("*^f8") || ServiceHotkeyAllowed("^+f10") || ServiceHotkeyAllowed("^!g")
            throw Error("Playback control gating failed")
        IsPlaying := false
        PendingPlaybackId := 42, PendingPlaybackDeadline := A_TickCount + 5000
        if !ServiceHotkeyAllowed("*^f8")
            throw Error("Stop control unavailable during pending playback")
        RunServiceHotkey("*^f8")
        if PendingPlaybackId || PendingPlaybackDeadline
            throw Error("Custom stop did not cancel pending playback")
        RunControlInputSmokeTest()
    } finally {
        ProfileRuntimeReady := flags[1], IsRecording := flags[2], IsPlaying := flags[3], EditorModalOpen := flags[4]
        PickerOpen := flags[5], AppUpdatePending := flags[6], ProfileMutationInProgress := flags[7]
        ServiceKeys := previous
        PrepareServiceHotkeys(previous)
        PruneServiceHotkeys(previous)
        try FileDelete(path)
    }
}

; Exercise the actual registered stop hook on the Windows test desktop.
; Only a dedicated, empty test window and a fake queued playback are used:
; no real macro or recording is launched, and no user data is accessed.
RunControlInputSmokeTest() {
    global PendingPlaybackId, PendingPlaybackDeadline, IsPlaying, StopRequested, PlaybackStopCause
    testWindow := Gui("+ToolWindow", "MouseMacro control input test")
    try {
        testWindow.Show("w240 h80")
        WinActivate("ahk_id " testWindow.Hwnd)
        if !WinWaitActive("ahk_id " testWindow.Hwnd, , 2)
            throw Error("Could not activate isolated control test window")
        PendingPlaybackId := 42, PendingPlaybackDeadline := A_TickCount + 5000
        SendLevel(0)
        SendEvent("^{F8}")
        Sleep(80)
        if PendingPlaybackId != 42
            throw Error("Default-level macro input triggered the emergency stop")
        SendLevel(2)
        SendEvent("^+{F8}") ; Extra held Shift must not prevent the stop.
        deadline := A_TickCount + 1000
        while PendingPlaybackId && A_TickCount < deadline
            Sleep(10)
        if PendingPlaybackId || PendingPlaybackDeadline
            throw Error("Registered emergency stop did not cancel queued playback")
        IsPlaying := true, StopRequested := false, PlaybackStopCause := ""
        SendEvent("^{F8}")
        deadline := A_TickCount + 1000
        while !StopRequested && A_TickCount < deadline
            Sleep(10)
        if !StopRequested || PlaybackStopCause != "manual_stop"
            throw Error("Registered emergency stop did not interrupt playback")
    } finally {
        SendLevel(0)
        IsPlaying := false, StopRequested := false, PlaybackStopCause := ""
        CancelPendingPlayback()
        testWindow.Destroy()
    }
}

RunProfileFoundationTests() {
    global RegisteredProfileKeys, AppLanguage, ServiceKeys
    previousLanguage := AppLanguage
    try {
        AppLanguage := "ru"
        if MacroBatchResultText("disable", 1) != "Макрос отключён."
            || MacroBatchResultText("enable", 2) != "Включено макросов: 2"
            || MacroBatchResultText("delete", 1) != "Макрос удалён."
            throw Error("Russian macro result labels incorrect")
        AppLanguage := "en"
        if MacroBatchResultText("enable", 1) != "Macro enabled."
            || MacroBatchResultText("disable", 3) != "Macros disabled: 3"
            || MacroBatchResultText("delete", 2) != "Macros deleted: 2"
            throw Error("English macro result labels incorrect")
    } finally {
        AppLanguage := previousLanguage
    }
    state := NewProfileState()
    state := ProfileAdd(state, "App A", "C:\Tools\A.exe").state
    state := ProfileAdd(state, "App B", "C:\Tools\B.exe").state
    events := [{delay: 25, button: "LButton", x: 10, y: 20},
        {type: "wheel", delay: 50, button: "WheelUp", x: -10, y: 30},
        {type: "wait_image", delay: 5, timeout: 1000, variation: 0, image: "MouseMacro_Images\sample.png"},
        ParseStep("I|100|LButton|500|0|old.png")]
    for index, profile in state.profiles
        state.macros.Push({id: index, profileId: profile.id, enabled: true, name: "Macro " index,
            key: "^!F6", repeat: 2, events: CloneMacroSteps(events)})
    state.nextMacroId := 4
    if (CanonicalMacroKey("!^F6") != "^!f6" || CanonicalMacroKey("F9") != "f9" || ValidateMacroKey("^F9").key != ""
        || CanonicalMacroKey("^^F6") != "" || CanonicalMacroKey("~F6") != "")
        throw Error("Hotkey normalization or reserved key protection failed")
    index := BuildProfileHotkeyIndex(state)
    before := ServiceKeys
    try {
        ServiceKeys := ValidateServiceKeys("^!r", "^!esc", "^!f6")
        ValidateProfileState(state)
        if (state.macros[1].key != "^!F6" || ValidateMacroKey("^!F6").key != ""
            || ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe") != 0)
            throw Error("Service shortcut did not shadow the existing hotkey")
    } finally {
        ServiceKeys := before
    }
    if ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe") != 1
        throw Error("Changing the service shortcut must restore the macro hotkey")
    try {
        PrepareProfileHotkeys(index)
        if (RegisteredProfileKeys.Count != 1)
            throw Error("One OS hotkey variant must cover all three profiles")
    } finally {
        PruneProfileHotkeys("")
    }
    if RegisteredProfileKeys.Count
        throw Error("Hotkey variant cleanup failed")
    ; Editor selection must never constrain foreground dispatch.
    for editorId in [1, 2, 3] {
        state.selectedProfileId := editorId
        index := BuildProfileHotkeyIndex(state)
        if (ResolveProfileHotkey(index, "!^f6", "C:\TOOLS\A.EXE") != 1
            || ResolveProfileHotkey(index, "^!F6", "C:\Tools\B.exe") != 1
            || ResolveProfileHotkey(index, "^!F6", "C:\Tools\Other.exe") != 1
            || ResolveProfileHotkey(index, "F8", "C:\Tools\A.exe") != 0
            || ResolveProfileHotkey(index, "^!F6", "") != 0
            || ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe", true) != 0)
            throw Error("Common precedence or unknown context failed")
        if (ResolveForegroundProfile(index, "c:\tools\a.exe") != 2
            || ResolveForegroundProfile(index, "c:\tools\b.exe") != 3
            || ResolveForegroundProfile(index, "c:\tools\other.exe") != 1
            || ResolveForegroundProfile(index, "") != 0)
            throw Error("Foreground indicator follows editor instead of EXE")
    }
    state.macros[1].enabled := false
    for editorId in [1, 2, 3] {
        state.selectedProfileId := editorId
        index := BuildProfileHotkeyIndex(state)
        if (ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe") != 2
            || ResolveProfileHotkey(index, "^!F6", "C:\Tools\B.exe") != 3
            || ResolveProfileHotkey(index, "^!F6", "C:\Elsewhere\A.exe") != 0)
            throw Error("Automatic foreground selection or full-path match failed")
    }
    state.macros[1].enabled := true
    state.profiles[2].includeCommon := false
    index := BuildProfileHotkeyIndex(state)
    if (ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe") != 2
        || ResolveProfileHotkey(index, "^!F6", "C:\Tools\B.exe") != 1
        || ResolveProfileHotkey(index, "^!F6", "C:\Tools\Other.exe") != 1)
        throw Error("Independent per-app Common preference failed")
    state.macros[2].enabled := false
    if ResolveProfileHotkey(BuildProfileHotkeyIndex(state), "^!F6", "C:\Tools\A.exe")
        throw Error("Disabled macro dispatched")
    state.macros[2].enabled := true
    state.profiles[2].enabled := false
    index := BuildProfileHotkeyIndex(state)
    if (ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe") != 1
        || ResolveForegroundProfile(index, "c:\tools\a.exe") != 1)
        throw Error("Disabled profile must fall back to Common")
    state.profiles[2].enabled := true
    state.profiles[1].enabled := false
    index := BuildProfileHotkeyIndex(state)
    if (ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe") != 2
        || ResolveProfileHotkey(index, "^!F6", "C:\Tools\B.exe") != 3
        || ResolveProfileHotkey(index, "^!F6", "C:\Tools\Other.exe") != 0)
        throw Error("Disabled Common profile dispatched or blocked app macros")
    state.profiles[1].enabled := true
    state.selectedProfileId := 2
    state.paused := true
    index := BuildProfileHotkeyIndex(state)
    if (ResolveProfileHotkey(index, "^!F6", "C:\Tools\A.exe")
        || ResolveProfileHotkey(index, "^!F6", "C:\Tools\B.exe")
        || ResolveForegroundProfile(index, "c:\tools\a.exe"))
        throw Error("Global pause failed")
    state.paused := false
    ; Alt+Tab through Common, unknown or unmatched apps must not repeat
    ; a notice. A different application profile still produces a new notice.
    observed := 0, announcements := []
    for current in [0, 1, -1, 2, 2, 0, 2, 1, 2, -1, 2, 3, 0, 3, 1, 3, -1, 3, 2, 1, 2] {
        next := NextObservedProfile(observed, current)
        if (next != observed && next > 1)
            announcements.Push(next)
        observed := next
    }
    if (announcements.Length != 3 || announcements[1] != 2 || announcements[2] != 3
        || announcements[3] != 2)
        throw Error("Profile notification Alt+Tab deduplication failed")
    state.profiles[1].enabled := false
    if ResolveForegroundProfile(BuildProfileHotkeyIndex(state), "c:\tools\other.exe", -1) != -1
        throw Error("Unmatched context must not enable Common")
    state.profiles[1].enabled := true
    rejected := false
    try ProfileAdd(state, "Duplicate", "c:/tools/./a.exe")
    catch ValueError
        rejected := true
    if !rejected
        throw Error("Duplicate executable accepted")
    rejected := false
    try ProfileTransferBatch(state, [{id: 1, key: "!^f6"}], 2)
    catch ValueError
        rejected := true
    if (!rejected || state.macros.Length != 3)
        throw Error("Conflict must not mutate source state")
    copy := ProfileTransferBatch(state, [{id: 1, key: "F7"}], 2)
    copied := ProfileFindMacro(copy.state, copy.ids[1])
    copied.events[1].delay := 999
    if (copy.ids[1] != 4 || copied.profileId != 2 || state.macros[1].events[1].delay != 25
        || state.macros.Length != 3 || copied.events.Length != 4)
        throw Error("Independent macro copy failed")
    moved := ProfileTransferBatch(copy.state, [{id: 4, key: "F7"}], 3, true)
    if (moved.ids[1] != 4 || ProfileFindMacro(moved.state, 4).profileId != 3
        || ProfileFindMacro(copy.state, 4).profileId != 2)
        throw Error("Move did not retain ID or preserve original model")

    rejected := false
    try ProfileTransferBatch(state, [{id: 1, key: "F7"}, {id: 2, key: "F7"}], 3)
    catch ValueError
        rejected := true
    if (!rejected || state.macros.Length != 3 || state.nextMacroId != 4)
        throw Error("Batch conflict changed original state")
    batch := ProfileTransferBatch(state, [{id: 1, key: "F7"}, {id: 2, key: "F8"}], 3)
    if (batch.ids.Length != 2 || batch.ids[1] != 4 || batch.ids[2] != 5
        || batch.state.macros.Length != 5 || state.macros.Length != 3)
        throw Error("Batch copy IDs or count invalid")
    batch.state.macros[4].events[1].delay := 999
    if (state.macros[1].events[1].delay != 25)
        throw Error("Batch copy shared mutable events")
    batchMove := ProfileTransferBatch(state, [{id: 1, key: "F7"}, {id: 2, key: "F8"}], 3, true)
    if (batchMove.state.macros.Length != 3 || batchMove.ids[1] != 1 || batchMove.ids[2] != 2
        || batchMove.state.macros[1].profileId != 3 || state.macros[1].profileId != 1)
        throw Error("Batch move ownership invalid")
    same := ProfileTransferBatch(state, [{id: 1, key: "F7"}], 1)
    if (same.ids[1] != 4 || same.state.macros[4].profileId != 1
        || same.state.macros[4].name = state.macros[1].name || state.macros.Length != 3)
        throw Error("Copy within same profile failed")
    rejected := false
    try ProfileTransferBatch(state, [{id: 1, key: "F7"}], 1, true)
    catch ValueError
        rejected := true
    if !rejected
        throw Error("Move to existing owner accepted")
    mixed := ProfileTransferBatch(state, [{id: 1, key: "F7"}, {id: 2, key: "F8"}], 1)
    if (mixed.state.macros.Length != 5 || mixed.state.macros[4].profileId != 1
        || mixed.state.macros[5].profileId != 1 || mixed.state.macros[5].name != state.macros[2].name)
        throw Error("Mixed source copy failed")
    rejected := false
    try ProfileTransferBatch(state, [{id: 1, key: "F7"}, {id: 1, key: "F8"}], 3)
    catch ValueError
        rejected := true
    if !rejected
        throw Error("Duplicate batch ID accepted")

    dir := A_Temp "\MouseMacro_profile_test_" ProcessExist() "_" A_TickCount
    DirCreate(dir)
    try {
        legacy := dir "\MouseMacro.ini", path := dir "\MouseMacro.profiles.ini", settings := dir "\settings.ini"
        IniWrite(1, legacy, "Settings", "MacroCount")
        IniWrite(23, legacy, "Settings", "NextId")
        IniWrite(22, legacy, "Macro1", "Id")
        IniWrite("Мой макрос", legacy, "Macro1", "Name")
        IniWrite("F8", legacy, "Macro1", "Hotkey")
        IniWrite(2, legacy, "Macro1", "Repeat")
        IniWrite(events.Length, legacy, "Macro1", "StepCount")
        for n, event in events
            IniWrite(SerializeStep(event), legacy, "Macro1", "Step" n)
        original := FileRead(legacy)
        imported := OpenProfileStore(path, legacy, settings)
        if (imported.macros.Length != 1 || imported.macros[1].id != 22
            || imported.macros[1].profileId != 1 || imported.nextMacroId != 23
            || imported.macros[1].name != "Мой макрос" || imported.macros[1].events.Length != 4
            || FileRead(legacy) != original)
            throw Error("Legacy migration changed or lost data")
        state.macros[1].name := ' Macro "quoted" '
        state.profiles[2].guardSpec := "1|1|enter,t|enter,esc"
        state.macros[1].useLayout := 1
        state.macros[1].events.Push(ParseStep("K|10|13|28|D|04090409"), ParseStep("K|20|13|28|U"),
            ParseStep("K|30|13|284|D"), ParseStep("K|40|13|284|U"))
        WriteProfileStore(state, path)
        saved := OpenProfileStore(path, legacy, settings)
        if GuardSpec(saved.profiles[2]) != "1|0|enter,t|enter,esc"
            throw Error("Guard settings lost")
        if (saved.macros[1].name != state.macros[1].name || saved.profiles.Length != 3
            || saved.macros.Length != 3 || !FileExist(path ".bak") || FileRead(legacy) != original)
            throw Error("Profile round-trip or backup failed")
        if MacroUsesLayout(saved.macros[1]) != 1 || MacroUsesLayout(saved.macros[2]) != 0
            || KeyboardStepLayout(saved.macros[1].events[5]) != "04090409"
            throw Error("Layout preference or metadata round-trip failed")
        if saved.macros[1].events.Length != 8 || saved.macros[1].events[5].sc != 28
            || saved.macros[1].events[7].sc != 284 || StepKind(saved.macros[1].events[8]) != "key_up"
            throw Error("Mixed keyboard/mouse INI round-trip failed")
        if (saved.selectedProfileId != 2 || saved.profiles[2].includeCommon || !saved.profiles[3].includeCommon
            || ResolveProfileHotkey(BuildProfileHotkeyIndex(saved), "^!F6", "C:\Tools\A.exe") != 2
            || ResolveProfileHotkey(BuildProfileHotkeyIndex(saved), "^!F6", "C:\Tools\B.exe") != 1)
            throw Error("Selected profile/Common preference after reload failed")
        ; Verify a section larger than the native bulk section limit,
        ; with Unicode names and physical keyboard layout metadata.
        large := NewProfileState()
        large.nextMacroId := 2
        large.macros.Push({id: 1, profileId: 1, enabled: true, name: ' Юникод "Ł" ', key: "F8",
            repeat: 1, useLayout: 1, events: []})
        Loop 2000
            large.macros[1].events.Push(ParseStep("K|15|65|30|D|04090409"))
        largePath := dir "\large.ini"
        largeStart := DiagnosticClock()
        WriteProfileStore(large, largePath)
        largeElapsed := DiagnosticClock() - largeStart
        FileAppend("Storage test: 2000 keyboard steps, write + verification: " largeElapsed " ms`n", "**", "UTF-8")
        check := ReadProfileStore(largePath)
        if check.macros[1].events.Length != 2000 || check.macros[1].name != large.macros[1].name
            || KeyboardStepLayout(check.macros[1].events[-1]) != "04090409"
            throw Error("Large Unicode profile round-trip failed")
        ; Simulate pre-test.4 schema 2: new fields have compatible defaults.
        IniDelete(path, "Profile2", "ChatGuard")
        if ParseGuard(GuardSpec(ReadProfileStore(path).profiles[2])).enabled
            throw Error("Older INIs must default to unprotected")
        IniWrite("1|1|enter|enter,esc", path, "Profile2", "ChatGuard")
        if GuardSpec(ReadProfileStore(path).profiles[2]) != "1|0|enter|enter,esc"
            throw Error("Test INI must keep protection without observation")
        IniDelete(path, "Settings", "SelectedProfileId")
        for i, profile in state.profiles
            IniDelete(path, "Profile" i, "IncludeCommon")
        earlier := ReadProfileStore(path)
        if (earlier.selectedProfileId != 1 || !earlier.profiles[2].includeCommon || earlier.macros.Length != 3)
            throw Error("Old schema 2 compatibility failed")
        FileMove(path, path ".saved")
        rejected := false
        try OpenProfileStore(path, legacy, settings)
        catch Error
            rejected := true
        if (!rejected || FileExist(path))
            throw Error("Missing migrated store must not re-import legacy globals")
        FileMove(path ".saved", path)
        IniWrite(999, path, "Settings", "SchemaVersion")
        rejected := false
        try OpenProfileStore(path, legacy, settings)
        catch Error
            rejected := true
        if (!rejected || IniRead(path, "Settings", "SchemaVersion") != "999")
            throw Error("Unknown schema must fail closed")
        invalid := dir "\bad.ini", invalidNew := dir "\bad-profiles.ini", invalidSettings := dir "\bad-settings.ini"
        FileCopy(legacy, invalid)
        IniWrite("invalid step", invalid, "Macro1", "Step2")
        invalidOriginal := FileRead(invalid)
        rejected := false
        try OpenProfileStore(invalidNew, invalid, invalidSettings)
        catch Error
            rejected := true
        if (!rejected || FileExist(invalidNew) || FileRead(invalid) != invalidOriginal)
            throw Error("Corrupt legacy data must never be partially imported")
    } finally {
        try DirDelete(dir, true)
    }
}

; Pure data/graph tests: no live input, no user INI.
RunNestedMacroTests() {
    global PlaybackProgress, PlaybackHeldKeys, StopRequested, IsPlaying, PlaybackStopCause
    call := ParseStep("M|25|2|3")
    if !IsObject(call) || StepKind(call) != "macro_call" || SerializeStep(call) != "M|25|2|3"
        throw Error("Macro call encoding")
    if IsObject(ParseStep("M|0|2|0")) || IsObject(ParseStep("M|0|0|1"))
        throw Error("Invalid macro call accepted")
    state := NewProfileState()
    leaf := {id: 2, profileId: 1, enabled: true, name: "Leaf", key: "", repeat: 9,
        events: [ParseStep("10|LButton|1|2")]}
    root := {id: 1, profileId: 1, enabled: true, name: "Root", key: "F8", repeat: 2,
        events: [call, ParseStep("20|LButton|2|3")]}
    state.macros := [root, leaf], state.nextMacroId := 3
    ValidateProfileState(state)
    index := BuildProfileHotkeyIndex(state)
    if index.byProfile[1].Count != 1
        throw Error("Keyless macro registered as a hotkey")
    graph := MacroCallGraph(state)
    if graph[1].count != 4 || graph[1].duration != 275 || graph[1].depth != 2
        throw Error("Call repeat/timing must ignore standalone repeat")
    leaf.name := "Renamed"
    if MacroCallGraph(state)[1].count != 4
        throw Error("Rename broke ID link")
    leaf.enabled := false
    if MacroCallGraph(state)[1].problem = ""
        throw Error("Disabled child not detected in preflight")
    leaf.enabled := true
    copied := ProfileTransferBatch(state, [{id: 1, key: "F7"}, {id: 2, key: ""}], 1)
    if copied.state.macros[3].events[1].targetId != copied.ids[2] || root.events[1].targetId != 2
        throw Error("Batch copy must remap only copied links")
    old := leaf.events
    leaf.events := [ParseStep("M|0|1|1")]
    rejected := false
    try ValidateProfileState(state)
    catch ValueError
        rejected := true
    if !rejected
        throw Error("Indirect cycle accepted")
    leaf.events := old
    broken := ProfileStateClone(state)
    broken.macros.Pop()
    rejected := false
    try ValidateProfileState(broken)
    catch ValueError
        rejected := true
    if !rejected
        throw Error("Deleting referenced macro accepted")
    ; A second call to the same child is not a cycle.
    root.events.Push(ParseStep("M|0|2|1"))
    if MacroCallGraph(state)[1].count != 5
        throw Error("Repeated sibling link rejected or miscounted")
    root.events.Pop()
    ; Calls must not start with a parent-injected key still held.
    root.events.InsertAt(1, ParseStep("K|0|16|42|D"))
    if MacroCallGraph(state)[1].problem = ""
        throw Error("Held key crossing call boundary accepted for playback")
    root.events.RemoveAt(1)
    scoped := ProfileAdd(state, "App", "C:\Tools\Nested.exe").state
    scoped.macros[2] := leaf.Clone()
    scoped.macros[2].profileId := 2
    rejected := false
    try ValidateProfileState(scoped)
    catch ValueError
        rejected := true
    if !rejected
        throw Error("Common macro allowed to call a scoped macro")
    ; A harmless unheld key_up exercises the actual recursive playback loop,
    ; repeats and root progress without sending any OS input.
    silentLeaf := leaf.Clone()
    silentLeaf.events := [ParseStep("K|0|65|30|U")]
    silentRoot := root.Clone()
    silentRoot.events := [ParseStep("M|0|2|3"), ParseStep("K|0|65|30|U")]
    session := {heldButton: "", stopReason: "", hasKeyboard: true, executed: 0,
        lateTotal: 0, lateMax: 0, macros: Map(1, silentRoot, 2, silentLeaf)}
    PlaybackHeldKeys := Map(), PlaybackProgress := {completed: 0}
    StopRequested := false, PlaybackStopCause := ""
    if !PlaybackRunSteps(silentRoot, 2, "", session, Map(), true)
        || session.executed != 8 || PlaybackProgress.completed != 4
        throw Error("Nested playback repeat/parent progress incorrect")
    silentLeaf.events[1].delay := 250
    session.executed := 0, PlaybackProgress.completed := 0
    IsPlaying := true
    try {
        SetTimer(StopPlayback, -10)
        if PlaybackRunSteps(silentRoot, 2, "", session, Map(), true)
            || session.executed != 0 || PlaybackProgress.completed != 0
            throw Error("Stop did not cancel entire nested chain")
    } finally {
        SetTimer(StopPlayback, 0)
        IsPlaying := false, StopRequested := false, PlaybackProgress := "", PlaybackStopCause := ""
    }
    dir := A_Temp "\MouseMacro_nested_test_" ProcessExist() "_" A_TickCount
    DirCreate(dir)
    try {
        path := dir "\profiles.ini"
        plain := NewProfileState()
        plain.macros := [{id: 1, profileId: 1, enabled: true, name: "Original", key: "F8", repeat: 1,
            events: [ParseStep("10|LButton|1|2")]}]
        plain.nextMacroId := 2
        WriteProfileStore(plain, path)
        WriteProfileStore(state, path)
        oldStore := ReadProfileStore(path ".pre-nested.bak")
        if oldStore.macros[1].name != "Original"
            throw Error("Pre-schema-3 backup missing")
        loaded := ReadProfileStore(path)
        if loaded.macros[2].key != "" || SerializeStep(loaded.macros[1].events[1]) != "M|25|2|3"
            throw Error("Nested macro round trip")
    } finally {
        try DirDelete(dir, true)
    }
}
