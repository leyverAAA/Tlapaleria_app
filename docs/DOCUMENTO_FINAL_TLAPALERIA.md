# Documento final del proyecto

## Tlapalería App — Punto de venta móvil

**Materia:** Desarrollo de Aplicaciones Móviles con Flutter  
**Docente:** Mtro. Mario Alberto Gea Pérez  
**Integrantes:** Leyver Aaron Gonzalez Mendoza · Zaid Emanuel Hernandez Espinosa · Benjamin Alberto Arce Hernandez  
**Grupo:** 5  
**Ruta:** Ruta A — Cliente real (tlapalería/ferretería)  
**Fecha de entrega:** 10 de diciembre de 2026  
**Versión:** 2.0.0+2  
**Repositorio:** https://github.com/leyverAAA/Tlapaleria_app

> Documento elaborado a partir del código, la configuración y las verificaciones reales del repositorio. Las capturas de interfaz se generaron desde la app actual con un usuario de demostración. Los datos del cliente y la evidencia de Ruta A que no existen en el repositorio se marcan como pendientes; no se inventaron.

<!-- INICIO_CONTENIDO -->

## Resumen ejecutivo

**Tlapalería App** es una aplicación móvil desarrollada en Flutter para apoyar el trabajo de mostrador de una tlapalería o ferretería. La app funciona como un punto de venta (POS) sencillo: permite buscar productos, armar una venta, ajustar cantidades, calcular el total automáticamente, cobrar y consultar el historial diario. El acceso se realiza con cuentas de empleado o administrador; el administrador además puede crear, editar y eliminar productos, ajustar inventario y definir la imagen de cada producto.

La versión actual corresponde a la Etapa 2 del proyecto: conserva la identidad y el flujo del MVP local y agrega **Firebase Authentication** y **Cloud Firestore** para la sesión, los productos y las ventas. No se usa Cloud Storage ni buckets: las imágenes se resuelven con archivos locales (`assets/`) o con una URL externa, igual que el enfoque del proyecto base Vivero+. Esta decisión simplifica la entrega, evita permisos de almacenamiento y mantiene la app alineada con las herramientas vistas en clase.

| Indicador | Estado |
|---|---|
| Aplicación funcional y navegable | ✅ Implementada y verificada con pruebas |
| Autenticación, roles y sesión persistente | ✅ Firebase Auth + perfiles en Firestore |
| Persistencia de productos y ventas | ✅ Cloud Firestore con reglas desplegadas |
| CRUD de productos e inventario | ✅ Disponible para administrador |
| Historial diario y ticket | ✅ Implementado |
| Recursos multimedia sin buckets | ✅ Imágenes por asset o URL |
| Calidad de código | ✅ `flutter analyze` sin incidencias; 14 pruebas aprobadas |
| APK | ✅ Generado; ⚠️ falta probarlo en un Android real |
| Documento final | ✅ Este documento; ⚠️ faltan datos y evidencias de Ruta A |
| Evidencia de cliente real | ❌ Pendiente: minutas, validación y nombre del negocio |

> **Nota de transparencia.** El documento distingue entre lo que ya opera y lo que falta por comprobar. Un elemento marcado con **⚠️** requiere una acción antes de la entrega; uno marcado con **❌** no existe todavía como evidencia. Las funciones descritas se pueden demostrar con el código y el APK, salvo que se indique lo contrario.

---

## 1. Identificación del proyecto

### 1.1 Ficha general

| Dato | Valor |
|---|---|
| Nombre del proyecto | Tlapalería App (punto de venta móvil para tlapalería/ferretería) |
| Tipo de proyecto | Aplicación móvil Flutter, continuación del proyecto del curso |
| Ruta elegida | Ruta A: Cliente real |
| Cliente / negocio | ⚠️ POR CONFIRMAR: nombre, ubicación y giro exacto |
| Integrantes | Leyver Aaron Gonzalez Mendoza, Zaid Emanuel Hernandez Espinosa y Benjamin Alberto Arce Hernandez |
| Grupo | 5 |
| Docente | Mtro. Mario Alberto Gea Pérez |
| Materia | Desarrollo de Aplicaciones Móviles con Flutter |
| Fecha de entrega | 10 de diciembre de 2026 |
| Versión de la app | `2.0.0+2` (visible como v2.0.0 en Perfil) |
| Repositorio | https://github.com/leyverAAA/Tlapaleria_app (rama `main`) |
| Proyecto Firebase | `tlapaleria-app-pos` (Firestore `(default)`, región `nam5`) |
| APK | `build/app/outputs/flutter-apk/app-release.apk` (59.3 MB, firma debug) |

### 1.2 Roles del equipo

| Integrante | Rol principal | Aportación verificable |
|---|---|---|
| Leyver Aaron Gonzalez Mendoza | Coordinación, Git y documentación | Autenticación y roles, rutas, organización del repositorio, README y bitácora de IA |
| Zaid Emanuel Hernandez Espinosa | UI/UX y diseño | Tema global, componentes reutilizables y pantallas del flujo de venta |
| Benjamin Alberto Arce Hernandez | Arquitectura, datos y navegación | Modelos, repositorios, Provider, inventario y persistencia de ventas |

