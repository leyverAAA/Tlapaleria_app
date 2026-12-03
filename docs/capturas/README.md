# Capturas de la aplicación

Las imágenes de esta carpeta muestran pantallas de la aplicación con datos de demostración. Se generaron desde widgets reales en pruebas; no verifican la instalación ni el funcionamiento del APK en un dispositivo.

Para regenerar las capturas de prueba desde la raíz del proyecto:

```bash
flutter test --update-goldens tool/capture_screens_test.dart
```

## Archivos

| Pantalla | Archivo |
|---|---|---|
| Splash | `01_splash.png` |
| Inicio de sesión | `02_login.png` |
| Inicio / POS | `03_inicio_pos.png` |
| Catálogo | `04_catalogo.png` |
| Detalle de producto | `05_detalle.png` |
| Venta actual | `06_venta_actual.png` |
| Confirmación de cobro | `07_confirmar_cobro.png` |
| Formulario de producto | `08_admin_producto.png` |
| Perfil | `09_perfil.png` |

## Capturas en dispositivo

Antes de entregar, instala el APK en un dispositivo Android y toma capturas del flujo principal, incluida la búsqueda, el cobro, el historial y la administración. Guarda las imágenes aquí con nombres claros. Evita mostrar notificaciones o datos personales y vuelve a tomar las capturas si cambia la interfaz.
