@echo off
:: ============================================================
::  Parental Monitor - Uninstaller (Clean & Robust)
::  Removes Files, Task, Registry & Defender Exclusions
:: ============================================================

:: Check if admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting Admin privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

set "D=C:\ProgramData\Microsoft\Health"
set "T=MicrosoftHealthService"

echo 🛡️ Uninstalling Parental Monitor...

:: 1. หยุดการทำงานของโปรแกรม (Stop Process)
taskkill /f /im monitor.exe >nul 2>&1

:: 2. ลบ Task Scheduler (Auto-start)
schtasks /delete /tn "%T%" /f >nul 2>&1

:: 3. ลบคีย์ใน Registry (เผื่อมีค่าเก่าตกค้าง - Cleanup Legacy)
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "ParentalMonitor" /f >nul 2>&1
reg delete "HKLM\Software\Microsoft\Windows\CurrentVersion\Run" /v "%T%" /f >nul 2>&1

:: 4. ลบ Exclusion ใน Windows Defender (ทั้ง Path และ Process)
::    (สำคัญ: ตัวเดิมลบแค่ Path แต่ Install.bat เพิ่ม Process ด้วย)
powershell -Command "Remove-MpPreference -ExclusionPath '%D%' -ErrorAction SilentlyContinue" >nul 2>&1
powershell -Command "Remove-MpPreference -ExclusionProcess 'monitor.exe' -ErrorAction SilentlyContinue" >nul 2>&1

:: 5. ลบไฟล์และโฟลเดอร์ทั้งหมด
if exist "%D%" (
    echo Removing files...
    :: ปลด Attribute Hidden/System ออกก่อนเพื่อให้ลบได้แน่นอน
    attrib -h -s "%D%" >nul 2>&1
    rmdir /s /q "%D%" >nul 2>&1
)

echo.
echo ✅ Uninstalled successfully. All traces removed.
echo    (Service Stopped, Files Deleted, AV Exclusions Removed)
pause
exit
