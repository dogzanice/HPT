@echo off
:: ============================================================
::  Parental Monitor - Uninstaller
::  Double-click to uninstall. Auto-elevates.
:: ============================================================

:: Check if admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: === ELEVATED ===
cd /d "%~dp0"

set "D=C:\ProgramData\Microsoft\Health"
set "T=MicrosoftHealthService"

echo.
echo ============================================================
echo   Parental Monitor - Uninstaller
echo ============================================================
echo.

:: Stop process
echo [1/5] Stopping monitor...
taskkill /f /im monitor.exe >nul 2>&1

:: Remove Scheduled Task
echo [2/5] Removing scheduled task...
schtasks /delete /tn "%T%" /f >nul 2>&1

:: Remove Registry
echo [3/5] Removing registry entries...
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" /v "%T%" /f >nul 2>&1

:: Remove Defender exclusion
echo [4/5] Removing Defender exclusion...
powershell -Command "Remove-MpPreference -ExclusionPath '%D%'; Remove-MpPreference -ExclusionProcess 'monitor.exe'" >nul 2>&1

:: Unhide and delete files
echo [5/5] Deleting files...
attrib -h -s "%D%" >nul 2>&1
rmdir /s /q "%D%" >nul 2>&1

echo.
echo ============================================================
echo   Uninstall complete!
echo ============================================================
echo.
pause
