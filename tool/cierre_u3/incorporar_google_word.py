from docx import Document
from docx.oxml.ns import qn
from pathlib import Path
p=Path('entrega_u3/Portafolio_U3_Frontend_ENTREGA.docx');d=Document(p);ps=d.paragraphs
for i,h in enumerate(ps):
 if h.text=='Google Sign-In: comprobación pendiente':
  h.runs[0].text='Google Sign-In comprobado en Samsung'
  for r in h.runs[1:]:r.text=''
  desc=ps[i+1];text=('Se comprobó el acceso real con Google, la sesión Firebase, el catálogo protegido y el perfil ADMIN con foto, correo, UID y fecha. La interfaz conserva la gestión y las dos pestañas sin carrito; no se cambiaron roles ni se repitieron CRUD o compras. El JSON anterior carecía de OAuth; se sustituyó por el archivo actualizado. Proveedor Google, cliente Web y ambas huellas de la APK instalada coinciden con Firebase. El selector nativo se comprobó en español. La toma final existe en el Samsung; su transferencia quedó incompleta y falta recuperarla para reemplazar el segmento 02:01–02:07. No se presenta el video antiguo como corregido.')
  desc.runs[0].text=text
  for r in desc.runs[1:]:r.text=''
  rid,_=d.part.get_or_add_image('entrega_u3/evidencias/51_google_uid_admin_final.png')
  blips=ps[i+2]._p.xpath('.//a:blip')
  if len(blips)!=1:raise ValueError('Imagen Google no identificada unívocamente')
  blips[0].set(qn('r:embed'),rid)
  cap=ps[i+3];cap.runs[0].text='Captura real del Samsung Galaxy A24: 51_google_uid_admin_final.png'
  for r in cap.runs[1:]:r.text=''
  break
else:raise RuntimeError('No se encontró sección Google pendiente')
# Current remote checks, without claiming a complete remote audit.
for p0 in d.paragraphs:
 if p0.text.startswith('Auditoría: registros/auditoria_cierre.json.'):
  p0.runs[0].text='Auditoría: registros/auditoria_cierre.json y configuracion_historica_remota.json. El objeto histórico de lib/firebase_options.dart también se confirmó en GitHub. Retirarlo del árbol actual no lo elimina de commits anteriores. El requisito de ausencia histórica sigue sin cumplirse; no se modificó el historial.'
  for r in p0.runs[1:]:r.text=''
d.save(p)
