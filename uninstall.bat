@echo off
:: ============================================================
::  Windows System Health Monitor - Uninstaller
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

chcp 65001 > nul
echo ============================================================
echo  Parental Monitor - Uninstaller
echo ============================================================
echo.

set "SERVICE_NAME=WinHealthMonitor"
set "INSTALL_PATH=C:\ProgramData\Microsoft\Health"

:: หยุดโปรเซส
echo [1/4] Stopping monitor...
taskkill /f /im monitor.exe >nul 2>&1
echo Done.

:: ลบ Scheduled Task
echo [2/4] Removing scheduled task...
schtasks /delete /tn "%SERVICE_NAME%" /f >nul 2>&1
echo Done.

:: ลบ Registry entry
echo [3/4] Removing registry entry...
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "%SERVICE_NAME%" /f >nul 2>&1
echo Done.

:: ลบ Windows Defender exclusion
echo [4/4] Removing Defender exclusion...
powershell -Command "Remove-MpPreference -ExclusionPath '%INSTALL_PATH%'" >nul 2>&1
powershell -Command "Remove-MpPreference -ExclusionProcess 'monitor.exe'" >nul 2>&1
echo Done.

:: ลบไฟล์
echo.
set /p "DEL_ALL=Delete all files including logs? (y/n): "
if /i "%DEL_ALL%"=="y" (
    attrib -h -s "%INSTALL_PATH%" >nul 2>&1
    rmdir /s /q "%INSTALL_PATH%" 2>nul
    echo Deleted: %INSTALL_PATH%
) else (
    attrib -h -s "%INSTALL_PATH%" >nul 2>&1
    del /f /q "%INSTALL_PATH%\monitor.exe" >nul 2>&1
    del /f /q "%INSTALL_PATH%\config.json" >nul 2>&1
    del /f /q "%INSTALL_PATH%\monitor_debug.log" >nul 2>&1
    echo Program files deleted. Logs preserved at %INSTALL_PATH%\logs\
)

echo.
echo ============================================================
echo  Uninstallation complete.
echo ============================================================
echo.
pause
