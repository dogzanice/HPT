"""
Parental Monitor - Main Entry Point
====================================
โปรแกรมเฝ้าระวังการใช้งานคอมพิวเตอร์
(โหมด: จับการส่งข้อความ Enter/Click)
"""

import os
import sys
import json
import time
import socket
import threading
from datetime import datetime
import logging

# ตั้งค่า base directory
if getattr(sys, 'frozen', False):
    BASE_DIR = os.path.dirname(sys.executable)
else:
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))

# ตั้งค่า logging
LOG_FILE = os.path.join(BASE_DIR, "monitor_debug.log")
logging.basicConfig(
    filename=LOG_FILE,
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
    datefmt="%Y-%m-%d %H:%M:%S",
)
logger = logging.getLogger("ParentalMonitor")


def load_config():
    """โหลดไฟล์ config.json"""
    config_path = os.path.join(BASE_DIR, "config.json")
    try:
        with open(config_path, "r", encoding="utf-8") as f:
            config = json.load(f)
    except FileNotFoundError:
        config = {}
    
    if config.get("pc_name", "AUTO") == "AUTO":
        config["pc_name"] = socket.gethostname()

    return config


class ParentalMonitor:
    """ตัวจัดการหลัก"""

    def __init__(self, config):
        self.config = config
        self.running = False
        
        # Import modules
        from keylogger import KeystrokeCapture
        from reporter import Reporter

        # Initialize
        self.reporter = Reporter(config)
        
        # เชื่อมต่อ Keylogger กับ Reporter
        # เมื่อ Keylogger จับ Submit ได้ -> ให้เรียก self.on_input_submit
        self.capture = KeystrokeCapture(on_submit_callback=self.on_input_submit)
        self.capture.pc_name = config.get("pc_name", socket.gethostname())

        self.report_interval = config.get("report_interval_minutes", 30) * 60
        self.daily_report_hour = config.get("daily_report_hour", 21)

    def on_input_submit(self, entry):
        """Callback เมื่อมีการส่งข้อความ (Enter/Click)"""
        try:
            # 1. บันทึกลง Log
            self.reporter.log_entries([entry])
            
            # 2. ส่งแจ้งเตือนทันที
            self.reporter.send_input_log(entry)
            
            logger.info(f"Input captured: {entry.process_name} (Trigger: {entry.trigger})")
        except Exception as e:
            logger.error(f"Error handling input: {e}")

    def start(self):
        """เริ่มทำงาน"""
        self.running = True
        logger.info("ParentalMonitor starting...")

        # แจ้งเตือนเริ่มงาน
        try:
            self.reporter.send_startup_notification()
        except Exception:
            pass

        # เริ่มจับ (ใน background thread ของ pynput)
        capture_thread = threading.Thread(target=self._run_capture, daemon=True)
        capture_thread.start()

        # เริ่มรายงานตามเวลา
        report_thread = threading.Thread(target=self._periodic_report, daemon=True)
        report_thread.start()
        
        daily_thread = threading.Thread(target=self._daily_report, daemon=True)
        daily_thread.start()
        
        # Main loop: keep alive
        while self.running:
            time.sleep(1)

    def _run_capture(self):
        """รัน capture"""
        try:
            self.capture.start()
        except Exception as e:
            logger.error(f"Capture error: {e}")

    def _periodic_report(self):
        """ส่งรายงานสรุป"""
        while self.running:
            time.sleep(self.report_interval)
            try:
                self.reporter.send_summary()
            except Exception:
                pass

    def _daily_report(self):
        """ส่งรายงานประจำวัน"""
        while self.running:
            now = datetime.now()
            target_hour = self.daily_report_hour
            
            if now.hour >= target_hour:
                import datetime as dt
                next_report = now.replace(hour=target_hour, minute=0, second=0) + dt.timedelta(days=1)
            else:
                next_report = now.replace(hour=target_hour, minute=0, second=0)
            
            wait_seconds = (next_report - now).total_seconds()
            time.sleep(max(wait_seconds, 60))
            
            if self.running:
                try:
                    self.reporter.send_daily_report()
                except Exception:
                    pass

    def stop(self):
        self.running = False
        self.capture.stop()


def main():
    config = load_config()
    monitor = ParentalMonitor(config)
    try:
        monitor.start()
    except KeyboardInterrupt:
        monitor.stop()
    except Exception:
        monitor.stop()

if __name__ == "__main__":
    main()
