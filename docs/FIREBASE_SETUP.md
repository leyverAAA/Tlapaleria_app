# Configuración Firebase — Tlapalería App

Proyecto conectado: `tlapaleria-app-pos`

## Servicios configurados

- Firebase Authentication con correo/contraseña.
- Cloud Firestore (base `(default)`, región multi-región `nam5`).
- Cloud Firestore Security Rules: `firestore.rules` (desplegadas el 2026-12-03).
- Aplicaciones Firebase registradas: Android, iOS, Web y Windows.
- Configuración Flutter: `lib/firebase_options.dart`.

> **Sin Cloud Storage:** la app no usa buckets. Las imágenes de producto se
> guardan como ruta de asset o URL externa en `products/{id}.rutaImagen`, igual
> que el proyecto base Vivero+.

## Habilitar autenticación por correo y contraseña

En Firebase Console abre **Authentication → Sign-in method** y activa
**Email/Password**. Este paso no puede hacerse desde Firebase CLI.

## Crear la primera cuenta administradora

El registro desde la aplicación crea únicamente empleados: un usuario no puede
asignarse privilegios de administrador. Para crear un administrador:

1. En Firebase Console abre **Authentication → Users** y agrega su correo y contraseña.
2. Copia su `UID`.
3. En **Firestore Database**, crea el documento `admins/{UID}` con al menos:

```text
email: correo-del-admin@ejemplo.com
nombre: Nombre del administrador
createdAt: fecha ISO-8601
```

Al iniciar sesión, la aplicación reconoce el documento `admins/{UID}` y habilita
la creación/edición de productos y los ajustes manuales de inventario.

## Permisos de datos

- Cualquier cuenta autenticada consulta productos y ventas.
- Empleados registran ventas propias y solo pueden disminuir `stock` al cobrar.
- Administradores crean, editan y eliminan productos y ajustan inventario.
- Un usuario no puede elevar su rol ni crear documentos en `admins` desde la app.

Despliegue de reglas e índices:

```bash
firebase deploy --only firestore:rules,firestore:indexes --project=tlapaleria-app-pos
```

> El despliegue de Firestore se completó el **2026-12-03**. No hay reglas de
> Storage porque el proyecto no usa Cloud Storage.

> La eliminación de productos semilla usa un documento con `eliminado: true`
> en `products`, por lo que requiere permisos de administrador.
