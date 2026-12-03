"""Replace exactly the old Google scene, copying the surrounding encoded video."""
from pathlib import Path
import subprocess,json,hashlib
src=Path('RESPALDO_ENTREGA/anteriores/entrega_u3_inicio/Hito_2_Demostracion_Venus_Semino.mp4').resolve()
raw=Path('RESPALDO_ENTREGA/videos_individuales/Google_SignIn_es_toma_real.mp4').resolve()
work=Path('/tmp/cierre_video_u3');work.mkdir(exist_ok=True)
plan=json.loads(Path('entrega_u3/registros/google_cortes_final.json').read_text())
def run(args):
 r=subprocess.run(['ffmpeg','-v','error','-y',*args],capture_output=True)
 if r.returncode:raise RuntimeError(r.stderr.decode()[:1800])
def probe(p):return json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','json',str(p)]))
raw_duration=float(probe(raw)['format']['duration'])
run(['-i',str(src),'-frames:v','3630','-an','-c:v','copy',str(work/'antes.mp4')])
run(['-ss','127','-i',str(src),'-an','-c:v','copy',str(work/'despues.mp4')])
clips=[];duration=0
for i,s in enumerate(plan):
 if s['inicio']<0 or s['fin']>raw_duration or s['fin']<=s['inicio']:raise ValueError('Corte fuera de la toma real')
 p=work/f'google_{i:02d}.mp4';title=work/f'titulo_{i:02d}.txt';title.write_text(s['titulo'])
 vf=f"fps=30,scale=720:1560,setsar=1,drawbox=x=0:y=0:w=iw:h=68:color=black@0.82:t=fill,drawtext=fontfile=/usr/share/fonts/TTF/DejaVuSans.ttf:textfile={title}:fontcolor=white:fontsize=23:x=18:y=22"
 run(['-ss',str(s['inicio']),'-i',str(raw),'-t',str(s['fin']-s['inicio']),'-an','-vf',vf,'-c:v','libx264','-preset','fast','-crf','21','-profile:v','high','-level:v','3.2','-pix_fmt','yuv420p','-video_track_timescale','15360','-threads','2',str(p)])
 clips.append(p);duration+=float(probe(p)['format']['duration'])
concat=work/'concat.txt';concat.write_text('\n'.join("file '"+str(p)+"'" for p in [work/'antes.mp4',*clips,work/'despues.mp4']))
out=Path('entrega_u3/Hito_2_Demostracion_Venus_Semino.mp4').resolve()
run(['-f','concat','-safe','0','-i',str(concat),'-c','copy','-movflags','+faststart',str(out)])
meta=probe(out)
old=json.loads(Path('RESPALDO_ENTREGA/anteriores/entrega_u3_inicio/registros/linea_tiempo_video.json').read_text());delta=duration-6
for s in old:
 if s['start']==121:
  s.update({'title':'Google: acceso real, catálogo y perfil ADMIN','end':121+duration,'source':str(raw),'source_ranges':plan});s.pop('source_start',None);s.pop('source_end',None)
 elif s['start']>=127:s['start']+=delta;s['end']+=delta
Path('entrega_u3/registros/linea_tiempo_video.json').write_text(json.dumps(old,indent=2,ensure_ascii=False))
record={'original_sha256':hashlib.sha256(src.read_bytes()).hexdigest(),'salida_sha256':hashlib.sha256(out.read_bytes()).hexdigest(),'segmento_original':[121,127],'nuevo_google_segundos':duration,'desplazamiento_posterior':delta,'salida_segundos':float(meta['format']['duration']),'metodo':'Copia directa de video antes de 121 s y después de 127 s. Solo se codificó la toma nueva Google, sin selector de cuentas y sin repetir pruebas ajenas.','cortes_reales_google':plan}
Path('entrega_u3/registros/reemplazo_google_final.json').write_text(json.dumps(record,indent=2,ensure_ascii=False));print(json.dumps(record,indent=2,ensure_ascii=False))