> Cada integrante debe poder explicar el código de su parte durante la defensa individual, no solo la pantalla.

---

## 2. Descripción del proyecto

### 2.1 Problema o necesidad que atiende

En una tlapalería de mostrador, el vendedor arma la venta mientras atiende al cliente. Anotar productos y calcular el total con calculadora o de memoria provoca errores de suma, retrasos y poca claridad sobre lo que se cobró. Cuando no queda un registro ordenado, también se dificulta consultar las ventas del día, identificar al vendedor y actualizar el inventario.

La app atiende esa necesidad con un flujo breve: encontrar el producto, agregarlo a la venta actual, ajustar cantidades, revisar el total y confirmar el cobro. El sistema registra la venta, descuenta existencias y deja un historial consultable.

### 2.2 Objetivo general

Desarrollar una aplicación móvil en Flutter tipo POS que permita a una tlapalería armar, cobrar y consultar ventas de mostrador de forma rápida y sencilla, con cuentas de empleado y administrador, control de inventario y persistencia en la nube.

### 2.3 Objetivos específicos

- Implementar una interfaz intuitiva para usarse durante la atención al cliente.
- Mostrar un catálogo con búsqueda, filtros por categoría y existencias visibles.
- Permitir agregar, quitar y modificar cantidades en la venta actual.
- Calcular subtotales y total automáticamente, sin calculadora externa.
- Registrar la venta en Firestore y descontar el inventario al confirmar el cobro.
- Mantener un historial diario con tickets, total del día y vendedor.
- Diferenciar permisos de empleado y administrador.
- Aplicar una arquitectura simple y escalable basada en Provider, Repository y organización por funcionalidades.
- Ofrecer autenticación, persistencia de sesión y manejo controlado de errores.

### 2.4 Usuarios y permisos

| Usuario | Necesidad principal | Permisos en la app |
|---|---|---|
| Empleado / vendedor de mostrador | Consultar productos, armar la venta, cobrar y revisar el historial del día | Leer productos y ventas; registrar ventas propias; el stock solo puede disminuir al cobrar |
| Administrador | Gestionar catálogo, inventario y consultar la operación | Todo lo del empleado + crear, editar y eliminar productos, ajustar stock y cambiar la ruta de imagen |

### 2.5 Alcance: Etapa 1 y Etapa 2

| Tema | Etapa 1 (MVP local) | Estado actual (Etapa 2) |
|---|---|---|
| Datos | Lista fija o JSON local | Firestore + semilla local fusionada |
| Autenticación | No incluida | Firebase Auth con correo/contraseña y roles |
| Cobro | Simulado, sin persistencia | Venta registrada y stock descontado |
| Historial | No incluido | Ventas por día y ticket |
| Productos | Catálogo de solo lectura | CRUD completo para administrador |
| Imágenes | Assets propios | Asset local o URL externa, sin Storage |
| APK | No incluido | APK release generado; falta validación en dispositivo |

### 2.6 Propuesta de valor

- **Cobro en pocos toques:** catálogo → detalle → venta → confirmación.
- **Totales confiables:** subtotales y total calculados por la app.
- **Trazabilidad:** cada venta guarda fecha, día, vendedor y artículos.
- **Inventario protegido:** el empleado solo puede disminuir stock; el administrador lo ajusta manualmente.
- **Operación sin conexión parcial:** el catálogo semilla local permite mostrar productos aunque Firestore no responda; las ventas se conservan localmente si falla el guardado remoto y se informa al usuario.
- **Entrega alineada con la base:** Material UI oficial, Provider, Firebase Auth y Firestore; sin Firebase Storage ni buckets.

---

## 3. Funcionalidades terminadas y flujo principal

### 3.1 Flujo principal de uso

1. **Splash (2 s):** restaura la sesión de Firebase y precarga productos y ventas.
2. **Autenticación:** si no hay sesión, permite iniciar sesión o registrar una cuenta de empleado.
3. **Inicio / Punto de venta:** muestra la venta en curso o el estado vacío, acciones rápidas (Explorar, Buscar, Mi venta, Cobrar) e historial de ventas por día con el total de hoy.
4. **Catálogo:** búsqueda por nombre, filtros por categoría, cuadrícula de productos, stock visible y botón `+` para agregar directo a la venta. El administrador ve la acción “Nuevo producto”.
5. **Detalle:** recibe el producto por argumentos, muestra descripción, categoría, inventario y precio, y permite agregarlo a la venta. El administrador puede editar, eliminar, ajustar stock o cambiar la ruta de imagen.
6. **Venta actual:** lista de artículos, control de cantidades, eliminación por producto, vaciado con confirmación, total y botón **Cobrar venta**.
7. **Confirmación de cobro:** diálogo con total y número de artículos. Al confirmar se guarda la venta, se descuenta el stock, se limpia la venta y se vuelve a Inicio con un aviso.
8. **Historial:** tarjetas por día con número de ventas, artículos y monto; al tocar una venta se abre el ticket con productos, subtotales, total, hora y vendedor.

