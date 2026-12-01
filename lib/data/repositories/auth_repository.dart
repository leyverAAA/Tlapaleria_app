import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '/models/app_user.dart';

/// Repositorio de autenticación y cuentas basado en el proyecto de referencia
/// (FirebaseAuth + colecciones `admins` y `users` en Cloud Firestore).
class AuthRepository {
  bool get _firebaseDisponible => Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth => _firebaseDisponible ? FirebaseAuth.instance : null;
  FirebaseFirestore? get _firestore =>
      _firebaseDisponible ? FirebaseFirestore.instance : null;

  User? get usuarioActual => _auth?.currentUser;

  Stream<User?> get cambiosDeSesion =>
      _auth?.authStateChanges() ?? const Stream.empty();

  Future<AppUser?> obtenerUsuarioActual() async {
    final user = usuarioActual;
    if (user == null) return null;
    return _resolverPerfil(user);
  }

  Future<AppUser> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    final auth = _auth;
    final firestore = _firestore;
    if (auth == null || firestore == null) {
      throw StateError('Firebase no está inicializado.');
    }

    final credential = await auth.createUserWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
    final user = credential.user!;
    final cleanName = nombre.trim().isEmpty
        ? correo.trim().split('@').first
        : nombre.trim();
    await user.updateDisplayName(cleanName);

    final appUser = AppUser(
      uid: user.uid,
      email: user.email ?? correo.trim(),
      name: cleanName,
      role: UserRole.employee,
      createdAt: DateTime.now(),
    );

    await firestore.collection('users').doc(user.uid).set(appUser.toMap());

    return appUser;
  }

  Future<AppUser> iniciarSesion(String correo, String contrasena) async {
    final auth = _auth;
    if (auth == null) {
      throw StateError('Firebase no está inicializado.');
    }

    final credential = await auth.signInWithEmailAndPassword(
      email: correo.trim(),
      password: contrasena,
    );
    return _resolverPerfil(credential.user!);
  }

  Future<void> cerrarSesion() async {
    await _auth?.signOut();
  }

  /// Verifica si la cuenta actual pertenece a un administrador, siguiendo la
  /// lógica del proyecto de referencia (`admins/{uid}` o `users/{uid}.rol`).
  Future<bool> esAdmin() async {
    final user = usuarioActual;
    final firestore = _firestore;
    if (user == null || firestore == null) return false;

    final adminDoc = await firestore.collection('admins').doc(user.uid).get();
    if (adminDoc.exists) return true;

    final userDoc = await firestore.collection('users').doc(user.uid).get();
    if (!userDoc.exists) return false;
    final data = userDoc.data();
    return UserRoleX.fromString(data?['rol'] as String?) == UserRole.admin;
  }

  Future<AppUser> _resolverPerfil(User user) async {
    final firestore = _firestore;
    if (firestore == null) {
      return AppUser(
        uid: user.uid,
        email: user.email ?? '',
        name: user.displayName ?? 'Usuario',
        role: UserRole.employee,
      );
    }

    final adminDoc = await firestore.collection('admins').doc(user.uid).get();
    final userDoc = await firestore.collection('users').doc(user.uid).get();

    if (userDoc.exists && userDoc.data() != null) {
      return AppUser.fromMap(
        user.uid,
        userDoc.data()!,
        forceAdmin: adminDoc.exists,
      );
    }

    final appUser = AppUser(
      uid: user.uid,
      email: user.email ?? '',
      name: (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : (user.email?.split('@').first ?? 'Usuario'),
      role: adminDoc.exists ? UserRole.admin : UserRole.employee,
      createdAt: DateTime.now(),
    );

    try {
      await firestore.collection('users').doc(user.uid).set(appUser.toMap());
    } catch (_) {
      // Si aún no hay permisos de escritura, devolvemos el perfil resuelto.
    }

    return appUser;
  }

  static String mensajeDeError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Este correo ya tiene una cuenta.';
      case 'invalid-email':
        return 'El correo que ingresaste no es válido.';
      case 'weak-password':
        return 'La contraseña debe tener al menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Correo o contraseña incorrectos.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
      case 'operation-not-allowed':
        return 'Habilita Correo/Contraseña en Firebase Authentication.';
      case 'network-request-failed':
        return 'Sin conexión. Intenta más tarde.';
      default:
        return 'Ocurrió un error al autenticar (${e.code}).';
    }
  }
}
