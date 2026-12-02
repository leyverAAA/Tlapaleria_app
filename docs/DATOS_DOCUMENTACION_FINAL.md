# Datos para la documentación final — Tlapalería App

> **Qué es este archivo:** insumo de trabajo para redactar el *documento breve* que pide `final.pdf`
> (apartados 1 a 7 de la página 5) y para preparar la entrega/demostración. No es el documento final:
> contiene los datos verificados del proyecto, la evidencia disponible y lo que falta por completar.
>
> **Fuente de los requisitos:** `final.pdf` — *Rúbrica de evaluación, Proyecto Final, Desarrollo de
> Aplicaciones Móviles con Flutter* (6 páginas, Mtro. Mario Alberto Gea Pérez). El PDF no tiene capa de
> texto; su contenido se recuperó con OCR local. Se complementa con `Rubrica_Proyecto.pdf` (Etapa 1).
>
> **Regla:** todo lo marcado con **⚠️ POR CONFIRMAR** o **❌ PENDIENTE** debe resolverse con evidencia
> real antes de entregar. No inventar datos, minutas, encuestas ni capturas.

---

## 0. Ficha de identificación

| Dato | Valor |
|---|---|
| Nombre del proyecto | **Tlapalería App** (punto de venta móvil para tlapalería/ferretería) |
| Tipo de proyecto | Aplicación móvil Flutter, continuación del proyecto de Etapa 1 |
| Materia | Desarrollo de Aplicaciones Móviles con Flutter |
| Docente | **Mtro. Mario Alberto Gea Pérez** |
| Integrantes | Leyver Aaron Gonzalez Mendoza · Zaid Emanuel Hernandez Espinosa · Benjamin Alberto Arce Hernandez |
| Grupo | 5 |
| Fecha de entrega | 10 de diciembre del 2026 |
| Ruta del proyecto | **Ruta A: Cliente real** (tlapalería/ferretería) |
| Cliente / negocio | **⚠️ POR CONFIRMAR** (nombre, ubicación y giro exacto) |
| Repositorio | https://github.com/leyverAAA/Tlapaleria_app (rama `main`) |
| Proyecto Firebase | `tlapaleria-app-pos` (Firestore `(default)`, región `nam5`) |
| Versión declarada | `pubspec.yaml`: `2.0.0+2` · la UI de Perfil muestra “v2.0.0” (consistente) |
| Estado del código | `flutter analyze`: **sin issues** (verificado) · `flutter test`: **14 pruebas aprobadas** (verificado) |
| APK | ✅ Generado en `build/app/outputs/flutter-apk/app-release.apk` (59.9 MB; firma debug) · falta verificar instalación en dispositivo |

### Integrantes, rol y correo

| Integrante | Rol en el equipo | Correo |
|---|---|---|
| Leyver Aaron Gonzalez Mendoza | Coordinación, Git y documentación | gonzalezleyver6@gmail.com |
| Zaid Emanuel Hernandez Espinosa | UI/UX y diseño | 233111046@upmh.edu.mx |
| Benjamin Alberto Arce Hernandez | Arquitectura, datos y navegación | 233111887@upmh.edu.mx |

> El README indica que cada integrante programa al menos una función completa (pantalla + lógica + datos),
> requisito de la defensa individual.

---

## 1. Descripción (para el apartado 2 del documento)

### Problema o necesidad que atiende

En una tlapalería de mostrador, el vendedor arma la venta mientras atiende al cliente. Anotar productos y
calcular el total con calculadora o de memoria provoca errores de suma, retrasos y poca claridad de lo que
se cobró. La app debe permitir encontrar productos rápido, agregarlos a una venta en curso, ajustar
cantidades, calcular el total automáticamente y registrar el cobro con trazabilidad del vendedor y del día.

### Objetivo general

Desarrollar una aplicación móvil en Flutter tipo POS que permita a una tlapalería armar, cobrar y consultar
ventas de mostrador de forma rápida y sencilla, con cuentas de empleado/administrador, control de inventario
y persistencia en la nube.

### Objetivos específicos

- Implementar una interfaz intuitiva y fácil de usar en mostrador.
- Mostrar un catálogo de productos con búsqueda, filtros y existencias.
- Permitir agregar, quitar y modificar cantidades en la venta actual.
- Calcular el total automáticamente y registrar la venta en Firestore.
- Descontar inventario al cobrar y permitir ajustes manuales al administrador.
- Mantener un flujo de navegación claro, sin callejones sin salida.
- Aplicar una arquitectura simple y escalable (Provider, Repository, feature-first).
- Ofrecer autenticación, roles y persistencia de sesión con Firebase.

### Usuarios

