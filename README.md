# 🛡️ Parental Monitor (HPT - Hidden Parental Tracker)

โปรแกรมเฝ้าระวังการใช้งานคอมพิวเตอร์ของเด็ก สำหรับผู้ปกครองที่ต้องการปกป้องบุตรหลานจาก **Cyberbullying**

## ✨ ฟีเจอร์หลัก

| ฟีเจอร์ | รายละเอียด |
|---------|-----------|
| ⌨️ **Keystroke Monitoring** | จับการกดแป้นพิมพ์ทุกตัวอักษร พร้อมจัดกลุ่มตามหน้าต่างและช่วงเวลา |
| 🖥️ **Active Window Tracking** | บันทึกชื่อหน้าต่าง, ชื่อโปรแกรม, และ path ของโปรเซส |
| 🚨 **Risk Detection** | ตรวจจับคำสุ่มเสี่ยง 7 หมวด (ทั้งไทย-อังกฤษ) พร้อม 4 ระดับความเสี่ยง |
| 📱 **Telegram Alerts** | แจ้งเตือน real-time ผ่าน Telegram Bot เมื่อพบเนื้อหาอันตราย |
| 💬 **Discord Alerts** | รองรับ Discord Webhook สำหรับแจ้งเตือน |
| 📊 **Summary Reports** | สรุปรายงานทุก 30 นาที + รายงานประจำวัน |
| 📋 **Beautiful HTML Logs** | บันทึก log เป็น HTML อ่านง่าย + JSON สำหรับวิเคราะห์ |
| 🔒 **Stealth Mode** | ทำงานเบื้องหลัง ไม่มี UI ไม่มีการแจ้งเตือนในเครื่องเด็ก |
| 🚀 **Auto-Start** | เริ่มทำงานอัตโนมัติเมื่อ login เข้าเครื่อง |

## 📁 โครงสร้างโปรเจกต์

```
HPT/
├── monitor.py          # 🎯 ตัวจัดการหลัก (Main entry point)
├── keylogger.py        # ⌨️ จับการกดแป้นพิมพ์ + ตรวจจับหน้าต่าง
├── risk_detector.py    # 🚨 ตรวจจับเนื้อหาสุ่มเสี่ยง (Cyberbullying)
├── reporter.py         # 📱 ส่งรายงาน (Telegram/Discord/Local)
├── config.json         # ⚙️ ไฟล์ตั้งค่า
├── requirements.txt    # 📦 Python dependencies
├── setup_telegram.py   # 🤖 ช่วยตั้งค่า Telegram Bot
├── install.bat         # 📥 ติดตั้ง (สร้าง Scheduled Task)
├── uninstall.bat       # 📤 ถอนการติดตั้ง
├── build.bat           # 🔨 Build เป็น .exe
└── logs/               # 📋 โฟลเดอร์เก็บ log (สร้างอัตโนมัติ)
    ├── log_2026-02-14.html    # HTML log (อ่านง่าย)
    └── log_2026-02-14.json    # JSON log (สำหรับวิเคราะห์)
```

## 🚀 วิธีติดตั้ง (ทำในเครื่องของเด็ก)

### ขั้นตอนที่ 1: ติดตั้ง Python Dependencies

```bash
pip install -r requirements.txt
```

### ขั้นตอนที่ 2: ตั้งค่า Telegram Bot (แนะนำ)

```bash
python setup_telegram.py
```

**ทำตามขั้นตอนใน script:**
1. เปิด Telegram → ค้นหา **@BotFather**
2. พิมพ์ `/newbot` → ตั้งชื่อ Bot (เช่น "Family Monitor")
3. คัดลอก **Bot Token** ที่ได้
4. ใส่ Token ลงใน script
5. กด Start ที่ Bot ใน Telegram
6. Script จะดึง Chat ID และตั้งค่าให้อัตโนมัติ

### ขั้นตอนที่ 3: (ถ้าต้องการ) Build เป็น .exe

```bash
build.bat
```

สร้างไฟล์ `dist/monitor.exe` ที่รันได้โดยไม่ต้องติดตั้ง Python

### ขั้นตอนที่ 4: ติดตั้ง Auto-Start

**คลิกขวาที่ `install.bat` → Run as administrator**

