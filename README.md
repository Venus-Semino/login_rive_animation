# VENUS / PLAY

Aplicación Flutter con Firebase Authentication, Google Sign-In y catálogo Spring Boot. La tienda presenta destacados del catálogo real, búsqueda, categorías, filtros en BottomSheet, detalles, carrito de sesión y navegación inferior. Las cuentas con permiso del servidor tienen gestión de productos en Mi cuenta.

## PLAY Assistant — implementación y demostración

El cliente abre una conversación nativa desde el robot del encabezado, con bienvenida, cinco sugerencias, historial, indicador de consulta, reintento, nueva conversación y tarjetas con detalles y carrito. La instancia del robot conserva la interacción 1 → 2 → 1; no se modificaron sus archivos `.riv`, controladores ni el robot de felicidad. ADMIN conserva la mascota, sin acceso al asistente. No hay voz ni reconocimiento de imágenes.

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

- `flutter analyze`: sin incidencias; **49 pruebas Flutter aprobadas**, incluidos carrito, checkout, robots y los nueve casos nuevos del asistente.
- Backend: **80 pruebas, cero fallos y cero omitidas**, con PostgreSQL temporal real y guardia de aislamiento. Incluyen permisos CLIENTE/ADMIN, CRUD, V004 repetible, compra concurrente/idempotente, rollback y los casos del asistente.
- Gemini real: dos pruebas aprobadas usando la clave privada. Una utiliza la exportación comercial de solo lectura de los 11 juegos reales con repositorio de prueba; otra utiliza el proveedor real, PostgreSQL temporal y endpoint mediante MockMvc, sustituyendo únicamente la verificación de identidad. No se presenta esa identidad de prueba como Firebase de producción.
- Android 15/API 35, AVD aislado `Play35`, x86_64/KVM: diez escenarios de regresión y asistente aprobados (más el cierre del runner). Carrito, compra simulada, happy original, perfil, autorización visual, robot, reintentos y autenticación controlada. Además pasó una prueba dedicada del teclado Android real: visibilidad, envío y ocultación al navegar. HTTP de interfaz y recomendaciones de las capturas usan fixtures de prueba.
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
```

Para un clon limpio, crear antes un AVD `Play35` con `avdmanager` y la imagen indicada, y un `firebase.json` con `emulators.auth.host=127.0.0.1`, `port=9099`, `ui.enabled=false`, `singleProjectMode=false`. Los runners apuntan exclusivamente a `emulator-5560`; no requieren el Galaxy A24.

Pendiente externa: Google OAuth de producción y la sesión de cuentas reales (proveedor habilitado, SHA de firma y cliente OAuth en Firebase/Google). No se crearon ni modificaron cuentas reales para superar esa comprobación. Gemini real sí se verificó; el recorrido completo con una sesión Firebase de producción no se atribuye a las pruebas controladas.

### Archivos de esta entrega

Flutter: `lib/models/assistant.dart`, `lib/widgets/assistant_conversation.dart`, integración en `lib/screens/products_screen.dart` y `lib/services/api_service.dart`; selección ABI y exclusión de bibliotecas de otras arquitecturas en `android/app/build.gradle.kts`. Pruebas: `test/assistant_test.dart`, `test/assistant_widget_test.dart`, `integration_test/autonomous_android_test.dart`, `integration_test/evidence_android_test.dart`, `integration_test/keyboard_android_test.dart`, `test_driver/integration_driver.dart` y el helper visual de `test/storefront_test.dart`. Herramientas: `tool/run_backend.py`, `tool/check_auth_emulator.py`, `tool/check_android_keyboard.py`.

Backend vecino `../base`: DTO `Assistant`, interfaz `AssistantProvider`, `AssistantService`, `GeminiAssistantProvider`, `AssistantController`, autorización de `/assistant/**` en `SecurityConfig`, exclusión privada en `.gitignore`; pruebas `AssistantServiceTest`, `GeminiAssistantProviderTest`, `GeminiLiveTest`, `AssistantLivePostgresTest`, ampliación de `CheckoutPostgresTest` y runner `database/tests/check_checkout.py`. Se conservaron los cambios de compras, roles y V004 que ya existían. No se realizaron commits ni push.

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
