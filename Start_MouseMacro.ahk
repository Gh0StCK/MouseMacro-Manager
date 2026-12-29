#Requires AutoHotkey v2.0
#SingleInstance Force

; One-time setup for the MIT-licensed WebViewToo bridge.
; Only the source repository archive is downloaded from GitHub;
; no installer or third-party executable is launched.

SetWorkingDir(A_ScriptDir)
if FileExist(A_ScriptDir "\CHAT-TEST.txt") {
    DetectHiddenWindows(true)
    for window in WinGetList("ahk_class AutoHotkey") {
        try {
            if InStr(WinGetTitle(window), "\MouseMacro_WebView.ahk - AutoHotkey") {
                MsgBox("Сначала выйди из MouseMacro через трей. / Exit MouseMacro from the tray first.")
                ExitApp()
            }
        }
    }
    DetectHiddenWindows(false)
    SplitPath(A_ScriptDir,, &parentDir)
    if !FileExist(A_ScriptDir "\Lib\WebViewToo.ahk") {
        if !FileExist(parentDir "\MouseMacro_WebView.ahk") || !FileExist(parentDir "\Lib\WebViewToo.ahk") {
            MsgBox("Помести папку ChatTest внутрь папки установленного MouseMacro. / Put ChatTest inside your existing MouseMacro folder.")
            ExitApp()
        }
        DirCopy(parentDir "\Lib", A_ScriptDir "\Lib", 1)
    }
    if !FileExist(A_ScriptDir "\MouseMacro.profiles.ini") && FileExist(parentDir "\MouseMacro_WebView.ahk") {
        for entry in ["MouseMacro.settings.ini","MouseMacro.profiles.ini"] {
            if FileExist(parentDir "\" entry) && !FileExist(A_ScriptDir "\" entry)
                FileCopy(parentDir "\" entry, A_ScriptDir "\" entry)
        }
    }
}
global LauncherLanguage := "ru"
try LauncherLanguage := StrLower(Trim(IniRead(A_ScriptDir "\MouseMacro.settings.ini", "Interface", "Language", "ru")))
engine := A_ScriptDir "\MouseMacro_WebView.ahk"
if !FileExist(engine) {
    MsgBox(LauncherText("Не найден MouseMacro_WebView.ahk рядом с файлом запуска.", "MouseMacro_WebView.ahk was not found next to the launcher."), "MouseMacro", "Icon!")
    ExitApp()
}

; Earlier updater versions copied only the old fixed file list.
; If an existing installation upgraded from preview.13, run the new updater
; once more to install these newly modularized files before starting AHK.
requiredFiles := [
    "src\LegacyGui.ahk", "src\Recording.ahk", "src\MacroEditor.ahk",
    "src\Playback.ahk", "src\Storage.ahk", "src\WebViewHost.ahk",
    "src\WebActions.ahk", "src\Profiles.ahk", "src\Hotkeys.ahk", "web\styles.css", "web\app.js"
]
needsRepair := false
for relativePath in requiredFiles {
    if !FileExist(A_ScriptDir "\" relativePath) {
        needsRepair := true
        break
    }
}
if needsRepair {
    if FileExist(A_ScriptDir "\.testing-channel") {
        MsgBox(LauncherText("В тестовой установке не хватает файлов. Запусти Update_MouseMacro_Test.cmd.", "Test installation files are missing. Run Update_MouseMacro_Test.cmd."), "MouseMacro", "Icon!")
        ExitApp()
    }
    updater := A_ScriptDir "\Update_MouseMacro.cmd"
    if !FileExist(updater) || !FileExist(A_ScriptDir "\Update_MouseMacro.ps1") {
        MsgBox(LauncherText("Не хватает файлов программы. Запусти Update_MouseMacro.cmd из полного архива новой версии.", "Program files are missing. Run Update_MouseMacro.cmd from the full archive of the new version."), "MouseMacro", "Icon!")
        ExitApp()
    }
    try Run('"' A_ComSpec '" /c ""' updater '""', A_ScriptDir)
    catch as err
        MsgBox(LauncherText("Не удалось восстановить файлы программы:`n", "Could not restore program files:`n") err.Message, "MouseMacro", "Icon!")
    ExitApp()
}

lib := A_ScriptDir "\Lib\WebViewToo.ahk"
loader := A_ScriptDir "\Lib\64bit\WebView2Loader.dll"
if !FileExist(lib) || !FileExist(loader) {
    choice := MsgBox(LauncherText("Для HTML-интерфейса нужна бесплатная библиотека WebViewToo (лицензия MIT).`n`n", "The HTML interface requires the free MIT-licensed WebViewToo library.`n`n")
        . LauncherText("Сейчас будет скачан архив исходного проекта The-CoDingman/WebViewToo (зафиксированная версия) с GitHub, затем в эту папку будут скопированы AHK-файлы библиотеки и WebView2Loader.dll.`n`n", "The pinned The-CoDingman/WebViewToo source archive will be downloaded from GitHub and the AHK library files and WebView2Loader.dll copied to this folder.`n`n")
        . LauncherText("Это выполняется один раз. Никакие установщики не запускаются. Продолжить?", "This is a one-time setup. No installers are run. Continue?"),
        LauncherText("MouseMacro — первое включение WebView2", "MouseMacro — first WebView2 setup"), "YesNo Icon?")
    if (choice != "Yes")
        ExitApp()
    revision := "53fc321984d1ad9665038950f5ef4cedd1face35"
    zipPath := A_Temp "\mousemacro-webviewtoo.zip"
    unpack := A_Temp "\mousemacro-webviewtoo-source"
    try {
        if FileExist(zipPath)
            FileDelete(zipPath)
        if DirExist(unpack)
            DirDelete(unpack, 1)
        Download("https://codeload.github.com/The-CoDingman/WebViewToo/zip/" revision, zipPath)
        DirCreate(unpack)
        ; Windows 10/11 includes tar.exe, which can extract ZIP archives.
        exitCode := RunWait('tar.exe -xf "' zipPath '" -C "' unpack '"',, "Hide")
        from := unpack "\WebViewToo-" revision "\Lib"
        if (exitCode != 0 || !FileExist(from "\WebViewToo.ahk"))
            throw Error(LauncherText("Не удалось распаковать ZIP библиотеки.", "Could not extract the library ZIP."))
        DirCopy(from, A_ScriptDir "\Lib", 1)
        license := unpack "\WebViewToo-" revision "\LICENSE"
        if FileExist(license)
            FileCopy(license, A_ScriptDir "\Lib\LICENSE-WebViewToo.txt", 1)
        if (!FileExist(lib) || !FileExist(loader))
            throw Error(LauncherText("В скачанном архиве отсутствуют необходимые файлы WebViewToo.", "The downloaded archive is missing required WebViewToo files."))
    } catch as err {
        MsgBox(LauncherText("Не удалось получить WebViewToo.`n`n", "Could not obtain WebViewToo.`n`n") err.Message "`n`n"
            . LauncherText("Можно вручную скачать исходники с https://github.com/The-CoDingman/WebViewToo и скопировать содержимое папки Lib рядом со скриптом.", "You can manually download the source from https://github.com/The-CoDingman/WebViewToo and copy the contents of Lib next to the script."),
            LauncherText("MouseMacro — ошибка подготовки", "MouseMacro — setup error"), "Icon!")
        ExitApp()
    }
    try FileDelete(zipPath)
    try DirDelete(unpack, 1)
}

try Run('"' A_AhkPath '" "' engine '"', A_ScriptDir)
catch as err
    MsgBox(LauncherText("Не удалось запустить приложение:`n", "Could not start the app:`n") err.Message, "MouseMacro", "Icon!")
ExitApp()

LauncherText(ru, en) {
    global LauncherLanguage
    return LauncherLanguage = "en" ? en : ru
}
