@echo off
chcp 65001 > nul
cls

echo.
echo ╔════════════════════════════════════════════════════════════════════╗
echo ║         BookVerse - Install Dependencies (أول مرة)                ║
echo ╚════════════════════════════════════════════════════════════════════╝
echo.

where flutter >nul 2>nul
if %errorlevel% neq 0 (
    color 0C
    echo ❌ Flutter not installed!
    echo Get it from: https://flutter.dev
    pause
    exit /b 1
)

echo ⏳ Installing Flutter dependencies...
echo This may take a minute...
echo.

call flutter pub get

if %errorlevel% neq 0 (
    color 0C
    echo.
    echo ❌ Error installing dependencies
    pause
    exit /b 1
)

echo.
echo ✓ Dependencies installed!
echo.
echo ⏳ Starting app...
echo.

call flutter run

pause
