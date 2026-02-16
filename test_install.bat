@echo off
:: ============================================================
::  TEST MODE - Parental Monitor
::  ไม่ลบไฟล์ ไม่สร้าง Auto-start
:: ============================================================

:: Check if admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"

set "D=C:\HPT_TEST"
set "SRC=%~dp0deploy"

echo.
echo ============================================================
echo   TEST MODE - Parental Monitor
echo   Install to: %D%
echo ============================================================
echo.

:: Stop old
echo [1] Stopping old monitor...
taskkill /f /im monitor.exe >nul 2>&1

:: Create directory
echo [2] Creating directory...
mkdir "%D%" >nul 2>&1
mkdir "%D%\logs" >nul 2>&1

:: Defender exclusion
echo [3] Adding Defender exclusion...
powershell -WindowStyle Hidden -Command "Add-MpPreference -ExclusionPath '%D%'" >nul 2>&1

:: Copy files
echo [4] Copying files...
copy /y "%SRC%\monitor.exe" "%D%\monitor.exe"
copy /y "%SRC%\config.json" "%D%\config.json"

:: Start monitor
echo [5] Starting monitor...
start "" "%D%\monitor.exe"

echo.
echo ============================================================
echo   Done! Monitor is running at %D%
echo ============================================================
echo.
echo   To stop:      taskkill /F /IM monitor.exe
echo   Debug log:    %D%\key_debug.log
echo   To cleanup:   rmdir /s /q %D%
echo.
pause
