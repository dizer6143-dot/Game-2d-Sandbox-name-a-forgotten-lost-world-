@echo off
setlocal EnableExtensions
title A Forgotten Lost World launcher

set "AFW_REPO=dizer6143-dot/Game-2d-Sandbox-name-a-forgotten-lost-world-"
set "ROOT_DIR=%~dp0"
set "PROJECT_DIR=%~dp0"
set "LOCAL_GODOT=%ROOT_DIR%.godot-engine\godot.exe"
set "GAME_DIR="
set "GAME_EXE="
set "FOUND=0"
set "HAS_PROJECT=0"
set "AFW_FORCE=0"

echo.
echo === A Forgotten Lost World ===
echo Folder: %ROOT_DIR%
echo.

rem ---- 1. look for a ready build
call :TRY_EXE "%PROJECT_DIR%builds\windows"
call :TRY_EXE "%PROJECT_DIR%game\builds\windows"
call :TRY_EXE "%PROJECT_DIR:~0,-1%"

rem ---- 2. look for a source project
if exist "%PROJECT_DIR%project.godot" set "HAS_PROJECT=1"
if "%HAS_PROJECT%"=="0" if exist "%PROJECT_DIR%game\project.godot" call :USE_GAME_SUBDIR

rem ---- 3. nothing found: download
if "%FOUND%"=="0" if "%HAS_PROJECT%"=="0" call :DOWNLOAD_GAME

rem ---- 4. run
if "%FOUND%"=="1" goto RUN_BUILD
if "%HAS_PROJECT%"=="1" goto RUN_PROJECT

echo.
echo ERROR: game was not found and could not be downloaded.
echo Check your internet connection and run this file again.
pause
exit /b 1

:RUN_BUILD
call :CHECK_UPDATE
call :CHECK_VC_RUNTIME
echo Starting the game...
start "" /D "%GAME_DIR%" "%GAME_EXE%"
exit /b 0

:RUN_PROJECT
set "GODOT_EXE="
where godot4.exe >nul 2>nul && set "GODOT_EXE=godot4.exe"
if not defined GODOT_EXE where godot.exe >nul 2>nul && set "GODOT_EXE=godot.exe"
if not defined GODOT_EXE if exist "%LOCAL_GODOT%" set "GODOT_EXE=%LOCAL_GODOT%"
if not defined GODOT_EXE call :INSTALL_GODOT
if not defined GODOT_EXE if exist "%LOCAL_GODOT%" set "GODOT_EXE=%LOCAL_GODOT%"
if not defined GODOT_EXE (
    echo.
    echo ERROR: Godot was not found and could not be downloaded.
    pause
    exit /b 1
)
if not exist "%PROJECT_DIR%.godot" (
    echo First run: importing project resources. This can take a few minutes...
    "%GODOT_EXE%" --headless --import --path "%PROJECT_DIR%."
)
echo Starting the project with Godot...
start "" "%GODOT_EXE%" --path "%PROJECT_DIR%."
exit /b 0

rem ====================================================================

:TRY_EXE
if "%FOUND%"=="1" exit /b 0
if exist "%~1\A_Forgotten_Lost_World.exe" set "GAME_DIR=%~1" & set "GAME_EXE=%~1\A_Forgotten_Lost_World.exe" & set "FOUND=1"
exit /b 0

:USE_GAME_SUBDIR
set "PROJECT_DIR=%PROJECT_DIR%game\"
set "HAS_PROJECT=1"
exit /b 0

:DOWNLOAD_GAME
echo Game not found next to this file.
rem -- first try a ready build from GitHub Releases
set "AFW_FORCE=1"
set "GAME_DIR=%PROJECT_DIR%builds\windows"
if not exist "%GAME_DIR%" mkdir "%GAME_DIR%"
call :CHECK_UPDATE
set "AFW_FORCE=0"
if exist "%GAME_DIR%\A_Forgotten_Lost_World.exe" set "GAME_EXE=%GAME_DIR%\A_Forgotten_Lost_World.exe" & set "FOUND=1" & exit /b 0

