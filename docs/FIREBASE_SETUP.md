# Configuración Firebase — Tlapalería App

Proyecto conectado: `tlapaleria-app-pos`

## Servicios configurados

- Cloud Firestore (base `(default)`, región multi-región `nam5`)
- Cloud Firestore Security Rules: `firestore.rules`
- Cloud Storage para imágenes de productos: `storage.rules`
- Aplicaciones Firebase registradas: Android, iOS, Web y Windows
- Configuración Flutter: `lib/firebase_options.dart`

## Habilitar Cloud Storage

1. En Firebase Console abre **Storage** y crea el bucket predeterminado
   (`tlapaleria-app-pos.firebasestorage.app`) si aún no existe.
2. Despliega las reglas incluidas en `storage.rules`:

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

- Cualquier cuenta autenticada consulta productos, ventas e imágenes.
- Empleados registran ventas propias y solo pueden disminuir `stock` al cobrar.
- Administradores crean, editan y eliminan productos, ajustan inventario y suben
  imágenes a `products/` en Cloud Storage.
- Un usuario no puede elevar su rol ni crear documentos en `admins` desde la app.

Despliegue de reglas e índices:

```bash
firebase deploy --only firestore:rules,firestore:indexes,storage --project=tlapaleria-app-pos
```

> La eliminación de productos semilla usa un documento con `eliminado: true`
> en `products`, por lo que requiere permisos de administrador.
