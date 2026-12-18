# Exercise the real updater in isolated fake installations. All network and
# application process launches are mocked; no user files or live app are read.
$ErrorActionPreference = 'Stop'
$source = Split-Path -Parent $PSScriptRoot
$work = Join-Path ([IO.Path]::GetTempPath()) ('mousemacro-auto-test-' + [guid]::NewGuid().ToString('N'))
$oldVersion = '0.1.0-preview.24'
$newVersion = '0.1.0-preview.999'
$release = Join-Path $work 'release'
$archive = Join-Path $work 'release.zip'
$manifest = Get-Content -Raw -LiteralPath (Join-Path $source 'update.json') | ConvertFrom-Json
$files = @($manifest.files.PSObject.Properties.Name)
$manifest.version = $newVersion
$global:MouseMacroTestManifest = $manifest
$global:MouseMacroTestArchive = $archive

function Assert-True([bool]$condition, [string]$message) {
    if (-not $condition) { throw $message }
}

# Functions in the invoking scope shadow the external operations of the
# updater, but file verification, copying, backup and recovery remain real.
function Invoke-RestMethod {
    param([switch]$UseBasicParsing, [string]$Uri, [int]$TimeoutSec)
    if ($global:MouseMacroTestScenario -eq 'network') { throw 'Simulated network failure' }
    if ($Uri -like '*/branches/updates') {
        return @{commit = @{sha = ('a' * 40)}}
    }
    if ($Uri -like '*/update.json') {
        if ($global:MouseMacroTestScenario -eq 'changed') {
            return [pscustomobject]@{version='0.1.0-preview.1000';channel='updates';files=$global:MouseMacroTestManifest.files}
        }
        if ($global:MouseMacroTestScenario -eq 'checksum') {
            $bad = $global:MouseMacroTestManifest | ConvertTo-Json -Depth 5 | ConvertFrom-Json
            $bad.files.'VERSION.txt' = '0' * 64
            return $bad
        }
        return $global:MouseMacroTestManifest
    }
    throw "Unexpected network URI: $Uri"
}

function Invoke-WebRequest {
    param([switch]$UseBasicParsing, [string]$Uri, [string]$OutFile, [int]$TimeoutSec)
    Copy-Item -LiteralPath $global:MouseMacroTestArchive -Destination $OutFile
}

function Get-CimInstance {
    param([string]$ClassName, [string]$Filter)
    if ($global:MouseMacroTestScenario -eq 'busy') {
        return [pscustomobject]@{CommandLine = ('"' + (Join-Path $global:MouseMacroTestInstall 'MouseMacro_WebView.ahk') + '"'); ProcessId = 12345}
    }
}

function Copy-Item {
    param([string]$LiteralPath, [string]$Destination, [switch]$Force)
    # Fail one actual replacement, after the first program file has already
    # been copied, to exercise rollback rather than just download rejection.
    if ($global:MouseMacroTestScenario -eq 'copy' -and
        $Destination -eq (Join-Path $global:MouseMacroTestInstall 'Start_MouseMacro.ahk') -and
        $LiteralPath -like '*\expanded\*') {
        throw 'Simulated file replacement failure'
    }
    Microsoft.PowerShell.Management\Copy-Item @PSBoundParameters
}

function Start-Process {
    param([string]$FilePath, [string[]]$ArgumentList, [string]$WorkingDirectory)
    $global:MouseMacroTestStarts += [pscustomobject]@{Path=$FilePath; Arguments=$ArgumentList; Directory=$WorkingDirectory}
}