### 3.2 Funcionalidades implementadas

| # | Función | Descripción | Archivo principal | Estado |
|---|---|---|---|---|
| 1 | Splash con restauración de sesión | Espera 2 s, resuelve usuario y precarga catálogo/ventas | `splash_screen.dart` | ✅ |
| 2 | Registro de empleado | Crea cuenta en Firebase Auth y documento `users/{uid}` con rol `empleado` | `auth_screen.dart`, `auth_repository.dart` | ✅ |
| 3 | Inicio y cierre de sesión | Correo/contraseña, mensajes de error traducidos y sesión persistente | `auth_provider.dart`, `auth_repository.dart` | ✅ |
| 4 | Roles | `admins/{uid}` o `users/{uid}.rol`; la interfaz muestra el rol y habilita acciones | `app_user.dart`, `profile_screen.dart` | ✅ |
| 5 | Catálogo con búsqueda | Filtro por nombre en tiempo real | `catalog_screen.dart` | ✅ |
| 6 | Filtros por categoría | Categorías, “Ver todas” y “Limpiar” | `catalog_screen.dart`, `category_circle.dart` | ✅ |
| 7 | Estados vacíos | Sin resultados, sin productos, venta vacía y sin historial, con acción sugerida | `empty_state.dart` y pantallas | ✅ |
| 8 | Detalle con argumentos | Ruta `/detail` recibe `Product`; error controlado si falta | `app_routes.dart`, `product_detail_screen.dart` | ✅ |
| 9 | Venta actual | Agregar, sumar/restar, eliminar, vaciar con confirmación y total | `cart_provider.dart`, `cart_screen.dart` | ✅ |
| 10 | Control de stock al agregar | Impide agregar más unidades que el inventario disponible | `catalog_screen.dart`, `product_detail_screen.dart` | ✅ |
| 11 | Cobro con confirmación | Diálogo, registro de venta, descuento de stock, aviso y retorno a Inicio | `cart_screen.dart`, `sales_provider.dart` | ✅ |
| 12 | Historial por día | Agrupa ventas por `YYYY-MM-DD`, total del día y detalle de ticket | `sales_provider.dart`, `home_screen.dart` | ✅ |
| 13 | CRUD de productos (admin) | Crear, consultar, editar y eliminar producto con formulario validado | `product_form_screen.dart`, `product_detail_screen.dart` | ✅ |
| 14 | Ajuste de inventario (admin) | Diálogo con control de cantidad y validación | `stock_editor_dialog.dart` | ✅ |
| 15 | Descuento de inventario en lote | `batch` de Firestore al cobrar | `product_repository.dart` | ✅ |
| 16 | Perfil y acerca de | Cuenta, rol, estadísticas, equipo, tecnologías y cierre de sesión | `profile_screen.dart` | ✅ |
| 17 | Navegación persistente | Cuatro pestañas con `IndexedStack`; atrás vuelve a Inicio | `app_shell.dart`, `navigation_controller.dart` | ✅ |
| 18 | Rutas y errores | Rutas nombradas, `onGenerateRoute` y `onUnknownRoute` | `app_routes.dart` | ✅ |
| 19 | Validaciones y errores | Formularios, indicadores de carga, snackbars y mensajes de Firebase Auth | Varias pantallas | ✅ |
| 20 | Multimedia | Imágenes por asset local o URL externa; edición de `rutaImagen` | `product_form_screen.dart`, `product_image_tile.dart` | ✅ |
| 21 | Eliminar producto | Confirmación y borrado remoto o “tombstone” para productos semilla | `product_detail_screen.dart`, `product_repository.dart` | ✅ |

> **Criterio para la demo:** declarar como terminado solo lo que se pueda mostrar en vivo. Las imágenes se muestran desde `assets/` o desde una URL; no requieren bucket ni permisos de Storage.

### 3.3 Funcionalidad complementaria

La rúbrica final otorga un apartado específico a la funcionalidad complementaria. En este proyecto se cubre con:

- **Historial diario y ticket:** las ventas se agrupan por día y conservan el detalle de artículos, subtotales, total, hora y vendedor.
- **Inventario con roles:** el stock se descuenta al cobrar y el administrador puede ajustarlo; el empleado no puede modificarlo al alza.
- **Gestión de catálogo:** alta, edición, eliminación y selección de imagen para cada producto.
- **Trabajo con datos locales y remotos:** el catálogo semilla sirve como respaldo y se fusiona con Firestore; las ventas tienen un manejo local cuando falla la nube.

### 3.4 Recursos multimedia: decisión de diseño

La app **no usa Cloud Storage ni buckets**. Cada producto guarda en `rutaImagen` una ruta de asset incluida en la app o una URL externa. El widget `ProductImageTile` resuelve ambos casos y muestra una imagen de respaldo si el recurso no carga.