| Usuario | Necesidad | Permisos en la app |
|---|---|---|
| **Empleado / vendedor de mostrador** | Consultar catálogo, armar la venta, cobrar y ver el historial del día | Leer productos y ventas; registrar ventas propias; el stock solo puede disminuir al cobrar |
| **Administrador** | Gestionar el catálogo y el inventario | Todo lo del empleado + crear, editar y eliminar productos y ajustar stock manualmente |

### Propuesta de valor

- Cobro en pocos toques: catálogo → detalle → venta → confirmación.
- Total y subtotales calculados automáticamente (sin calculadora).
- Historial diario con tickets, total del día y vendedor.
- Inventario que se descuenta solo y roles que evitan que un empleado modifique precios o stock al alza.
- Funciona con catálogo semilla local y sincroniza con Firestore cuando hay conexión.

### Alcance actual (Etapa 1 vs. Etapa 2)

| Tema | Etapa 1 | Estado actual (Etapa 2) |
|---|---|---|
| Datos | Locales (JSON/assets) | Firestore + semilla local fusionada |
| Autenticación | No | Firebase Auth (correo/contraseña), roles |
| Cobro | Simulado, sin persistencia | Se registra la venta y se descuenta stock |
| Historial | No | Ventas por día y ticket |
| CRUD productos | No | Crear, consultar, editar, eliminar y ajustar stock (admin) |
| Multimedia | Assets propios | Subida a Firebase Storage + URL/asset existente |
| APK | No | ✅ `app-release.apk` generado · falta verificar instalación en dispositivo |

---

## 2. Funcionalidades terminadas y flujo principal (apartado 3)

### Flujo principal (guion para redactar y para la demo)

1. **Splash** (2 s): restaura la sesión de Firebase y precarga productos y ventas.
2. **Autenticación**: si no hay sesión, permite **iniciar sesión** o **registrar una cuenta de empleado**.
3. **Inicio / Punto de venta**: muestra la venta en curso (o “No hay venta en curso”), acciones rápidas
   (Explorar, Buscar, Mi venta, Cobrar) e **historial de ventas por día** con total de hoy.
4. **Catálogo**: búsqueda por nombre, filtros por categoría, cuadrícula de productos, stock visible y
   botón `+` para agregar directo a la venta. El administrador ve el botón “Nuevo producto”.
5. **Detalle**: recibe el objeto `Product` por argumentos, muestra descripción, categoría, inventario y
   precio; permite agregar a la venta. El administrador puede editar el producto, eliminarlo con
   confirmación, ajustar el stock o subir una foto a Firebase Storage desde el formulario.
6. **Venta actual**: lista de artículos, control de cantidades, eliminación por producto, vaciar con
   confirmación, total y botón **Cobrar venta**.
7. **Confirmación de cobro**: diálogo con total y número de artículos; al confirmar se guarda la venta en
   Firestore, se descuenta el stock, se limpia la venta y se vuelve a Inicio con aviso.
8. **Historial**: tarjetas por día con número de ventas, artículos y monto; al tocar una venta se abre el
   ticket con productos, subtotales, total, hora y vendedor.

### Tabla de funcionalidades