จะทำสิ่งต่อไปนี้:
- สร้าง Scheduled Task ให้รันอัตโนมัติเมื่อ login
- ซ่อนไฟล์ log
- เพิ่ม exclusion ใน Windows Defender
- เริ่มรัน monitor ทันที

## ⚙️ การตั้งค่า (config.json)

```json
{
    "pc_name": "AUTO",                    // "AUTO" = ดึงชื่อเครื่องอัตโนมัติ
    "log_dir": "logs",                    // โฟลเดอร์เก็บ log
    "flush_interval_seconds": 10,         // ความถี่ในการประมวลผล (วินาที)
    "report_interval_minutes": 30,        // ความถี่ในการส่งรายงานสรุป (นาที)
    "daily_report_hour": 21,              // ชั่วโมงที่ส่งรายงานประจำวัน (21 = 3 ทุ่ม)
    "max_log_days": 30,                   // เก็บ log กี่วัน

    "telegram": {
        "enabled": true,                  // เปิดใช้งาน Telegram
        "bot_token": "YOUR_TOKEN",        // Bot Token จาก @BotFather
        "chat_id": "YOUR_CHAT_ID"         // Chat ID ของผู้ปกครอง
    },

    "discord": {
        "enabled": false,                 // เปิดใช้งาน Discord
        "webhook_url": "YOUR_URL"         // Discord Webhook URL
    },

    "risk_detection": {
        "enabled": true,                  // เปิดใช้งานการตรวจจับ
        "alert_cooldown_seconds": 300,    // หน่วงแจ้งเตือนคำเดิม (วินาที)
        "sensitivity": "medium"           // ความไว: "low", "medium", "high"
    }
}
```

## 🚨 ระบบตรวจจับความเสี่ยง

### 7 หมวดที่ตรวจจับ

| หมวด | ตัวอย่าง | ระดับ |
|------|---------|-------|
| 🔴 **การกลั่นแกล้ง** | "ไปตายซะ", "nobody likes you" | MEDIUM - HIGH |
| 🟠 **คำหยาบคาย** | คำหยาบต่างๆ ทั้งไทย/อังกฤษ | LOW - MEDIUM |
| 🔴 **ทำร้ายตัวเอง** | "อยากตาย", "kill myself" | HIGH - CRITICAL |
| 🟠 **เนื้อหาทางเพศ** | "send nudes", "ส่งรูปมา" | MEDIUM - HIGH |
| 🔴 **การข่มขู่** | "จะฆ่า", "i know where you live" | HIGH - CRITICAL |
| 🟡 **สารเสพติด** | "ยาบ้า", "meth" | MEDIUM - HIGH |
| 🟡 **ข้อมูลส่วนตัว** | "เบอร์โทร", "my address is" | MEDIUM |

### 4 ระดับความเสี่ยง

| ระดับ | Emoji | คำอธิบาย |
|-------|-------|---------|
| 🟡 LOW | ต่ำ | คำที่อาจไม่เหมาะสม |
| 🟠 MEDIUM | ปานกลาง | เนื้อหาที่น่าเป็นห่วง |
| 🔴 HIGH | สูง | เนื้อหาอันตราย ควรตรวจสอบ |
| 🚨 CRITICAL | วิกฤต | เนื้อหาอันตรายมาก ต้องดำเนินการทันที |

### ความไว (Sensitivity)

- **`high`** - แจ้งเตือนเฉพาะ HIGH + CRITICAL (สำหรับเด็กโต ไม่รบกวนมาก)
- **`medium`** - แจ้งเตือน MEDIUM ขึ้นไป (แนะนำ)
- **`low`** - แจ้งเตือนทุกระดับ (สำหรับเด็กเล็ก)

## 📱 ตัวอย่างการแจ้งเตือน Telegram

```
🚨 แจ้งเตือนเนื้อหาสุ่มเสี่ยง

📍 เครื่อง: DESKTOP-KID01
🖥️ แอป: chrome.exe
🪟 หน้าต่าง: Facebook Messenger - Google Chrome
⏰ เวลา: 14/02/2026 15:30:45

⚠️ ความเสี่ยงที่พบ:
  🔴 การกลั่นแกล้ง - ระดับ: สูง (คำที่พบ: ไปตายซะ)

📝 เนื้อหา:
  [ข้อความที่พิมพ์]

🔴 ระดับความเสี่ยงสูงสุด: สูง
```

