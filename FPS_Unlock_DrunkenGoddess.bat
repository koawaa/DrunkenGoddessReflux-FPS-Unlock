@echo off
setlocal enabledelayedexpansion
title FPS Unlock - Drunken Goddess Reflux
color 0A
echo.
echo ============================================
echo   FPS Unlock - Drunken Goddess Reflux
echo   (PUKEY GODDESS SHOT TRICK)
echo ============================================
echo.

:: Check if ReadOnly mode is requested
set "READONLY=0"
if /i "%~1"=="-ReadOnly" set "READONLY=1"
if /i "%~1"=="/ReadOnly" set "READONLY=1"

:: Ask for FPS limit
echo Enter the maximum FPS you want.
echo (Enter 0 for unlimited)
echo.
set /p MAXFPS="Max FPS: "

:: Validate input
echo %MAXFPS%| findstr /r "^[0-9][0-9]*$" >nul
if errorlevel 1 (
    echo Invalid number. Using 0 (unlimited).
    set "MAXFPS=0"
)
if "%MAXFPS%"=="" set "MAXFPS=0"

echo.
echo Selected FPS limit: %MAXFPS%
echo.

:: Find Steam
set "STEAM_PATH="
if exist "%ProgramFiles(x86)%\Steam\steam.exe" set "STEAM_PATH=%ProgramFiles(x86)%\Steam"
if exist "%ProgramFiles%\Steam\steam.exe" set "STEAM_PATH=%ProgramFiles%\Steam"
if "%STEAM_PATH%"=="" (
    for /f "tokens=2*" %%a in ('reg query "HKLM\SOFTWARE\WOW6432Node\Valve\Steam" /v InstallPath 2^>nul') do set "STEAM_PATH=%%b"
)
if "%STEAM_PATH%"=="" (
    for /f "tokens=2*" %%a in ('reg query "HKCU\SOFTWARE\Valve\Steam" /v SteamPath 2^>nul') do set "STEAM_PATH=%%b"
)

if "%STEAM_PATH%"=="" (
    echo [ERROR] Steam not found. Install Steam and the game first.
    pause
    exit /b 1
)
echo [OK] Steam found: %STEAM_PATH%

:: Find game
set "GAME_PATH="
for %%L in (
    "%STEAM_PATH%\steamapps\common\Drunken Goddess Reflux"
    "%STEAM_PATH%\steamapps\common\PUKEY GODDESS SHOT TRICK"
    "%STEAM_PATH%\steamapps\common\PUKEYGODDESSSHOTTRICK"
) do (
    if exist "%%~L" set "GAME_PATH=%%~L"
)

if "%GAME_PATH%"=="" (
    if exist "%STEAM_PATH%\steamapps\libraryfolders.vdf" (
        for /f "tokens=*" %%a in ('findstr /i "path" "%STEAM_PATH%\steamapps\libraryfolders.vdf"') do (
            set "line=%%a"
            set "line=!line:path=!"
            set "line=!line:"=!"
            set "line=!line:	=!"
            set "line=!line: =!"
            if exist "!line!\steamapps\common" (
                for /d %%d in ("!line!\steamapps\common\*") do (
                    if exist "%%d\*-Win64-Shipping.exe" set "GAME_PATH=%%d"
                )
            )
        )
    )
)

if "%GAME_PATH%"=="" (
    echo [ERROR] Game not found. Make sure it is installed via Steam.
    pause
    exit /b 1
)
echo [OK] Game found: %GAME_PATH%

:: Detect Unreal project name
set "PROJECT_NAME="
for %%f in ("%GAME_PATH%\*-Win64-Shipping.exe") do (
    set "exe=%%~nf"
    set "PROJECT_NAME=!exe:-Win64-Shipping=!"
)
if "%PROJECT_NAME%"=="" (
    echo [WARNING] Could not detect Unreal project name. Using default.
    set "PROJECT_NAME=DrunkenGoddessReflux"
)
echo [OK] Project detected: %PROJECT_NAME%

