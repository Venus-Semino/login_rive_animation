"""Comprueba el IME nativo y captura solo el AVD aislado emulator-5560."""
from pathlib import Path
import subprocess
import time

root = Path(__file__).resolve().parents[1]
evidence = root / 'build/evidence'
evidence.mkdir(parents=True, exist_ok=True)
log_path = root / 'build/play-keyboard.log'
subprocess.run(['adb', '-s', 'emulator-5560', 'shell', 'settings', 'put',
                'secure', 'show_ime_with_hard_keyboard', '1'], check=True)
captured = False
with log_path.open('w') as log:
    process = subprocess.Popen(['flutter', 'test',
        'integration_test/keyboard_android_test.dart', '-d', 'emulator-5560'],
        cwd=root, stdout=log, stderr=subprocess.STDOUT)
    deadline = time.monotonic() + 300
    while process.poll() is None and time.monotonic() < deadline:
        if not captured and 'PLAY_NATIVE_KEYBOARD_READY' in log_path.read_text():
            result = subprocess.run(['adb', '-s', 'emulator-5560', 'exec-out',
                                     'screencap', '-p'], capture_output=True, check=True)
            (evidence / '08-teclado-nativo.png').write_bytes(result.stdout)
            captured = True
        time.sleep(0.5)
    if process.poll() is None:
        process.terminate()
        raise SystemExit('La prueba del teclado agotó el tiempo; consulta build/play-keyboard.log.')
    if process.returncode or not captured:
        raise SystemExit('Falló la comprobación; consulta build/play-keyboard.log.')
print('PASS: IME Android visible, envío y ocultación al navegar; captura nativa guardada.')
