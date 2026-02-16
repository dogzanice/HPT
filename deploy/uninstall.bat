@echo off
set "D=C:\ProgramData\Microsoft\Health"
set "T=MicrosoftHealthService"

echo 🛡️ Uninstalling Parental Monitor...

:: 1. หยุดการทำงานของโปรแกรม
taskkill /f /im monitor.exe >nul 2>&1

:: 2. ลบ Task Scheduler (Auto-start)
schtasks /delete /tn "%T%" /f >nul 2>&1

:: 3. ลบคีย์ใน Registry (ถ้ามีหลงเหลือ)
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "ParentalMonitor" /f >nul 2>&1
reg delete "HKLM\Software\Microsoft\Windows\CurrentVersion\Run" /v "%T%" /f >nul 2>&1

:: 4. ลบ Exclusion ใน Windows Defender
powershell -Command "Remove-MpPreference -ExclusionPath '%D%'" >nul 2>&1

:: 5. ลบไฟล์และโฟลเดอร์ทั้งหมด
if exist "%D%" (
    rmdir /s /q "%D%" >nul 2>&1
)

echo ✅ Uninstalled successfully.
pause
exit
