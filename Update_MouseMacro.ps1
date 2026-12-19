param(
    [string]$AutomaticVersion = '',
    [int]$PreviousProcessId = 0,
    [string]$AutoHotkeyPath = ''
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$automatic = $PSBoundParameters.ContainsKey('AutomaticVersion')
$autoSucceeded = $false
$updateLock = $null
$ownsUpdateLock = $false
$lockContended = $false
if (Test-Path -LiteralPath (Join-Path $root '.testing-channel')) {
    Write-Host 'Private test installation: use Update_MouseMacro_Test.cmd instead.'
    exit 1
}
# Keep the console language aligned with the application preference.
$language = 'ru'
try {
    $settings = Join-Path $root 'MouseMacro.settings.ini'
    if (Test-Path -LiteralPath $settings) {
        $section = ''
        foreach ($line in Get-Content -LiteralPath $settings) {
            if ($line -match '^\s*\[([^\]]+)\]\s*$') { $section = $Matches[1] }
            elseif ($section -eq 'Interface' -and $line -match '^\s*Language\s*=\s*(en|ru)\s*$') {
                $language = $Matches[1].ToLowerInvariant()
            }
        }
    }
} catch { $language = 'ru' }

function Select-UiText([string]$en, [string]$ru) {
    if ($language -eq 'en') { return $en }
    return $ru
}

$branchUrl = 'https://api.github.com/repos/Gh0StCK/MouseMacro-Manager/branches/updates'
$manifestUrl = ''
$packageUrl = ''
$files = @('MouseMacro_WebView.ahk','Start_MouseMacro.ahk','web/index.html','src/LegacyGui.ahk','src/Recording.ahk','src/MacroEditor.ahk','src/Playback.ahk','src/Storage.ahk','src/WebViewHost.ahk','src/WebActions.ahk','src/Profiles.ahk','src/Hotkeys.ahk','web/styles.css','web/app.js','README.txt','TEST_REPORT.txt','Update_MouseMacro.cmd','Update_MouseMacro.ps1','VERSION.txt')
$work = Join-Path ([System.IO.Path]::GetTempPath()) ('mousemacro-update-' + [guid]::NewGuid().ToString('N'))
$archive = Join-Path $work 'package.zip'
$expanded = Join-Path $work 'expanded'
$backup = ''

function Test-MouseMacroRunning {
    $engine = [regex]::Escape((Join-Path $root 'MouseMacro_WebView.ahk'))
    @(Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%'" | Where-Object {
        $_.CommandLine -and $_.CommandLine -match $engine
    })
}