try {
    foreach ($rel in $files) {
        $dst = Join-Path $release $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
        Copy-Item -LiteralPath (Join-Path $source $rel) -Destination $dst
    }
    Set-Content -LiteralPath (Join-Path $release 'VERSION.txt') -Value $newVersion -Encoding ASCII
    foreach ($rel in $files) {
        $manifest.files.PSObject.Properties[$rel].Value = (Get-FileHash -LiteralPath (Join-Path $release $rel) -Algorithm SHA256).Hash
    }
    Compress-Archive -Path $release -DestinationPath $archive
    foreach ($scenario in @('success', 'network', 'changed', 'checksum', 'busy', 'current', 'locked', 'copy')) {
        $global:MouseMacroTestScenario = $scenario
        $install = Join-Path $work ('install-' + $scenario)
        $global:MouseMacroTestInstall = $install
        $global:MouseMacroTestStarts = @()
        New-Item -ItemType Directory -Path $install -Force | Out-Null
        $updater = Join-Path $install 'Update_MouseMacro.ps1'
        Copy-Item -LiteralPath (Join-Path $source 'Update_MouseMacro.ps1') -Destination $updater
        $engine = Join-Path $install 'MouseMacro_WebView.ahk'
        Set-Content -LiteralPath $engine -Value 'old engine' -Encoding ASCII
        $versionFile = Join-Path $install 'VERSION.txt'
        Set-Content -LiteralPath $versionFile -Value $oldVersion -Encoding ASCII
        $settings = Join-Path $install 'MouseMacro.settings.ini'
        Set-Content -LiteralPath $settings -Value @('[Interface]', 'AutoUpdate=1', 'Language=en') -Encoding ASCII
        $profile = Join-Path $install 'MouseMacro.profiles.ini'
        Set-Content -LiteralPath $profile -Value 'private profile' -Encoding ASCII
        $fakeAhk = Join-Path $install 'fake-ahk.exe'
        Set-Content -LiteralPath $fakeAhk -Value 'not executable' -Encoding ASCII
        $settingsHash = (Get-FileHash -LiteralPath $settings).Hash
        $profileHash = (Get-FileHash -LiteralPath $profile).Hash
        if ($scenario -eq 'current') {
            foreach ($rel in $files) {
                $dst = Join-Path $install $rel
                New-Item -ItemType Directory -Path (Split-Path -Parent $dst) -Force | Out-Null
                Copy-Item -LiteralPath (Join-Path $release $rel) -Destination $dst -Force
            }
        }
        $oldEngineHash = (Get-FileHash -LiteralPath $engine).Hash
        # The previous process has already ended; the ID cannot be valid.
        $heldLock = $null
        if ($scenario -eq 'locked') {
            $heldLock = [IO.File]::Open((Join-Path $install '.mousemacro-update.lock'), [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite, [IO.FileShare]::None)
        }
        try {
            & $updater -AutomaticVersion $newVersion -PreviousProcessId 2147483647 -AutoHotkeyPath $fakeAhk
        } finally {
            if ($heldLock) { $heldLock.Dispose() }
        }
        $starts = $global:MouseMacroTestStarts
        $ok = $scenario -in @('success','current')
        $expectedVersion = if ($ok) {$newVersion} else {$oldVersion}
        Assert-True ((Get-Content -Raw -LiteralPath $versionFile).Trim() -eq $expectedVersion) "$scenario installed version"
        Assert-True ((Get-FileHash -LiteralPath $settings).Hash -eq $settingsHash) "$scenario changed interface settings"
        Assert-True ((Get-FileHash -LiteralPath $profile).Hash -eq $profileHash) "$scenario changed saved macros"
        if ($scenario -eq 'success') {
            foreach ($rel in $files) {
                Assert-True ((Get-FileHash -LiteralPath (Join-Path $install $rel)).Hash -eq $manifest.files.PSObject.Properties[$rel].Value) "Incorrect installed file: $rel"
            }
            $backup = Get-ChildItem -LiteralPath (Join-Path $install 'Backups') -Directory | Select-Object -First 1
            Assert-True ($null -ne $backup) 'Missing backup'
            Assert-True ((Get-FileHash -LiteralPath (Join-Path $backup.FullName 'data\MouseMacro.settings.ini')).Hash -eq $settingsHash) 'Missing original settings backup'
            Assert-True ((Get-FileHash -LiteralPath (Join-Path $backup.FullName 'data\MouseMacro.profiles.ini')).Hash -eq $profileHash) 'Missing saved macros backup'
        } else {
            Assert-True ((Get-FileHash -LiteralPath $engine).Hash -eq $oldEngineHash) "$scenario changed engine unexpectedly"
            if ($scenario -eq 'copy') {
                Assert-True (Test-Path -LiteralPath (Join-Path $install 'Backups')) 'Rollback test did not reach replacement'
                Assert-True (-not (Test-Path -LiteralPath (Join-Path $install 'Start_MouseMacro.ahk'))) 'Rollback left a new file'
            }
        }
        if ($scenario -in @('busy','locked')) {
            Assert-True ($starts.Count -eq 0) 'Must not restart over a running instance'
        } else {
            $expectedFlag = if ($ok) {'--after-auto-update'} else {'--auto-update-failed'}
            Assert-True ($starts.Count -eq 1) "$scenario must relaunch exactly once"
            Assert-True ($starts[0].Path -eq $fakeAhk -and $starts[0].Arguments[-1] -eq $expectedFlag) "$scenario wrong restart mode"
        }
        if (-not $ok) {
            Assert-True (Test-Path -LiteralPath (Join-Path $install 'MouseMacro.errors.log')) "$scenario missing failure diagnostic"
        }
        Write-Host "Automatic update scenario passed: $scenario"
    }
} finally {
    Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}
exit 0