Esta decisión es suficiente para el alcance actual porque:

1. El catálogo se administra desde la app, pero las imágenes no se capturan con la cámara ni se suben desde el dispositivo.
2. El proyecto base Vivero+ utiliza el mismo enfoque de imágenes por asset (`rutaImagen`), y la indicación del equipo fue no usar herramientas ajenas a la base ni buckets.
3. Evita configurar permisos, reglas y costos de almacenamiento para una función que no forma parte del flujo principal.
4. Permite demostrar el requisito de multimedia con imágenes reales del catálogo y con una URL externa controlada.

> **Estado:** ✅ implementado. **⚠️** Falta comprobar en un dispositivo que los assets se vean y que una URL externa cargue o muestre el respaldo de forma controlada.

---

## 4. Tecnologías utilizadas

### 4.1 Stack de la aplicación

| Tecnología | Versión / uso |
|---|---|
| Flutter | 3.47.2 en el equipo; CI fija 3.50.0. La migración a `material_ui` mantiene compatibilidad con CI |
| Dart SDK | `^3.13.2` |
| Provider | `6.1.5+1` para estado compartido con `ChangeNotifier` |
| firebase_core | `5.2.0` |
| firebase_auth | `7.1.0` con correo/contraseña |
| cloud_firestore | `7.2.0` |
| Interfaz | `material_ui: ^1.12.0`, biblioteca oficial de Material para Flutter |
| Tipografías | Outfit para títulos e Inter para texto, empaquetadas en `assets/fonts` |
| Recursos | 8 productos semilla, 8 imágenes de producto y logo/bienvenida en `assets/` |
| Firebase | Authentication y Cloud Firestore; reglas e índices en `firebase.json` y `firestore.rules` |
| Herramientas | Git/GitHub, GitHub Actions, `flutter_lints`, `flutter analyze`, `flutter test` y DevTools |
| CI/CD | `.github/workflows/flutter_ci.yml`: formato, analyze, test y APK debug como artifact |

### 4.2 Servicios de Firebase

- **Authentication:** registro e inicio de sesión con correo y contraseña; restauración de sesión.
- **Cloud Firestore:** colecciones `users`, `admins`, `products` y `sales`.
- **Reglas e índices:** desplegados en el proyecto `tlapaleria-app-pos` el **3 de diciembre de 2026**.
- **Cloud Storage:** no se utiliza. No hay `storage.rules`, no hay bucket y no se suben archivos.

### 4.3 Comandos de verificación

```bash
flutter pub get
flutter analyze      # verificado: No issues found
flutter test         # verificado: 14 pruebas aprobadas
flutter build apk --release
```

### 4.4 Alineación con el proyecto base Vivero+

| Aspecto | Vivero+ (base) | Tlapalería App (actual) | Decisión |
|---|---|---|---|
| UI | Flutter Material | `material_ui` | ✅ Misma biblioteca Material; el paquete se separó del SDK en Flutter 3.50 |
| Estado | Provider + `ChangeNotifier` | Provider + `ChangeNotifier` | ✅ Mismo enfoque |
| Firebase | Auth + Firestore | Auth + Firestore | ✅ Alineado |
| Imágenes | Assets locales (`rutaImagen`) | Assets locales o URL externa | ✅ Mismo enfoque; sin Storage ni buckets |
| Persistencia | Firestore + JSON semilla | Firestore + JSON semilla | ✅ Misma estrategia |
| Autenticación | Correo/contraseña y admin por `admins/{uid}` | Igual, con perfil `users` y rol visible | ➕ Ampliación sin dependencia nueva |
| CRUD | Productos tipo planta, solo admin | Productos de tlapalería + stock + ventas | ➕ Ampliación del alcance |
| Arquitectura | Archivos planos en `lib/` | `core/`, `data/`, `features/`, `models/` | ➕ Refactor organizativo sin dependencia nueva |

La comparación se hizo contra `C:\moviles_9A-2026\viveroa`. Se eliminaron `firebase_storage`, `image_picker`, `storage_repository.dart` y `storage.rules`. `material_ui` es la biblioteca oficial de Material, separada del SDK en Flutter 3.50, y reemplaza el antiguo import `package:flutter/material.dart`.

---

## 5. Datos y arquitectura

### 5.1 Organización del código

```text
lib/
├── core/
│   ├── routes/       # AppRoutes: rutas, argumentos y ruta de error
│   ├── theme/        # AppColors, AppRadius, AppShadows, AppTheme
│   ├── utils/        # formato de precio/fecha y lenguaje visual
│   └── widgets/      # BrandHeader, ProductCard, EmptyState, etc.
├── data/
│   ├── local/        # products_data.dart (respaldo estático)
│   └── repositories/ # AuthRepository, ProductRepository, SaleRepository
├── features/
│   ├── auth/         # Login/registro + AuthProvider
│   ├── catalog/      # Catálogo, filtros, formulario y ProductProvider
│   ├── product_detail/
│   ├── cart/         # Venta actual + CartProvider
│   ├── sales/        # Historial y SalesProvider
│   ├── home/         # Tablero POS + historial del día
│   ├── profile/      # Cuenta, equipo y tecnologías
│   ├── shell/        # AppShell + navegación inferior
│   └── splash/
├── models/           # Product, Sale/SaleItem, AppUser/UserRole
├── firebase_options.dart
└── main.dart         # Firebase + MultiProvider + MaterialApp
```

