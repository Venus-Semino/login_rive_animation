# VENUS / PLAY

Aplicación Flutter con Firebase Authentication, Google Sign-In y catálogo Spring Boot. La tienda presenta destacados del catálogo real, búsqueda, categorías, filtros en BottomSheet, detalles, carrito de sesión y navegación inferior. Las cuentas con permiso del servidor tienen gestión de productos en Mi cuenta.

## Auditoría final de Hito 1 y Hito 2

Corte: 30 de noviembre de 2026, America/Mexico_City. Referencia obligatoria: rúbrica oficial suministrada por la propietaria en esta conversación. Esta es una estimación técnica del estado local; no acredita entrega en Teams ni sustituye la revisión presencial. Las secciones posteriores conservan el historial de implementación. En caso de discrepancia, prevalece esta auditoría.

**Resultado:** las funciones principales están implementadas y probadas. Hay pendientes indispensables de seguridad, configuración OAuth y entrega. No debe presentarse el proyecto como totalmente terminado mientras sigan pendientes. No se implementó voz ni escáner, no se cambiaron las animaciones originales, no se borraron datos ni se realizaron commits o push.

### Matriz oficial y puntuación estimada

Los máximos son oficiales. Las fracciones y puntos parciales son juicio técnico de esta auditoría: la rúbrica no proporciona subponderaciones por inciso. «Emulado» identifica Firebase Authentication Emulator; «simulado» identifica dobles HTTP, identidad o proveedor exclusivamente de pruebas.

| Hito | Criterio oficial | Máximo | Estado | Evidencia técnica | Estimación | Pendientes |
|---|---|---:|---|---|---:|---|
| 1 | Login seguro según OWASP | 5 | Parcial: flujo verificado, hallazgo de seguridad heredado | Sin regex de complejidad; presencia; único mensaje Credenciales inválidas; sad/happy reales; carga; espera 1200 ms; pushReplacement; SDK Firebase emulado y rutas verificadas | 4 | Clave JWT heredada pública pendiente de externalización/rotación autorizada |
| 1 | Registro validado y Firebase real | 6 | Implementado; UI controlada y SDK emulado verificados | Pantalla propia, regreso, dominio institucional, reglas visibles, 8 caracteres y complejidad, confirmación, errores por campo, createUserWithEmailAndPassword y aviso | 5 | Evidencia del registro institucional de producción en Firebase Console; no se crean cuentas reales durante esta auditoría |
| 1 | Recuperación y logout | 4 | Implementado; correo real histórico y SDK emulado verificados | sendPasswordResetEmail; cinco mensajes reales recibidos de este proyecto en noviembre; signOut y retorno con limpieza de rutas | 4 | Captura del correo sin exponer su enlace/código; aceptar diferencia Mi cuenta frente al AppBar original |
| 1 | Temática, diez productos y backend | 3 | Implementado y verificado con PostgreSQL real | Tienda de videojuegos, 11 filas originales, nombre/precio/categoría/stock y API Spring Boot; no catálogo estático en producción | 3 | Ninguno técnico; mostrarlo en el video |
| 1 | Credenciales fuera de GitHub | 2 | No cumplido en el repositorio publicado | application-dev.properties ignorado y sin historial; Gemini privado; firebase_options.dart publicado e histórico; JWT heredado incrustado en fuente pública | 0 | Revisar retirada pública e historial y aprobar rotación JWT. Ignorar un archivo no borra versiones anteriores |
| 2 | imageUrl y Supabase | 6 | Implementado y verificado con servicios reales | Entidad, dominio, mapper, columna PostgreSQL, 11 URL públicas del bucket productos; 11 JPEG descargados/decodificados y coincidentes con los originales locales; Image.network + errorBuilder | 6 | Captura del panel del bucket para Teams |
| 2 | CRUD Flutter–Spring–PostgreSQL | 7 | Implementado y verificado por capas | Formularios/API Flutter con dobles; endpoints y persistencia en PostgreSQL temporal real; permisos por UID; ADMIN sin carrito/compra; CLIENTE sin escrituras administrativas | 7 | Publicar cambios actuales del backend tras autorización; recorrido único con sesión Firebase de producción no atribuido a estas pruebas |
| 2 | Diseño y errores de red | 4 | Parcial | Identidad nativa luminosa, portadas, precios, stock, estado Servidor no disponible y Reintentar; TCP real caído/recuperado y ciclo real de Spring Boot comprobados | 3 | No hay distinción específica de stock positivo bajo frente a abundante. No se añadió un rediseño durante esta auditoría |
| 2 | Buscador y filtros | 3 | Implementado y verificado | Nombre, categorías, plataforma, precios, disponibilidad, orden y combinaciones; preservación al navegar | 3 | Ninguno técnico |
| 2 | Gafete y perfil | 3 | Implementado y verificado con SDK emulado/dobles | currentUser, correo, avatar/fallback, UID desplegable, fecha de creación y logout; sin diagnósticos internos para clientes | 3 | Evidencia audiovisual con la cuenta real al grabar |
| 2 | Google Sign-In y robot | 4 | Parcial; autenticación real no verificada | Paquete, botón, credencial Firebase, celebración compartida y cancelación/error implementados. Credencial Google emulada comprobada; no equivale a Google OAuth | 1 | JSON Android sin oauth_client, falta verificar proveedor/SHA-1/cliente web y acceso Google real |
| 2 | Demostración móvil y revisión | 3 | Ejecución Android verificada; entrega pendiente | Android 15/API 35 x86_64, SDK Rive real, capturas y APK normal. Sin usar Galaxy | 1 | Video móvil, envío Teams y revisión presencial del 2 de diciembre. No se otorgan los tres puntos completos |
| Extra | Chat con IA y catálogo real | 6 | Integración Gemini real verificada | Proveedor HTTPS real; contexto comercial de PostgreSQL; IDs/stock/precio validados tras inferencia; consultas oficiales de presupuesto, Xbox, mínimo y combinación | 6 | Mostrarlo en la grabación con cuenta CLIENTE; el recorrido completo con Firebase de producción sigue sin acreditarse |
| Extra | Voz o escáner visual | 3 | No implementado por decisión expresa | Sin speech_to_text ni ML Kit | 0 | No implementarlo |
| Extra | Animación adicional fluida | 2 | Implementación verificada; origen/documentación parcial | Segundo asset Rive independiente con toque 1 → 2 → 1 y acceso al chat; happy original reutilizado en confirmación; fondo ambiental Flutter | 1–2 | Adjuntar enlace/atribución Rive Community del secundario o confirmar aceptación del profesor. Reutilizar happy no constituye por sí solo un asset nuevo; el fondo Flutter no sustituye este criterio |

**Estimación conservadora:** Hito 1 **16/20**; Hito 2 **24/30**; extras **7–8**. Son **40/50 puntos base**, más **7–8 extras**, es decir **47–48 puntos si el profesor suma los extras a esos 50**. No se supone una fórmula de conversión a calificación, tope o puntos oficialmente otorgados. Resolver seguridad, OAuth y evidencias podría mejorar la valoración; no se garantiza una nota. La entrega del Hito 1 y su revisión ya ocurrieron en calendario: esta auditoría del estado actual no prueba qué versión se entregó entonces.

### Correcciones funcionales de esta auditoría

1. Login: el vacío y las credenciales incorrectas usan el mismo mensaje global y el robot original de error. Se conserva la espera original de éxito de 1200 ms y se reemplaza la ruta al catálogo.
2. Logout: vuelve a un login nuevo y retira todas las rutas privadas; funciona cuando el catálogo es la raíz después del reemplazo. No se alteraron archivos Rive, máquinas, controladores, estados, transiciones ni velocidades.
3. Chat: un 400 de validación ya no bloquea el compositor ni contamina el historial del siguiente intento. Los fallos transitorios conservan el reintento sin duplicar mensajes.
4. Presupuestos: se corrige la lectura de MXN con miles, por ejemplo $1,500 y $1,500.00, además de decimal 350,50.
5. Respuestas comerciales: una llamada real seleccionó Minecraft en vez del mínimo Terraria en Sandbox. El mínimo lo calcula ahora Spring Boot con el catálogo filtrado y precios actuales. Otra llamada devolvió dos recomendaciones cuando se pidieron tres: se completa/trunca la cantidad con productos elegibles reales, después de validar la respuesta Gemini. No es un proveedor simulado ni una respuesta inventada; Gemini sigue interpretando intención y filtros.
6. Red: se conserva la vista existente y se corrige su texto a Servidor no disponible. Reintentar consulta nuevamente el servicio.
7. Seguridad de entrega: se agregaron exclusiones locales y se retiró solo del índice lib/firebase_options.dart; el archivo local sigue disponible. Esa retirada está preparada para revisión, sin commit. No borra lo que ya existe en GitHub ni en el historial.