try {
    if ($automatic) {
        if ($AutomaticVersion -notmatch '^\d+\.\d+\.\d+(?:-[a-zA-Z0-9.-]+)?$' -or
            $PreviousProcessId -le 0 -or -not (Test-Path -LiteralPath $AutoHotkeyPath -PathType Leaf)) {
            throw 'Invalid automatic update request.'
        }
        # The app exits itself after starting us. Never terminate it or a
        # newly started instance automatically.
        if (Get-Process -Id $PreviousProcessId -ErrorAction SilentlyContinue) {
            Wait-Process -Id $PreviousProcessId -Timeout 15 -ErrorAction SilentlyContinue
        }
        if ((Get-Process -Id $PreviousProcessId -ErrorAction SilentlyContinue) -or @(Test-MouseMacroRunning).Count -gt 0) {
            throw (Select-UiText 'MouseMacro is still running.' 'MouseMacro ещё запущен.')
        }
    }
    # Serialize manual and automatic installs per installation directory.
    # An OS-held file handle is released even if the updater is killed.
    try {
        $updateLock = [IO.File]::Open((Join-Path $root '.mousemacro-update.lock'), [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
        $ownsUpdateLock = $true
    } catch {
        # Win32 sharing violation (32) or lock violation (33).
        $lockContended = ($_.Exception.GetBaseException().HResult -band 0xffff) -in @(32, 33)
        throw (Select-UiText 'Another update is running or the installation is not writable.' 'Уже выполняется обновление или папка программы недоступна для записи.')
    }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    New-Item -ItemType Directory -Path $work -Force | Out-Null
    Write-Host (Select-UiText 'MouseMacro: checking for updates...' 'MouseMacro: проверка обновлений...')
    $branch = Invoke-RestMethod -UseBasicParsing -Uri $branchUrl -TimeoutSec 25
    $commit = [string]$branch.commit.sha
    if ($commit -notmatch '^[0-9a-fA-F]{40}$') { throw (Select-UiText 'Invalid commit SHA.' 'Некорректный SHA коммита.') }
    $manifestUrl = 'https://raw.githubusercontent.com/Gh0StCK/MouseMacro-Manager/' + $commit + '/update.json'
    $packageUrl = 'https://codeload.github.com/Gh0StCK/MouseMacro-Manager/zip/' + $commit
    Write-Host ((Select-UiText 'Update commit: ' 'Коммит обновления: ') + $commit.Substring(0,12))
    $manifest = Invoke-RestMethod -UseBasicParsing -Uri $manifestUrl -TimeoutSec 25
    if (-not $manifest.version -or $manifest.channel -ne 'updates' -or -not $manifest.files) {
        throw (Select-UiText 'The update manifest is invalid.' 'Некорректный манифест обновления.')
    }
    if ($automatic -and [string]$manifest.version -ne $AutomaticVersion) {
        throw (Select-UiText 'The available release changed. Retry from application settings.' 'Доступная версия изменилась. Повторите проверку в настройках.')
    }
    $versionFile = Join-Path $root 'VERSION.txt'
    $current = if (Test-Path -LiteralPath $versionFile) { (Get-Content -Raw -LiteralPath $versionFile).Trim() } else { '' }
    $localMatches = ($current -eq [string]$manifest.version)
    if ($localMatches) {
        foreach ($rel in $files) {
            $installed = Join-Path $root $rel
            $expected = [string]$manifest.files.PSObject.Properties[$rel].Value
            if (-not (Test-Path -LiteralPath $installed -PathType Leaf) -or $expected -notmatch '^[0-9a-fA-F]{64}$' -or (Get-FileHash -Algorithm SHA256 -LiteralPath $installed).Hash -ine $expected) {
                $localMatches = $false
                break
            }
        }
    }
    if ($localMatches) {
        Write-Host ((Select-UiText 'Already up to date: ' 'Уже установлена актуальная версия: ') + $current)
        $autoSucceeded = $true
        exit 0
    }

    $running = @(Test-MouseMacroRunning)
    if ($running.Count -gt 0) {
        if ($automatic) {
            throw (Select-UiText 'MouseMacro was started again; no files were changed.' 'MouseMacro запустили снова; файлы не изменены.')
        }
        Write-Host (Select-UiText 'MouseMacro is running. Requesting a normal shutdown...' 'MouseMacro запущен. Запрашиваю штатное завершение...')
        foreach ($p in $running) {
            try { (Get-Process -Id $p.ProcessId -ErrorAction Stop).CloseMainWindow() | Out-Null } catch { }
        }
        Start-Sleep -Seconds 3
        if (@(Test-MouseMacroRunning).Count -gt 0) {
            throw (Select-UiText 'Please stop playback using your configured stop shortcut and close MouseMacro before retrying. Nothing was changed.' 'Остановите воспроизведение назначенным сочетанием и закройте MouseMacro перед повторной попыткой. Ничего не изменено.')
        }
    }

    Write-Host ((Select-UiText 'Downloading version ' 'Загрузка версии ') + $manifest.version + '...')
    Invoke-WebRequest -UseBasicParsing -Uri $packageUrl -OutFile $archive -TimeoutSec 90
    Expand-Archive -LiteralPath $archive -DestinationPath $expanded -Force
    $unpackedDir = Get-ChildItem -LiteralPath $expanded -Directory | Select-Object -First 1
    if (-not $unpackedDir) { throw (Select-UiText 'Downloaded repository archive is empty.' 'Скачанный архив репозитория пуст.') }
    $srcRoot = $unpackedDir.FullName
    foreach ($rel in $files) {
        $src = Join-Path $srcRoot $rel
        if (-not (Test-Path -LiteralPath $src -PathType Leaf)) {
            throw ((Select-UiText 'Missing file in downloaded package: ' 'В скачанном пакете отсутствует файл: ') + $rel)
        }
        $expected = [string]$manifest.files.PSObject.Properties[$rel].Value
        if ($expected -notmatch '^[0-9a-fA-F]{64}$') { throw ((Select-UiText 'Invalid checksum for: ' 'Некорректная контрольная сумма: ') + $rel) }
        $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $src).Hash.ToLowerInvariant()
        if ($actual -ine $expected) {
            throw ((Select-UiText 'Checksum mismatch: ' 'Контрольная сумма не совпадает: ') + $rel + (Select-UiText '; expected: ' '; ожидается: ') + $expected + (Select-UiText '; actual: ' '; получено: ') + $actual + (Select-UiText '; commit: ' '; коммит: ') + $commit)
        }
    }
    if ((Get-Content -Raw -LiteralPath (Join-Path $srcRoot 'VERSION.txt')).Trim() -ne [string]$manifest.version) {
        throw (Select-UiText 'Package version does not match the update manifest.' 'Версия пакета не совпадает с манифестом.')
    }

    if ($automatic -and @(Test-MouseMacroRunning).Count -gt 0) {
        throw (Select-UiText 'MouseMacro was started again; no files were changed.' 'MouseMacro запустили снова; файлы не изменены.')
    }
    $backup = Join-Path $root ('Backups\before-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    New-Item -ItemType Directory -Path $backup -Force | Out-Null
    if ($automatic) {
        # An unattended release may contain a data-format migration. Keep a
        # private snapshot beside the existing program backup before copying
        # any application files. The updater never restores over live data.
        $dataBackup = Join-Path $backup 'data'
        New-Item -ItemType Directory -Path $dataBackup -Force | Out-Null
        foreach ($name in @('MouseMacro.profiles.ini', 'MouseMacro.settings.ini', 'MouseMacro.ini')) {
            $savedData = Join-Path $root $name
            if (Test-Path -LiteralPath $savedData -PathType Leaf) {
                Copy-Item -LiteralPath $savedData -Destination (Join-Path $dataBackup $name)
            }
        }
    }
    $present = @{}
    foreach ($rel in $files) {
        $dst = Join-Path $root $rel
        $hadFile = Test-Path -LiteralPath $dst -PathType Leaf
        $present[$rel] = $hadFile
        if ($hadFile) {
            $backupDst = Join-Path $backup $rel
            New-Item -ItemType Directory -Path (Split-Path -Parent $backupDst) -Force | Out-Null
            Copy-Item -LiteralPath $dst -Destination $backupDst -Force
        }
    }

    $applied = New-Object 'System.Collections.Generic.List[string]'
    try {
        foreach ($rel in $files) {
            $src = Join-Path $srcRoot $rel
            $dst = Join-Path $root $rel
            New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
            $applied.Add($rel)
            Copy-Item -LiteralPath $src -Destination $dst -Force
        }
    } catch {
        Write-Host (Select-UiText 'Copy failed. Restoring program files from backup...' 'Ошибка копирования. Восстановление файлов из резервной копии...')
        foreach ($rel in $applied) {
            $dst = Join-Path $root $rel
            try {
                if ($present[$rel]) { Copy-Item -LiteralPath (Join-Path $backup $rel) -Destination $dst -Force }
                else { Remove-Item -LiteralPath $dst -Force -ErrorAction SilentlyContinue }
            } catch { Write-Warning ((Select-UiText 'Could not restore ' 'Не удалось восстановить ') + $rel) }
        }
        throw
    }

    Write-Host ((Select-UiText 'Update completed: ' 'Обновление завершено: ') + $manifest.version)
    Write-Host (Select-UiText 'Saved macros and MouseMacro_Images were not modified.' 'Сохранённые макросы и MouseMacro_Images не изменены.')
    $autoSucceeded = $true
    if (-not $automatic) {
        $updateLock.Dispose()
        $ownsUpdateLock = $false
        try { Start-Process -FilePath (Join-Path $root 'Start_MouseMacro.ahk') -WorkingDirectory $root }
        catch { Write-Warning (Select-UiText 'Updated, but could not automatically start the app. Open Start_MouseMacro.ahk manually.' 'Обновление установлено, но автоматически запустить программу не удалось. Откройте Start_MouseMacro.ahk вручную.') }
    }
} catch {
    Write-Host ((Select-UiText 'Update error: ' 'Ошибка обновления: ') + $_.Exception.Message) -ForegroundColor Red
    if ($automatic) {
        try {
            Add-Content -LiteralPath (Join-Path $root 'MouseMacro.errors.log') -Encoding UTF8 -Value ((Get-Date -Format 'yyyy-MM-dd HH:mm:ss') + ' | auto_update | ' + $_.Exception.Message)
        } catch { }
    }
    exit 1
} finally {
    try { if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force } } catch { }
    if ($ownsUpdateLock) { $updateLock.Dispose() }
    # If acquisition failed because the directory is read-only, restore the app.
    # A sharing violation belongs to another updater, which owns the restart.
    if ($automatic -and ($ownsUpdateLock -or -not $lockContended)) {
        # Restore normal operation on success, failed download, or rollback.
        # The restart argument suppresses another automatic attempt.
        try {
            if (@(Test-MouseMacroRunning).Count -eq 0) {
                $restartFlag = if ($autoSucceeded) { '--after-auto-update' } else { '--auto-update-failed' }
                Start-Process -FilePath $AutoHotkeyPath -ArgumentList @(('"' + (Join-Path $root 'MouseMacro_WebView.ahk') + '"'), $restartFlag) -WorkingDirectory $root
            }
        } catch {
            try {
                Add-Type -AssemblyName System.Windows.Forms
                [System.Windows.Forms.MessageBox]::Show((Select-UiText 'Could not restart MouseMacro. Open Start_MouseMacro.ahk manually.' 'Не удалось снова запустить MouseMacro. Откройте Start_MouseMacro.ahk вручную.'), 'MouseMacro') | Out-Null
            } catch { }
        }
    }
}
