# VENUS / PLAY

Aplicación Flutter con Firebase Authentication, Google Sign-In y catálogo Spring Boot. La tienda presenta destacados del catálogo real, búsqueda, categorías, filtros en BottomSheet, detalles, carrito de sesión y navegación inferior. Las cuentas con permiso del servidor tienen gestión de productos en Mi cuenta.

## Configuración

```sh
flutter pub get
flutter run --dart-define=API_BASE_URL=http://DIRECCION_DEL_SERVIDOR:8080
```

Sin `API_BASE_URL`, Android utiliza `http://10.0.2.2:8080` para el emulador; escritorio y web utilizan `http://127.0.0.1:8080`. En un teléfono físico configura la dirección accesible del servidor. La configuración Android existente limita las bibliotecas nativas a ARM64.

Firebase conserva la configuración del proyecto. Para Google en Android deben estar habilitados el proveedor, las huellas de firma y el cliente OAuth correspondiente. Si se necesita un cliente explícito, usa `--dart-define=GOOGLE_SERVER_CLIENT_ID=...`.

La API recibe un ID token Firebase en cada solicitud y fuerza su renovación una sola vez ante un 401. Se usan `/videogames`, `/consoles` y `/auth/me`; `canManageCatalog` controla la entrada visual a administración. El backend vecino ya verifica el token y restringe POST/PUT/DELETE a sus roles de catálogo. No se asignan permisos por correo ni desde Flutter.

Las portadas conservan las URL públicas del bucket `productos` de Supabase. El editor permite asignar o quitar esa URL; esta copia no incorpora un cargador de archivos a Storage. La creación y edición requieren una plataforma existente. Las categorías se editan por producto.

El carrito conserva cantidades durante la navegación entre pestañas y se reconcilia con stock, precios y productos eliminados al actualizar el catálogo, conservando la selección y avisando cuando requiere revisión. Permite modificar cantidades, quitar productos y vaciar con confirmación. Los importes se calculan en centavos. Es un carrito de sesión en memoria; esta copia no incluye pago, creación de pedidos ni persistencia entre reinicios.

## Robots recuperados

Origen: `/home/venus/UNI/frontend-aplicaciones/mobile/login_rive_animation`, rama `ProyectoVideojuego`, commit base `fc1f708`, incluidos los cambios locales del widget secundario. No se modificó el repositorio de origen.

- `assets/Login_robot.riv`: SHA-256 `f6f7d71f49aa57f8177fa590746a1a2a23771c20215497ff9e71886a994725ce`.
- `assets/swich_robot.riv`: SHA-256 `c8da0af4fe7de08562b4973ddadeaeca3494f8f711c6351a64fdbc664d81ed6d`.

`login_robot.dart` se recuperó íntegro. `switch_robot.dart` conserva su carga, máquina, entradas, transiciones, tiempos y bloqueo de interacción originales; se retiraron la etiqueta «¡Tócame!» y su importación de tema. El contenedor Flutter del login conserva la escala 1,25. El secundario ocupa un espacio de 96 × 48 en el encabezado del catálogo, separado de la navegación y sin superponerse al contenido. No se usa su opción `compact`, que redimensiona componentes Rive internamente.

Se mantiene Rive 0.13.20. La mascota no ofrece un chatbot ni respuestas simuladas. Cualquier integración futura de IA requiere una propuesta técnica y aprobación previa.

## Verificación

```sh
flutter analyze
# En Linux, preparar una vez el runtime de pruebas Rive 0.13:
python3 tool/build_rive_test_runtime.py
LD_PRELOAD="$PWD/.dart_tool/rive_test_native/build/librive_text.so" flutter test
flutter build apk --debug --no-pub
```

El helper recuperado compila el runtime del paquete instalado dentro de `.dart_tool`; no modifica Rive ni el SDK de Flutter. Android utiliza su runtime empaquetado.

Las pruebas usan datos aislados y no escriben en PostgreSQL ni Firebase. Cubren más de 11 productos, filtros combinados, stock, actualización del carrito, autorización de solicitudes, formularios CRUD, navegación, anchos 320/412/800 con texto ampliado, reacciones del login y alternancia 1 → 2 → 1 del secundario.

Pendiente en Android: probar con cuentas CLIENTE/ADMIN reales; confirmar Google OAuth y Firebase; comprobar acceso a Spring Boot y PostgreSQL, los 11 juegos y altas posteriores; validar portadas Supabase, teclado, áreas seguras y movimientos completos de los robots. Verificar también la denegación directa de escrituras con una cuenta CLIENTE. Se consultó también `docs/HITO2.md` de la copia original: se conservan registro institucional, recuperación genérica, perfil real y renovación de token. La demostración integral contra los servicios reales sigue pendiente.
