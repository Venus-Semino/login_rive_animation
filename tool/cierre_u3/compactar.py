from docx import Document
from docx.shared import Pt
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from pathlib import Path
import json,hashlib
src=Path('RESPALDO_ENTREGA/anteriores/entrega_u3_inicio/Portafolio_U3_Frontend_ENTREGA.docx')
d=Document(src);ps=list(d.paragraphs);removed=[]
def replace(i,text):
 p=ps[i]
 runs=p.runs
 if runs:
  runs[0].text=text
  for r in runs[1:]:r.text=''
 else:p.add_run(text)
replace(69,'El administrador no dispone de carrito ni botones de compra en la interfaz grabada. El rechazo de compra ADMIN está cubierto por pruebas aisladas del backend; no se comprobó con una sesión ADMIN real por API y no se presenta como validación real.')
replace(74,'Se conservan los registros del análisis de Flutter y de las pruebas ya realizadas correctamente. No se repitieron para esta edición documental: 52 pruebas Flutter aprobadas; backend con 83 casos reportados, 81 ejecutados, dos omitidos y cero fallos.')
replace(88,'Auditoría de cierre del historial disponible: Flutter registra 10 commits en nueve días anteriores al 24 de noviembre y 15 posteriores en cuatro días (incluidos merges). Spring Boot no registra commits posteriores al Hito 1. Las fechas y refs locales no acreditan publicación remota; el backend mantiene cambios sin publicar.')
replace(89,'Auditoría: registros/auditoria_cierre.json. lib/firebase_options.dart existe en un objeto histórico de Flutter aunque hoy esté excluido. No se ha reescrito el historial ni verificado el remoto completo. El requisito de ausencia histórica de ese archivo no se marca cumplido.')
replace(186,'Fallo real conservado: No se pudo iniciar sesión con Google. El google-services.json local del proyecto flutter-spring-venus coincide con com.example.login_rive_animation, pero no contiene clientes OAuth Android ni Web. La APK local usa firma debug; las huellas completas se guardan en registros/diagnostico_google_cierre.json. Firebase Console y la firma de la APK instalada están pendientes de contraste: ADB no detectó el teléfono en esta sesión. El acceso Google y sus roles siguen sin aprobarse.')
# Remove only one byte-identical repeated image; original occurrence remains in manual.
for i in [112,113]:
 ps[i]._p.getparent().remove(ps[i]._p);removed.append(i)
# Blank paragraphs and forced breaks that do not carry substantive content.
for i,p in enumerate(ps):
 if p._p.getparent() is None:continue
 has_image=bool(p._p.xpath('.//w:drawing|.//w:pict'))
 if not p.text.strip() and not has_image and i!=9:
  if not p._p.xpath('.//w:fldChar|.//w:instrText|.//w:sectPr'):
   p._p.getparent().remove(p._p);removed.append(i)
# Keep section beginnings, allow regular content to flow without manual blank pages.
for p in d.paragraphs:
 if p.paragraph_format.space_after is not None and p.paragraph_format.space_after > Pt(16) and p._p not in [q._p for q in ps[:10]]:
  p.paragraph_format.space_after=Pt(8)
 if p.style.name=='Heading 1':p.paragraph_format.page_break_before=p.text not in ['Evidencias de resultados del repaso','Actividades extra','Conclusiones de la unidad 3']
 if p._p.xpath('.//w:drawing'):
  p.paragraph_format.keep_with_next=not bool(p.text.strip())
 if p.style.name=='Caption':p.paragraph_format.keep_with_next=False
# Keep each Android heading and explanation with its capture.
android=False
for p in d.paragraphs:
 if p.text=='Inicio y robot Rive':android=True
 if p.text=='Matriz de requisitos y evidencias':android=False
 if android and p.style.name!='Caption':p.paragraph_format.keep_with_next=True
# State audit in matrix without approving security / OAuth.
t=d.tables[0]
for row in t.rows:
 text=' '.join(c.text for c in row.cells)
 if 'Credenciales' in text or 'credenciales' in text:
  row.cells[-1].text='Pendiente: firebase_options.dart aparece en el historial local; ver auditoria_cierre.json. No se auditó el remoto completo.'
 if 'commits' in text.lower() and 'Entrega' in text:
  row.cells[-1].text='Flutter cumple mínimo local; backend con cambios sin publicar. Sin commits ni push en esta sesión.'
 for c in row.cells:
  for p in c.paragraphs:
   p.paragraph_format.keep_with_next=False
settings=d.settings.element
u=OxmlElement('w:updateFields');u.set(qn('w:val'),'true');settings.append(u)
d.save('entrega_u3/Portafolio_U3_Frontend_ENTREGA.docx')
Path('entrega_u3/registros/compactacion.json').write_text(json.dumps({'original':str(src),'parrafos_vacios_o_saltos_eliminados':removed,'duplicado_identico_eliminado':'Resumen backend repetido; se conserva en sección 15 del manual','imagenes_antes':46,'imagenes_despues':len(d.inline_shapes),'estilos_margenes_fuentes_tamanos_imagenes':'conservados; ajuste de saltos y agrupación de captura con pie'},indent=2,ensure_ascii=False))
print('saved',len(d.paragraphs),len(d.inline_shapes))
