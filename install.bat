@echo off
chcp 65001 > nul
echo ============================================================
echo  🛡️  Parental Monitor - Installation Script
echo ============================================================
echo.

:: ตรวจสอบสิทธิ์ Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ❌ กรุณารัน script นี้ในฐานะ Administrator
    echo    คลิกขวาที่ไฟล์ ^> Run as administrator
    echo.
    pause
    exit /b 1
)

echo ✅ สิทธิ์ Administrator: ตรวจสอบแล้ว
echo.

:: กำหนด path
set "INSTALL_DIR=%~dp0"
set "MONITOR_EXE=%INSTALL_DIR%dist\monitor.exe"
set "MONITOR_PY=%INSTALL_DIR%monitor.py"
set "TASK_NAME=ParentalMonitorService"

:: ตรวจสอบว่ามี exe หรือ py
if exist "%MONITOR_EXE%" (
    set "RUN_CMD=%MONITOR_EXE%"
    echo 📦 พบไฟล์ monitor.exe - จะใช้ไฟล์ exe
) else (
    :: ตรวจสอบ Python
    where pythonw >nul 2>&1
    if %errorLevel% neq 0 (
        echo ❌ ไม่พบ Python - กรุณาติดตั้ง Python ก่อน
        echo    หรือ build เป็น exe ด้วย build.bat
        pause
        exit /b 1
    )
    set "RUN_CMD=pythonw "%MONITOR_PY%""
    echo 🐍 ใช้ Python script mode
)
echo.

:: ลบ Task เดิม (ถ้ามี)
echo 🗑️  ลบ scheduled task เดิม (ถ้ามี)...
schtasks /delete /tn "%TASK_NAME%" /f >nul 2>&1

:: สร้าง Scheduled Task
echo 📅 สร้าง Scheduled Task...
echo    - ชื่อ Task: %TASK_NAME%
echo    - ทำงานเมื่อ: User Logon
echo    - สิทธิ์: Highest
echo.

if exist "%MONITOR_EXE%" (
    schtasks /create /tn "%TASK_NAME%" /tr "\"%MONITOR_EXE%\"" /sc onlogon /rl highest /f /ru "%USERNAME%" 2>nul
) else (
    schtasks /create /tn "%TASK_NAME%" /tr "pythonw \"%MONITOR_PY%\"" /sc onlogon /rl highest /f /ru "%USERNAME%" 2>nul
)

if %errorLevel% equ 0 (
    echo ✅ สร้าง Scheduled Task สำเร็จ!
) else (
    echo ❌ ไม่สามารถสร้าง Scheduled Task ได้
    echo    ลองรัน script อีกครั้งในฐานะ Administrator
    pause
    exit /b 1
)

echo.

:: ซ่อน folder (optional)
echo 🔒 ซ่อนไฟล์ log...
if not exist "%INSTALL_DIR%logs" mkdir "%INSTALL_DIR%logs"
attrib +h "%INSTALL_DIR%logs" >nul 2>&1
attrib +h "%INSTALL_DIR%monitor_debug.log" >nul 2>&1

:: เพิ่มเข้า Windows Defender exclusion (เพื่อไม่ให้ถูกบล็อก)
echo 🛡️  เพิ่ม exclusion ใน Windows Defender...
powershell -Command "Add-MpPreference -ExclusionPath '%INSTALL_DIR%'" >nul 2>&1

:: เริ่มรัน monitor ทันที
echo.
echo 🚀 เริ่มรัน Parental Monitor...
if exist "%MONITOR_EXE%" (
    start "" "%MONITOR_EXE%"
) else (
    start "" pythonw "%MONITOR_PY%"
)

echo.
echo ============================================================
echo  ✅ ติดตั้งเสร็จสมบูรณ์!
echo ============================================================
echo.
echo  📋 สรุป:
echo    • Monitor จะทำงานอัตโนมัติเมื่อเปิดเครื่อง
echo    • Log จะถูกเก็บที่: %INSTALL_DIR%logs\
echo    • การแจ้งเตือนจะส่งผ่าน Telegram/Discord (ถ้าตั้งค่าไว้)
echo.
echo  📝 หมายเหตุ:
echo    • รัน setup_telegram.py เพื่อตั้งค่า Telegram Bot
echo    • รัน uninstall.bat เพื่อถอนการติดตั้ง
echo    • แก้ไข config.json เพื่อปรับการตั้งค่า
echo.
pause
