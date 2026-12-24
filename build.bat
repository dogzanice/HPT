@echo off
chcp 65001 > nul
echo ============================================================
echo  🛡️  Parental Monitor - Build ^& Package
echo  สร้าง Deployment Package แบบ One-Click
echo ============================================================
echo.

:: ตรวจสอบ Python
where python >nul 2>&1
if %errorLevel% neq 0 (
    echo ❌ ไม่พบ Python - กรุณาติดตั้ง Python ก่อน
    pause
    exit /b 1
)

cd /d "%~dp0"

:: ติดตั้ง dependencies
echo 📦 [1/4] ติดตั้ง dependencies...
pip install pynput psutil requests pyinstaller pycryptodomex pywin32 Pillow opencv-python-headless --quiet 2>nul
echo ✅ Dependencies พร้อม
echo.

:: Build exe
echo 🔨 [2/4] กำลัง build monitor.exe... (1-3 นาที)
echo.

:: Kill running instances to unlock file
taskkill /f /im monitor.exe >nul 2>&1
timeout /t 2 /nobreak >nul


pyinstaller --noconfirm --onefile --noconsole ^
    --noupx ^
    --version-file "version_info.txt" ^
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
    echo.
    echo ❌ Build ไม่สำเร็จ! ตรวจสอบ error ด้านบน
    pause
    exit /b 1
)

echo.
echo ✅ Build สำเร็จ!
echo.

:: สร้าง deploy folder
echo 📁 [3/4] สร้าง Deployment Package...

if not exist "deploy" mkdir "deploy"
copy /y "dist\monitor.exe" "deploy\monitor.exe" >nul 2>&1
copy /y "config.json" "deploy\config.json" >nul 2>&1

echo ✅ Deployment Package พร้อม!
echo.

:: สรุป
echo 📋 [4/4] สรุป
echo.
echo ============================================================
echo  ✅ สร้าง Deployment Package สำเร็จ!
echo ============================================================
echo.
echo  📁 โฟลเดอร์: %~dp0deploy\
echo  📄 ไฟล์ทั้งหมด:
echo     • monitor.exe   - ตัวโปรแกรม
echo     • config.json   - การตั้งค่า (มี Telegram token)
echo     • install.bat   - ตัวติดตั้ง (คลิกเดียว!)
echo.
echo  🚀 วิธีใช้:
echo     1. คัดลอกโฟลเดอร์ 'deploy' ไปเครื่องลูก
echo        (ใส่ USB หรือส่งผ่าน Network)
echo     2. ดับเบิลคลิก install.bat ในเครื่องลูก
echo     3. เสร็จ! Monitor จะทำงานอัตโนมัติ
echo.
echo  ⚠️ หมายเหตุ:
echo     • install.bat จะขอสิทธิ์ Admin อัตโนมัติ
echo     • หลังติดตั้ง ไฟล์จะถูกลบ (self-cleanup)
echo     • Monitor ซ่อนอยู่ที่ C:\ProgramData\Microsoft\Health\
echo.
pause
