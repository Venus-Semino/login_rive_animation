import json,subprocess
from pathlib import Path
segments=json.load(open('entrega_u3/registros/linea_tiempo_video.json'));dest=Path('RESPALDO_ENTREGA/videos_individuales');dest.mkdir(exist_ok=True,parents=True)
records=[]
for i,s in enumerate(segments,1):
 p=dest/f'{i:02d}_extracto_recopilatorio.mp4'
 r=subprocess.run(['ffmpeg','-v','error','-y','-ss',str(s['start']),'-i','entrega_u3/Hito_2_Demostracion_Venus_Semino.mp4','-t',str(s['end']-s['start']),'-an','-c:v','libx264','-preset','ultrafast','-crf','18','-threads','2','-movflags','+faststart',str(p)],capture_output=True)
 if r.returncode:raise RuntimeError(r.stderr.decode())
 records.append({'archivo':str(p),'titulo':s['title'],'inicio_en_recopilatorio':s['start'],'fin_en_recopilatorio':s['end'],'procedencia':'Extracto del recopilatorio existente; no es el bruto original ni una grabación nueva.'})
(dest/'INDICE_SEGMENTOS.json').write_text(json.dumps(records,indent=2,ensure_ascii=False))
(dest/'LEEME.txt').write_text('Estos videos individuales son extractos fieles del recopilatorio ya existente. Los brutos originales referidos en los registros antiguos estaban en /tmp/venus-entrega-work, que no existe en esta sesión. No se han recuperado ni se presentan como originales. No se repitieron pruebas ni grabaciones. El segmento 14 contiene el fallo Google y sigue pendiente de reemplazo.\n')
print(len(records),'extractos preservados')
