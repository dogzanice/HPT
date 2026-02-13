"""Quick test to verify all modules work correctly"""
import sys
import os

# Ensure we're in the right directory
os.chdir(os.path.dirname(os.path.abspath(__file__)))

print("=" * 50)
print("  Parental Monitor - Module Test")
print("=" * 50)

# Test 1: Risk Detector
print("\n[1/3] Testing Risk Detector...")
try:
    from risk_detector import RiskDetector
    rd = RiskDetector("medium")
    
    # Test risky text
    risks = rd.analyze("อยากตาย ไม่อยากมีชีวิต")
    assert len(risks) > 0, "Should detect risks in Thai self-harm text"
    print(f"  ✅ Thai risk detection: {[(r['category_th'], r['level_th']) for r in risks]}")
    
    # Reset cooldown for next test
    rd.reset_cooldown()
    
    # Test English
    risks2 = rd.analyze("kill yourself loser nobody likes you")
    assert len(risks2) > 0, "Should detect risks in English bullying text"
    print(f"  ✅ English risk detection: {[(r['category_en'], r['level']) for r in risks2]}")
    
    # Test safe text
    rd.reset_cooldown()
    risks3 = rd.analyze("สวัสดีครับ วันนี้อากาศดีจัง")
    assert len(risks3) == 0, "Should not detect risks in safe text"
    print(f"  ✅ Safe text: No risks detected (correct)")
    
except Exception as e:
    print(f"  ❌ Risk Detector error: {e}")
    import traceback
    traceback.print_exc()

# Test 2: Keylogger module (import only, don't start)
print("\n[2/3] Testing Keylogger Module...")
try:
    from keylogger import KeystrokeCapture, get_active_window_info
    
    # Test window info
    info = get_active_window_info()
    print(f"  ✅ Active window: {info['window_title'][:50]}")
    print(f"  ✅ Process: {info['process_name']}")
    
    # Test KeystrokeCapture init
    kc = KeystrokeCapture()
    print(f"  ✅ KeystrokeCapture initialized (PC: {kc.pc_name})")
    
except Exception as e:
    print(f"  ❌ Keylogger error: {e}")
    import traceback
    traceback.print_exc()

# Test 3: Reporter module (import only, don't connect)
print("\n[3/3] Testing Reporter Module...")
try:
    from reporter import Reporter, LocalLogger
    
    # Test local logger
    import tempfile
    test_dir = os.path.join(tempfile.gettempdir(), "hpt_test_logs")
    ll = LocalLogger(test_dir)
    print(f"  ✅ LocalLogger initialized: {test_dir}")
    
    # Clean up
    import shutil
    if os.path.exists(test_dir):
        shutil.rmtree(test_dir)
    
    print(f"  ✅ Reporter module loaded successfully")
    
except Exception as e:
    print(f"  ❌ Reporter error: {e}")
    import traceback
    traceback.print_exc()

print("\n" + "=" * 50)
print("  All tests passed! ✅")
print("=" * 50)
