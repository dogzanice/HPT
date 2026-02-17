@echo off
chcp 65001 > nul
echo 🔨 Rebuilding monitor.exe...

:: Kill running instances
taskkill /f /im monitor.exe >nul 2>&1
timeout /t 1 /nobreak >nul

:: Build
pyinstaller --noconfirm --onefile --noconsole ^
    --name "monitor" ^
    --hidden-import "pynput.keyboard._win32" ^
    --hidden-import "pynput.mouse._win32" ^
    --hidden-import "pynput._util.win32" ^
    --hidden-import "pynput._util" ^
    --hidden-import "pynput.keyboard" ^
    --hidden-import "pynput.mouse" ^
    --clean ^
    monitor.py

if %errorLevel% neq 0 (
    echo ❌ Build Failed!
    exit /b 1
)

:: Deploy
if not exist "deploy" mkdir "deploy"
copy /y "dist\monitor.exe" "deploy\monitor.exe" >nul 2>&1
copy /y "config.json" "deploy\config.json" >nul 2>&1

echo ✅ Rebuild Complete!
exit /b 0
