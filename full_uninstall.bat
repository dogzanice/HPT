@echo off
chcp 65001 > nul
echo ============================================================
echo  🛡️  Parental Monitor - Full Uninstaller
echo ============================================================
echo.

:: ตรวจสอบสิทธิ์ Administrator
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ❌ กรุณารัน script นี้ในฐานะ Administrator
    echo    กำลังพยายามขอสิทธิ์...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

set "INSTALL_DIR=%~dp0"
set "TASK_NAME=ParentalMonitorService"

echo 🛑 กำลังหยุดการทำงานของโปรแกรม...
taskkill /f /im monitor.exe >nul 2>&1

echo 🗑️ กำลังลบ Scheduled Task...
schtasks /delete /tn "%TASK_NAME%" /f >nul 2>&1

echo 🛡️ กำลังลบ Exclusion ใน Windows Defender...
powershell -Command "Remove-MpPreference -ExclusionPath '%INSTALL_DIR%'" >nul 2>&1

echo 📂 กำลังทำความสะอาดไฟล์ที่สร้างจากการติดตั้ง...
attrib -h "%INSTALL_DIR%logs" >nul 2>&1
attrib -h "%INSTALL_DIR%monitor_debug.log" >nul 2>&1
if exist "%INSTALL_DIR%dist" (
    echo    - ลบโฟลเดอร์ dist...
    rmdir /s /q "%INSTALL_DIR%dist" >nul 2>&1
)
if exist "%INSTALL_DIR%build" (
    echo    - ลบโฟลเดอร์ build...
    rmdir /s /q "%INSTALL_DIR%build" >nul 2>&1
)

echo.
echo ============================================================
echo  ✅ ถอนการติดตั้งเสร็จสมบูรณ์!
echo ============================================================
echo.
pause