- **Patrón:** feature-first + Provider/ChangeNotifier + Repository + modelos inmutables con `toMap`/`fromMap`.
- **Tamaño actual:** 38 archivos Dart, aproximadamente 6,226 líneas en `lib/` y 8 archivos de prueba.
- **Separación:** la interfaz lee y escribe a través de providers y repositorios; las pantallas no contienen la lógica de persistencia.

### 5.2 Providers registrados

| Provider | Estado que administra |
|---|---|
| `AuthProvider` | Usuario actual, rol, carga y errores de autenticación |
| `ProductProvider` | Catálogo, filtros base, alta/edición y stock |
| `SalesProvider` | Ventas, resumen por día y total de hoy |
| `CartProvider` | Venta en curso: artículos, cantidades y total |
| `NavigationController` | Pestaña activa del shell |

### 5.3 Rutas principales

| Ruta | Pantalla |
|---|---|
| `/` | Splash |
| `/auth` | Iniciar sesión / crear cuenta |
| `/home` | AppShell, pestaña Inicio |
| `/catalog` | AppShell, pestaña Catálogo |
| `/cart` | AppShell, pestaña Venta |
| `/profile` | AppShell, pestaña Perfil |
| `/detail` | Detalle; recibe `Product` |
| `/product-form` | Formulario de producto (admin); recibe `Product` para editar |

### 5.4 Modelos y campos

**Product** (`lib/models/product.dart`)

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

**Sale / SaleItem** (`lib/models/sale.dart`)

| Sale | Tipo | Clave en Firestore |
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

`SaleItem` contiene `productoId`, `nombre`, `precioUnitario`, `cantidad` y `subtotal`.

**AppUser / UserRole** (`lib/models/app_user.dart`)

| Propiedad | Tipo | Clave en Firestore |
|---|---|---|
| `uid` | String | `uid` |
| `email` | String | `email` |
| `name` | String | `nombre` |
| `role` | `admin` / `empleado` | `rol` |
| `createdAt` | DateTime? | `createdAt` (ISO-8601) |

### 5.5 Colecciones de Firestore

| Colección | Documento | Campos principales | Quién escribe |
|---|---|---|---|
| `users` | `{uid}` | `uid`, `email`, `nombre`, `rol`, `createdAt` | El propio usuario al registrarse |
| `admins` | `{uid}` | `email`, `nombre`, `createdAt` | Solo Firebase Console |
| `products` | `{productId}` | `nombre`, `precio`, `categoria`, `descripcion`, `rutaImagen`, `stock` | Admin (CRUD); empleado solo baja de stock |
| `sales` | `{saleId}` | `total`, `cantidadArticulos`, `items[]`, `fecha`, `dia`, `vendedorId`, `vendedorCorreo`, `vendedorNombre` | Usuario autenticado al cobrar |

- **Semilla local:** `assets/data/products_seed.json` con 8 productos en 6 categorías (Herramientas, Pinturas, Fijación, Medición, Protección y Construcción).
- **Fusión:** `ProductRepository` combina la semilla con `products` de Firestore por nombre normalizado; los datos remotos tienen prioridad, incluido el stock.
- **Eliminación de semilla:** si se elimina un producto local, se guarda un documento con `eliminado: true` para que la fusión lo oculte al recargar.
- **Imágenes:** `rutaImagen` guarda una ruta de asset o una URL externa. No hay subida de archivos ni bucket.
- **Categorías del formulario:** Herramientas, Pinturas, Fijación, Medición, Protección, Construcción, Plomería, Eléctrico y Ferretería.
- **Historial:** `SaleRepository` consulta `sales` ordenado por `fecha` descendente, con límite de 100 registros.

### 5.6 Reglas de seguridad

| Colección | Regla resumida |
|---|---|
| `products` | Lectura para usuarios autenticados. Crear y borrar solo admin. Actualizar admin o empleado **solo** si cambia `stock` y lo disminuye. |
| `sales` | Lectura para usuarios autenticados. Crear solo si el documento pertenece al propio vendedor (`vendedorId`). Actualizar o borrar solo admin. |
| `users` | El dueño crea, lee y actualiza su perfil; el rol solo puede ser `empleado`; no se elimina. |
| `admins` | Solo el propio admin lee su documento; nadie crea, lista o borra desde la app. |

Las reglas y los índices se desplegaron correctamente el **3 de diciembre de 2026** con:

```bash
firebase deploy --only firestore:rules,firestore:indexes --project=tlapaleria-app-pos
```

