from pathlib import Path
import json,subprocess,hashlib,re
reg=Path('entrega_u3/registros');audit=json.load(open(reg/'auditoria_cierre.json'))
Path('ENTREGA_TEAMS/Enlaces_repositorios.txt').write_text('''REPOSITORIOS PARA TEAMS — comprobación local 1 de diciembre de 2026

Flutter — rama ProyectoVideojuego
https://github.com/Venus-Semino/login_rive_animation/tree/ProyectoVideojuego
Historial:
https://github.com/Venus-Semino/login_rive_animation/commits/ProyectoVideojuego

Spring Boot — rama master
https://github.com/Venus-Semino/TiendaVideojuegos_PAplicada-Venus/tree/master
Historial:
https://github.com/Venus-Semino/TiendaVideojuegos_PAplicada-Venus/commits/master

Los enlaces derivan de git remote y de las ramas locales. No se verificó acceso público ni estado remoto en GitHub. Comprueba acceso del docente.
PENDIENTE: el backend conserva sin publicar imageUrl, seguridad, checkout y asistente, entre otros cambios. El enlace aún no garantiza la versión demostrada. No se hizo commit ni push; se necesita autorización antes de publicarla.
''')
Path('RESPALDO_ENTREGA/GUIA_CIERRE_Y_TEAMS.txt').write_text('''CIERRE U3 / HITO 2 — 1 de diciembre de 2026 (America/Mexico_City)
ESTADO: preparación parcial verificable, pendiente intervención. No entregar como si Google estuviera aprobado.

GOOGLE — CONFIGURACIÓN EXTERNA QUE DEBE REALIZAR LA USUARIA
1. Firebase Console: proyecto flutter-spring-venus. Authentication > Sign-in method / Método de acceso > Google: habilitar, elegir correo de soporte y guardar. No deshabilitar correo/contraseña.
2. Configuración del proyecto > General > Tus apps > Android com.example.login_rive_animation. No crear otra app con otro paquete.
3. Agregar SHA-1 y SHA-256 de la firma que realmente tenga instalada el Samsung. La APK LOCAL app-debug.apk tiene:
SHA-1 F9:8E:62:C3:E0:96:22:41:B8:9F:61:05:B7:A0:5B:93:93:D9:30:78
SHA-256 C3:E5:79:93:36:72:48:49:4A:2B:45:36:FB:98:5E:2D:8D:90:E1:8F:CB:AD:24:30:BE:EC:88:05:4E:4C:49:50
La firma instalada aún NO se pudo leer: no hay dispositivo en adb devices. Si se instala desde Play, registrar también el certificado de firma de Play; la clave de subida no lo sustituye.
4. Descargar google-services.json actualizado y colocarlo en entrega_u3/entrada_google/google-services.json. Confirmar que terminaste; aún no se reemplazó el archivo de Android.
5. Debe corresponder al mismo proyecto/paquete y contener oauth_client client_type 3 (Web). Si no aparece, revisar en Google Cloud Console > APIs y servicios > Credenciales que el proyecto sea el mismo: cliente Android con paquete/SHA-1 correctos y cliente Web. Si Firebase no generó el Web, seguir la documentación del plugin para registrar app Web y volver a descargar JSON. No usar un ID Android como serverClientId. Si OAuth exige pantalla de consentimiento, configurar audiencia y usuarios de prueba según la cuenta; no inventar datos ni cambiar permisos sin consultar.
6. Conectar A24, desbloquear y aceptar depuración USB. Contrastar la APK instalada con adb shell pm path com.example.login_rive_animation; copiar el APK a respaldo y usar apksigner verify --print-certs sobre él. Comparar ambas huellas con Console.
7. Tras la confirmación: validar JSON, reconstruir APK con la misma firma y API_BASE_URL correcta, reinstalar sin borrar datos y comprobar Google. El JSON actualizado con Web permite inicializar sin GOOGLE_SERVER_CLIENT_ID explícito.
8. La usuaria elige la cuenta en el selector de Google. Grabar solo el acceso, animación de éxito, catálogo y perfil; excluir el selector y datos ajenos. Comprobar cancelar, error global genérico, logout y permisos de esa identidad. No repetir CRUD ni compra ya demostrados.
9. ADMIN proviene del backend (claim admin o lista de UIDs configurada); no inferirlo del correo ni asignarlo desde Flutter. Si Google usa otro UID, es CLIENTE salvo asignación autorizada. No cambiar roles para hacer pasar una prueba. El registro correo/contraseña exige correo institucional; la rúbrica no exige expresamente restringir Google a ese dominio. Aclarar política antes de añadir restricciones nuevas.
10. Reemplazar solo 02:01–02:07 del recopilatorio por el acceso comprobado. Si el segmento nuevo dura D segundos, desplazar las marcas posteriores D-6 y actualizar matriz/Word. No eliminar el fallo y presentarlo como éxito sin nueva grabación real.
Fuentes: https://firebase.google.com/docs/auth/android/google-signin y https://pub.dev/packages/google_sign_in_android

CAPTURA SUPABASE PENDIENTE
1. Abrir tu proyecto real en https://supabase.com/dashboard.
2. Storage > Files / Archivos > bucket productos.
3. Mostrar el nombre productos, indicador PUBLIC/Público y lista de imágenes existentes (miniaturas/nombres). Si Public no se ve, abrir configuración del bucket en una segunda captura. No cambiarlo sin consultar.
4. Capturar con la herramienta del sistema. Evitar Settings > API, claves, tokens y paneles ajenos. No sustituir por una captura del catálogo: la rúbrica pide el bucket.
5. Guardar la imagen real como ENTREGA_TEAMS/Captura_Supabase_productos.png. Incorporarla al portafolio y actualizar estado en matriz solo después de revisarla.

CAPTURA CORREO DE RECUPERACIÓN PENDIENTE
1. Abrir el mensaje YA recibido de Firebase (buscar en Recibidos y Spam). No es necesario repetir la solicitud ni volver a cambiar la contraseña.
2. Mostrar remitente, asunto, fecha y texto de recuperación. Ocultar el enlace completo, oobCode, tokens y correos ajenos antes de compartir; no alterar el resultado que demuestra el correo.
3. Guardar captura real como ENTREGA_TEAMS/Correo_recuperacion.png. No usar la confirmación genérica de la app como prueba de recepción.
4. Añadir al portafolio junto a Solicitud de recuperación y actualizar matriz. No volver a usar un enlace vencido.

QUÉ SUBIR A CADA ACTIVIDAD DE TEAMS
Hito 1 (actividad del 24 de noviembre; revisión del 25): ambos enlaces de Enlaces_repositorios.txt y capturas móviles de registro real, mensaje global de login y correo recibido. Alternativa oficial: video de máximo 1 minuto que cubra esos requisitos; el recopilatorio de 4:28 no cumple ese máximo para Hito 1. Se pueden usar las capturas existentes 06_registro_cuenta_creada.png y 02_login_error_global.png, junto con el correo pendiente. No se preparó una entrega nueva de Hito 1 ni se alteran evidencias anteriores.
Hito 2 (actividad del 1 de diciembre; revisión presencial del 2): adjuntar Hito_2_Demostracion_Venus_Semino.mp4, Captura_Supabase_productos.png real y ambos enlaces con rama. La guía no exige APK, ZIP del código ni PDF. Antes de entregar, publicar el backend requiere autorización y resolver la exposición histórica; no se hizo automáticamente.
Portafolio Unidad 3 (actividad separada): adjuntar Portafolio_U3_Frontend_ENTREGA.docx. El sitio oficial consultado describe los hitos, pero no contiene una rúbrica específica del portafolio U3: verificar las instrucciones de esa actividad en Teams. Repasos y actividades personales siguen pendientes; no inventar resultados.
No subir RESPALDO_ENTREGA, registros, matriz, APK, JSON de Firebase, propiedades locales ni videos individuales salvo que el docente los solicite expresamente.

EVIDENCIA CONSERVADA
Word original de 57 páginas, PDF, video y registros: RESPALDO_ENTREGA/anteriores/entrega_u3_inicio.
Las capturas U2 y U3 siguen en el documento; solo se retiró una imagen de resumen backend idéntica repetida. El video recopilatorio no se ha modificado.
Los brutos individuales que los registros antiguos ubicaban en /tmp/venus-entrega-work ya no existen aquí. Se conservaron 25 extractos del recopilatorio en videos_individuales, claramente identificados como extractos, sin nuevas grabaciones.
No se repitieron pruebas aprobadas. Los 52 casos Flutter y los 81 ejecutados backend provienen de registros anteriores.

PENDIENTES DE CIERRE
Google real, firma instalada, confirmación Console y segmento nuevo; captura Supabase; correo recibido; evidencias personales de repaso/extras; publicación autorizada de backend y comprobación remota; revisión presencial.
''')
# Current filesystem audit: record paths and risk classes, never secret values.
current=[]
for repo in [Path.cwd(),Path('../base').resolve()]:
 for p in repo.rglob('*'):
  if not p.is_file() or any(n in p.parts for n in ['.git','build','.dart_tool','RESPALDO_ENTREGA','entrega_u3_backup_2026-12-01']):continue
  rel=str(p.relative_to(repo))
  if re.search(r'firebase_options\.dart$|application-dev\.properties$|firebase-debug\.log$|google-services\.json$|\.env(?:\.|$)|\.(jks|keystore)$',rel):
   tracked=subprocess.run(['git','-C',str(repo),'ls-files','--error-unmatch',rel],capture_output=True).returncode==0
   current.append({'repo':str(repo),'ruta':rel,'rastreado':tracked,'nota':'Config Firebase cliente no equivale a clave privada; revisar restricciones. Propiedades/env/logs quedan fuera de Teams.'})
(reg/'archivos_sensibles_actuales.json').write_text(json.dumps(current,indent=2,ensure_ascii=False))
