@echo off
chcp 65001 >nul
setlocal EnableExtensions
set "PROJECT_DIR=%~dp0"
set "GAME_DIR=%PROJECT_DIR%"
set "GAME_EXE=%PROJECT_DIR%A_Forgotten_Lost_World.exe"

if exist "%PROJECT_DIR%builds\windows\A_Forgotten_Lost_World.exe" (
    set "GAME_DIR=%PROJECT_DIR%builds\windows"
    set "GAME_EXE=%PROJECT_DIR%builds\windows\A_Forgotten_Lost_World.exe"
)

call :CHECK_UPDATE

if exist "%GAME_EXE%" (
    call :CHECK_VC_RUNTIME
    echo Запускаю игру для Windows...
    start "" /D "%GAME_DIR%" "%GAME_EXE%"
    exit /b 0
)

where godot4.exe >nul 2>nul
if not errorlevel 1 (
    echo Запускаю проект через Godot 4...
    godot4.exe --path "%PROJECT_DIR%"
    exit /b %errorlevel%
)

where godot.exe >nul 2>nul
if not errorlevel 1 (
    echo Запускаю проект через Godot...
    godot.exe --path "%PROJECT_DIR%"
    exit /b %errorlevel%
)

echo ОШИБКА: Не найден исполняемый файл игры или Godot 4.
echo Установите Godot 4 или распакуйте сборку игры рядом со скриптом.
pause
exit /b 1

:CHECK_UPDATE
set "RELEASE_INFO=%TEMP%\afw_release_%RANDOM%.txt"
set "AFW_GAME_DIR=%GAME_DIR%"
set "AFW_RELEASE_INFO=%RELEASE_INFO%"
if exist "%RELEASE_INFO%" del /q "%RELEASE_INFO%" >nul 2>nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $r=Invoke-RestMethod -Uri 'https://api.github.com/repos/dizer6143-dot/Game-2d-Sandbox-name-a-forgotten-lost-world-/releases/latest' -Headers @{'User-Agent'='A-Forgotten-Lost-World'} -TimeoutSec 12; $installed='v0.5'; $vf=Join-Path $env:AFW_GAME_DIR '.game-version'; if (Test-Path $vf) { $installed=(Get-Content -Raw $vf).Trim() }; $cur=[version]($installed.TrimStart('v')); $latest=[version]($r.tag_name.TrimStart('v')); $a=$r.assets | Where-Object { $_.name -match '^A_Forgotten_Lost_World_v[0-9.]+_Windows\.zip$' } | Select-Object -First 1; if ($a -and $latest -gt $cur) { Set-Content -LiteralPath $env:AFW_RELEASE_INFO -Value ($r.tag_name + '|' + $a.browser_download_url) -Encoding ascii } } catch {}" >nul 2>nul
if not exist "%RELEASE_INFO%" exit /b 0
set "UPDATE_TAG="
set "UPDATE_URL="
set /p "UPDATE_TAG="<"%RELEASE_INFO%"
for /f "usebackq skip=1 delims=" %%A in ("%RELEASE_INFO%") do if not defined UPDATE_URL set "UPDATE_URL=%%A"
del /q "%RELEASE_INFO%" >nul 2>nul
if not defined UPDATE_URL exit /b 0

echo.
set "ANSWER="
set /p "ANSWER=Доступна версия %UPDATE_TAG%. Скачать и обновить игру? [д/y]: "
if /I "%ANSWER%"=="д" goto DOWNLOAD_UPDATE
if /I "%ANSWER%"=="y" goto DOWNLOAD_UPDATE
echo Обновление пропущено; запускается текущая версия.
exit /b 0

:DOWNLOAD_UPDATE
set "AFW_UPDATE_URL=%UPDATE_URL%"
set "AFW_ARCHIVE=%TEMP%\afw_update_%RANDOM%.zip"
set "AFW_EXTRACT=%TEMP%\afw_update_%RANDOM%"
echo Скачиваю архив обновления...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { Invoke-WebRequest -Uri $env:AFW_UPDATE_URL -OutFile $env:AFW_ARCHIVE -TimeoutSec 120; Expand-Archive -LiteralPath $env:AFW_ARCHIVE -DestinationPath $env:AFW_EXTRACT -Force; $exe=Join-Path $env:AFW_EXTRACT 'A_Forgotten_Lost_World.exe'; if (!(Test-Path $exe)) { throw 'В архиве отсутствует исполняемый файл игры.' }; Copy-Item -LiteralPath $exe -Destination (Join-Path $env:AFW_GAME_DIR 'A_Forgotten_Lost_World.exe') -Force; Set-Content -LiteralPath (Join-Path $env:AFW_GAME_DIR '.game-version') -Value '%UPDATE_TAG%' -Encoding ascii; exit 0 } catch { Write-Error $_; exit 1 }" 2>nul
if errorlevel 1 (
    echo Не удалось скачать или установить обновление; запускается текущая версия.
) else (
    set "GAME_EXE=%GAME_DIR%\A_Forgotten_Lost_World.exe"
    echo Игра обновлена до %UPDATE_TAG%.
)
if exist "%AFW_ARCHIVE%" del /q "%AFW_ARCHIVE%" >nul 2>nul
if exist "%AFW_EXTRACT%" rmdir /s /q "%AFW_EXTRACT%" >nul 2>nul
exit /b 0

:CHECK_VC_RUNTIME
if exist "%GAME_DIR%\vcruntime140.dll" exit /b 0
if exist "%WINDIR%\System32\vcruntime140.dll" exit /b 0
if exist "%WINDIR%\SysWOW64\vcruntime140.dll" exit /b 0
where vcruntime140.dll >nul 2>nul
if not errorlevel 1 exit /b 0
echo.
echo Не найдена библиотека Microsoft Visual C++ Runtime (vcruntime140.dll).
set "ANSWER="
set /p "ANSWER=Скачать и установить официальный пакет Microsoft Visual C++ Runtime? [д/y]: "
if /I not "%ANSWER%"=="д" if /I not "%ANSWER%"=="y" (
    echo Установка пропущена; пробую запустить текущую игру.
    exit /b 0
)
set "VC_INSTALLER=%TEMP%\afw_vc_redist_x64.exe"
echo Скачиваю официальный установщик с сайта Microsoft...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { Invoke-WebRequest -Uri 'https://aka.ms/vs/17/release/vc_redist.x64.exe' -OutFile (Join-Path $env:TEMP 'afw_vc_redist_x64.exe') -TimeoutSec 120; exit 0 } catch { exit 1 }" >nul 2>nul
if errorlevel 1 (
    echo Не удалось скачать установщик; пробую запустить текущую игру.
    exit /b 0
)
echo Запускаю установщик Microsoft Visual C++ Runtime...
start /wait "" "%VC_INSTALLER%" /install /passive /norestart
del /q "%VC_INSTALLER%" >nul 2>nul
exit /b 0