No hay despliegue de Storage pendiente porque esa función se retiró.

### 5.7 Decisiones de arquitectura

- **Provider** en lugar de una solución más pesada: la base y el curso usan `ChangeNotifier`; el tamaño del proyecto no justifica otra dependencia.
- **Repository** para aislar Firestore y los datos locales: las pantallas no conocen detalles de persistencia.
- **Feature-first** para que cada flujo (auth, catálogo, venta, historial) tenga sus pantallas y su provider cerca.
- **Modelos inmutables** con `toMap`/`fromMap` para mantener consistencia entre Firestore y la app.
- **Semilla local + Firestore** para que el catálogo esté disponible desde el primer arranque y para no depender de una carga manual inicial.
- **Sin Storage** para no agregar una herramienta que la base no usa y que el flujo actual no necesita.

---

## 6. Instalación y uso

### 6.1 Requisitos

- Flutter SDK stable (probado con 3.47.2 / Dart 3.13.2) y Android SDK.
- Dispositivo o emulador Android.
- Java 17 para compilar Android.
- Acceso al proyecto Firebase `tlapaleria-app-pos` o a uno propio configurado con `flutterfire configure`.

### 6.2 Ejecutar desde el código fuente

```bash
git clone https://github.com/leyverAAA/Tlapaleria_app.git
cd Tlapaleria_app
flutter pub get
flutter run
```

### 6.3 Configuración de Firebase

1. En **Authentication → Sign-in method**, habilitar **Correo/Contraseña**.
2. Desplegar reglas e índices de Firestore:

   ```bash
   firebase deploy --only firestore:rules,firestore:indexes --project=tlapaleria-app-pos
   ```

3. Crear la primera cuenta administradora:
   - Crear el usuario en **Authentication → Users**.
   - Copiar su `UID`.
   - Crear en Firestore el documento `admins/{UID}` con `email`, `nombre` y `createdAt`.
   - El registro desde la app solo crea empleados.

### 6.4 Uso básico

1. Abrir la app → Splash → iniciar sesión o registrar un empleado.
2. Ir a **Catálogo**, buscar o filtrar y agregar productos.
3. En **Venta**, ajustar cantidades y pulsar **Cobrar venta** → **Confirmar**.
4. Ver el ticket en **Inicio → Historial de ventas por día**.
5. Como administrador: **Nuevo producto**, **Editar producto**, **Eliminar producto**, **Editar inventario** o cambiar la **ruta de imagen**.
6. Cerrar sesión desde **Perfil**.

### 6.5 Generar e instalar el APK