## 📊 ตัวอย่างรายงานสรุป

```
📊 รายงานสรุป - Parental Monitor

📍 เครื่อง: DESKTOP-KID01
📅 วันที่: 14/02/2026 21:00:00
⏱️ ระยะเวลาทำงาน: 8 ชม. 30 นาที

📱 แอปพลิเคชันที่ใช้งาน:
  1. chrome.exe - 1,234 keystrokes
  2. Discord.exe - 567 keystrokes
  3. notepad.exe - 123 keystrokes

⌨️ จำนวน entries ทั้งหมด: 89
⚠️ การแจ้งเตือน: 🔴 2 ครั้ง

✅ สถานะ: กำลังทำงาน
```

## 🗑️ การถอนการติดตั้ง

**คลิกขวาที่ `uninstall.bat` → Run as administrator**

จะทำสิ่งต่อไปนี้:
- หยุดโปรเซส monitor
- ลบ Scheduled Task
- ลบ Windows Defender exclusion
- (ถามก่อน) ลบไฟล์ log

## ❓ FAQ

### Q: ทำไมต้อง Run as Administrator?
A: จำเป็นสำหรับการสร้าง Scheduled Task และเพิ่ม Windows Defender exclusion

### Q: Monitor ทำงานก่อน Login ได้ไหม?
A: Scheduled Task จะเริ่มทำงานทันทีที่ user login ไม่สามารถจับ keystroke ก่อน login ได้เนื่องจากข้อจำกัดของ Windows (keyboard hooks ต้องการ user session) แต่จะเริ่มทำงานทันทีหลัง login โดยไม่ต้องรอเปิดโปรแกรมใดๆ

### Q: เด็กจะเห็นโปรแกรมนี้ไหม?
A: โปรแกรมไม่มี UI ไม่มี icon ใน System Tray และไม่แสดง Notification แต่จะเห็นได้ใน Task Manager (ชื่อ `monitor.exe` หรือ `pythonw.exe`)

### Q: Log เก็บไว้กี่วัน?
A: ค่าเริ่มต้น 30 วัน ปรับได้ใน `config.json` (max_log_days)

### Q: เพิ่มคำสุ่มเสี่ยงได้ไหม?
A: ได้ แก้ไขใน `risk_detector.py` ที่ dictionary `RISK_KEYWORDS`

## ⚠️ ข้อควรระวัง

1. **กฎหมาย**: การติดตามการใช้งานคอมพิวเตอร์ของผู้เยาว์ที่อยู่ในความดูแลของคุณโดยทั่วไปถือว่าถูกกฎหมาย แต่ควรปรึกษาผู้เชี่ยวชาญด้านกฎหมายในประเทศของคุณ
2. **ความเป็นส่วนตัว**: ข้อมูลที่จับได้ควรเก็บรักษาอย่างปลอดภัย
3. **การสื่อสาร**: แนะนำให้พูดคุยกับลูกเรื่องความปลอดภัยบนอินเทอร์เน็ตควบคู่กับการใช้เครื่องมือนี้
4. **อย่าใช้ในทางที่ผิด**: โปรแกรมนี้ออกแบบมาเพื่อปกป้องเด็กเท่านั้น ห้ามใช้ติดตามผู้ใหญ่โดยไม่ได้รับอนุญาต

## 🔧 การแก้ไขปัญหา

### Monitor ไม่ทำงาน
1. ตรวจสอบไฟล์ `monitor_debug.log` สำหรับ error
2. ตรวจสอบว่ามี Python dependencies ครบ: `pip install -r requirements.txt`
3. ตรวจสอบว่า Scheduled Task อยู่ใน Task Scheduler

### ไม่ได้รับแจ้งเตือน Telegram
1. ตรวจสอบว่า `config.json` ตั้งค่า Telegram ถูกต้อง
2. ตรวจสอบว่า `telegram.enabled` เป็น `true`
3. ลองรัน `python setup_telegram.py` อีกครั้ง
4. ตรวจสอบว่าเครื่องเชื่อมต่ออินเทอร์เน็ต

### Windows Defender บล็อกโปรแกรม
1. รัน `install.bat` ในฐานะ Administrator (จะเพิ่ม exclusion อัตโนมัติ)
2. หรือเพิ่ม exclusion ด้วยตนเองใน Windows Security → Virus & threat protection → Exclusions