| # | Función | Descripción | Dónde está | Estado |
|---|---|---|---|---|
| 1 | Splash con restauración de sesión | Espera 2 s, resuelve usuario y precarga catálogo/ventas | `lib/features/splash/splash_screen.dart` | ✅ |
| 2 | Registro de empleado | Crea cuenta en Firebase Auth y documento `users/{uid}` con rol `empleado` | `auth_screen.dart`, `auth_repository.dart` | ✅ |
| 3 | Inicio y cierre de sesión | Correo/contraseña, mensajes de error traducidos, persistencia de sesión | `auth_provider.dart`, `auth_repository.dart` | ✅ |
| 4 | Roles | `admins/{uid}` o `users/{uid}.rol`; la UI muestra el rol y habilita acciones | `app_user.dart`, `profile_screen.dart` | ✅ |
| 5 | Catálogo con búsqueda | Filtro por nombre en tiempo real | `catalog_screen.dart` | ✅ |
| 6 | Filtros por categoría | Círculos de categoría + “Ver todas” + “Limpiar” | `catalog_screen.dart`, `category_circle.dart` | ✅ |
| 7 | Estados vacíos | Sin resultados, sin productos, venta vacía, sin historial; con acción | `empty_state.dart` y pantallas | ✅ |
| 8 | Detalle con argumentos | Ruta `/detail` recibe `Product`; error controlado si falta | `app_routes.dart`, `product_detail_screen.dart` | ✅ |
| 9 | Venta actual (carrito) | Agregar, sumar/restar, eliminar, vaciar con confirmación y total | `cart_provider.dart`, `cart_screen.dart` | ✅ |
| 10 | Control de stock al agregar | Impide agregar más unidades que el inventario disponible | `catalog_screen.dart`, `product_detail_screen.dart` | ✅ |
| 11 | Cobro con confirmación | Diálogo, registro de venta, descuento de stock, aviso y retorno a Inicio | `cart_screen.dart`, `sales_provider.dart` | ✅ |
| 12 | Historial por día | Agrupa ventas por `YYYY-MM-DD`, total del día y detalle de ticket | `sales_provider.dart`, `home_screen.dart` | ✅ |
| 13 | CRUD de productos (admin) | Crear, consultar, editar y eliminar producto con formulario validado | `product_form_screen.dart`, `product_detail_screen.dart` | ✅ |
| 14 | Ajuste de inventario (admin) | Diálogo con stepper y validación de cantidad | `stock_editor_dialog.dart` | ✅ |
| 15 | Descuento de inventario en lote | `batch` de Firestore al cobrar | `product_repository.dart` | ✅ |
| 16 | Perfil y acerca de | Cuenta, rol, estadísticas, equipo, tecnologías y cierre de sesión | `profile_screen.dart` | ✅ |
| 17 | Navegación persistente | 4 pestañas con `IndexedStack`; atrás vuelve a Inicio | `app_shell.dart`, `navigation_controller.dart` | ✅ |
| 18 | Rutas y errores | Rutas nombradas, `onGenerateRoute`, `onUnknownRoute` | `app_routes.dart` | ✅ |
| 19 | Validaciones y errores | Formularios, loaders, snackbars, mensajes de Firebase Auth | Varias pantallas | ✅ |
| 20 | Multimedia | Selección de imagen desde galería y subida a Firebase Storage; también acepta URL/asset | `storage_repository.dart`, `product_form_screen.dart` | ✅ |
| 21 | Eliminar producto | Confirmación + borrado remoto o “tombstone” para productos semilla | `product_detail_screen.dart`, `product_repository.dart` | ✅ |

> **Nota para redactar:** declarar como terminado solo lo que se demuestre en vivo. La subida de imágenes
> requiere que las reglas de Storage estén desplegadas y que la cuenta sea administradora.

---

## 3. Tecnologías (apartado 4)

| Tecnología | Versión / detalle |
|---|---|
| Flutter | 3.47.2 stable en el equipo (Dart 3.13.2) · la CI fija `3.50.0` **⚠️ alinear** |
| Dart SDK | `^3.13.2` (definido en `pubspec.yaml`) |
| provider | `6.1.5+1` (estado compartido con `ChangeNotifier`) |
| firebase_core | `5.2.0` |
| firebase_auth | `7.1.0` (correo/contraseña) |
| cloud_firestore | `7.2.0` |
| firebase_storage | `14.1.0` (imágenes de productos) |
| image_picker | `1.2.4` (selección desde galería) |
| material_ui | `1.11.0` (paquete de UI usado en los imports del proyecto) |
| Tipografías | Outfit (títulos) e Inter (texto), empaquetadas en `assets/fonts` |
| Recursos | 8 productos semilla + 8 imágenes de producto + logo/bienvenida en `assets/` |
| Firebase | Authentication (Email/Password), Cloud Firestore, Cloud Storage, reglas e índices (`firebase.json`, `firestore.rules`, `storage.rules`) |
| Herramientas | Git/GitHub, GitHub Actions, `flutter_lints`, `flutter analyze`, `flutter test`, DevTools |
| CI/CD | `.github/workflows/flutter_ci.yml`: formato, analyze, test y APK debug como artifact `app-debug-apk` |

### Comandos de verificación

```bash
flutter pub get
flutter analyze      # verificado: No issues found
flutter test         # verificado: 14 pruebas aprobadas
flutter build apk --release
```

---

## 4. Datos y arquitectura (apartado 5)

### Organización del código

```text
lib/
├── core/
│   ├── routes/      # AppRoutes: rutas nombradas, argumentos y ruta de error
│   ├── theme/       # AppColors, AppRadius, AppShadows, AppTheme (Material 3)
│   ├── utils/       # formato de precio/fecha, lenguaje visual por categoría
│   └── widgets/     # BrandHeader, ProductCard, CustomButton, EmptyState, etc.
├── data/
│   ├── local/       # products_data.dart (respaldo estático)
│   └── repositories/# AuthRepository, ProductRepository, SaleRepository
├── features/
│   ├── auth/        # Login/registro + AuthProvider
│   ├── catalog/     # Catálogo, búsqueda/filtros, formulario y ProductProvider
│   ├── product_detail/
│   ├── cart/        # Venta actual + CartProvider
│   ├── sales/       # Historial y SalesProvider
│   ├── home/        # Tablero POS + historial del día
│   ├── profile/     # Cuenta, equipo y tecnologías
│   ├── shell/       # AppShell + navegación inferior
│   └── splash/
├── models/          # Product, Sale/SaleItem, AppUser/UserRole
├── firebase_options.dart
└── main.dart        # MultiProvider + MaterialApp + Firebase.initializeApp
```

