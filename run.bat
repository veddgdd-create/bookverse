@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

color 0A
cls

echo.
echo ╔════════════════════════════════════════════════════════════════════╗
echo ║                      BookVerse - Running                           ║
echo ╚════════════════════════════════════════════════════════════════════╝
echo.

REM Check Flutter
echo [1/4] Checking Flutter installation...
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    color 0C
    echo.
    echo ❌ ERROR: Flutter not found!
    echo.
    echo Please install Flutter from: https://flutter.dev/docs/get-started/install
    echo.
    pause
    exit /b 1
)
echo ✓ Flutter found
echo.

REM Check pub get
echo [2/4] Checking dependencies...
if not exist "pubspec.lock" (
    echo   Running: flutter pub get
    call flutter pub get
    if %errorlevel% neq 0 (
        color 0C
        echo.
        echo ❌ ERROR: Failed to get dependencies
        echo.
        pause
        exit /b 1
    )
)
echo ✓ Dependencies OK
echo.

REM Check Firebase config
echo [3/4] Checking Firebase configuration...
if not exist "lib\firebase_options.dart" (
    color 0C
    echo.
    echo ❌ ERROR: Firebase not configured
    echo.
    echo Running setup...
    call setup.bat
    exit /b 0
)
echo ✓ Firebase configured
echo.

REM Check device
echo [4/4] Checking connected devices...
flutter devices > temp_devices.txt 2>&1
type temp_devices.txt
del temp_devices.txt

echo.
echo ✓ Starting BookVerse...
echo.

call flutter run

color 07
pause
exit /b 0