### Resultados y alcance de las pruebas

- `flutter analyze`: sin incidencias. **52 pruebas Flutter aprobadas** en la ejecución final.
- **83 pruebas Spring Boot aprobadas, cero fallos y cero omitidas**, con PostgreSQL temporal real, V004 repetible, CRUD, permisos, concurrencia, rollback e idempotencia. Incluyen las nuevas regresiones de miles, mínimo y cantidad de recomendaciones.
- **19 escenarios Android aprobados**: tienda/asistente 10, ADMIN 4, formularios/auth/red 4 y teclado nativo 1. Los mensajes tearDownAll del runner no se suman como casos funcionales.
- **Gemini real:** dos casos JUnit con seis llamadas de proveedor en la suite final. Se comprobaron recomendación general, tres productos bajo $500, Xbox, el mínimo Sandbox, combinación dentro de $500 y el endpoint con PostgreSQL temporal. Se conservan los fallos semánticos iniciales y las correcciones de servidor; no se sustituyeron las aserciones por comprobaciones más débiles.
- **Red real:** Spring Boot respondió 401 sin sesión, se detuvo, se comprobó conexión rechazada y se reinició hasta 401. La UI se comprobó contra un servidor TCP controlado que se cierra y recupera; no se atribuye ese fixture a Spring Boot ni a una sesión cloud.
- **Supabase real:** 11 portadas descargadas y decodificadas, HTTP 200; las 11 coinciden por hash con los archivos originales de imágenes proporcionados.
- **Entrega:** APK normales ARM64 y x86_64 compilados; arquitecturas, ausencia de clave Gemini y assets Rive originales verificados. [APK ARM64](build/app/outputs/flutter-apk/play-arm64-debug.apk) y [APK AVD](build/app/outputs/flutter-apk/play-emulator-debug.apk).
- Evidencia local ignorada: [resumen](build/audit/summary.json), [JUnit](build/audit/backend-junit/), [seguridad](build/audit/security.json), [historial](build/audit/history.json), [portadas](build/audit/covers.json), [catálogo](build/audit/catalog.json), [correo histórico sin códigos](build/audit/mail-recovery.json), [recuperación Spring](build/audit/backend-recovery.json) y logs `build/audit/`. Para entregar esas evidencias deben adjuntarse a Teams o seleccionarse explícitamente para documentación pública; Git no las publica automáticamente.
- Capturas: [login normal](build/evidence/09-aplicacion-normal.png), [asistente](build/evidence/03-play-assistant.png), [recomendaciones controladas](build/evidence/04-recomendaciones.png), [teclado nativo](build/evidence/08-teclado-nativo.png), [ADMIN sin carrito](build/evidence/10-admin-catalogo.png) y [auth emulada](build/evidence/13-auth-audit-login.png).

Las pruebas móviles nuevas detectaron un diálogo ANR de Messages ajeno a VENUS que robaba el foco del AVD. Se cerró en el AVD aislado y se repitieron. También se corrigió el harness que intentaba ocultar un TestTextInput no registrado y conservaba un cliente de texto obsoleto al reactivar la contraseña. La prueba de auth introduce ese segundo texto mediante el controlador; la prueba dedicada del IME sí comprueba el teclado nativo. Se conservan los logs fallidos para no ocultar el diagnóstico.

**Servicios y dobles:** Firebase SDK usa Authentication Emulator, no cuentas cloud nuevas. La prueba real Gemini + PostgreSQL temporal + MockMvc sustituye solamente el verificador de identidad. La otra prueba Gemini usa exportación comercial de solo lectura del catálogo real, con repositorio de prueba. Las capturas de tienda/chat/ADMIN usan fixtures, salvo el login normal y el flujo de autenticación emulada. Ninguna captura con fixtures acredita por sí sola IA, OAuth o persistencia de producción.

**Datos:** las pruebas destructivas usan PostgreSQL temporal con guardia aleatoria. No se aplicaron migraciones a la base propietaria en esta auditoría. Se conservaron 11 productos. Frente a la exportación de la sesión anterior, al leer se observaron stocks diferentes: IDs 1 (12 → 11), 4 (10 → 8) y 6 (14 → 13). No se atribuye su origen ni se revierten: esta auditoría solo ejecuta SELECT sobre la base real. Las huellas de las tres compras y sus tres líneas coinciden al cierre de la auditoría; la FK real conserva RESTRICT. No se eliminó ni modificó el historial. V004 y la protección de compras históricas se verifican en el entorno aislado.

### Gemini real

La clave está en .gemini.env del backend, ignorada y con permisos 600. El proceso usa GEMINI_API_KEY; nunca la recibe Flutter. Se verificó ausencia de esa clave exacta en archivos públicos actuales, blobs históricos locales inspeccionados y logs. No se guardan el token Firebase, UID, perfil ni datos administrativos en el contexto del proveedor. El chat advierte sobre datos personales y filtra patrones conocidos; no se presenta ese filtro como un sistema infalible de anonimización.

Modelo configurado/predeterminado: gemini-3.5-flash-lite. El backend consulta PostgreSQL antes y después del modelo, valida IDs y filtros, calcula importes y mínimos, y acota seis tarjetas, 1000 caracteres por mensaje, 12 turnos/6000 caracteres y 10 peticiones/minuto por UID con una en curso. Los errores de cuota, transporte, timeout y JSON inválido tienen pruebas controladas; no se agotó deliberadamente la cuota real. No hay fallback simulado en la aplicación normal.

### Google Sign-In real

**No acreditado.** android/app/google-services.json pertenece al proyecto y paquete actuales, pero su lista oauth_client está vacía. Las compilaciones auditadas no pasaron GOOGLE_SERVER_CLIENT_ID. No se pudo confirmar mediante archivos locales si el proveedor Google está habilitado en la consola. No debe confundirse una credencial Google del Authentication Emulator con OAuth real.

