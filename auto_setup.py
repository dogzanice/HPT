"""Auto setup: verify bot token, get chat_id, update config, send test message"""
import requests
import json
import os
import time

TOKEN = "8550261334:AAHzZT_1B-roYLve-OyHz9UHu_GoJ1GKWvw"
API = f"https://api.telegram.org/bot{TOKEN}"
CONFIG_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "config.json")

print("=" * 50)
print("  Step 1: Verify Bot Token")
print("=" * 50)

try:
    r = requests.get(f"{API}/getMe", timeout=15)
    data = r.json()
    if data.get("ok"):
        bot = data["result"]
        print(f"  ✅ Bot: {bot['first_name']} (@{bot['username']})")
    else:
        print(f"  ❌ Token invalid: {data}")
        exit(1)
except Exception as e:
    print(f"  ❌ Error: {e}")
    exit(1)

print()
print("=" * 50)
print("  Step 2: Get Chat ID from recent messages")
print("=" * 50)

chat_id = None
for attempt in range(3):
    try:
        r = requests.get(f"{API}/getUpdates", timeout=15)
        data = r.json()
        if data.get("ok") and data.get("result"):
            for update in reversed(data["result"]):
                msg = update.get("message", {})
                chat = msg.get("chat", {})
                if chat.get("id"):
                    chat_id = str(chat["id"])
                    name = (chat.get("first_name", "") + " " + chat.get("last_name", "")).strip()
                    print(f"  ✅ Chat ID: {chat_id}")
                    print(f"  ✅ User: {name}")
                    break
            if chat_id:
                break
        print(f"  ⏳ No messages yet... (attempt {attempt+1}/3)")
        print(f"  👉 Please send any message to @{bot['username']} on Telegram")
        time.sleep(5)
    except Exception as e:
        print(f"  ❌ Error: {e}")

if not chat_id:
    print("  ❌ No chat_id found. Please send a message to the bot first!")
    print(f"  👉 Open: https://t.me/{bot['username']}")
    print(f"  👉 Send any message, then run this script again")
    exit(1)

print()
print("=" * 50)
print("  Step 3: Update config.json")
print("=" * 50)

with open(CONFIG_PATH, "r", encoding="utf-8") as f:
    config = json.load(f)

config["telegram"]["enabled"] = True
config["telegram"]["bot_token"] = TOKEN
config["telegram"]["chat_id"] = chat_id

with open(CONFIG_PATH, "w", encoding="utf-8") as f:
    json.dump(config, f, ensure_ascii=False, indent=4)

print(f"  ✅ Config updated: {CONFIG_PATH}")

print()
print("=" * 50)
print("  Step 4: Send test message")
print("=" * 50)

try:
    msg = (
        "🛡️ <b>Parental Monitor - ทดสอบการเชื่อมต่อ</b>\n\n"
        "✅ ระบบเชื่อมต่อสำเร็จ!\n"
        "📍 การแจ้งเตือนจะถูกส่งมาที่นี่\n\n"
        "🔒 คุณจะได้รับ:\n"
        "  • แจ้งเตือน real-time เมื่อพบเนื้อหาสุ่มเสี่ยง\n"
        "  • รายงานสรุปทุก 30 นาที\n"
        "  • รายงานประจำวัน พร้อมไฟล์ log\n"
    )
    r = requests.post(f"{API}/sendMessage", json={
        "chat_id": chat_id,
        "text": msg,
        "parse_mode": "HTML",
    }, timeout=15)
    if r.status_code == 200:
        print("  ✅ Test message sent! Check your Telegram!")
    else:
        print(f"  ❌ Send failed: {r.text}")
except Exception as e:
    print(f"  ❌ Error: {e}")

print()
print("=" * 50)
print("  ✅ Setup Complete!")
print("=" * 50)
print(f"  Bot: @{bot['username']}")
print(f"  Chat: {chat_id}")
print(f"  Ready to monitor!")
