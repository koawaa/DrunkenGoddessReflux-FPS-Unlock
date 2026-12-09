@echo off
title FPS Limit - Drunken Goddess Reflux
set "FPSU_SELF=%~f0"
set "FPSU_ARG=%~1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=[IO.File]::ReadAllText($env:FPSU_SELF); iex $s.Substring($s.IndexOf('#PS'+'_BEGIN'))"
exit /b %errorlevel%

#PS_BEGIN
# Everything below is PowerShell, run by the line above. Do not edit the batch part.
$ErrorActionPreference = 'Stop'
$AppId = '4150720'
$enc = New-Object System.Text.UTF8Encoding($false)

# Keys this script manages. Every old copy is removed before the new values are written,
# so a leftover "t.MaxFPS=0" can no longer override the limit you choose.
$keys = 't\.MaxFPS|r\.VSync|rhi\.SyncInterval|FrameRateLimit|bUseVSync|bSmoothFrameRate|bUseFixedFrameRate|FixedFrameRate|MinSmoothedFrameRate|MaxSmoothedFrameRate|SmoothedFrameRateRange|MinDesiredFrameRate'

function Finish([int]$code) {
    Write-Host ''
    Write-Host '============================================' -ForegroundColor Cyan
    Write-Host '  Press ENTER to close this window' -ForegroundColor Cyan
    Write-Host '============================================' -ForegroundColor Cyan
    Read-Host | Out-Null
    exit $code
}

function Get-IniLines([string]$path) {
    $list = New-Object System.Collections.ArrayList
    if (Test-Path -LiteralPath $path) {
        foreach ($l in ([IO.File]::ReadAllText($path) -split "`r?`n")) { [void]$list.Add($l) }
    }
    return ,$list
}

function Remove-ManagedKeys($lines) {
    $out = New-Object System.Collections.ArrayList
    foreach ($l in $lines) {
        if ($l -match '^\s*;\s*---\s*(FIN\s+)?FPS UNLOCK') { continue }
        if ($l -match "^\s*[+\-.!?]?($keys)\s*=") { continue }
        [void]$out.Add($l)
    }
    return ,$out
}

function Find-Section($lines, [string[]]$names, [string]$default) {
    $cur = $null
    foreach ($l in $lines) {
        if ($l -match '^\s*\[(.+)\]\s*$') { $cur = $Matches[1]; continue }
        if ($cur) { foreach ($n in $names) { if ($l -match "^\s*$n\s*=") { return $cur } } }
    }
    return $default
}

function Add-Keys($lines, [string]$section, [string[]]$pairs) {
    $idx = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -ieq "[$section]") { $idx = $i; break }
    }
    if ($idx -lt 0) {
        while ($lines.Count -gt 0 -and $lines[$lines.Count - 1].Trim() -eq '') { $lines.RemoveAt($lines.Count - 1) }
        if ($lines.Count -gt 0) { [void]$lines.Add('') }
        [void]$lines.Add("[$section]")
        $idx = $lines.Count - 1
    }
    $lines.InsertRange($idx + 1, [string[]]$pairs)
}

function Save-Ini([string]$path, $lines) {
    $text = (($lines -join "`r`n").TrimEnd()) + "`r`n"
    [IO.File]::WriteAllText($path, $text, $enc)
}

