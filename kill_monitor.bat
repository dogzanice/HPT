@echo off
:: Check if admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Admin privileges to kill monitor.exe...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"
echo Killing monitor.exe...
taskkill /F /IM monitor.exe
echo Done.
timeout /t 3