```bash
flutter build apk --debug
flutter build apk --release
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

**Datos verificados del APK:**

| Dato | Valor |
|---|---|
| Archivo | `build/app/outputs/flutter-apk/app-release.apk` |
| Tamaño | 62,200,534 bytes (59.3 MB) |
| Paquete | `com.example.tlapaleria_app` |
| Versión | `versionName 2.0.0`, `versionCode 2` |
| SDK mínimo / objetivo | 24 / 36 |
| Firma | Certificado **Android Debug** |
| SHA-256 | `0604A033D8A015DDD6A718C1D8F8002A98BD3608110821CE72F21FDC65490D35` |

> **⚠️ Pendiente:** instalar y abrir el APK en un Android real, recorrer login, venta, historial, eliminación de producto e imágenes, y guardar evidencia. Para una entrega formal conviene un keystore propio y un `applicationId` distinto de `com.example.*`.

---

## 7. Evidencias y evaluación

### 7.1 Verificación técnica

| Verificación | Resultado |
|---|---|
| `flutter --version` | 3.47.2 stable · Dart 3.13.2 |
| `flutter analyze` | ✅ No issues found |
| `flutter test` | ✅ 14 pruebas aprobadas |
| Archivos Dart en `lib/` | 38 |
| Líneas en `lib/` | Aproximadamente 6,226 |
| Archivos de prueba | 8 |
| Productos semilla | 8 en 6 categorías |
| APK release | ✅ Generado (59.3 MB, firma debug) |
| Reglas e índices de Firestore | ✅ Desplegados el 2026-12-03 |
| Cloud Storage | ➖ No aplica: sin buckets; imágenes por asset/URL |

### 7.2 Pruebas automatizadas

| Archivo | Qué cubre | Estado |
|---|---|---|
| `test/cart_provider_test.dart` | Carrito, totales y modelo `Product` | ✅ |
| `test/product_provider_test.dart` | Eliminación de producto en el catálogo | ✅ |
| `test/sales_provider_test.dart` | Venta local cuando falla el guardado en la nube | ✅ |
| `test/widget_test.dart` | Splash→Home, Home→Catálogo y carrito vacío | ✅ |
| `test/navigation_and_cart_test.dart` | Pestañas y botón `+` | ✅ |
| `test/sale_flow_test.dart` | Flujo catálogo→detalle→venta→cobro | ✅ |
| `test/responsive_test.dart` | Sin overflow en pantalla angosta o texto grande | ✅ |
| `test/auth_screen_test.dart` | El registro público solo crea empleados | ✅ |

**Resultado real:** 14 pruebas aprobadas. Las cuatro pruebas que fallaban estaban desactualizadas por cambios de etiquetas y del paso por autenticación; ya se corrigieron.

### 7.3 Capturas de la interfaz actual

Las siguientes capturas se generaron automáticamente desde los widgets reales de la versión actual, con un usuario de demostración (`demo@tlapaleria.test`) y una resolución lógica de 393 × 852. Sirven como evidencia visual del diseño y del flujo, pero **no sustituyen** la prueba del APK en un dispositivo Android.

[GALERIA]

| Pantalla | Archivo |
|---|---|
| Splash | `docs/capturas/final/01_splash.png` |
| Inicio de sesión | `docs/capturas/final/02_login.png` |
| Inicio / POS | `docs/capturas/final/03_inicio_pos.png` |
| Catálogo | `docs/capturas/final/04_catalogo.png` |
| Detalle | `docs/capturas/final/05_detalle.png` |
| Venta actual | `docs/capturas/final/06_venta_actual.png` |
| Confirmación de cobro | `docs/capturas/final/07_confirmar_cobro.png` |
| Formulario de producto (admin) | `docs/capturas/final/08_admin_producto.png` |
| Perfil | `docs/capturas/final/09_perfil.png` |

> **⚠️ Pendiente:** reemplazar o complementar con capturas tomadas en el dispositivo donde se instale el APK, incluyendo historial/ticket y una venta real de demostración.

### 7.4 Evidencia de Ruta A (cliente real)

| Documento | Contenido esperado | Estado |
|---|---|---|
| `docs/evidencia_ruta_a/01_minutas_reuniones.md` | Al menos 2 reuniones con fecha, participantes, temas, acuerdos y evidencia | ❌ Plantilla vacía |
| `docs/evidencia_ruta_a/02_necesidades_y_decisiones.md` | Contexto del negocio, necesidades y justificación de la app | ❌ Plantilla vacía |
| `docs/evidencia_ruta_a/03_validacion_cliente.md` | Validación del MVP, retroalimentación y plan de atención | ❌ Plantilla vacía |

**Falta:** nombre del negocio, ubicación, minutas reales, requisitos confirmados, evidencia (foto, mensaje o correo) y retroalimentación del cliente. No se pueden inventar; deben completarse antes de la entrega.

### 7.5 Guion sugerido para la demostración (5–7 min)

| Tiempo | Pantalla / acción | Quién | Mensaje clave |
|---|---|---|---|
| 0:00–0:40 | Splash + login | Leyver | Problema del mostrador y propuesta de valor |
| 0:40–1:40 | Catálogo: búsqueda y filtro | Leyver | Encontrar productos rápido; stock visible |
| 1:40–2:30 | Detalle + agregar a la venta | Zaid | Navegación con argumentos y control de inventario |
| 2:30–3:30 | Venta: cantidades, total y cobro | Zaid | Cálculo automático y confirmación |
| 3:30–4:30 | Historial y ticket | Benjamin | Persistencia en Firestore y trazabilidad del vendedor |
| 4:30–5:30 | Admin: producto, stock e imagen | Benjamin | Roles, CRUD completo y reglas de seguridad |
| 5:30–6:30 | Cierre y preguntas | Todos | Arquitectura, decisiones y pendientes declarados |

**Reparto para la defensa individual:**

- **Leyver:** autenticación y roles (`auth_provider`, `auth_repository`), rutas y documentación.
- **Zaid:** tema global, componentes reutilizables y pantallas de catálogo, detalle y venta.
- **Benjamin:** modelos, repositorios de productos/ventas, Provider y descuento de inventario.

### 7.6 Autoevaluación preliminar de la rúbrica

| Criterio | Evidencia principal | Estado |
|---|---|---|
| 1. Funcionalidad y propósito (30) | Flujo completo Splash→Auth→Catálogo→Detalle→Venta→Cobro→Historial; totales y stock reales | ✅ Demostrable |
| 2. Autenticación y persistencia (20) | Firebase Auth, sesión persistente, `users`/`admins`, Firestore y reglas | ✅ Implementado |
| 3. Interfaz, navegación y experiencia (15) | Tema, componentes, cuatro pestañas, estados vacíos, mensajes y responsive | ✅ Implementado |
| 4. Arquitectura y calidad (10) | Carpetas por responsabilidad, modelos, repositorios y providers | ✅ Implementado |
| 5. Validaciones, estados y errores (10) | Validadores, loaders, snackbars, errores de Auth y reintentos | ✅ Implementado |
| 6. Funcionalidad complementaria (5) | Historial diario, tickets, inventario y roles | ✅ Implementado |
| 7. APK, código y documentación (5) | APK generado, README, `docs/` y este documento; falta instalar el APK | ⚠️ Parcial |
| 8. Presentación y dominio (5) | Guion de demo y reparto por integrante; falta ensayar y validar en dispositivo | ⚠️ Preparar |

> Esta tabla es una autoevaluación del equipo, no una calificación oficial. La rúbrica se evalúa con el producto y la demostración en vivo.

### 7.7 Pendientes antes de entregar

**P0 — bloquean la demo o la rúbrica**

1. **Verificar el APK en un Android real:** instalarlo, iniciar sesión, cobrar una venta, consultar el historial, eliminar un producto y probar las imágenes. Guardar captura o video.
2. **Completar la evidencia de Ruta A:** nombre del negocio, al menos dos minutas con fecha y participantes, requisitos confirmados y validación del MVP.
3. **Sustituir las capturas de interfaz por capturas del dispositivo** donde se pruebe el APK, si el docente lo exige como evidencia de instalación.

**P1 — afectan criterios de la rúbrica**

4. **Inventario de productos semilla:** si un producto solo existe en el asset y nunca se editó, la regla de `products` no permite al empleado actualizar su stock en Firestore. El descuento se ve en la app, pero no persiste. Solución: que el administrador edite o importe el producto una vez, o agregar una carga inicial del catálogo.
5. **Comprobar las imágenes en el dispositivo:** los assets deben verse y una URL externa debe cargar o mostrar el respaldo de forma controlada.
6. **Alinear la versión de Flutter de CI (3.50.0) con la local (3.47.2).**

**P2 — mejoras**

7. Configurar un keystore propio y un `applicationId` distinto de `com.example.*`.
8. Agregar notificaciones si el alcance lo requiere.
9. Confirmar el nombre del cliente y cualquier dato de la ficha que aún no esté validado.

### 7.8 Conclusiones

El proyecto cumple con el propósito de un POS móvil para tlapalería: permite encontrar productos, armar una venta, calcular el total, cobrar, descontar inventario y consultar el historial. La arquitectura es comprensible y coincide con las herramientas del curso y de la base Vivero+: Material UI oficial, Provider, Firebase Auth y Firestore. La decisión de no usar Storage ni buckets está justificada por el alcance y por la alineación con la base.

La aplicación está lista para una demostración técnica. Para cerrar la entrega documental faltan evidencias que dependen de terceros o de un dispositivo: el nombre y la validación del cliente real, las minutas, la instalación del APK y las capturas tomadas en el dispositivo. Esos puntos se declaran aquí como pendientes y no se presentan como terminados.

---

## Anexo A. Comandos de reproducibilidad

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Para regenerar las capturas de interfaz usadas en este documento:

```bash
flutter test --update-goldens tool/capture_screens_test.dart
```

Las imágenes se escriben en `tool/goldens/` y se copian a `docs/capturas/final/`. La utilidad no forma parte de la suite de CI.

## Anexo B. Archivos clave

| Propósito | Archivo |
|---|---|
| Entrada y providers | `lib/main.dart` |
| Rutas | `lib/core/routes/app_routes.dart` |
| Tema | `lib/core/theme/app_theme.dart` |
| Autenticación | `lib/features/auth/auth_provider.dart`, `lib/data/repositories/auth_repository.dart` |
| Catálogo | `lib/features/catalog/catalog_screen.dart`, `product_provider.dart` |
| Detalle | `lib/features/product_detail/product_detail_screen.dart` |
| Venta y cobro | `lib/features/cart/cart_provider.dart`, `cart_screen.dart` |
| Historial | `lib/features/sales/sales_provider.dart`, `lib/features/home/home_screen.dart` |
| Productos | `lib/models/product.dart`, `lib/data/repositories/product_repository.dart` |
| Ventas | `lib/models/sale.dart`, `lib/data/repositories/sale_repository.dart` |
| Imágenes asset/URL | `lib/core/widgets/product_image_tile.dart`, `lib/features/catalog/product_form_screen.dart` |
| Usuarios y roles | `lib/models/app_user.dart` |
| Seguridad | `firestore.rules` (sin reglas de Storage) |
| Configuración Firebase | `docs/FIREBASE_SETUP.md`, `lib/firebase_options.dart` |
| Definición y alcance | `docs/DEFINICION_PROYECTO.md` |
| Evidencia Ruta A | `docs/evidencia_ruta_a/` |
| Bitácora de IA | `AI_LOG.md` |

## Anexo C. Uso de inteligencia artificial

El proyecto mantiene una bitácora en `AI_LOG.md` con fecha, integrante, consulta, tipo de uso, justificación, resultado y confirmación de que el equipo entendió el cambio. La IA se utilizó como apoyo para estructura, revisión de código, diseño y documentación; las decisiones y la validación final corresponden al equipo.

En esta etapa se usó apoyo de IA para comparar el proyecto con la base Vivero+, retirar dependencias ajenas a la base, corregir las reglas de ventas, actualizar pruebas y redactar este documento. Los cambios deben ser revisados y explicados por cada integrante durante la defensa.

---

**Fin del documento.**