try {
    Write-Host ''
    Write-Host '============================================' -ForegroundColor Green
    Write-Host '  FPS Limit - Drunken Goddess Reflux'          -ForegroundColor Green
    Write-Host '  (PUKEY GODDESS SHOT TRICK)'                  -ForegroundColor Green
    Write-Host '============================================' -ForegroundColor Green
    Write-Host ''

    # 1. Ask for the FPS limit
    $in = (Read-Host 'Max FPS (0 = unlimited)').Trim()
    if ($in -notmatch '^\d+$') { Write-Host 'Invalid number. Using 0 (unlimited).' -ForegroundColor Yellow; $in = '0' }
    $fps = [int]$in
    $readOnly = $env:FPSU_ARG -match '^[-/]ReadOnly$'
    if (-not $readOnly) { $readOnly = (Read-Host 'Lock config files as read-only afterwards? (y/N)') -match '^[yY]' }
    Write-Host ''

    # 2. Find Steam and its libraries
    $steam = $null
    foreach ($k in 'HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam') {
        $p = Get-ItemProperty -Path $k -ErrorAction SilentlyContinue
        if ($p -and $p.SteamPath) { $steam = $p.SteamPath; break }
        if ($p -and $p.InstallPath) { $steam = $p.InstallPath; break }
    }
    if (-not $steam) { $steam = "${env:ProgramFiles(x86)}\Steam" }
    $steam = $steam -replace '/', '\'
    $libs = @($steam)
    $vdf = Join-Path $steam 'steamapps\libraryfolders.vdf'
    if (Test-Path -LiteralPath $vdf) {
        foreach ($m in [regex]::Matches([IO.File]::ReadAllText($vdf), '"path"\s+"([^"]+)"')) {
            $libs += ($m.Groups[1].Value -replace '\\\\', '\')
        }
    }

    # 3. Find the game through its Steam manifest
    $game = $null
    foreach ($l in ($libs | Select-Object -Unique)) {
        $acf = Join-Path $l "steamapps\appmanifest_$AppId.acf"
        if (Test-Path -LiteralPath $acf) {
            $m = [regex]::Match([IO.File]::ReadAllText($acf), '"installdir"\s+"([^"]+)"')
            if ($m.Success) {
                $c = Join-Path $l ('steamapps\common\' + $m.Groups[1].Value)
                if (Test-Path -LiteralPath $c) { $game = $c; break }
            }
        }
    }
    if (-not $game) { throw "Game (Steam AppID $AppId) not found in: $($libs -join ', ')" }
    Write-Host "[OK] Game: $game"

    # 4. Unreal project name = folder that holds Binaries\Win64\*-Win64-Shipping.exe
    $exe = Get-ChildItem -LiteralPath $game -Recurse -Filter '*-Win64-Shipping.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $exe) { throw 'Unreal executable (*-Win64-Shipping.exe) not found in the game folder.' }
    $project = $exe.Directory.Parent.Parent.Name
    Write-Host "[OK] Project: $project"

    # The game rewrites GameUserSettings.ini when it closes, so it must not be running
    if (Get-Process -Name $exe.BaseName -ErrorAction SilentlyContinue) { throw 'The game is running. Close it, then run this script again.' }

    $cfg = Join-Path $env:LOCALAPPDATA "$project\Saved\Config\Windows"
    if (-not (Test-Path -LiteralPath $cfg)) { throw "Config folder not found: $cfg. Launch the game once, close it, then run this script again." }
    Write-Host "[OK] Config: $cfg"

    # 5. Backup every .ini and clear read-only flags
    $bak = Join-Path $cfg ('backup_fps_' + (Get-Date -Format 'yyyyMMdd_HHmmss'))
    New-Item -ItemType Directory -Path $bak | Out-Null
    $inis = @(Get-ChildItem -LiteralPath $cfg -Filter '*.ini' -File)
    foreach ($f in $inis) { $f.IsReadOnly = $false; Copy-Item -LiteralPath $f.FullName -Destination $bak }
    Write-Host "[OK] Backup: $bak"

    $gusPath = Join-Path $cfg 'GameUserSettings.ini'
    $engPath = Join-Path $cfg 'Engine.ini'

    # 6. Remove old FPS/VSync lines from any other .ini in the folder
    foreach ($f in $inis) {
        if ($f.FullName -ieq $gusPath -or $f.FullName -ieq $engPath) { continue }
        $orig = Get-IniLines $f.FullName
        $clean = Remove-ManagedKeys $orig
        if ($clean.Count -ne $orig.Count) { Save-Ini $f.FullName $clean; Write-Host "[OK] Cleaned old FPS lines in $($f.Name)" }
    }

    # 7. GameUserSettings.ini: keep the game's own settings section (it may be a custom class)
    $gus = Get-IniLines $gusPath
    $gusSection = Find-Section $gus @('FrameRateLimit', 'ResolutionSizeX', 'bUseVSync') '/Script/Engine.GameUserSettings'
    $gus = Remove-ManagedKeys $gus
    Add-Keys $gus $gusSection @(('FrameRateLimit={0}.000000' -f $fps), 'bUseVSync=False')
    Save-Ini $gusPath $gus
    Write-Host "[OK] GameUserSettings.ini: FrameRateLimit=$fps in [$gusSection]"

    # 8. Engine.ini: exactly one t.MaxFPS, set to the chosen value
    $eng = Remove-ManagedKeys (Get-IniLines $engPath)
    Add-Keys $eng 'SystemSettings' @("t.MaxFPS=$fps", 'r.VSync=0', 'rhi.SyncInterval=0')
    Add-Keys $eng '/Script/Engine.Engine' @('bSmoothFrameRate=False', 'bUseFixedFrameRate=False')
    Save-Ini $engPath $eng
    Write-Host "[OK] Engine.ini: t.MaxFPS=$fps"

    # 9. Optional read-only lock
    if ($readOnly) {
        foreach ($p in $gusPath, $engPath) { (Get-Item -LiteralPath $p).IsReadOnly = $true }
        Write-Host '[OK] Files locked as read-only'
    }

    Write-Host ''
    Write-Host '============================================' -ForegroundColor Green
    if ($fps -eq 0) { Write-Host '  DONE - FPS unlimited' -ForegroundColor Green } else { Write-Host "  DONE - FPS capped at $fps" -ForegroundColor Green }
    Write-Host '============================================' -ForegroundColor Green
    Write-Host 'Check with the Steam FPS counter while walking around the bar.'
    Write-Host 'If the cap is still ignored, run this script again and answer y to lock the files.'
    Write-Host "To undo: copy the .ini files from $bak back into $cfg"
    Finish 0
}
catch {
    Write-Host ''
    Write-Host "[ERROR] $($_.Exception.Message)" -ForegroundColor Red
    Finish 1
}
