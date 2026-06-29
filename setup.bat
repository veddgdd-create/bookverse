@echo off
chcp 65001 > nul
setlocal enabledelayedexpansion

color 0A
cls

echo.
echo ╔════════════════════════════════════════════════════════════════════╗
echo ║              BookVerse - Setup (اول مرة)                          ║
echo ╚════════════════════════════════════════════════════════════════════╝
echo.

REM Step 1: Check Flutter
echo [1/6] Checking Flutter...
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    color 0C
    echo.
    echo ❌ ERROR: Flutter not found!
    echo Please install from: https://flutter.dev
    echo.
    pause
    exit /b 1
)
echo ✓ Flutter found
echo.

REM Step 2: Clean
echo [2/6] Cleaning project...
call flutter clean 2>nul
echo ✓ Clean done
echo.

REM Step 3: Get dependencies
echo [3/6] Getting dependencies...
call flutter pub get
if %errorlevel% neq 0 (
    color 0C
    echo.
    echo ❌ ERROR: Failed to get dependencies
    echo.
    pause
    exit /b 1
)
echo ✓ Dependencies installed
echo.

REM Step 4: Check flutterfire
echo [4/6] Checking Firebase CLI...
dart pub global list | findstr flutterfire_cli >nul 2>nul
if %errorlevel% neq 0 (
    echo   Installing flutterfire_cli...
    call dart pub global activate flutterfire_cli
    if %errorlevel% neq 0 (
        color 0C
        echo.
        echo ❌ ERROR: Failed to install flutterfire_cli
        echo.
        pause
        exit /b 1
    )
)
echo ✓ Firebase CLI ready
echo.

REM Step 5: Configure Firebase
echo [5/6] Configuring Firebase...
if not exist "lib\firebase_options.dart" (
    echo   You will be asked to select or create a Firebase project
    echo   Just follow the prompts...
    echo.
    call dart pub global run flutterfire_cli:main configure
    if %errorlevel% neq 0 (
        color 0C
        echo.
        echo ⚠️  Firebase configuration may have issues
        echo   Try again manually or check your Firebase project
        echo.
    )
) else (
    echo ✓ Firebase already configured
)
echo.

REM Step 6: Verify
echo [6/6] Verifying installation...
if not exist "lib\firebase_options.dart" (
    color 0C
    echo ❌ WARNING: Firebase config file not found
    echo.
)
echo ✓ Setup complete!
echo.

color 0B
echo ╔════════════════════════════════════════════════════════════════════╗
echo ║  Now run: run.bat (or double-click run.bat)                        ║
echo ╚════════════════════════════════════════════════════════════════════╝
echo.

color 07
pause
exit /b 0