- **Patrón:** feature-first + `ChangeNotifier`/Provider + Repository + modelos inmutables con `toMap`/`fromMap`.
- **Tamaño actual:** 39 archivos Dart, ~6,314 líneas en `lib/`; 8 archivos de prueba.
- **Pantallas sin lógica de negocio:** la UI lee/escribe a través de providers y repositorios.

### Providers registrados en `main.dart`

| Provider | Estado que administra |
|---|---|
| `AuthProvider` | Usuario actual, rol, carga, errores de autenticación |
| `ProductProvider` | Catálogo, filtros base, alta/edición, stock |
| `SalesProvider` | Ventas, resumen por día, total de hoy |
| `CartProvider` | Venta en curso: artículos, cantidades, total |
| `NavigationController` | Pestaña activa del shell |

### Rutas

| Ruta | Pantalla |
|---|---|
| `/` | Splash |
| `/auth` | Iniciar sesión / crear cuenta |
| `/home` | AppShell pestaña Inicio |
| `/catalog` | AppShell pestaña Catálogo |
| `/cart` | AppShell pestaña Venta |
| `/profile` | AppShell pestaña Perfil |
| `/detail` | Detalle (recibe `Product`) |
| `/product-form` | Formulario de producto (admin; recibe `Product` para editar) |

### Modelos y campos

**`Product`** (`lib/models/product.dart`)

| Propiedad | Tipo | Clave en Firestore |
|---|---|---|
| `id` | String | ID del documento |
| `name` | String | `nombre` |
| `price` | double | `precio` |
| `category` | String | `categoria` |
| `description` | String | `descripcion` |
| `image` | String | `rutaImagen` |
| `stock` | int | `stock` (acepta `inventario`/`cantidad` al leer) |
| `esLocal` | bool | No se guarda; indica si viene de la semilla |

**`Sale` / `SaleItem`** (`lib/models/sale.dart`)

| `Sale` | Tipo | Clave en Firestore |
|---|---|---|
| `id` | String | ID del documento |
| `total` | double | `total` |
| `itemCount` | int | `cantidadArticulos` |
| `items` | List<SaleItem> | `items` |
| `createdAt` | DateTime | `fecha` (ISO-8601 UTC) |
| `dayKey` | String | `dia` (`YYYY-MM-DD` local) |
| `sellerId` | String | `vendedorId` |
| `sellerEmail` | String | `vendedorCorreo` |
| `sellerName` | String | `vendedorNombre` |

`SaleItem`: `productoId`, `nombre`, `precioUnitario`, `cantidad`, `subtotal`.

**`AppUser` / `UserRole`** (`lib/models/app_user.dart`)

| Propiedad | Tipo | Clave en Firestore |
|---|---|---|
| `uid` | String | `uid` |
| `email` | String | `email` |
| `name` | String | `nombre` |
| `role` | `admin` / `empleado` | `rol` |
| `createdAt` | DateTime? | `createdAt` (ISO-8601) |

### Colecciones de Firestore

| Colección | Documento | Campos principales | Quién escribe |
|---|---|---|---|
| `users` | `{uid}` | `uid`, `email`, `nombre`, `rol` (`empleado`), `createdAt` | El propio usuario al registrarse |
| `admins` | `{uid}` | `email`, `nombre`, `createdAt` | Solo Firebase Console (creación manual) |
| `products` | `{productId}` | `nombre`, `precio`, `categoria`, `descripcion`, `rutaImagen`, `stock` | Admin (CRUD); empleado solo baja de `stock` |
| `sales` | `{saleId}` | `total`, `cantidadArticulos`, `items[]`, `fecha`, `dia`, `vendedorId`, `vendedorCorreo`, `vendedorNombre` | Usuario autenticado al cobrar |

- **Semilla local:** `assets/data/products_seed.json` con **8 productos** en 6 categorías
  (Herramientas, Pinturas, Fijación, Medición, Protección, Construcción).
- **Fusión:** `ProductRepository` carga la semilla y la combina por nombre normalizado con `products` de
  Firestore; **los datos remotos tienen prioridad** (incluido `stock`).
- **Eliminación de semilla:** si un producto local se elimina, se guarda un documento con
  `eliminado: true` en `products` para que la fusión lo oculte al recargar.