Para completarlo: comprobar proveedor Google habilitado; registrar SHA-1 del certificado realmente usado por debug/release y paquete com.example.login_rive_animation; descargar JSON actualizado que incluya cliente web tipo 3, o proporcionar su ID público mediante GOOGLE_SERVER_CLIENT_ID. Ese ID no es un client secret. Luego comprobar cuenta Google real, Firebase User, celebración y catálogo. No se cambiaron claves ni configuración de la consola para aparentar esa prueba. Documentación primaria: [Firebase](https://firebase.google.com/docs/auth/flutter/federated-auth) y [plugin Android](https://pub.dev/packages/google_sign_in_android).

```sh
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/login_videogame/android
./gradlew signingReport
```

### Archivos sensibles e historial

- **lib/firebase_options.dart:** sigue local, está ignorado y fue retirado del índice (`D` preparado). Sigue publicado en ProyectoVideojuego y en el historial desde 5aa87eb, 16 de noviembre. Normalmente contiene configuración cliente Firebase, pero la rúbrica exige excluir ese archivo. Cumplimiento público pendiente.
- **application-dev.properties:** ignorado, no rastreado y sin apariciones en el historial inspeccionado. Credencial PostgreSQL por variable de entorno; el helper puede obtenerla de .pgpass en memoria.
- **.gemini.env y .env.local:** ignorados, permisos 600. El UID administrador permanece privado. No se imprimen valores en este informe.
- **JWT heredado:** JwtUtil.java contiene una clave fija publicada; debe externalizarse y rotarse. La propuesta está en build/audit/proposed-JwtUtil.java. La revisión automática rechazó aplicar esa rotación sin autorización explícita porque invalidaría tokens heredados e interrumpiría esas sesiones. No se modificaron la clave activa ni la configuración privada. Firebase ID Token no necesitaría cambiar. Esta corrección queda pendiente de autorización; el hallazgo impide afirmar que todas las credenciales están protegidas.
- **Historia Git:** se inspeccionaron todos los refs locales, incluidos respaldos/stash, con búsqueda de la clave Gemini conocida y bloques de clave privada en blobs de hasta 2 MB: 276 Flutter y 95 backend en la primera pasada. No se encontraron esos patrones. Es una comprobación acotada, no una certificación de ausencia de cualquier secreto desconocido; el JWT fijo se detectó por inspección adicional.
- Añadir .gitignore o retirar del índice no elimina datos de commits antiguos. Limpiar historia publicada, revocar/rotar y publicar la retirada requiere coordinarse después de revisar este informe. No se reescribió historia ni se hizo push.

### Repositorios, ramas y calendario de commits

Ambos repositorios se comprobaron como **públicos** mediante GitHub. Flutter: [Venus-Semino/login_rive_animation](https://github.com/Venus-Semino/login_rive_animation), trabajo en **ProyectoVideojuego**, HEAD ae542aa; rama predeterminada main en 92559e5. Backend: [Venus-Semino/TiendaVideojuegos_PAplicada-Venus](https://github.com/Venus-Semino/TiendaVideojuegos_PAplicada-Venus), trabajo/predeterminada **master**, HEAD 23a63f1. No se cambiaron ramas.

**Publicación pendiente:** ADMIN sin carrito y las correcciones de auditoría están locales. Gran parte de la integración Firebase/imageUrl/compras/Gemini del backend permanece modificada o sin rastrear en master; GitHub no contiene esa implementación solo porque funcione en este equipo. El wrapper properties del backend también está pendiente de incluir. Entregar únicamente el enlace actual del backend no demuestra el Hito 2.

Conteo sobre commits regulares alcanzables desde HEAD, sin merges ni stash: Flutter **15 commits en 13 días**, Hito 1 **11 en 10 días** hasta el 24 de noviembre, Hito 2 **4 adicionales en 3 días** (28, 29 y 30 de noviembre). Cumple el mínimo temporal solicitado para Flutter. Backend: **14 commits históricos**, último 11 de agosto; **cero commits posteriores al Hito 1**. Si el mínimo de días se exige por repositorio, el backend no lo acredita. No se puede solucionar creando hoy commits con fechas ficticias: confirmar con el profesor el alcance de esa condición. Los refs de respaldo y stash no se cuentan para inflar la entrega.

Fechas siguientes en America/Mexico_City. Autor y committer coinciden en día en todos los commits mostrados; el inicial backend tiene minutos distintos, sin cambio de día. El informe no asegura la hora límite de Teams, que no fue proporcionada.

**Flutter, rama ProyectoVideojuego:**

| Commit | Fecha del autor | Asunto |
|---|---|---|
| `ae542aa` | 2026-11-30T17:04:26-06:00 | feat: integrate PLAY Assistant for product recommendations and chat functionality |
| `b9e8e94` | 2026-11-29T19:41:59-06:00 | feat: Implement checkout functionality with purchase confirmation |
| `f56422f` | 2026-11-29T18:07:52-06:00 | feat: update videogame application |
| `fc1f708` | 2026-11-28T19:06:39-06:00 | feat(catalog): implement CRUD, product images and Google authentication |
| `fade6f7` | 2026-11-24T22:45:11-06:00 | feat: Refactor login and product screens, integrate API service for product retrieval |
| `e9b97af` | 2026-11-23T17:38:04-06:00 | feat: Add authentication screens and components |
| `83fccce` | 2026-11-23T14:20:14-06:00 | feat(products): add ProductsScreen and API service for product retrieval |
| `5aa87eb` | 2026-11-16T22:36:27-06:00 | feat(firebase): integrate Firebase authentication and core services |
| `d6498b0` | 2026-11-09T17:59:26-06:00 | feat(login): add success/fail triggers with email and password regex validation |
| `f71893c` | 2026-10-21T17:43:44-06:00 | "feat(login): focus-based bear reactions and numLook behavior with typing debounce" |
| `265d967` | 2026-10-19T17:50:18-06:00 | "feat(rive): wire up isChecking/isHandsUp inputs on login" |
| `dd05930` | 2026-10-14T17:46:57-06:00 | feat(login): add email and password inputs |
| `6f33eb5` | 2026-10-12T17:54:17-06:00 | feat(ui): wrap rive animation with SafeArea, Padding, and responsive layout |
| `a6dd260` | 2026-10-07T17:50:34-06:00 | feat(rive): animation added |
| `6831631` | 2026-10-05T17:55:13-06:00 | First commit |

**Backend, rama master:**

| Commit | Fecha del autor | Asunto |
|---|---|---|
| `23a63f1` | 2026-08-11T17:07:47-06:00 | Enhance README with data management and security details |
| `a5b0ada` | 2026-08-11T16:58:59-06:00 | Create README.md for Tienda de Videojuegos API |
| `86f8105` | 2026-08-04T07:19:11-06:00 | feat(auth): configure JWT authorization with Swagger and Spring Security |
| `28d821d` | 2026-07-30T20:33:48-06:00 | feat(auth): configure JWT authorization with Swagger and Spring Security |
| `be2b1ea` | 2026-07-30T19:59:01-06:00 | feat(auth): configure JWT authorization with Swagger and Spring Security |
| `0ee1376` | 2026-07-30T18:55:55-06:00 | feat(auth): add login endpoint with JWT token generation and password encryption |
| `44910e3` | 2026-07-28T08:46:02-06:00 | feat(web): add REST controllers, services, and repositories for Client and Purchase |
| `ba84de2` | 2026-07-27T19:41:46-06:00 | feat(web): add REST controllers, services, and repositories for Console and Videogame |
| `d4b74b4` | 2026-07-23T08:40:57-06:00 | fix(persistence): resolve schema validation errors in Compra and Videojuego entities |
| `79d4e4a` | 2026-07-23T08:27:19-06:00 | fix(persistence): add Compravideojuego entity to resolve compilation error |
| `9b56a59` | 2026-07-23T08:24:10-06:00 | feat(domain): add domain POJOs and MapStruct mappers for all entities |
| `ed7707b` | 2026-07-23T07:45:28-06:00 | feat(persistence): implement Cliente and Compra repositories and entity relationships |
| `5194e0c` | 2026-07-21T08:15:48-06:00 | feat(persistence): implement Consola and Videojuego repositories and entity relationships" |
| `ae0bd11` | 2026-07-20T08:08:07-06:00 | chore: initial Spring Boot project setup |

El Hito 1 debía entregarse el martes 24 de noviembre y revisarse el miércoles 25. Hito 2: martes 1 de diciembre; revisión miércoles 2. El último commit existente Flutter es del 30 de noviembre, anterior al día de entrega del Hito 2. No se puede certificar aún el último commit de la entrega final porque estos cambios no se han autorizado para commit/push.

### Comandos definitivos de ejecución

Requisitos de este checkout: Java **25** (lo exige build.gradle), Gradle Wrapper del proyecto, Flutter/Dart compatibles con pubspec.lock, PostgreSQL existente y SDK Android API 35 para el AVD probado. El README antiguo del backend que menciona Java 17 no describe su toolchain local actual.

```sh
# Terminal 1: Spring Boot con configuración privada ya preparada.
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/login_videogame
python3 tool/run_backend.py

# Terminal 2: AVD aislado configurado en este equipo.
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/login_videogame
ANDROID_AVD_HOME="$PWD/.dart_tool/play_avd" "$HOME/Android/Sdk/emulator/emulator" -avd Play35 -port 5560 -no-window -no-snapshot -no-audio -no-boot-anim -gpu swiftshader -feature -Vulkan -memory 2560 -cores 2

# Terminal 3: aplicación normal en el AVD, no el runner de pruebas.
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/login_videogame
flutter pub get
flutter run -d emulator-5560 --dart-define=API_BASE_URL=http://10.0.2.2:8080

# APK normal ARM64.
flutter build apk --debug --target-platform android-arm64 --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

El backend usa **8080**, diferencia intencionada frente al 8090 de la guía. Conexión PostgreSQL existente IPv6 ::1:5432, base Tienda-videojuegos-venus. El helper carga Gemini exclusivamente en el proceso, activa dev y usa .env.local/application-dev.properties privados y SPRING_DATASOURCE_PASSWORD o .pgpass. No ejecutar migraciones ni reinicializar esa base para demostrar el proyecto. En un clon limpio deben suministrarse privadamente las configuraciones excluidas; no se obtiene una instalación completa solo del GitHub actual.

El APK ARM64 con API localhost requiere `adb -s ID_DISPOSITIVO reverse tcp:8080 tcp:8080` para USB, o recompilar con dirección LAN. Ningún comando de la auditoría se ejecutó contra el Galaxy. Un AVD que ya está arrancado no necesita abrirse dos veces. Antes de una ejecución normal, cerrar los runners de prueba y no configurar Firebase Auth Emulator en esa ejecución.

Pruebas definitivas del código local, usando siempre su PostgreSQL aislado:

```sh
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/login_videogame
flutter analyze
python3 tool/build_rive_test_runtime.py
LD_PRELOAD="$PWD/.dart_tool/rive_test_native/build/librive_text.so" flutter test
# En shell privado; nunca imprimir las variables ni activar set -x.
(
  source ../base/.gemini.env
  export PLAY_LIVE_CATALOG="$PWD/.dart_tool/audit_live_catalog.json"
  cd ../base
  python3 database/tests/check_checkout.py
)
# Authentication Emulator, otra terminal:
firebase emulators:start --only auth --project demo-venus-play --config .dart_tool/play_firebase/firebase.json
python3 tool/check_auth_emulator.py
flutter drive --driver=test_driver/integration_driver.dart --target=integration_test/auth_audit_android_test.dart -d emulator-5560
flutter drive --driver=test_driver/integration_driver.dart --target=integration_test/autonomous_android_test.dart -d emulator-5560
flutter drive --driver=test_driver/integration_driver.dart --target=integration_test/admin_android_test.dart -d emulator-5560
python3 tool/check_android_keyboard.py
```

La exportación comercial es una instantánea privada de prueba, no el catálogo que usa la aplicación: producción consulta PostgreSQL en cada solicitud. Sin GEMINI_API_KEY los casos live se omiten explícitamente; no presentar esa ejecución como Gemini real.

### Guion de video y explicación presencial

**Hito 1, hasta un minuto:** 0:00–0:10 mostrar emulador/dispositivo y login con error global/sad; 0:10–0:30 registro con correo institucional y validaciones, luego registro real y evidencia Firebase Console; 0:30–0:40 recuperación y correo recibido, ocultando enlace y código; 0:40–1:00 login/happy/espera, catálogo de 11 juegos y logout desde Mi cuenta. La auditoría no grabó ni envió esa evidencia histórica de Teams. No simular un registro cloud con la cuenta del emulador ni mostrar claves en terminales.

**Hito 2, unos tres minutos, aplicación normal Android:**

| Tiempo | Acción visible | Explicación breve |
|---|---|---|
| 0:00–0:15 | Login CLIENTE, happy y catálogo | Firebase valida; se espera la animación original antes del reemplazo |
| 0:15–0:40 | Portadas, nombre/precio/categoría/stock, búsqueda y filtros combinados | Datos consultados a Spring Boot y PostgreSQL; imágenes del bucket productos |
| 0:40–1:10 | Tocar robot, pedir tres juegos por menos de $500, consultar Xbox o mínimo de Sandbox | Gemini interpreta; backend valida IDs y hechos y recalcula mínimos/importes. Reservar tiempo de red |
| 1:10–1:30 | Ver producto, agregar al carrito, variar unidades y mostrar total | Stock mostrado = stock real menos selección; agregar no escribe inventario. Puede omitirse Pagar para no alterar productos originales |
| 1:30–1:45 | Mi cuenta, UID desplegable, fecha y logout | currentUser real; cerrar limpia las rutas privadas |
| 1:45–2:20 | Login ADMIN, dos pestañas, crear/editar/eliminar solo un producto temporal sin compras | El UID autorizado decide el servidor; ADMIN no compra ni tiene carrito. No tocar los 11 originales |
| 2:20–2:40 | Backend apagado, Servidor no disponible, reinicio y Reintentar | Recuperación real de la petición. Capturar móvil, no el escritorio con variables privadas |
| 2:40–3:00 | Toques del segundo robot 1 → 2 → 1 y cierre con repositorios | Asset y controladores originales. Entregar captura del bucket por separado |

Google real se muestra únicamente cuando se complete OAuth y se haya comprobado con una cuenta real. No atribuir cuatro puntos a mostrar el botón. Para evidenciar happy de compra sin escribir en la base del propietario, anexar una ejecución de integración claramente identificada como prueba aislada; no presentarla como compra de producción. Si se necesita el flujo real completo para video, usar un entorno de demostración aislado con datos temporales y autenticación legítima, sin desactivar la verificación de tokens.

En la revisión explicar: Firebase ID token frente a JWT heredado; verificación issuer/audience/firma/expiración; UID único y roles por defecto; separación Flutter/API/dominio/repositorio/JPA; relación consola y imageUrl; selección de carrito frente a descuento transaccional; UUID de idempotencia y bloqueos; FK RESTRICT; Gemini solo lectura y validación posterior; diferencia entre SDK emulado, proveedor simulado y servicios cloud reales. Explicar también los pendientes, sin ocultarlos.

### Pendientes indispensables antes de entregar

1. Autorizar y revisar la corrección de la clave JWT heredada. La revisión automática bloqueó la rotación por su efecto sobre sesiones; no hay autorización implícita sustitutiva.
2. Revisar la retirada de firebase_options.dart del repositorio publicado y el tratamiento del historial. Mantener las configuraciones locales y Gemini/PostgreSQL privados.
3. Completar Google OAuth: proveedor, SHA-1, cliente web/JSON y prueba real; comprobar el recorrido completo con Firebase de producción.
4. Revisar y autorizar commits/push de ambos repositorios, especialmente el backend aún local y su wrapper. No falsificar fechas; aclarar la interpretación temporal para el backend.
5. Capturar el bucket productos, registro Firebase cloud y correo de recuperación sin enlaces sensibles; grabar videos móviles y entregar en Teams. La publicación y entrega no se ejecutaron.
6. Documentar origen Rive Community del secundario o confirmar aceptación; revisar con el profesor la ubicación del logout y la ausencia de distinción visual de stock bajo, sin añadir cambios de diseño no autorizados.
7. Asistir a la revisión del miércoles 2 de diciembre y explicar el código. La auditoría automática no sustituye ese acto.

---

## PLAY Assistant — implementación y demostración

El cliente abre una conversación nativa desde el robot del encabezado, con bienvenida, cinco sugerencias, historial, indicador de consulta, reintento, nueva conversación y tarjetas con detalles y carrito. La instancia del robot conserva la interacción 1 → 2 → 1; no se modificaron sus archivos `.riv`, controladores ni el robot de felicidad. ADMIN conserva la mascota y dispone únicamente de Catálogo y Mi cuenta con gestión de productos. No tiene carrito, botones para agregar productos ni compra. Spring Boot rechaza con 403 sus solicitudes a `/purchases/simulated`, antes de modificar stock o historial; CLIENTE mantiene el flujo de compra y el asistente. No hay voz ni reconocimiento de imágenes.

Flujo: Flutter → `POST /assistant/messages` → Spring Boot → catálogo PostgreSQL → Gemini → validación Spring Boot → Flutter. Firebase ID Token sigue siendo obligatorio; únicamente CLIENTE puede consultar el endpoint. El UID administrador procede de configuración privada del servidor. La conversación permanece en memoria y se reinicia al salir de la sesión.

Gemini recibe mensaje, historial acotado y campos comerciales del catálogo. Devuelve un plan estructurado con intención, filtros e identificadores. Spring Boot vuelve a leer el catálogo después de la inferencia y valida IDs, filtros, precios, stock y suma de combinaciones; construye el texto comercial y las tarjetas con datos de PostgreSQL. No se transmite prosa comercial arbitraria del modelo. El asistente solo consulta: no compra, descuenta stock ni ejecuta SQL generado. Las tarjetas reutilizan el carrito existente y actualizan sus metadatos con la respuesta validada.

El modelo predeterminado es `gemini-3.5-flash-lite`, comprobado mediante llamadas reales. Referencias oficiales: [modelo](https://aistudio.google.com/docs/models/gemini-3.5-flash-lite), [generateContent](https://aistudio.google.com/api-reference/generate-content) y [salida estructurada](https://aistudio.google.com/docs/structured-output). Puede configurarse `GEMINI_MODEL` con un identificador compatible. Se utiliza Java HttpClient y Jackson existentes, sin SDK adicional.

### Configuración y ejecución

`GEMINI_API_KEY` se carga exclusivamente como variable del proceso Spring Boot. El archivo privado local `../base/.gemini.env` está excluido de Git y tiene permisos 600. No se incluye la clave en Flutter, solicitudes del cliente, URL de Gemini ni mensajes de error. El helper solo interpreta `GEMINI_API_KEY` y `GEMINI_MODEL`; no ejecuta el contenido del archivo. No hay proveedor simulado en la aplicación normal: sin clave se devuelve un error de indisponibilidad.

Desde este proyecto, con PostgreSQL en marcha y V004 ya aplicada:

```sh
python3 tool/run_backend.py
# En otra terminal; Android Emulator usa 10.0.2.2 automáticamente:
flutter run -d emulator-5560
# APK normal para ARM64 y API por localhost/USB:
flutter build apk --debug --target-platform android-arm64 --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

El helper conserva el perfil `dev`, `CATALOG_ADMIN_UID` de `.env.local` y `ddl-auto=validate`. Requiere `SPRING_DATASOURCE_PASSWORD` o credenciales locales `.pgpass` para la conexión existente; no escribe contraseñas. En otro equipo, configurar también la URL/usuario PostgreSQL y el proyecto Firebase correspondientes.

Para la exposición: iniciar backend, abrir la aplicación normal con una cuenta CLIENTE y tocar el robot. Consultar «¿Qué juegos están disponibles?», un presupuesto, una plataforma y una comparación entre títulos presentes. Abrir «Ver producto», agregar una recomendación y comprobar el carrito. «Nueva conversación» limpia el historial; volver al catálogo conserva la selección. La compra simulada requiere confirmación explícita en el carrito. ADMIN no dispone de este acceso.

APK normal actualizado: [play-arm64-debug.apk](build/app/outputs/flutter-apk/play-arm64-debug.apk) (solo ARM64; API `http://127.0.0.1:8080`). La copia `app-debug.apk` de entrega contiene el mismo paquete. También se generó [play-emulator-debug.apk](build/app/outputs/flutter-apk/play-emulator-debug.apk), solo x86_64 y API `10.0.2.2`, para reemplazar la aplicación de pruebas en el AVD sin tocar el Galaxy.

### Límites y seguridad

Máximo 1000 caracteres por mensaje, 12 turnos y 6000 caracteres de contexto; al alcanzar el límite se pide una nueva conversación. Por UID se admiten 10 consultas/minuto y una en curso; el limitador reside en memoria de esta instancia. Catálogo máximo: 500 productos; respuesta máxima: seis tarjetas. Conexión a Gemini: 5 s; petición: 20 s, con espera cancelable acotada a 22 s. Se distinguen cuota agotada, fallo de conexión, tiempo agotado y salida inválida, sin exponer mensajes internos del proveedor.

El backend nunca agrega perfiles, correos, ID tokens ni UID al contexto Gemini. Filtra patrones conocidos de datos personales y credenciales escritos en el chat y rechaza instrucciones administrativas frecuentes. Es un filtro preventivo, no una garantía de reconocer cualquier dato personal escrito libremente. La interfaz pide compartir solo preferencias. El modelo no tiene herramientas ni acceso a operaciones administrativas; toda recomendación debe superar validación del servidor.

### Verificación actual y evidencia

- `flutter analyze`: sin incidencias; **50 pruebas Flutter aprobadas**, incluidos carrito, checkout, robots y los diez casos nuevos del asistente y la separación de compras por rol.
- Backend: **80 pruebas, cero fallos y cero omitidas**, con PostgreSQL temporal real y guardia de aislamiento. Incluyen permisos CLIENTE/ADMIN, CRUD, V004 repetible, compra concurrente/idempotente, rollback y los casos del asistente.
- Gemini real: dos pruebas aprobadas usando la clave privada. Una utiliza la exportación comercial de solo lectura de los 11 juegos reales con repositorio de prueba; otra utiliza el proveedor real, PostgreSQL temporal y endpoint mediante MockMvc, sustituyendo únicamente la verificación de identidad. No se presenta esa identidad de prueba como Firebase de producción.
- Android 15/API 35, AVD aislado `Play35`, x86_64/KVM: diez escenarios de regresión y asistente aprobados (más el cierre del runner). Carrito, compra simulada, happy original, perfil, autorización visual, robot, reintentos y autenticación controlada. Además pasó una prueba dedicada del teclado Android real: visibilidad, envío y ocultación al navegar. HTTP de interfaz y recomendaciones de las capturas usan fixtures de prueba.
- Android ADMIN: cuatro escenarios adicionales aprobados en AVD, con navegación sin carrito, detalles sin compra y regresión de gestión. [Catálogo ADMIN](build/evidence/10-admin-catalogo.png), [detalle ADMIN](build/evidence/11-admin-detalle.png), [gestión](build/evidence/12-admin-gestion.png). Las capturas usan datos controlados.
- Firebase Authentication Emulator: registro, rechazo de duplicados/contraseña incorrecta, login, recuperación, cierre y limpieza exclusivamente emulada. La prueba Android utiliza el SDK Firebase real conectado al emulador; Google se prueba con credencial emulada, sin OAuth real.
- PostgreSQL del propietario: solo lecturas en esta entrega; 11 productos. Las 11 portadas públicas Supabase se descargaron y decodificaron correctamente: HTTP 200, `image/jpeg` y dimensiones registradas. No se modificaron cuentas reales ni historial, ni se reaplicó V004 sobre la base real.
- Evidencia local: `build/evidence/backend-junit/`, `build/evidence/auth-emulator-results.txt`, `build/evidence/supabase-results.json` y `build/evidence/catalog-preservation.json` y `build/evidence/runtime-http.json`. Los logs permanecen bajo `build/play-*.log`, ignorados por Git.

Capturas de interfaz obtenidas en el AVD con datos controlados: [login](build/evidence/01-inicio-sesion.png), [catálogo](build/evidence/02-catalogo.png), [asistente](build/evidence/03-play-assistant.png), [recomendaciones](build/evidence/04-recomendaciones.png), [carrito](build/evidence/05-carrito.png), [cuenta](build/evidence/06-mi-cuenta.png) y [compositor del chat](build/evidence/07-teclado-chat.png). La [aplicación normal en Android](build/evidence/09-aplicacion-normal.png) se capturó después de restaurar el APK sin runner. La [captura del teclado nativo](build/evidence/08-teclado-nativo.png) incluye el IME real de Android y el campo visible sobre él. Estas imágenes no acreditan respuestas Gemini reales; las llamadas reales se acreditan con las pruebas JUnit descritas arriba.

### Repetir las pruebas

```sh
flutter analyze
python3 tool/build_rive_test_runtime.py
LD_PRELOAD="$PWD/.dart_tool/rive_test_native/build/librive_text.so" flutter test
# Crea y elimina exclusivamente su PostgreSQL temporal:
(cd ../base && python3 database/tests/check_checkout.py)
```

Para repetir las 80 pruebas con la configuración privada ya preparada (la clave no se imprime):

```sh
(
  source ../base/.gemini.env
  export PLAY_LIVE_CATALOG="$PWD/.dart_tool/play_live_catalog.json"
  cd ../base
  python3 database/tests/check_checkout.py
)
```

Las pruebas Gemini reales se habilitan cuando `GEMINI_API_KEY` está en el entorno del runner; de lo contrario se omiten explícitamente. `GeminiLiveTest` requiere además `PLAY_LIVE_CATALOG` apuntando a una exportación comercial JSON de solo lectura; la exportación local está en `.dart_tool/play_live_catalog.json`, ignorada. No ejecutar ni copiar scripts de configuración con la clave en terminales compartidas.

El AVD se configuró con SDK `system-images;android-35;google_apis;x86_64`, KVM y `ANDROID_AVD_HOME="$PWD/.dart_tool/play_avd"`, independiente de los AVD del usuario:

```sh
ANDROID_AVD_HOME="$PWD/.dart_tool/play_avd" "$HOME/Android/Sdk/emulator/emulator" -avd Play35 -port 5560 -no-window -no-snapshot -no-audio -no-boot-anim -gpu swiftshader -feature -Vulkan -memory 2560 -cores 2
# Otra terminal: Authentication Emulator, proyecto exclusivamente de prueba:
firebase emulators:start --only auth --project demo-venus-play --config .dart_tool/play_firebase/firebase.json
python3 tool/check_auth_emulator.py
flutter drive --driver=test_driver/integration_driver.dart --target=integration_test/autonomous_android_test.dart -d emulator-5560
python3 tool/check_android_keyboard.py
# ADMIN: navegación sin carrito, detalles sin compra y gestión CRUD:
flutter drive --driver=test_driver/integration_driver.dart --target=integration_test/admin_android_test.dart -d emulator-5560
```

Para un clon limpio, crear antes un AVD `Play35` con `avdmanager` y la imagen indicada, y un `firebase.json` con `emulators.auth.host=127.0.0.1`, `port=9099`, `ui.enabled=false`, `singleProjectMode=false`. Los runners apuntan exclusivamente a `emulator-5560`; no requieren el Galaxy A24.

Pendiente externa: Google OAuth de producción y la sesión de cuentas reales (proveedor habilitado, SHA de firma y cliente OAuth en Firebase/Google). No se crearon ni modificaron cuentas reales para superar esa comprobación. Gemini real sí se verificó; el recorrido completo con una sesión Firebase de producción no se atribuye a las pruebas controladas.

### Archivos de esta entrega

Flutter: `lib/models/assistant.dart`, `lib/widgets/assistant_conversation.dart`, integración en `lib/screens/products_screen.dart` y `lib/services/api_service.dart`; selección ABI y exclusión de bibliotecas de otras arquitecturas en `android/app/build.gradle.kts`. Pruebas: `test/assistant_test.dart`, `test/assistant_widget_test.dart`, `integration_test/autonomous_android_test.dart`, `integration_test/evidence_android_test.dart`, `integration_test/keyboard_android_test.dart`, `integration_test/admin_android_test.dart`, `test_driver/integration_driver.dart` y el helper visual de `test/storefront_test.dart`. Herramientas: `tool/run_backend.py`, `tool/check_auth_emulator.py`, `tool/check_android_keyboard.py`.

Backend vecino `../base`: DTO `Assistant`, interfaz `AssistantProvider`, `AssistantService`, `GeminiAssistantProvider`, `AssistantController`, autorización de `/assistant/**` en `SecurityConfig`, exclusión privada en `.gitignore`; pruebas `AssistantServiceTest`, `GeminiAssistantProviderTest`, `GeminiLiveTest`, `AssistantLivePostgresTest`, ampliación de `CheckoutPostgresTest` y runner `database/tests/check_checkout.py`. Se conservaron los cambios de compras, roles y V004 que ya existían. La compilación nativa de Rive utiliza la misma ABI seleccionada por la aplicación:
ARM64 para este APK y x86_64 para las pruebas del emulador.
No se realizaron commits ni push.

## Validación real de Twitch en Flutter Web

Estado actual: **pendiente de autorización personal en Twitch**. No está certificada
la autenticación real ni se ha generado todavía el video completo solicitado.
La ventana automatizada llegó a `https://www.twitch.tv/login`; la grabación está
pausada durante credenciales, segundo factor y consentimiento.

### Ejecutar el entorno

Desde `login_videogame/`, con PostgreSQL local disponible:

```sh
# Terminal 1: backend real y variables privadas del proyecto.
python3 tool/run_backend.py

# Terminal 2: Flutter Web en un origen fijo.
flutter run -d web-server --web-hostname localhost --web-port 3000 \
  --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Abrir `http://localhost:3000/`. El helper utiliza la conexión existente a PostgreSQL
en `::1:5432`, base `Tienda-videojuegos-venus`, usuario `videojuegos_user` y la
contraseña disponible mediante `.pgpass` o el entorno. Carga `CATALOG_ADMIN_UID`
desde `base/.env.local`, Gemini desde `base/.gemini.env` y la clave publishable
pública de Supabase. Valida el esquema y desactiva la inicialización SQL; no
ejecuta migraciones, semillas ni borrados.

### Configuración web y comprobaciones realizadas

- Supabase debe permitir exactamente `http://localhost:3000/` como Redirect URL
  o Site URL. Se solicitó confirmación de ese valor. Se conserva la redirección
  Android `com.example.loginriveanimation://login-callback/`.
- PKCE está activo. El retorno web utiliza el origen actual con `/`, sin copiar
  parámetros OAuth ni fragmentos. El SDK abre OAuth en la misma pestaña.
- El SDK conserva sesión y verificador en almacenamiento local del mismo origen.
  La persistencia real tras un retorno y una recarga sigue pendiente de comprobar.
- CORS real: Spring Boot responde 200 al preflight de `http://localhost:3000` y
  Supabase Auth responde 200 al preflight del intercambio PKCE. El backend devuelve
  401 al acceso sin sesión, con el encabezado CORS correspondiente.
- PostgreSQL está disponible y el catálogo existente contiene 12 videojuegos.
- Flutter Web abrió VENUS / PLAY, dibujó el robot original y expuso
  «Continuar con Twitch». El botón navegó a la página oficial de Twitch.
- 65 pruebas Flutter aprobadas; análisis estático sin incidencias.
- No se modificaron los archivos `.riv`, el paquete Android ni su intent-filter.

### Automatización y evidencia

```sh
npm install --prefix .dart_tool/web-e2e playwright
./.dart_tool/web-e2e/node_modules/.bin/playwright install chromium
node tool/validate_twitch_web.cjs
```

Chromium es visible y usa su propio perfil persistente en
`.dart_tool/web-e2e/profile`. No se copian cookies de otros navegadores.
El controlador no intercepta respuestas, no fabrica sesiones y no utiliza
usuarios de prueba. Comprueba el intercambio HTTPS real con Supabase, la respuesta
real de `/auth/me`, CLIENTE, el evento de reproducción de `happy`, catálogo,
carrito, chatbot, perfil, persistencia y logout. El carrito se prueba sin comprar.

La grabación MP4 usa 1920 × 1080 y 20 fps. Se omite el intervalo en que la persona
introduce credenciales/2FA y se ocultan correo e identificador interno del perfil.
La barra de direcciones y las herramientas de desarrollo no se graban, evitando
exponer códigos OAuth o tokens. Las capturas de Twitch ocultan campos de entrada.

Capturas reales disponibles:
[VENUS / PLAY](entrega_u3/Evidencias/01_venus_play_web.png) y
[Twitch oficial](entrega_u3/Evidencias/02_twitch_oficial.png).

El archivo definitivo se guarda **únicamente cuando el flujo real completo pasa**:

```text
entrega_u3/Evidencias/Twitch_Login_Web_Demostracion.mp4
```

El registro de resultados, sin tokens ni datos personales, es
`entrega_u3/Evidencias/Twitch_Login_Web_Validacion.json`.
Un archivo con sufijo `_Parcial.mp4` corresponde a un intento incompleto y no
demuestra la autenticación. No se presenta como el video final.

Única intervención de cuenta pendiente: iniciar sesión y autorizar VENUS PLAY
en la ventana oficial de Twitch; completar 2FA si Twitch lo solicita. El script
continúa automáticamente cuando regresa a Flutter. Mientras no ocurra ese retorno,
rol CLIENTE, animación posterior al acceso, catálogo autenticado, perfil,
carrito/chatbot y logout reales permanecen sin certificar en web.

No se hicieron commits ni push.

## Configuración

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://DIRECCION_DEL_SERVIDOR:8080
```

Sin `API_BASE_URL`, Android utiliza `http://10.0.2.2:8080` para el emulador; escritorio y web utilizan `http://127.0.0.1:8080`. En un teléfono físico configura la dirección accesible del servidor. La compilación normal conserva ARM64; `--target-platform android-x64` selecciona x86_64 para el AVD de pruebas.

Firebase conserva la configuración del proyecto. Para Google en Android deben estar habilitados el proveedor, las huellas de firma y el cliente OAuth correspondiente. Si se necesita un cliente explícito, usa `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.

La API recibe un ID token Firebase en cada solicitud y fuerza su renovación una sola vez ante un 401. Se usan `/videogames`, `/consoles` y `/auth/me`; `canManageCatalog` controla la entrada visual a administración. El backend verifica el token y restringe POST/PUT/DELETE del catálogo exclusivamente al UID configurado mediante `CATALOG_ADMIN_UID`. Los claims `admin` y el antiguo rol `USER` no conceden gestión del catálogo. No se asignan permisos por correo ni desde Flutter.

Las portadas conservan las URL públicas del bucket `productos` de Supabase. El editor permite asignar o quitar esa URL; esta copia no incorpora un cargador de archivos a Storage. La creación y edición requieren una plataforma existente. Las categorías se editan por producto.

El carrito conserva cantidades durante la navegación entre pestañas y se reconcilia con stock, precios y productos eliminados al actualizar el catálogo, conservando la selección y avisando cuando requiere revisión. Permite modificar cantidades, quitar productos y vaciar con confirmación. Los importes se calculan en centavos. Es un carrito de sesión en memoria; incluye compra simulada persistida por el backend, sin cobros reales. La selección sigue siendo de sesión y no persiste entre reinicios.

## Correcciones posteriores a Android

El SnackBar del Scaffold estaba por debajo de la ruta del BottomSheet: ahora hay confirmación visible dentro de detalles y SnackBar flotante sin acumulación. El catálogo leía stock original y solo algunas partes escuchaban el carrito; ahora todos los formatos y los filtros de disponibilidad usan `stock real - unidades seleccionadas`, con mínimo cero. El indicador cuenta unidades, incluidos los iconos seleccionado y no seleccionado.

El perfil ya no presenta estados internos de permisos. Nombre, correo, avatar y fecha proceden de Firebase; el UID queda dentro de «Información de la cuenta». Una autorización fallida oculta la gestión y el backend sigue denegándola.

La gestión anterior dependía de configuración externa que no estaba presente en esta copia y ofrecía alta/borrado mediante iconos y menús. Hay botones visibles «Nuevo videojuego», «Editar» y «Eliminar», con confirmación, bloqueo de pulsaciones repetidas y recarga tras cambios. El borrado de un juego comprado devuelve 409 con un mensaje comprensible; no se elimina historial.

Se configuró el único UID administrador suministrado en `../base/.env.local`, excluido de Git y con permisos 0600. El perfil `dev` lee ese archivo automáticamente mediante `spring.config.import` en su configuración local. El UID no se agregó a código, pruebas ni documentación pública. Las demás identidades Firebase, incluidas las de Google, quedan sin permisos de gestión. Hay que reiniciar Spring Boot para cargar la configuración.

Spring Boot no respondía en 8080. Una comprobación fuera del aislamiento de red confirmó que PostgreSQL sí estaba activo en ::1:5432. La autenticación local permitió verificar los permisos CRUD de videojuegos_user y que las tablas pertenecen a postgres. No se atribuye el fallo exacto visto inicialmente en el teléfono a un HTTP concreto. La comprobación adicional del token real del administrador no pudo completarse por interrupciones de ADB; permanece pendiente esa validación manual.

## Compra simulada y preparación del backend

El antiguo `PurchaseService` guardaba únicamente la cabecera. La nueva operación `POST /purchases/simulated` usa las tablas existentes `compras` y `compras_videojuegos`, identifica al comprador mediante su UID verificado, valida precios y stock bajo bloqueo de filas y registra cabecera, cantidades, precios unitarios y descuento de stock dentro de la misma transacción. Los importes se calculan con `BigDecimal`. La inspección real descubrió ON DELETE CASCADE desde compras_videojuegos hacia videojuegos. V004 reemplaza esa relación por RESTRICT sin borrar líneas; además, el servicio comprueba explícitamente las compras relacionadas antes de eliminar. Las demás relaciones históricas se conservan.

La migración V004 agrega campos de compra Firebase, clave de idempotencia, total y precio unitario histórico. `id_cliente` admite NULL para compras vinculadas al UID, conservando su FK para compras anteriores; no se crean clientes ficticios para poder comprar. Las nuevas columnas históricas son opcionales y no se inventan precios de compras anteriores. La migración se verificó dos veces sobre una base temporal.

Con PostgreSQL real en marcha, aplicar primero la migración como propietario de las tablas (sustituir `PROPIETARIO_DE_TABLAS`). V004 ya se aplicó en la base real con autorización explícita. Las huellas de productos y datos históricos coincidieron antes y después, con 11 juegos conservados. Estos son los comandos para repetir la preparación en otro entorno:

```sh
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/base
psql -X -h ::1 -p 5432 -U PROPIETARIO_DE_TABLAS -d Tienda-videojuegos-venus -v ON_ERROR_STOP=1 -f database/migrations/V004_compra_simulada.sql
# Con SPRING_DATASOURCE_PASSWORD ya configurada en el entorno:
SPRING_PROFILES_ACTIVE=dev ./gradlew bootRun
```

Se mantienen la dirección IPv6 y las credenciales externas de PostgreSQL. El usuario de la aplicación necesita SELECT/INSERT/UPDATE/DELETE en las tablas y USAGE/SELECT en sus secuencias; no necesita permisos ALTER durante la ejecución.

Flutter envía una instantánea de líneas/precios y una clave UUID por intento. El servidor serializa reintentos y almacena una huella de la selección: la misma solicitud devuelve la compra original y no vuelve a descontar stock. Mientras hay una compra en curso, se bloquean cambios del carrito. Si se pierde la respuesta, «Pagar» reintenta la misma solicitud; el carrito se conserva hasta confirmar el resultado. Un 409 por stock o precio permite revisar la selección y actualiza el catálogo.

El resumen muestra cantidad, subtotal, total MXN y «Compra simulada». Solo una respuesta válida del backend vacía el carrito y presenta el robot original con `succeed()`/`happy`, «¡Gracias por tu compra!» y «Seguir explorando». La confirmación cierra a los 3,5 segundos; el catálogo se vuelve a consultar. No hay pasarela de pago, tarjetas ni cobros.

Para probar compras, concurrencia, rollback, CRUD e integridad sin usar la base del propietario:

```sh
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/base
python3 database/tests/check_checkout.py
```

El script crea y destruye su PostgreSQL temporal, aplica V004 dos veces y verifica persistencia, reintentos concurrentes, última unidad, cambio de precio, falta de stock, fallo después del primer descuento, permisos y conservación de once registros de prueba e historial. Una marca aleatoria impide que las pruebas destructivas se ejecuten contra otra base.

## Volver a ejecutar en Android físico

Con Spring Boot actualizado y accesible:

```sh
cd /home/venus/UNI/frontend-aplicaciones/PROYECTO/login_videogame
flutter pub get
flutter devices
adb -s ID_DISPOSITIVO reverse tcp:8080 tcp:8080
flutter run -d ID_DISPOSITIVO --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Como alternativa, utilizar la IP LAN del servidor en `API_BASE_URL`. El APK de depuración ARM64 se genera con:

```sh
flutter build apk --debug --target-platform android-arm64 --no-pub --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

## Resultados anteriores a PLAY Assistant

- `flutter analyze`: sin incidencias.
- Flutter: 40 pruebas aprobadas de carrito, compra, perfil, CRUD, robots y tamaños de pantalla.
- Backend: 54 pruebas aprobadas, incluidas 14 con PostgreSQL real temporal y usuario de permisos limitados. La migración se probó desde el CASCADE existente en la base real.
- Galaxy A24 (Android 16, ARM64): 4 pruebas de integración aprobadas. Usaron respuestas HTTP aisladas; verifican avisos, unidades, disponibilidad, éxito, happy original, cierre automático/manual, doble pulsación, rechazo y perfil. No crearon compras en la base del propietario.
- APK ARM64 normal recompilado con API_BASE_URL=http://127.0.0.1:8080 para conexión USB. Se verificó firma compatible para actualizar conservando los datos. El APK de entrega es la aplicación normal, no la aplicación de pruebas.
- `.riv`, widgets/controladores originales de ambos robots y login: sin cambios. Los hashes de los assets empaquetados coinciden con los originales.
- La base real conserva sus 11 productos y los datos históricos verificados mediante huellas. V004 se aplicó con autorización y Spring Boot quedó activo en 8080. Se comprobaron individualmente SELECT/INSERT/UPDATE/DELETE y los permisos de uso de las secuencias de videojuegos_user.

Para repetir las pruebas de UI en un Android conectado (se instala temporalmente la aplicación de prueba):

```sh
flutter test integration_test/storefront_android_test.dart -d ID_DISPOSITIVO
# Restaurar después la aplicación normal:
flutter run -d ID_DISPOSITIVO --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

La comprobación adicional opcional con la sesión Firebase persistida puede repetirse con el teléfono estable, desbloqueado y con la API activa. El UID esperado se obtiene de configuración local; no se guarda en el código:

```sh
set -a
source ../base/.env.local
set +a
flutter test integration_test/backend_session_android_test.dart -d ID_DISPOSITIVO --dart-define=API_BASE_URL=http://127.0.0.1:8080 --dart-define=EXPECTED_ADMIN_UID="$CATALOG_ADMIN_UID"
```

Esta prueba consulta el catálogo real y verifica permisos. Si la sesión es administradora, crea, modifica y elimina únicamente su registro con nombre único `VERIFICACION_TEMPORAL_...`; si la sesión es cliente, comprueba rechazos 403 y omite ese CRUD. Si no hay sesión persistida, requiere iniciar sesión y volver a ejecutar. Tras estas pruebas, reinstalar el APK normal o usar `flutter run`.

## Archivos de esta corrección

Flutter: `pubspec.yaml`, `pubspec.lock`, `integration_test/storefront_android_test.dart`, `integration_test/backend_session_android_test.dart`, `lib/models/catalog.dart`, `lib/models/checkout.dart`, `lib/services/api_service.dart`, `lib/screens/products_screen.dart`, `lib/widgets/purchase_confirmation.dart`; pruebas `checkout_test.dart`, `storefront_checkout_test.dart`, `admin_catalog_test.dart` y ajustes de expectativas en `storefront_test.dart`. No se modificaron los robots ni el inicio de sesión.

Backend: `security/JwtFilter.java`, `security/SecurityConfig.java`, `web/controller/SessionController.java`, `web/controller/VideogameController.java`, `web/controller/CheckoutController.java`, `domain/dto/SimulatedPurchase.java`, `domain/repository/CheckoutRepository.java`, `domain/service/CheckoutService.java`, `domain/service/VideogameService.java`, `persistence/SimulatedPurchaseRepository.java`, `persistence/VideojuegoRepository.java`, `database/migrations/V004_compra_simulada.sql`, `database/tests/check_checkout.py`, `CheckoutPostgresTest.java`, `CatalogSecurityTest.java` y `.gitignore`. Configuración local: `.env.local` y `src/main/resources/application-dev.properties`.

## Robots recuperados

Origen: `/home/venus/UNI/frontend-aplicaciones/mobile/login_rive_animation`, rama `ProyectoVideojuego`, commit base `fc1f708`, incluidos los cambios locales del widget secundario. No se modificó el repositorio de origen.

- `assets/Login_robot.riv`: SHA-256 `f6f7d71f49aa57f8177fa590746a1a2a23771c20215497ff9e71886a994725ce`.
- `assets/swich_robot.riv`: SHA-256 `c8da0af4fe7de08562b4973ddadeaeca3494f8f711c6351a64fdbc664d81ed6d`.

`login_robot.dart` se recuperó íntegro. `switch_robot.dart` conserva su carga, máquina, entradas, transiciones, tiempos y bloqueo de interacción originales; se retiraron la etiqueta «¡Tócame!» y su importación de tema. El contenedor Flutter del login conserva la escala 1,25. El secundario ocupa un espacio de 96 × 48 en el encabezado del catálogo, separado de la navegación y sin superponerse al contenido. No se usa su opción `compact`, que redimensiona componentes Rive internamente.

Se mantiene Rive 0.13.20. El acceso a PLAY Assistant se integra en el contenedor del encabezado. El widget Rive y su controlador conservan su implementación original y la misma instancia al abrir la conversación.

## Verificación

```sh
flutter analyze
# En Linux, preparar una vez el runtime de pruebas Rive 0.13:
python3 tool/build_rive_test_runtime.py
LD_PRELOAD="$PWD/.dart_tool/rive_test_native/build/librive_text.so" flutter test
flutter build apk --debug --no-pub
```

El helper recuperado compila el runtime del paquete instalado dentro de `.dart_tool`; no modifica Rive ni el SDK de Flutter. Android utiliza su runtime empaquetado.

Las pruebas Flutter usan dobles HTTP/Firebase y no escriben en servicios reales. Las pruebas de integración del backend utilizan un PostgreSQL temporal real, con datos sintéticos exclusivos de prueba y un usuario sin privilegios de propietario. Cubren más de 11 productos, filtros combinados, stock, actualización del carrito, autorización de solicitudes, formularios CRUD, navegación, anchos 320/412/800 con texto ampliado, reacciones del login y alternancia 1 → 2 → 1 del secundario.

Las comprobaciones actuales de PLAY Assistant se detallan al principio. Google OAuth y una sesión CLIENTE/ADMIN de producción siguen requiriendo validación con cuentas reales. Las pruebas controladas no se presentan como autenticación de producción.

## Twitch mediante Supabase (Android)

Validación final del 2 de diciembre de 2026. La usuaria confirmó que esta Redirect URL
ya está agregada y guardada en Supabase Authentication → URL Configuration:

```text
com.example.loginriveanimation://login-callback/
```

El paquete sigue siendo `com.example.login_rive_animation`. El esquema del retorno
omite los guiones bajos porque no son válidos en un URI. El callback registrado en
Twitch sigue siendo `https://ahyvwepvaergvxopyfjt.supabase.co/auth/v1/callback`.
No se requiere otra configuración del proveedor para las pruebas realizadas.

La app usa navegador externo y PKCE. Flutter y Spring Boot incluyen únicamente la
clave publishable pública del proyecto. Se puede sustituir con
`--dart-define=SUPABASE_PUBLISHABLE_KEY=...` en Flutter y la variable
`SUPABASE_PUBLISHABLE_KEY` en Spring Boot; se admite también `SUPABASE_PUBLIC_KEY`.
Se rechazan claves secretas y claves con rol `service_role`.

Spring Boot consulta `/auth/v1/user` con el access token de Supabase, comprueba el
proveedor en `app_metadata` y asigna exclusivamente CLIENTE a `twitch:<uuid>`.
Nunca se confía en `user_metadata` para otorgar permisos. Antes de reproducir
`happy` y navegar, Flutter exige que `/auth/me` confirme ese UID, `role=CLIENTE` y
`canManageCatalog=false`, incluso cuando se inyecta el lanzamiento OAuth de prueba.
Correo y Google siguen usando Firebase. Las cuentas no se fusionan por correo y
el historial existente conserva sus identidades. Los archivos `.riv` originales
no se modificaron.

### Validaciones autónomas

- 64 pruebas Flutter aprobadas, incluidos carrito, compras, chatbot y robots.
- 89 pruebas de backend aprobadas con PostgreSQL temporal; 2 pruebas
  dependientes de servicios externos se omitieron. Se verificaron permisos,
  idempotencia, stock, separación de compras Firebase/Twitch e historial intacto.
- Análisis estático sin incidencias.
- Suite nativa Twitch aprobada en un Android 35 aislado: el host envía un intent
  VIEW a la actividad real; `app_links` entrega el retorno a Supabase Flutter;
  el SDK intercambia el código con su verificador PKCE; se comprueban CLIENTE,
  `happy`, catálogo, nombre/correo/UID del perfil y cierre de ambas sesiones.
  También se rechaza ADMIN antes de celebrar o navegar.
- Regresión nativa Firebase aprobada: formularios, recuperación, error/reintento
  de red, login con SDK, `sad`/`happy`, perfil, logout y credencial Google emulada.
- Supabase real acepta la clave pública, tiene Twitch habilitado y responde 302
  hacia `id.twitch.tv` con el callback correcto. El backend real devuelve 401 al
  catálogo sin sesión y a un token Twitch falsificado.

La suite nativa usa respuestas HTTP controladas para Supabase y el backend; sus
tokens sintéticos no son credenciales de producción. El intent, el SDK, PKCE,
los widgets y el cierre de sesión sí se ejecutan en Android. Esta comprobación
no certifica el consentimiento de una cuenta real ni el intercambio de Twitch
con Supabase en producción. No se crearon usuarios reales ni se modificaron
compras o productos de la base del propietario.

Evidencia local: [resultado Android](build/twitch-android-final.json),
[registro Twitch](build/twitch-android-final.log),
[regresión Firebase](build/twitch-final-firebase-android.log),
[proveedor real](build/twitch-public-config.json),
[rechazo de tokens falsificados](build/twitch-live-backend-security.json).

Para repetir las pruebas con un emulador Android ya arrancado:

```sh
# No admite dispositivos físicos; usa solo fixtures HTTP controlados.
python3 tool/check_twitch_android.py emulator-5562
# Firebase Authentication Emulator debe estar escuchando en localhost:9099.
adb -s emulator-5562 reverse tcp:9099 tcp:9099
flutter drive --no-pub --driver=test_driver/integration_driver.dart \
  --target=integration_test/auth_audit_android_test.dart -d emulator-5562 \
  --dart-define=AUTH_EMULATOR_HOST=127.0.0.1
# Desde base/: crea PostgreSQL temporal y verifica permisos, compras e historial.
python3 database/tests/check_checkout.py
```

### APK definitivo

[VENUS PLAY — Twitch, release ARM64](build/app/outputs/flutter-apk/venus-play-twitch-release.apk).
Tamaño: 25.2 MB. Firma v2 verificada y mismo certificado que el APK de depuración
existente. [SHA-256](build/app/outputs/flutter-apk/venus-play-twitch-release.apk.sha256)
y [verificación del artefacto](build/twitch-final-artifact.json).
Es la aplicación normal desde `lib/main.dart`, sin servidor de prueba ni Firebase
Emulator. Mantiene el paquete, la versión y la clave de firma ya configurada en
el proyecto (debug), para conservar compatibilidad con la instalación existente.
La conexión al backend conserva la modalidad anterior por USB:
`API_BASE_URL=http://127.0.0.1:8080`; el servidor Spring Boot debe estar disponible
a través de la conexión ADB ya documentada en este README. No incorpora credenciales
privadas de Firebase, Twitch ni Supabase.

```sh
flutter build apk --release --target-platform android-arm64 \
  --dart-define=API_BASE_URL=http://127.0.0.1:8080
```

Único paso pendiente de la usuaria: en la aplicación, pulsar **Continuar con Twitch**,
iniciar sesión con su cuenta y autorizar **VENUS PLAY** en Twitch (incluido 2FA si
Twitch lo solicita).
La compilación nativa de Rive utiliza la misma ABI seleccionada por la aplicación:
ARM64 para este APK y x86_64 para las pruebas del emulador.
No se realizaron commits ni push.
