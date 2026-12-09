@echo off
setlocal enabledelayedexpansion
title FPS Unlock - Drunken Goddess Reflux / PUKEY GODDESS SHOT TRICK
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
    echo [ERREUR] Steam non trouve. Installe Steam et le jeu d'abord.
    pause
    exit /b 1
)
echo [OK] Steam trouve : %STEAM_PATH%

:: Find game via libraryfolders.vdf or common path
set "GAME_PATH="
set "APPID=4150720"

:: Try common paths first
for %%L in (
    "%STEAM_PATH%\steamapps\common\Drunken Goddess Reflux"
    "%STEAM_PATH%\steamapps\common\PUKEY GODDESS SHOT TRICK"
    "%STEAM_PATH%\steamapps\common\PUKEYGODDESSSHOTTRICK"
) do (
    if exist "%%~L" set "GAME_PATH=%%~L"
)

:: Search libraryfolders if needed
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
    echo [ERREUR] Jeu non trouve. Assure-toi qu'il est installe via Steam.
    pause
    exit /b 1
)
echo [OK] Jeu trouve : %GAME_PATH%

:: Detect Unreal project name from exe
set "PROJECT_NAME="
for %%f in ("%GAME_PATH%\*-Win64-Shipping.exe") do (
    set "exe=%%~nf"
    set "PROJECT_NAME=!exe:-Win64-Shipping=!"
)
if "%PROJECT_NAME%"=="" (
    echo [ATTENTION] Impossible de detecter le nom du projet Unreal.
    echo Essai avec des noms communs...
    set "PROJECT_NAME=DrunkenGoddessReflux"
)
echo [OK] Projet detecte : %PROJECT_NAME%

:: Config folder
set "CONFIG_DIR=%LOCALAPPDATA%\%PROJECT_NAME%\Saved\Config\Windows"
if not exist "%CONFIG_DIR%" (
    echo [INFO] Dossier config introuvable. Lance le jeu une fois puis relance ce script.
    mkdir "%CONFIG_DIR%" 2>nul
    pause
    exit /b 1
)
echo [OK] Config : %CONFIG_DIR%

:: Backup
set "BACKUP_DIR=%CONFIG_DIR%\backup_fps_%date:~-4%%date:~-7,2%%date:~-10,2%_%time:~0,2%%time:~3,2%"
set "BACKUP_DIR=!BACKUP_DIR: =0!"
mkdir "%BACKUP_DIR%" 2>nul
copy /Y "%CONFIG_DIR%\*.ini" "%BACKUP_DIR%\" >nul 2>&1
echo [OK] Backup cree : %BACKUP_DIR%

:: Modify GameUserSettings.ini
set "GUS=%CONFIG_DIR%\GameUserSettings.ini"
if not exist "%GUS%" (
    echo [INFO] Creation de GameUserSettings.ini
    echo [/Script/Engine.GameUserSettings] > "%GUS%"
)
powershell -Command "(Get-Content '%GUS%' -Raw -ErrorAction SilentlyContinue) -replace '(?m)^FrameRateLimit=.*','FrameRateLimit=0.000000' -replace '(?m)^bUseVSync=.*','bUseVSync=False' | Set-Content '%GUS%'"
findstr /i "FrameRateLimit=" "%GUS%" >nul || echo FrameRateLimit=0.000000 >> "%GUS%"
findstr /i "bUseVSync=" "%GUS%" >nul || echo bUseVSync=False >> "%GUS%"
echo [OK] GameUserSettings.ini modifie

:: Modify / Create Engine.ini
set "ENGINE=%CONFIG_DIR%\Engine.ini"
if not exist "%ENGINE%" echo. > "%ENGINE%"

:: Add or update SystemSettings
powershell -Command @"
`$content = Get-Content '%ENGINE%' -Raw -ErrorAction SilentlyContinue
if (-not `$content) { `$content = '' }
`$settings = @'
[SystemSettings]
t.MaxFPS=0
r.VSync=0
rhi.SyncInterval=0
bSmoothFrameRate=False
bUseFixedFrameRate=False
MinSmoothedFrameRate=0
MaxSmoothedFrameRate=1000

[/script/engine.engine]
bSmoothFrameRate=False
MinSmoothedFrameRate=0
MaxSmoothedFrameRate=1000
'@
if (`$content -notmatch '\[SystemSettings\]') {
    `$content += \"`r`n\" + `$settings
} else {
    `$content = `$content -replace '(?s)\[SystemSettings\].*?(?=\[|\z)', `$settings.TrimEnd() + \"`r`n`r`n\"
}
Set-Content -Path '%ENGINE%' -Value `$content -NoNewline
"@
echo [OK] Engine.ini modifie

:: Optional ReadOnly
if "%READONLY%"=="1" (
    attrib +R "%GUS%"
    attrib +R "%ENGINE%"
    echo [OK] Fichiers mis en lecture seule
) else (
    attrib -R "%GUS%" 2>nul
    attrib -R "%ENGINE%" 2>nul
)

echo.
echo ============================================
echo   TERMINE !
echo ============================================
echo.
echo Les configs ont ete modifiees.
echo Backup : %BACKUP_DIR%
echo.
if "%READONLY%"=="1" (
    echo Mode lecture seule active.
) else (
    echo Si le jeu remet 60 FPS, relance avec : %~nx0 -ReadOnly
)
echo.
echo Pour verifier : active le compteur FPS Steam et deplace-toi dans le bar.
echo.
pause
exit /b 0
