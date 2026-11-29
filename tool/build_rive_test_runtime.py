"""Build the installed Rive 0.13 Linux test runtime without modifying Flutter.

Run after flutter pub get. Output stays under the ignored .dart_tool directory.
Android and Web use their own packaged runtime and do not need this helper.
"""
import json
from pathlib import Path
import re
import shutil
import subprocess
from urllib.parse import unquote, urljoin, urlparse

project = Path(__file__).resolve().parents[1]
config = project / '.dart_tool/package_config.json'
packages = json.loads(config.read_text())['packages']
package = next(p for p in packages if p['name'] == 'rive_common')
root = Path(unquote(urlparse(urljoin(config.as_uri(), package['rootUri'])).path))
linux = root / 'linux'
original = (linux / 'CMakeLists.txt').read_text()
sources = re.search(r'list\(APPEND PLUGIN_SOURCES(.*?)\n\)', original, re.S)
if sources is None:
    raise SystemExit('La estructura del runtime Rive cambió; revisa el CMake del paquete instalado.')
for command in ['cmake', 'clang', 'clang++']:
    if not shutil.which(command):
        raise SystemExit(f'Requiere {command} para las pruebas Rive en Linux.')
output = project / '.dart_tool/rive_test_native'
output.mkdir(parents=True, exist_ok=True)
quote = lambda path: '"' + str(path).replace('\\', '/').replace('"', '\\"') + '"'
include_dirs = ['harfbuzz/src', 'rive-cpp/skia/renderer/include', 'rive-cpp/include', 'SheenBidi/Headers', 'miniaudio', 'yoga']
cmake = 'cmake_minimum_required(VERSION 3.14)\nproject(rive_text LANGUAGES CXX C)\nset(CMAKE_CXX_STANDARD 11)\n'
cmake += 'add_library(rive_text SHARED\n' + '\n'.join(quote((linux / source).resolve()) for source in sources.group(1).split()) + '\n)\n'
cmake += 'target_include_directories(rive_text PRIVATE\n' + '\n'.join(quote(root / 'macos' / item) for item in include_dirs) + '\n)\n'
cmake += 'target_compile_definitions(rive_text PRIVATE YOGA_EXPORT= WITH_RIVE_TEXT WITH_RIVE_AUDIO_TOOLS WITH_RIVE_AUDIO MA_NO_RESOURCE_MANAGER HAVE_OT HB_NO_FALLBACK_SHAPE HB_NO_WIN1256 HB_NO_BUFFER_VERIFY HB_NO_BUFFER_MESSAGE HB_NO_PAINT HB_NO_MMAP HB_NO_META)\n'
(output / 'CMakeLists.txt').write_text(cmake)
subprocess.run(['cmake', '-S', str(output), '-B', str(output / 'build'), '-DCMAKE_C_COMPILER=clang', '-DCMAKE_CXX_COMPILER=clang++', '-DCMAKE_CXX_FLAGS=-O0 -g0', '-DCMAKE_C_FLAGS=-O0 -g0 -DSB_CONFIG_UNITY'], check=True)
subprocess.run(['cmake', '--build', str(output / 'build'), '-j2'], check=True)
print(output / 'build/librive_text.so')