- **Storage:** las fotos se guardan en `products/{timestamp}_{archivo}` y su URL de descarga se almacena
  en `products/{id}.rutaImagen`.
- **Categorías del formulario:** Herramientas, Pinturas, Fijación, Medición, Protección, Construcción,
  Plomería, Eléctrico, Ferretería.
- **Historial:** `SaleRepository` consulta `sales` ordenado por `fecha` descendente, límite 100.

### Reglas de seguridad (`firestore.rules`) — resumen

- Cualquier usuario autenticado **lee** `products` y `sales`.
- `users/{uid}`: el dueño crea/lee/actualiza su perfil; el rol solo puede ser `empleado`; no se borra.
- `admins/{uid}`: solo el propio admin puede leer su documento; nadie crea/listas/borra desde la app.
- `products`: crear/borrar solo admin; actualizar admin o empleado **solo** si cambia `stock` y lo disminuye.
- `sales`: crear si el documento es del propio vendedor (`vendedorId`); actualizar/borrar solo admin.
- **Storage (`storage.rules`)**: lectura para cuentas autenticadas; escritura solo administradores
  (`admins/{uid}`), archivos de imagen y máximo 5 MB.

> **✅ Corregido:** la regla de `sales` ahora valida `vendedorId`, la misma clave que escribe
> `Sale.toMap()`. **Falta desplegar las reglas** con una cuenta de Firebase autenticada.
> Ver §9.

### Componentes reutilizables propios

`BrandHeader`, `BrandLogo`, `ProductCard`, `ProductImageTile`, `CategoryCircle`, `SectionHeader`,
`EmptyState`, `QuantityStepper`, `CustomButton`, `CustomOutlinedButton`, `CartActionButton`,
`StockEditorDialog`.

### Tema global

- Paleta: naranja `#FF6B00` / `#F97316` (marca), carbón `#151515`, fondo `#F7F7F8`, texto `#1C1917`,
  borde `#E7E5E4`, éxito `#15803D`, peligro `#DC2626`.
- Radios `12/16/20/24/28`, sombras de tarjeta y flotante, Material 3, tipografías Outfit/Inter.

---

## 5. Instalación y uso (apartado 6)

### Requisitos

- Flutter SDK stable (probado con 3.47.2 / Dart 3.13.2) y Android SDK.
- Dispositivo o emulador Android.
- Java 17 para compilar Android (la CI lo configura así).
- Acceso al proyecto Firebase `tlapaleria-app-pos` (o uno propio con `flutterfire configure`).

### Ejecutar desde código fuente

```bash
git clone https://github.com/leyverAAA/Tlapaleria_app.git
cd Tlapaleria_app
flutter pub get
flutter run
```

### Configuración de Firebase (resumen de `docs/FIREBASE_SETUP.md`)

1. En **Authentication → Sign-in method**, habilitar **Correo/Contraseña**.
2. En **Storage**, crear el bucket predeterminado si aún no existe.
3. Desplegar reglas e índices:

   ```bash
   firebase deploy --only firestore:rules,firestore:indexes,storage --project=tlapaleria-app-pos
   ```

4. Crear la primera cuenta administradora:
   - Crear el usuario en **Authentication → Users**.
   - Copiar su `UID`.
   - Crear en Firestore el documento `admins/{UID}` con `email`, `nombre` y `createdAt`.
   - El registro desde la app **solo crea empleados**.

### Uso básico

1. Abrir la app → Splash → iniciar sesión o registrar empleado.
2. Ir a **Catálogo**, buscar/filtrar y agregar productos.
3. En **Venta**, ajustar cantidades y pulsar **Cobrar venta** → **Confirmar**.
4. Ver el ticket en **Inicio → Historial de ventas por día**.
5. Como administrador: **Nuevo producto**, **Editar producto**, **Eliminar producto**, **Editar inventario** o **Subir imagen a Firebase Storage**.
6. Cerrar sesión desde **Perfil**.

### Generar e instalar el APK