:: Config folder
set "CONFIG_DIR=%LOCALAPPDATA%\%PROJECT_NAME%\Saved\Config\Windows"
if not exist "%CONFIG_DIR%" (
    echo [INFO] Config folder not found. Launch the game once, then run this script again.
    mkdir "%CONFIG_DIR%" 2>nul
    pause
    exit /b 1
)
echo [OK] Config: %CONFIG_DIR%

:: Backup
set "BACKUP_DIR=%CONFIG_DIR%\backup_fps_%date:~-4%%date:~-7,2%%date:~-10,2%_%time:~0,2%%time:~3,2%"
set "BACKUP_DIR=!BACKUP_DIR: =0!"
mkdir "%BACKUP_DIR%" 2>nul
copy /Y "%CONFIG_DIR%\*.ini" "%BACKUP_DIR%\" >nul 2>&1
echo [OK] Backup created: %BACKUP_DIR%

:: Modify GameUserSettings.ini
set "GUS=%CONFIG_DIR%\GameUserSettings.ini"
if not exist "%GUS%" (
    echo [/Script/Engine.GameUserSettings] > "%GUS%"
)
powershell -Command "(Get-Content '%GUS%' -Raw -ErrorAction SilentlyContinue) -replace '(?m)^FrameRateLimit=.*','FrameRateLimit=%MAXFPS%.000000' -replace '(?m)^bUseVSync=.*','bUseVSync=False' | Set-Content '%GUS%'"
findstr /i "FrameRateLimit=" "%GUS%" >nul || echo FrameRateLimit=%MAXFPS%.000000 >> "%GUS%"
findstr /i "bUseVSync=" "%GUS%" >nul || echo bUseVSync=False >> "%GUS%"
echo [OK] GameUserSettings.ini updated

:: Modify / Create Engine.ini
set "ENGINE=%CONFIG_DIR%\Engine.ini"
if not exist "%ENGINE%" echo. > "%ENGINE%"

set "MAXSMOOTH=1000"
if not "%MAXFPS%"=="0" set "MAXSMOOTH=%MAXFPS%"

powershell -Command @"
`$maxfps = '%MAXFPS%'
`$maxsmooth = '%MAXSMOOTH%'
`$content = Get-Content '%ENGINE%' -Raw -ErrorAction SilentlyContinue
if (-not `$content) { `$content = '' }
`$settings = @"
[SystemSettings]
t.MaxFPS=`$maxfps
r.VSync=0
rhi.SyncInterval=0
bSmoothFrameRate=False
bUseFixedFrameRate=False
MinSmoothedFrameRate=0
MaxSmoothedFrameRate=`$maxsmooth

[/script/engine.engine]
bSmoothFrameRate=False
MinSmoothedFrameRate=0
MaxSmoothedFrameRate=`$maxsmooth
"@
if (`$content -notmatch '\[SystemSettings\]') {
    `$content += \"`r`n\" + `$settings
} else {
    `$content = `$content -replace '(?s)\[SystemSettings\].*?(?=\[|\z)', `$settings.TrimEnd() + \"`r`n`r`n\"
}
Set-Content -Path '%ENGINE%' -Value `$content -NoNewline
"@
echo [OK] Engine.ini updated

:: Optional ReadOnly
if "%READONLY%"=="1" (
    attrib +R "%GUS%"
    attrib +R "%ENGINE%"
    echo [OK] Files set to read-only
) else (
    attrib -R "%GUS%" 2>nul
    attrib -R "%ENGINE%" 2>nul
)

echo.
echo ============================================
echo   DONE!
echo ============================================
echo.
echo Settings applied. Max FPS: %MAXFPS%
echo Backup: %BACKUP_DIR%
echo.
if "%READONLY%"=="1" (
    echo Read-only mode enabled.
) else (
    echo If the game resets the limit, run again with: %~nx0 -ReadOnly
)
echo.
echo Enable Steam FPS counter and check in the bar.
echo.
timeout /t 3 >nul
exit /b 0
