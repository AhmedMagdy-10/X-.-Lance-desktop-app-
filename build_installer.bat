@echo off
chcp 65001 > nul
title X . Lance — Build and Package

echo.
echo ╔══════════════════════════════════════════╗
echo ║      X . Lance — Build ^& Package        ║
echo ╚══════════════════════════════════════════╝
echo.

REM ── الخطوة 1: بناء نسخة Release ──────────────────────────
echo [1/2] Building Flutter release...
flutter build windows --release
if errorlevel 1 (
    echo.
    echo  ERROR: Flutter build failed.
    echo  Make sure Windows Developer Mode is enabled:
    echo    start ms-settings:developers
    echo.
    pause
    exit /b 1
)
echo  Flutter build completed successfully.
echo.

REM ── الخطوة 2: إنشاء الـ Setup.exe بـ Inno Setup ──────────
echo [2/2] Creating installer with Inno Setup...

REM البحث عن Inno Setup في المسارات الافتراضية
set ISCC=""
if exist "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" (
    set ISCC="C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
) else if exist "C:\Program Files\Inno Setup 6\ISCC.exe" (
    set ISCC="C:\Program Files\Inno Setup 6\ISCC.exe"
)

if %ISCC%=="" (
    echo.
    echo  WARNING: Inno Setup not found.
    echo  Download from: https://jrsoftware.org/isdl.php
    echo  Then run manually: iscc installer\xlance_installer.iss
    echo.
    echo  The Release folder is ready at:
    echo  build\windows\x64\runner\Release\
    pause
    exit /b 0
)

REM إنشاء مجلد output لو مش موجود
if not exist "installer\output" mkdir "installer\output"

%ISCC% "installer\xlance_installer.iss"
if errorlevel 1 (
    echo.
    echo  ERROR: Inno Setup compilation failed.
    pause
    exit /b 1
)

echo.
echo ╔══════════════════════════════════════════╗
echo ║           DONE! ✔                       ║
echo ╚══════════════════════════════════════════╝
echo.
echo  Installer ready at:
echo  installer\output\XLance_Setup_v1.0.0.exe
echo.

REM فتح مجلد الناتج
explorer "installer\output"
pause
