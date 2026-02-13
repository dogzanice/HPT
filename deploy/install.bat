@echo off
:: ============================================================
::  Parental Monitor - Installer (Debug Version)
::  ติดตั้งที่ C:\HPT เพื่อทดสอบระบบ
:: ============================================================

:: --- Auto-Elevate to Administrator ---
>nul 2>&1 "%SYSTEMROOT%\system32\cacls.exe" "%SYSTEMROOT%\system32\config\system"
if '%errorlevel%' NEQ '0' (
    echo Requesting admin privileges...
    goto UACPrompt
) else ( goto gotAdmin )

:UACPrompt
    echo Set UAC = CreateObject^("Shell.Application"^) > "%temp%\getadmin.vbs"
    echo UAC.ShellExecute "%~s0", "", "", "runas", 1 >> "%temp%\getadmin.vbs"
    "%temp%\getadmin.vbs"
    exit /B

:gotAdmin
    if exist "%temp%\getadmin.vbs" ( del "%temp%\getadmin.vbs" )
    pushd "%CD%"
    CD /D "%~dp0"

:: --- Configuration ---
set "SERVICE_NAME=HPTMonitor"
set "DISPLAY_NAME=Parental Monitor"
set "INSTALL_PATH=C:\HPT"
set "SOURCE_DIR=%~dp0"

:: --- Stop existing instance ---
taskkill /f /im monitor.exe >nul 2>&1
schtasks /delete /tn "%SERVICE_NAME%" /f >nul 2>&1

:: --- Create install directory ---
if not exist "%INSTALL_PATH%" mkdir "%INSTALL_PATH%"

:: --- Copy files ---
copy /y "%SOURCE_DIR%monitor.exe" "%INSTALL_PATH%\monitor.exe" >nul 2>&1
copy /y "%SOURCE_DIR%config.json" "%INSTALL_PATH%\config.json" >nul 2>&1

:: --- Create logs directory ---
if not exist "%INSTALL_PATH%\logs" mkdir "%INSTALL_PATH%\logs"

:: --- DO NOT HIDE (for debug) ---
:: attrib +h +s "%INSTALL_PATH%" >nul 2>&1

:: --- Add Windows Defender exclusion ---
powershell -Command "Add-MpPreference -ExclusionPath '%INSTALL_PATH%'" >nul 2>&1
powershell -Command "Add-MpPreference -ExclusionProcess 'monitor.exe'" >nul 2>&1

:: --- Create Scheduled Task (User Logon) ---
schtasks /create /tn "%SERVICE_NAME%" /tr "\"%INSTALL_PATH%\monitor.exe\"" /sc onlogon /rl highest /f /ru "SYSTEM" >nul 2>&1

:: --- Start monitor now (visible console for debug if possible? no, hidden is default) ---
start "" /B "%INSTALL_PATH%\monitor.exe"

:: NO CLEANUP (for debug - keep the installer)
echo.
echo ============================================================
echo  ✅ ติดตั้งเสร็จสมบูรณ์ที่: %INSTALL_PATH%
echo ============================================================
echo.
echo  ขณะนี้ monitor.exe กำลังทำงาน...
echo  หากยังไม่ทำงาน ให้ตรวจสอบไฟล์ log ที่:
echo  %INSTALL_PATH%\monitor_debug.log
echo.
pause
