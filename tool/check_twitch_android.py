"""Android VIEW + real Supabase SDK/PKCE with controlled HTTP fixtures only.

Requires an already booted Android emulator. Never uses a physical device,
Twitch credentials, production users, or the owner's database.
"""
import json
from pathlib import Path
import subprocess
import threading
import time
import sys

project = Path(__file__).resolve().parents[1]
serial = sys.argv[1] if len(sys.argv) > 1 else 'emulator-5562'
if not serial.startswith('emulator-'):
    raise SystemExit('Only an Android emulator is permitted.')
deadline = time.monotonic() + 120
while time.monotonic() < deadline:
    try:
        boot = subprocess.run(['adb', '-s', serial, 'shell', 'getprop', 'sys.boot_completed'],
                              capture_output=True, text=True, timeout=4)
        if boot.stdout.strip() == '1':
            break
    except subprocess.TimeoutExpired:
        pass
    time.sleep(1)
else:
    raise SystemExit('The isolated emulator did not finish booting.')
flutter = '/home/venus/development/flutter/bin/flutter'
build = project / 'build'
build.mkdir(exist_ok=True)
evidence = {'serial': serial, 'controlled_auth_server': True, 'native_callback': False}
logger = subprocess.Popen(['adb', '-s', serial, 'logcat', '-v', 'brief', '-T', '1'],
                          stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)

def callback():
    for line in logger.stdout:
        if 'TWITCH_ANDROID_WAITING_CALLBACK' not in line:
            continue
        result = subprocess.run([
            'adb', '-s', serial, 'shell', 'am', 'start', '-W',
            '-a', 'android.intent.action.VIEW', '-c', 'android.intent.category.BROWSABLE',
            '-d', 'com.example.loginriveanimation://login-callback/?code=controlled-android-code',
            '-p', 'com.example.login_rive_animation',
        ], capture_output=True, text=True, timeout=30)
        evidence['native_callback'] = result.returncode == 0 and 'Error' not in result.stdout
        evidence['intent_result'] = result.stdout.strip()
        return

thread = threading.Thread(target=callback, daemon=True)
thread.start()
try:
    with (build / 'twitch-android-final.log').open('w') as output:
        result = subprocess.run([
            flutter, 'drive', '--no-pub', '--driver=test_driver/integration_driver.dart',
            '--target=integration_test/twitch_android_test.dart', '-d', serial,
            '--dart-define=API_BASE_URL=http://127.0.0.1:8765',
        ], cwd=project, stdout=output, stderr=subprocess.STDOUT, timeout=300)
    evidence['flutter_exit_code'] = result.returncode
finally:
    logger.terminate()
    logger.wait(timeout=10)
    (build / 'twitch-android-final.json').write_text(json.dumps(evidence, indent=2) + '\n')
print(json.dumps(evidence, indent=2))
raise SystemExit(result.returncode)