```bash
flutter build apk --debug     # salida: build/app/outputs/flutter-apk/app-debug.apk
# o release (hoy firma con la llave debug; ver nota):
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

- ✅ **APK generado:** `build/app/outputs/flutter-apk/app-release.apk` (59.9 MB).
- **⚠️ Firma:** `android/app/build.gradle.kts` usa `signingConfigs.debug` para `release` (TODO pendiente).
  Para una entrega formal conviene configurar un keystore propio.
- **⚠️ Falta verificar la instalación** en un dispositivo Android compatible (entregable 10) y, si se
  requiere, adjuntar el APK fuera del repositorio (está excluido por `.gitignore`).
- La CI sigue publicando el artifact `app-debug-apk` en cada push.

### Estructura del documento final (según `final.pdf`, p. 5)

| Apartado | Contenido solicitado | Dónde está el insumo |
|---|---|---|
| 1. Identificación | Nombre, integrantes, grupo, docente | §0 |
| 2. Descripción | Problema/necesidad, objetivo y usuarios | §1 |
| 3. Funcionalidades | Funciones terminadas y flujo principal | §2 |
| 4. Tecnologías | Flutter/Dart, Firebase y herramientas | §3 |
| 5. Datos y arquitectura | Colecciones/entidades y organización del código | §4 |
| 6. Instalación y uso | Requisitos, pasos y APK | §5 |
| 7. Evidencias | Capturas y pruebas de funciones principales | §6 |

---

## 6. Evidencias disponibles (apartado 7)

### APK

- ✅ Compilado con `flutter build apk --release`:
  `build/app/outputs/flutter-apk/app-release.apk` (59.9 MB).
- Verificado con `aapt`: paquete `com.example.tlapaleria_app`, `versionName 2.0.0`,
  `versionCode 2`, `minSdk 24`, `targetSdk 36`; firmado con el certificado **Android Debug**.
- ⚠️ Usa la firma **debug** y un `applicationId` de ejemplo (`com.example.*`); para la entrega formal
  conviene un keystore y un ID propio.
- ⚠️ **Falta instalar y abrir el APK en un Android real** y guardar captura/video como evidencia.

### Capturas

- `docs/capturas/` contiene **5 capturas** (`Screenshot 2026-11-05 1134xx.png`).
- **⚠️** No están renombradas ni organizadas por pantalla, y no cubren las pantallas nuevas
  (login/registro, formulario de producto, edición de inventario, historial/ticket).
- Nombres sugeridos por el README: `splash.png`, `auth.png`, `home.png`, `catalogo.png`, `detalle.png`,
  `venta.png`, `cobro.png`, `historial.png`, `admin-producto.png`.

### Pruebas automatizadas

| Archivo | Qué cubre | Estado |
|---|---|---|
| `test/cart_provider_test.dart` | Carrito, totales, modelo `Product` | ✅ |
| `test/product_provider_test.dart` | Eliminación de producto en el catálogo | ✅ |
| `test/sales_provider_test.dart` | Venta local cuando falla el guardado en la nube | ✅ |
| `test/widget_test.dart` | Splash→Home, Home→Catálogo, carrito vacío | ✅ |
| `test/navigation_and_cart_test.dart` | Pestañas y botón `+` | ✅ |
| `test/sale_flow_test.dart` | Flujo catálogo→detalle→venta→cobro | ✅ |
| `test/responsive_test.dart` | Sin overflow en pantalla angosta/texto grande | ✅ |
| `test/auth_screen_test.dart` | Registro público solo crea empleados | ✅ |

**Resultado real de `flutter test` (verificado):** **14 pruebas aprobadas**.

Las 4 pruebas que fallaban estaban desactualizadas (etiquetas “Cobrar venta”/“Perfil” y el paso por Auth);
ya se corrigieron y el README se actualizó para reflejar el estado real.

### Análisis estático

- `flutter analyze`: **No issues found** (verificado).

### Git y CI

- Repositorio único con ramas `main`, `origin/feature/ui`.
- Commits de las 3 personas (aparecen 4 nombres de autor porque una persona usó dos cuentas:
  “Leyver Aaron Gonzalez Mendoza” y “leyverAAA”).
- `.github/workflows/flutter_ci.yml`: formato, analyze, test y APK debug en push/PR a `main`,
  `develop` y `feature/**`; artifact `app-debug-apk`.
- **⚠️** La CI fija Flutter `3.50.0` mientras el equipo usa `3.47.2`; conviene unificar para evitar
  diferencias entre local y CI.

### Evidencia pendiente de Ruta A (cliente real)

Las plantillas `docs/evidencia_ruta_a/01_minutas_reuniones.md`, `02_necesidades_y_decisiones.md` y
`03_validacion_cliente.md` están **vacías**. Para la rúbrica de Etapa 1 se pedían ≥2 reuniones y validación;
para la entrega final sigue siendo la evidencia de que el proyecto responde a un cliente real.

**❌ Falta:** nombre del negocio, 2 minutas con fecha/participantes, requisitos confirmados, evidencia
(foto/mensaje) y retroalimentación del MVP con plan de atención.

---

## 7. Matriz de entregables finales (`final.pdf`, pp. 1–2)

| # | Entregable | Estado actual | Evidencia / acción |
|---|---|---|---|
| 1 | Aplicación móvil funcional | ✅ | Flujo completo implementado; `flutter analyze` limpio |
| 2 | Autenticación de usuarios | ✅ | Registro, login, logout, persistencia y roles |
| 3 | Persistencia de datos | ✅ | Firestore: `products`, `sales`, `users` |
| 4 | Operaciones CRUD | ✅ | Crear, consultar, editar y eliminar producto (admin); ventas persistidas |
| 5 | Recursos multimedia | ✅ | Selección de imagen y carga a Firebase Storage; también acepta URL/asset |
| 6 | Interfaz y experiencia | ✅ | Tema global, componentes, navegación, estados vacíos, responsive básico |
| 7 | Validaciones y errores | ✅ | Formularios, loaders, snackbars, errores de Auth, reintentos |
| 8 | Organización del código | ✅ | `core/`, `data/`, `features/`, `models/`; 39 archivos |
| 9 | Funcionalidad complementaria | ✅ | Historial diario con tickets + control de inventario y roles |
| 10 | APK e instalación | ⚠️ | APK release generado; **falta verificar instalación** en dispositivo y definir entrega |
| 11 | Código fuente y documentación | ⚠️ | Código completo y README actualizado; **falta redactar el documento breve final** |
| 12 | Presentación y demostración | ⚠️ | Preparar guion y ensayar; cada integrante explica su parte |

> El PDF pide declarar lo no terminado como pendiente y **no dar por hecho** funciones solo descritas.

---

## 8. Rúbrica de evaluación final (`final.pdf`, pp. 3–4) — evidencia por criterio

| Criterio | Puntos | Dónde se demuestra |
|---|---|---|
| 1. Funcionalidad y propósito | 30 | Flujo Splash→Auth→Catálogo→Detalle→Venta→Cobro→Historial; stock y totales reales |
| 2. Autenticación y persistencia | 20 | Firebase Auth, sesión persistente, `users`/`admins`, Firestore y reglas |
| 3. Interfaz, navegación y experiencia | 15 | Tema, componentes, 4 pestañas, estados vacíos, mensajes, responsive |
| 4. Arquitectura y calidad | 10 | Carpetas por responsabilidad, modelos, repositorios, providers |
| 5. Validaciones, estados y errores | 10 | Validadores de formulario, loaders, snackbars, errores de red/Auth |
| 6. Funcionalidad complementaria | 5 | Historial por día + tickets + inventario con roles |
| 7. APK, código fuente y documentación | 5 | APK generado + README/`docs/`; **falta documento breve final e instalar el APK** |
| 8. Presentación y dominio | 5 | Demo en vivo; defensa individual por integrante |

**Niveles:** Destacado / Satisfactorio / Básico / Insuficiente. La calificación se asigna por evidencia
observada en el producto **y** en la demostración.

---

## 9. Pendientes y riesgos antes de entregar

### P0 — bloquean la demo o la rúbrica

1. **Desplegar las reglas.** El código ya está corregido (`vendedorId`) y se agregó `storage.rules`, pero
   **no se pudieron desplegar** porque las credenciales de Firebase CLI están vencidas. Ejecutar:
   `firebase login --reauth` y luego
   `firebase deploy --only firestore:rules,firestore:indexes,storage --project=tlapaleria-app-pos`.
   Sin este paso, el cobro y la subida de imágenes pueden fallar por permisos.
2. **Verificar el APK en un Android real:** instalarlo, abrir la app, iniciar sesión, cobrar una venta y
   subir una imagen. Guardar captura/video. La firma actual es **debug**; para entrega formal, configurar
   un keystore propio.
3. **Completar la evidencia de Ruta A (cliente real):** nombre del negocio, ≥2 minutas con fecha y
   participantes, requisitos confirmados y validación del MVP. Las plantillas de `docs/evidencia_ruta_a/`
   siguen vacías; no se pueden inventar.
4. **Redactar el documento final breve** a partir de este archivo; este Markdown es un insumo, no el
   entregable. Incluir portada, los 7 apartados, capturas y conclusiones.

### P1 — afectan criterios de la rúbrica

5. **Actualizar capturas** de la versión actual (auth, admin, historial, carga de imagen) y renombrarlas.
6. **Inventario de productos semilla:** si un producto solo existe en el asset y nunca se editó, la regla
   de `products` no permite al empleado actualizar su `stock` en Firestore. El descuento se ve en la app
   pero no persiste. Solución: que el administrador edite/importe el producto una vez (lo crea en
   Firestore) o agregar una carga inicial del catálogo.
7. **Confirmar que el bucket de Storage existe** y que el usuario de prueba es administrador; de lo
   contrario, la subida de imágenes mostrará un error controlado.

### P2 — mejoras

8. Alinear la versión de Flutter de CI (`3.50.0`) con la local (`3.47.2`).
9. Notificaciones, firma release con keystore propio y `applicationId` distinto de `com.example.*`.
10. Confirmar grupo, fecha de entrega y nombre del cliente.

---

## 10. Guion sugerido para la demo (5–7 min)

| Tiempo | Pantalla / acción | Quién | Mensaje clave |
|---|---|---|---|
| 0:00–0:40 | Splash + login | Integrante A | Problema del mostrador y propuesta de valor |
| 0:40–1:40 | Catálogo: búsqueda y filtro | A | Encontrar productos rápido; stock visible |
| 1:40–2:30 | Detalle + agregar a la venta | B | Navegación con argumentos y control de inventario |
| 2:30–3:30 | Venta: cantidades, total, cobrar | B | Cálculo automático y confirmación |
| 3:30–4:30 | Historial y ticket | C | Persistencia en Firestore y trazabilidad del vendedor |
| 4:30–5:30 | Admin: crear/editar/eliminar producto, stock y subir foto | C | Roles, CRUD completo, Storage y reglas de seguridad |
| 5:30–6:30 | Cierre + preguntas | Todos | Arquitectura, decisiones y pendientes declarados |

**Reparto para defensa individual** (cada quien debe poder explicar código, no solo la pantalla):

- **Leyver:** autenticación/roles (`auth_provider`, `auth_repository`), rutas y navegación, documentación.
- **Zaid:** tema global, componentes reutilizables y pantallas (catálogo, detalle, venta).
- **Benjamin:** modelos y repositorios (productos/ventas), Provider y descuento de inventario.

---

## 11. Datos que faltan por confirmar

- [ ] Nombre del negocio/cliente, ubicación y giro exacto.
- [ ] Número de grupo y fecha/hora de entrega y demo.
- [ ] Dos minutas reales de reunión con el cliente (fecha, participantes, requisitos, evidencia).
- [ ] Retroalimentación real del cliente tras probar el MVP y plan de Etapa 2.
- [ ] Capturas actuales renombradas y evidencia de instalación del APK.
- [ ] Enlace/QR del repositorio y del APK para la entrega.
- [ ] Confirmar que las reglas de Firestore y Storage quedaron desplegadas en el proyecto.
- [ ] Definir si se usará firma release propia o se acepta la firma debug para la entrega.

---

## Anexo A — Verificación técnica realizada

| Verificación | Resultado |
|---|---|
| `flutter --version` | 3.47.2 stable · Dart 3.13.2 |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ 14 pruebas aprobadas |
| Archivos Dart en `lib/` | 39 |
| Líneas en `lib/` | ~6,314 |
| Archivos de prueba | 8 |
| Productos semilla | 8 (6 categorías) |
| APK generado | ✅ `build/app/outputs/flutter-apk/app-release.apk` (59.9 MB, firma debug) |
| APK en el repositorio | ❌ Excluido por `.gitignore`; entregar aparte |
| Colecciones Firestore | `users`, `admins`, `products`, `sales` |
| Storage | ✅ Integrado (`products/`, reglas en `storage.rules`) |
| Despliegue de reglas | ⚠️ Pendiente: Firebase CLI sin autenticación válida |

## Anexo B — Archivos clave para citar en el documento

| Propósito | Archivo |
|---|---|
| Entrada y providers | `lib/main.dart` |
| Rutas | `lib/core/routes/app_routes.dart` |
| Tema | `lib/core/theme/app_theme.dart` |
| Autenticación | `lib/features/auth/auth_provider.dart`, `lib/data/repositories/auth_repository.dart` |
| Catálogo | `lib/features/catalog/catalog_screen.dart`, `product_provider.dart` |
| Detalle | `lib/features/product_detail/product_detail_screen.dart` |
| Venta/cobro | `lib/features/cart/cart_provider.dart`, `cart_screen.dart` |
| Historial | `lib/features/sales/sales_provider.dart`, `lib/features/home/home_screen.dart` |
| Productos (datos) | `lib/models/product.dart`, `lib/data/repositories/product_repository.dart` |
| Ventas (datos) | `lib/models/sale.dart`, `lib/data/repositories/sale_repository.dart` |
| Imágenes (Storage) | `lib/data/repositories/storage_repository.dart`, `lib/features/catalog/product_form_screen.dart` |
| Usuarios/roles | `lib/models/app_user.dart` |
| Seguridad | `firestore.rules`, `storage.rules` |
| Configuración Firebase | `docs/FIREBASE_SETUP.md`, `lib/firebase_options.dart` |
| Definición y alcance | `docs/DEFINICION_PROYECTO.md` |
| Evidencia Ruta A | `docs/evidencia_ruta_a/` |
| Bitácora IA | `AI_LOG.md` |
