@echo off
setlocal
set "PROJECT_DIR=%~dp0"

if exist "%PROJECT_DIR%builds\windows\A_Forgotten_Lost_World.exe" (
    echo Запускаю готовую игру для Windows...
    start "" /D "%PROJECT_DIR%builds\windows" "%PROJECT_DIR%builds\windows\A_Forgotten_Lost_World.exe"
    exit /b 0
)

if exist "%PROJECT_DIR%A_Forgotten_Lost_World.exe" (
    echo Запускаю готовую игру для Windows...
    start "" /D "%PROJECT_DIR%" "%PROJECT_DIR%A_Forgotten_Lost_World.exe"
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
echo Установите Godot 4 либо распакуйте готовую сборку игры в папку builds\windows.
pause
exit /b 1
