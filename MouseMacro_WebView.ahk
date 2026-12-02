#Requires AutoHotkey v2.0
#SingleInstance Force
#Include Lib\WebViewToo.ahk

; MouseMacro Manager - multiple mouse-click macros, AutoHotkey v2 / Windows.
; Ctrl+Alt+R   Start a new recording / stop and save current recording.
; Ctrl+Alt+Esc Cancel current recording.
; F9           Emergency stop during playback.
; Each saved macro has its own configurable playback hotkey.
; Recorded: left/right/middle mouse clicks and wheel up/down + screen coordinates + timing.
; Not recorded: keyboard input, drags, horizontal/precision wheel deltas, plain mouse moves.

CoordMode("Mouse", "Screen")
CoordMode("Pixel", "Screen")
SendMode("Event")
SetMouseDelay(-1)

global IniPath := A_ScriptDir "\MouseMacro.ini"
global InterfaceSettingsPath := A_ScriptDir "\MouseMacro.settings.ini"
global AppLanguage := "ru"
global Macros := []
global NextId := 1
global Draft := ""
; 0 means a new macro; a nonzero ID means record extra steps for an existing one.
global RecordingTargetId := 0
global RecordingAfterStep := 0
global SelectedId := 0
global IsRecording := false
global IsPlaying := false
global StopRequested := false
global PendingPlaybackId := 0
global PendingPlaybackDeadline := 0
global PickerOpen := false
global LastRecordedAt := 0
global MouseGuardHook := 0
global MouseGuardCallback := 0
global MouseGuardActive := false
; Give the active application time to register the final mouse-up before restoring cursor.
global CursorRestoreDelayMs := 50
global ClickHoldMs := 50
global PlaybackProgress := ""

global StatusText := ""
global SelectedRows := []
global WebGui := ""
global WebLastState := ""
global WebDataRevision := 0
global StepUndoHistory := []
global UpdateCheckRequest := ""
global UpdateCheckStartedAt := 0
global AppUpdatePending := false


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
        original := [{delay: 250, button: "LButton", x: 2, y: 3}, {type: "wheel", delay: 20, button: "WheelUp", x: 4, y: 5}]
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
            WriteInterfaceLanguage(languageTestPath, "en")
            if (ReadInterfaceLanguage(languageTestPath) != "en")
                throw Error("English language preference did not round-trip.")
            AppLanguage := "en"
            if (UiText("Готово", "Ready") != "Ready")
                throw Error("English native localization failed.")
            WriteInterfaceLanguage(languageTestPath, "ru")
            AppLanguage := "ru"
            if (ReadInterfaceLanguage(languageTestPath) != "ru" || UiText("Готово", "Ready") != "Готово")
                throw Error("Russian language preference or native localization failed.")
            if (NormalizeInterfaceLanguage("invalid") != "ru")
                throw Error("Invalid language preference did not fall back.")
        } finally {
            AppLanguage := "ru"
            try FileDelete(languageTestPath)
        }

        ; Duration uses the playback scheduler's click hold and overlapping delays.
        durationMacro := {repeat: 2, events: [{delay: 10, button: "LButton", x: 1, y: 1},
            {delay: 20, button: "RButton", x: 2, y: 2}, {type: "wheel", delay: 200, button: "WheelUp", x: 0, y: 0}]}
        if (EstimatePlaybackMs(durationMacro) != 510)
            throw Error("Playback duration estimate failed.")
        durationMacro.events.Push(ParseStep("W|0|1000|0|template.png"))
        if (EstimatePlaybackMs(durationMacro) != -1)
            throw Error("Image-dependent duration must not be presented as fixed.")

        ; Cached table data must be refreshed after a model edit or language change.
        Macros := [{id: 42, name: "Макрос", key: "F8", repeat: 1, events: [{delay: 10, button: "LButton", x: 1, y: 2}]}]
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
        previousIniPath := IniPath
        testDir := A_Temp "\MouseMacro_editor_test_" ProcessExist() "_" A_TickCount
        DirCreate(testDir)
        IniPath := testDir "\test.ini"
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
            if (macro.events.Length != 4 || macro.events[3].delay != 85)
                throw Error("Removing a step did not preserve subsequent timing.")
            UndoStepChange()
            if (macro.events.Length != 5 || macro.events[3].delay != 55)
                throw Error("Undo after deletion failed.")
            if (IniRead(IniPath, "Macro1", "StepCount", "") != "5" || !FileExist(IniPath ".bak"))
                throw Error("INI persistence or backup failed.")
            ; Historical image-click data must remain readable and writable.
            macro.events.Push(ParseStep("I|100|LButton|500|0|old.png"))
            SaveAll()
            if (IniRead(IniPath, "Macro1", "Step6", "") != "I|100|LButton|500|0|old.png")
                throw Error("Legacy image-click data was not preserved.")
        } finally {
            IniPath := previousIniPath
            try DirDelete(testDir, true)
        }
        Macros := []
        StepUndoHistory := []
        RefreshList()
        if SelectedId
            throw Error("Empty macro list retained an invalid selection.")

        ; F9 must cancel a macro scheduled to start after a mouse-button release.
        PendingPlaybackId := 42
        PendingPlaybackDeadline := A_TickCount + 5000
        StopPlayback()
        if (PendingPlaybackId != 0 || PendingPlaybackDeadline != 0)
            throw Error("F9 failed to cancel queued mouse-hotkey playback.")
    } catch as err {
        FileAppend(err.Message "`n" err.Stack, A_Temp "\MouseMacro_core_test_error.log", "UTF-8")
        ExitApp(1)
    }
    ExitApp(0)
}

OnExit(ReleaseMouseGuard)
AppLanguage := ReadInterfaceLanguage(InterfaceSettingsPath)
LoadAll()
StatusText := UiText("Готово", "Ready")
RefreshList()
SetupTray()
InitWebInterface()

^!r::ToggleRecording()
^!Esc::CancelRecording()
F9::StopPlayback()

~*LButton::RecordClick("LButton")
~*RButton::RecordClick("RButton")
~*MButton::RecordClick("MButton")
~*WheelUp::RecordClick("WheelUp")
~*WheelDown::RecordClick("WheelDown")

; Mouse-key capture must stay active while the hotkey picker is open,
; even if a mouse driver briefly shifts focus away from WebView2.
#HotIf PickerOpen
*XButton1::OnWebSideButton("XButton1")
*XButton2::OnWebSideButton("XButton2")
*MButton::OnWebSideButton("MButton")
#HotIf

; Outside the picker, consume side buttons only while our window is active.
; Assigned global macro hotkeys remain usable in other applications.
#HotIf WebWindowIsActive() && !PickerOpen
*XButton1::OnWebSideButton("XButton1")
*XButton2::OnWebSideButton("XButton2")
*MButton::OnWebSideButton("MButton")
#HotIf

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