rem -- then the source project
echo.
echo No ready build in releases.
set "ANSWER="
set /p "ANSWER=Download the source project from GitHub? [y/n]: "
if /I not "%ANSWER%"=="y" exit /b 1
set "AFW_DEST=%PROJECT_DIR%game"
echo Downloading game archive...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $dest=$env:AFW_DEST; $tmp=Join-Path $env:TEMP ('afw_src_'+[guid]::NewGuid()); New-Item -ItemType Directory -Force -Path $tmp | Out-Null; $ok=$false; foreach ($b in 'main','master') { try { $zip=Join-Path $tmp ($b+'.zip'); Invoke-WebRequest -UseBasicParsing -Uri ('https://github.com/'+$env:AFW_REPO+'/archive/refs/heads/'+$b+'.zip') -OutFile $zip -TimeoutSec 600; $out=Join-Path $tmp ('x_'+$b); Expand-Archive -LiteralPath $zip -DestinationPath $out -Force; $p=Get-ChildItem -LiteralPath $out -Recurse -Force -Filter project.godot | Select-Object -First 1; if ($p) { New-Item -ItemType Directory -Force -Path $dest | Out-Null; Copy-Item -Path (Join-Path $p.DirectoryName '*') -Destination $dest -Recurse -Force; $ok=$true; break } } catch {} }; Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue; if ($ok) { exit 0 } else { exit 1 }"
if errorlevel 1 (
    echo Could not download the game archive.
    exit /b 1
)
set "PROJECT_DIR=%PROJECT_DIR%game\"
set "HAS_PROJECT=1"
echo Game downloaded to %PROJECT_DIR%
exit /b 0

:CHECK_UPDATE
set "RELEASE_INFO=%TEMP%\afw_release_%RANDOM%.txt"
set "AFW_GAME_DIR=%GAME_DIR%"
set "AFW_RELEASE_INFO=%RELEASE_INFO%"
if exist "%RELEASE_INFO%" del /q "%RELEASE_INFO%" >nul 2>nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $r=Invoke-RestMethod -UseBasicParsing -Uri ('https://api.github.com/repos/'+$env:AFW_REPO+'/releases/latest') -Headers @{'User-Agent'='A-Forgotten-Lost-World'} -TimeoutSec 20; $installed='v0.0'; $vf=Join-Path $env:AFW_GAME_DIR '.game-version'; if (Test-Path $vf) { $installed=(Get-Content -Raw $vf).Trim() }; $cur=[version]($installed.TrimStart('v')); $latest=[version]($r.tag_name.TrimStart('v')); $a=$r.assets | Where-Object { $_.name -match '^A_Forgotten_Lost_World_v[0-9.]+_Windows\.zip$' } | Select-Object -First 1; if ($a -and (($latest -gt $cur) -or $env:AFW_FORCE -eq '1')) { Set-Content -LiteralPath $env:AFW_RELEASE_INFO -Value @($r.tag_name, $a.browser_download_url) -Encoding ascii } } catch {}" >nul 2>nul
if not exist "%RELEASE_INFO%" exit /b 1
set "UPDATE_TAG="
set "UPDATE_URL="
set /p "UPDATE_TAG="<"%RELEASE_INFO%"
for /f "usebackq skip=1 delims=" %%A in ("%RELEASE_INFO%") do if not defined UPDATE_URL set "UPDATE_URL=%%A"
del /q "%RELEASE_INFO%" >nul 2>nul
if not defined UPDATE_URL exit /b 1

echo.
set "ANSWER="
if "%AFW_FORCE%"=="1" goto ASK_NEW
set /p "ANSWER=Version %UPDATE_TAG% is available. Download and update? [y/n]: "
goto ASK_DONE
:ASK_NEW
set /p "ANSWER=Game not found. Download version %UPDATE_TAG%? [y/n]: "
:ASK_DONE
if /I not "%ANSWER%"=="y" exit /b 1

