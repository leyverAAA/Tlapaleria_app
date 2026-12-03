# Tlapalería App

[![CI](https://github.com/leyverAAA/Tlapaleria_app/actions/workflows/flutter_ci.yml/badge.svg)](https://github.com/leyverAAA/Tlapaleria_app/actions/workflows/flutter_ci.yml)

<img src="assets/images/Tlapalería App_ herramientas al alcance.png">

Aplicación móvil de punto de venta para una tlapalería o ferretería. Permite consultar productos, preparar ventas, cobrar y revisar el historial. Usa Firebase Authentication y Cloud Firestore para cuentas, catálogo, inventario y ventas.

## Funciones

- Inicio de sesión con roles de empleado y administrador.
- Catálogo con búsqueda, filtros y detalle de productos.
- Venta actual con cantidades, total y confirmación de cobro.
- Historial diario de ventas y tickets.
- Administración de productos e inventario según el rol.
- Imágenes de producto desde assets o URL. No se usa Firebase Storage.

## Tecnologías

Flutter y Dart, `material_ui` (biblioteca oficial de Material para Flutter), Provider, Firebase Authentication y Cloud Firestore. La interfaz usa las fuentes Outfit e Inter.

## Requisitos

- Flutter instalado y configurado.
- Una aplicación Firebase configurada para las plataformas que se quieran ejecutar.
- Firebase CLI solo para desplegar reglas e índices.

## Inicio rápido

Desde la raíz del proyecto:

```bash
flutter pub get
flutter run
```

Consulta [Configuración de Firebase](docs/FIREBASE_SETUP.md) para habilitar el inicio de sesión, crear la cuenta administradora y desplegar las reglas e índices de Firestore.

Para validar y generar un APK:

```bash
flutter analyze
flutter test
flutter build apk --release
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`.

## Estructura

```text
lib/
  core/       rutas, tema, utilidades y componentes compartidos
  data/       repositorios y acceso a datos
  features/   autenticación, inicio, catálogo, venta y perfil
  models/     modelos de datos
  main.dart   inicialización de la aplicación
```

## Documentación

- [Definición del proyecto](docs/DEFINICION_PROYECTO.md): problema, usuarios y alcance.
- [Bocetos y navegación](docs/BOCETOS.md): pantallas y flujo de uso.
- [Configuración de Firebase](docs/FIREBASE_SETUP.md): servicios, roles y reglas.
- [Documento final en Markdown](docs/DOCUMENTO_FINAL_TLAPALERIA.md).
- [PDF del proyecto](final.pdf).
- [Guía y capturas de la interfaz](docs/capturas/README.md).
- [Bitácora de uso de IA](AI_LOG.md).

## Estado y pendientes

La aplicación cuenta con autenticación, catálogo e historial conectados a Firestore, además de administración de productos e inventario. Queda pendiente implementar notificaciones, firmar el APK de entrega con una clave propia y verificar la instalación en un dispositivo Android. Las capturas actuales muestran la interfaz en pruebas; no sustituyen esa verificación.

## Integración continua

GitHub Actions ejecuta formato, análisis, pruebas y compilación de un APK debug en los cambios a `main`, `develop` y ramas `feature/**`, y en pull requests hacia `main` o `develop`. La configuración está en [flutter_ci.yml](.github/workflows/flutter_ci.yml).

## Equipo

- Leyver Aaron Gonzalez Mendoza
- Zaid Emanuel Hernandez Espinosa
- Benjamin Alberto Arce Hernandez
