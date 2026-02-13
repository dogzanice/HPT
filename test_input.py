"""
Simple Keylogger Test
=====================
ทดสอบว่า pynput ทำงานได้ไหมบนเครื่องนี้
"""

from pynput import keyboard, mouse
import time

def on_press(key):
    try:
        if hasattr(key, 'char'):
            print(f"Key pressed: {key.char}")
        else:
            print(f"Special key: {key}")
    except Exception as e:
        print(f"Error: {e}")

def on_click(x, y, button, pressed):
    if pressed:
        print(f"Mouse clicked at {x}, {y} with {button}")

print("Listening for keyboard and mouse events... (Press Ctrl+C to stop)")

# Setup listener
k_listener = keyboard.Listener(on_press=on_press)
m_listener = mouse.Listener(on_click=on_click)

k_listener.start()
m_listener.start()

try:
    while True:
        time.sleep(1)
except KeyboardInterrupt:
    print("Stopping...")
    k_listener.stop()
    m_listener.stop()
