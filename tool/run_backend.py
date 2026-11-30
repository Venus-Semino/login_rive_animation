"""Arranca Spring Boot con variables privadas; nunca imprime ni copia secretos al código."""
import ctypes
import os
from pathlib import Path
import shlex

base=Path(__file__).resolve().parents[2]/'base'
env=os.environ.copy()
private=base/'.gemini.env'
if private.exists():
    private.chmod(0o600)
    for line in private.read_text().splitlines():
        line=line.strip().removeprefix('export ')
        if line.startswith(('GEMINI_API_KEY=','GEMINI_MODEL=')):
            key,value=line.split('=',1)
            parsed=shlex.split(value)
            if parsed and key not in env:env[key]=parsed[0]
if not env.get('SPRING_DATASOURCE_PASSWORD'):
    lib=ctypes.CDLL('libpq.so.5')
    lib.PQconnectdb.argtypes=[ctypes.c_char_p];lib.PQconnectdb.restype=ctypes.c_void_p
    lib.PQstatus.argtypes=[ctypes.c_void_p];lib.PQstatus.restype=ctypes.c_int
    lib.PQpass.argtypes=[ctypes.c_void_p];lib.PQpass.restype=ctypes.c_char_p
    lib.PQfinish.argtypes=[ctypes.c_void_p]
    connection=lib.PQconnectdb(b'host=::1 port=5432 dbname=Tienda-videojuegos-venus user=videojuegos_user connect_timeout=3')
    if lib.PQstatus(connection)!=0:
        lib.PQfinish(connection)
        raise SystemExit('Configura SPRING_DATASOURCE_PASSWORD o la autenticación local .pgpass.')
    env['SPRING_DATASOURCE_PASSWORD']=(lib.PQpass(connection) or b'').decode()
    lib.PQfinish(connection)
env['SPRING_PROFILES_ACTIVE']='dev'
os.chdir(base)
os.execvpe(str(base/'gradlew'),[str(base/'gradlew'),'--offline','bootRun'],env)
