from pathlib import Path
from docx import Document
import csv,json
reg=Path('entrega_u3/registros');lines=Path('/tmp/paginacion_u3.tsv').read_text().splitlines();pages=int(lines[0].split('\t')[1]);loc={t:int(p) for p,t in (l.split('\t',1) for l in lines[1:])}
(reg/'paginacion_cierre.json').write_text(json.dumps({'paginas':pages,'ubicaciones':loc},indent=2,ensure_ascii=False))
anchors=[['Login seguro: mensaje global','Inicio y robot Rive'],['Registro institucional','Validaciones por campo','Cuenta creada en Firebase'],['Solicitud de recuperación','Cierre de sesión CLIENTE','Cierre de sesión al terminar'],['Catálogo real e imágenes de Supabase','Filtro de categoría'],['Evidencias del repositorio de código','Pruebas y trazabilidad del repositorio'],['Catálogo real e imágenes de Supabase','Crear un videojuego temporal','Persistencia del alta en PostgreSQL'],['ADMIN: gestión de videojuegos','Crear un videojuego temporal','Persistencia del alta en PostgreSQL','Edición persistida','Confirmación de eliminación','Producto temporal eliminado'],['Error de red y opción de reintentar','Catálogo real e imágenes de Supabase'],['Búsqueda por nombre','Filtro de categoría'],['Gafete de perfil CLIENTE','ADMIN: gestión de videojuegos'],['Google Sign-In: validación final pendiente'],['Validación actualizada y demostración en Android físico','Cierre de sesión al terminar'],['Evidencias del repositorio de código','Pruebas y trazabilidad del repositorio'],['Gafete de perfil CLIENTE','ADMIN: catálogo sin compra','ADMIN: gestión de videojuegos'],['CLIENTE: detalle y compra habilitada','Carrito del CLIENTE','Carrito: cantidades y límite de stock','Compra simulada confirmada','Consulta final del carrito vacío'],['Robot interactivo y PLAY Assistant','Respuesta real de Gemini'],['Robot interactivo y PLAY Assistant','Compra simulada confirmada'],['Pendientes ajenos a la captura de la aplicación'],['Evidencias de resultados del repaso','Actividades extra']]
# Read original matrix to avoid repeated page annotations.
with open('entrega_u3/Matriz_requisitos_evidencias.csv',encoding='utf-8-sig',newline='') as f:rows=list(csv.DictReader(f))
for row,aa in zip(rows,anchors):
 row['paginas_portafolio']=', '.join(str(n) for n in sorted({loc[a] for a in aa if a in loc}))
 if not row['paginas_portafolio']:raise RuntimeError(aa)
rows[4]['estado']='Pendiente de remediación: firebase_options.dart existe en un objeto histórico confirmado en GitHub. Actualmente excluido; no se modificó historial. Ver configuracion_historica_remota.json.'
rows[10]['estado']='Pendiente: la usuaria reporta que el último intento no llegó al catálogo. Se conservan capturas del recorrido anterior, sin aprobar el flujo actual. Configuración y huellas verificadas; falta diagnóstico en el teléfono.'
rows[10]['evidencia']='Perfil real Google ADMIN: 51_google_uid_admin_final.png; catálogo 49_google_catalogo_real.png; diagnostico_google_cierre.json'
rows[10]['video']='02:01–02:07: fallo antiguo; reemplazo pendiente de recuperar la toma válida'
rows[12]['estado']='Flutter: mínimo local cumplido (10 commits/9 días anteriores al 24 y 15/4 posteriores, incluidos merges). Backend master con cambios sin publicar. Ramas y HEAD remotos confirmados. Sin commits ni push en esta sesión.'
with open('entrega_u3/Matriz_requisitos_evidencias.csv','w',encoding='utf-8-sig',newline='') as f:
 w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
(reg/'matriz_requisitos_cierre.json').write_text(json.dumps(rows,indent=2,ensure_ascii=False))
d=Document('entrega_u3/Portafolio_U3_Frontend_ENTREGA.docx');t=d.tables[0] if d.tables else None
for row,entry in zip(t.rows[1:] if t else [],rows):
 row.cells[1].text=entry['evidencia']+'\nPáginas: '+entry['paginas_portafolio']
 row.cells[-1].text=entry['estado']
 for c in row.cells:
  for p in c.paragraphs:
   p.paragraph_format.keep_with_next=False
   p.paragraph_format.space_before=0
   p.paragraph_format.space_after=0
# Keep the original conclusion's pending items explicit.
d.save('entrega_u3/Portafolio_U3_Frontend_ENTREGA.docx')
print('matriz',len(rows),'páginas',pages)