set "AFW_UPDATE_URL=%UPDATE_URL%"
set "AFW_TAG=%UPDATE_TAG%"
set "AFW_ARCHIVE=%TEMP%\afw_update_%RANDOM%.zip"
set "AFW_EXTRACT=%TEMP%\afw_update_%RANDOM%"
echo Downloading the game...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri $env:AFW_UPDATE_URL -OutFile $env:AFW_ARCHIVE -TimeoutSec 900; Expand-Archive -LiteralPath $env:AFW_ARCHIVE -DestinationPath $env:AFW_EXTRACT -Force; $exe=Get-ChildItem -LiteralPath $env:AFW_EXTRACT -Recurse -Filter A_Forgotten_Lost_World.exe | Select-Object -First 1; if (-not $exe) { throw 'game exe not found in archive' }; New-Item -ItemType Directory -Force -Path $env:AFW_GAME_DIR | Out-Null; Copy-Item -Path (Join-Path $exe.DirectoryName '*') -Destination $env:AFW_GAME_DIR -Recurse -Force; Set-Content -LiteralPath (Join-Path $env:AFW_GAME_DIR '.game-version') -Value $env:AFW_TAG -Encoding ascii; exit 0 } catch { Write-Error $_; exit 1 }" 2>nul
set "UPD_RESULT=%errorlevel%"
if exist "%AFW_ARCHIVE%" del /q "%AFW_ARCHIVE%" >nul 2>nul
if exist "%AFW_EXTRACT%" rmdir /s /q "%AFW_EXTRACT%" >nul 2>nul
if not "%UPD_RESULT%"=="0" (
    echo Download or install failed.
    exit /b 1
)
set "GAME_EXE=%GAME_DIR%\A_Forgotten_Lost_World.exe"
set "FOUND=1"
echo Game updated to %UPDATE_TAG%.
exit /b 0

:CHECK_VC_RUNTIME
if exist "%GAME_DIR%\vcruntime140.dll" exit /b 0
if exist "%WINDIR%\System32\vcruntime140.dll" exit /b 0
if exist "%WINDIR%\SysWOW64\vcruntime140.dll" exit /b 0
echo.
echo Microsoft Visual C++ Runtime (vcruntime140.dll) was not found.
set "ANSWER="
set /p "ANSWER=Download and install the official Microsoft package? [y/n]: "
if /I not "%ANSWER%"=="y" exit /b 0
set "VC_INSTALLER=%TEMP%\afw_vc_redist_x64.exe"
echo Downloading from microsoft.com...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri 'https://aka.ms/vs/17/release/vc_redist.x64.exe' -OutFile (Join-Path $env:TEMP 'afw_vc_redist_x64.exe') -TimeoutSec 300; exit 0 } catch { exit 1 }" >nul 2>nul
if errorlevel 1 (
    echo Could not download the installer.
    exit /b 0
)
start /wait "" "%VC_INSTALLER%" /install /passive /norestart
del /q "%VC_INSTALLER%" >nul 2>nul
exit /b 0

:INSTALL_GODOT
if not exist "%PROJECT_DIR%project.godot" exit /b 1
echo.
set "ANSWER="
set /p "ANSWER=Godot 4 not found. Download Godot for this project (about 60 MB)? [y/n]: "
if /I not "%ANSWER%"=="y" exit /b 1
set "AFW_PROJECT_FILE=%PROJECT_DIR%project.godot"
set "AFW_ENGINE_DIR=%ROOT_DIR%.godot-engine"
echo Downloading Godot...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12; $ver=$null; $m=Select-String -Path $env:AFW_PROJECT_FILE -Pattern 'PackedStringArray\(.(\d+\.\d+)' | Select-Object -First 1; if ($m) { $ver=$m.Matches[0].Groups[1].Value }; if ($ver) { $tag=$ver+'-stable' } else { $tag=(Invoke-RestMethod -UseBasicParsing -Uri 'https://api.github.com/repos/godotengine/godot/releases/latest' -Headers @{'User-Agent'='A-Forgotten-Lost-World'} -TimeoutSec 20).tag_name }; $url='https://github.com/godotengine/godot/releases/download/'+$tag+'/Godot_v'+$tag+'_win64.exe.zip'; $zip=Join-Path $env:TEMP 'afw_godot.zip'; Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $zip -TimeoutSec 900; New-Item -ItemType Directory -Force -Path $env:AFW_ENGINE_DIR | Out-Null; Expand-Archive -LiteralPath $zip -DestinationPath $env:AFW_ENGINE_DIR -Force; $exe=Get-ChildItem -LiteralPath $env:AFW_ENGINE_DIR -Filter 'Godot_v*_win64.exe' | Where-Object { $_.Name -notmatch 'console' } | Select-Object -First 1; if (-not $exe) { throw 'Godot exe not found' }; Copy-Item -LiteralPath $exe.FullName -Destination (Join-Path $env:AFW_ENGINE_DIR 'godot.exe') -Force; Remove-Item -LiteralPath $zip -Force; exit 0 } catch { Write-Error $_; exit 1 }" 2>nul
if errorlevel 1 echo Could not download Godot.
exit /b 0
