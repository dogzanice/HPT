"""
Telegram Bot Setup Helper
==========================
ช่วยตั้งค่า Telegram Bot สำหรับ Parental Monitor

วิธีใช้:
1. เปิด Telegram แล้วค้นหา @BotFather
2. พิมพ์ /newbot แล้วตั้งชื่อ Bot
3. จะได้ Bot Token (เช่น 123456789:ABCdefGHI...)
4. รัน script นี้แล้วใส่ Token
5. กด Start ที่ Bot ของคุณใน Telegram
6. Script จะดึง Chat ID ให้อัตโนมัติ
"""

import json
import os
import sys
import time
import requests


def get_base_dir():
    if getattr(sys, 'frozen', False):
        return os.path.dirname(sys.executable)
    return os.path.dirname(os.path.abspath(__file__))


def test_bot_token(token):
    """ทดสอบว่า token ใช้ได้ไหม"""
    try:
        url = f"https://api.telegram.org/bot{token}/getMe"
        resp = requests.get(url, timeout=10)
        data = resp.json()
        if data.get("ok"):
            bot_info = data["result"]
            print(f"\n✅ Bot Token ถูกต้อง!")
            print(f"   🤖 ชื่อ Bot: {bot_info['first_name']}")
            print(f"   📛 Username: @{bot_info['username']}")
            return True, bot_info
        else:
            print(f"\n❌ Token ไม่ถูกต้อง: {data.get('description', 'Unknown error')}")
            return False, None
    except Exception as e:
        print(f"\n❌ เกิดข้อผิดพลาด: {e}")
        return False, None


def get_chat_id(token):
    """ดึง Chat ID จากข้อความล่าสุดที่ส่งมาที่ Bot"""
    try:
        url = f"https://api.telegram.org/bot{token}/getUpdates"
        resp = requests.get(url, timeout=10)
        data = resp.json()

        if data.get("ok") and data.get("result"):
            # ดึง chat_id จากข้อความล่าสุด
            for update in reversed(data["result"]):
                msg = update.get("message", {})
                chat = msg.get("chat", {})
                if chat.get("id"):
                    chat_id = str(chat["id"])
                    chat_name = chat.get("first_name", "") + " " + chat.get("last_name", "")
                    chat_name = chat_name.strip()
                    print(f"\n✅ พบ Chat ID!")
                    print(f"   💬 Chat ID: {chat_id}")
                    print(f"   👤 ชื่อ: {chat_name}")
                    return chat_id, chat_name
            return None, None
        return None, None
    except Exception as e:
        print(f"\n❌ เกิดข้อผิดพลาด: {e}")
        return None, None


def send_test_message(token, chat_id):
    """ส่งข้อความทดสอบ"""
    try:
        url = f"https://api.telegram.org/bot{token}/sendMessage"
        payload = {
            "chat_id": chat_id,
            "text": "🛡️ <b>Parental Monitor - ทดสอบการเชื่อมต่อ</b>\n\n"
                    "✅ ระบบเชื่อมต่อสำเร็จ!\n"
                    "📍 การแจ้งเตือนจะถูกส่งมาที่นี่\n\n"
                    "🔒 คุณจะได้รับ:\n"
                    "  • แจ้งเตือนเมื่อพบเนื้อหาสุ่มเสี่ยง\n"
                    "  • รายงานสรุปทุก 30 นาที\n"
                    "  • รายงานประจำวัน\n",
            "parse_mode": "HTML",
        }
        resp = requests.post(url, json=payload, timeout=10)
        if resp.status_code == 200:
            print("\n✅ ส่งข้อความทดสอบสำเร็จ! ตรวจสอบ Telegram ของคุณ")
            return True
        else:
            print(f"\n❌ ส่งข้อความไม่สำเร็จ: {resp.text}")
            return False
    except Exception as e:
        print(f"\n❌ เกิดข้อผิดพลาด: {e}")
        return False


def update_config(token, chat_id):
    """อัปเดต config.json"""
    config_path = os.path.join(get_base_dir(), "config.json")

    try:
        with open(config_path, "r", encoding="utf-8") as f:
            config = json.load(f)
    except (FileNotFoundError, json.JSONDecodeError):
        config = {}

    if "telegram" not in config:
        config["telegram"] = {}

    config["telegram"]["enabled"] = True
    config["telegram"]["bot_token"] = token
    config["telegram"]["chat_id"] = chat_id

    with open(config_path, "w", encoding="utf-8") as f:
        json.dump(config, f, ensure_ascii=False, indent=4)

    print(f"\n✅ อัปเดต config.json สำเร็จ: {config_path}")


def main():
    print("=" * 60)
    print("🛡️  Parental Monitor - ตั้งค่า Telegram Bot")
    print("=" * 60)
    print()
    print("📋 ขั้นตอน:")
    print("   1. เปิด Telegram แล้วค้นหา @BotFather")
    print("   2. พิมพ์ /newbot")
    print("   3. ตั้งชื่อ Bot (เช่น 'My Child Monitor')")
    print("   4. ตั้ง Username (เช่น 'mychild_monitor_bot')")
    print("   5. คัดลอก Bot Token ที่ได้")
    print()

    # Step 1: ใส่ Bot Token
    token = input("🔑 ใส่ Bot Token: ").strip()
    if not token:
        print("❌ กรุณาใส่ Token")
        return

    valid, bot_info = test_bot_token(token)
    if not valid:
        return

    # Step 2: ดึง Chat ID
    print(f"\n📱 ขั้นตอนต่อไป:")
    print(f"   1. เปิด Telegram")
    print(f"   2. ค้นหา @{bot_info['username']}")
    print(f"   3. กด Start หรือส่งข้อความอะไรก็ได้")
    print()
    input("   กด Enter เมื่อส่งข้อความแล้ว...")

    # ลองดึง chat_id หลายครั้ง
    chat_id = None
    for attempt in range(5):
        chat_id, chat_name = get_chat_id(token)
        if chat_id:
            break
        print(f"   ⏳ รอรับข้อความ... (ครั้งที่ {attempt + 1}/5)")
        time.sleep(3)

    if not chat_id:
        print("\n❌ ไม่พบ Chat ID - กรุณาส่งข้อความไปที่ Bot แล้วลองใหม่")
        chat_id = input("   หรือใส่ Chat ID ด้วยตนเอง: ").strip()
        if not chat_id:
            return

    # Step 3: ส่งข้อความทดสอบ
    print("\n📤 ส่งข้อความทดสอบ...")
    send_test_message(token, chat_id)

    # Step 4: อัปเดต config
    print("\n💾 อัปเดตไฟล์ config.json...")
    update_config(token, chat_id)

    print()
    print("=" * 60)
    print("✅ ตั้งค่าเสร็จสมบูรณ์!")
    print()
    print("📋 ข้อมูลที่ตั้งค่า:")
    print(f"   🤖 Bot: @{bot_info['username']}")
    print(f"   💬 Chat ID: {chat_id}")
    print()
    print("🚀 คุณสามารถรัน monitor.py ได้เลย!")
    print("=" * 60)


if __name__ == "__main__":
    main()
