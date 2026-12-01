import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '/data/repositories/auth_repository.dart';
import '/models/app_user.dart';

/// Estado compartido de autenticación y rol (Empleado / Administrador).
class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository;
  StreamSubscription<User?>? _authSub;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  bool _initialized = false;

  AuthProvider({AuthRepository? repository, AppUser? initialUser})
    : _repository = repository ?? AuthRepository(),
      _currentUser = initialUser {
    if (Firebase.apps.isNotEmpty) {
      _authSub = _repository.cambiosDeSesion.listen((user) async {
        if (user == null) {
          _currentUser = null;
          _initialized = true;
          notifyListeners();
        } else {
          await refreshProfile();
        }
      });
    } else {
      _initialized = true;
    }
  }

  AppUser? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isInitialized => _initialized;
  bool get isAuthenticated => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  bool get isEmployee => _currentUser != null && !isAdmin;
  bool get firebaseReady => Firebase.apps.isNotEmpty;

  Future<AppUser?> resolveInitialSession() async {
    if (Firebase.apps.isEmpty) {
      _initialized = true;
      return _currentUser;
    }

    try {
      final user = await _repository.obtenerUsuarioActual();
      _currentUser = user;
    } catch (_) {
      _currentUser = null;
    }
    _initialized = true;
    notifyListeners();
    return _currentUser;
  }

  Future<void> refreshProfile() async {
    if (Firebase.apps.isEmpty) return;
    try {
      _currentUser = await _repository.obtenerUsuarioActual();
    } catch (e) {
      debugPrint('No se pudo resolver el perfil del usuario: $e');
    }
    _initialized = true;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      if (Firebase.apps.isEmpty) {
        _errorMessage = 'Firebase no está conectado en este entorno.';
        return false;
      }
      _currentUser = await _repository.iniciarSesion(email, password);
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = AuthRepository.mensajeDeError(e);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'No se pudo iniciar sesión. Intenta de nuevo.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      if (Firebase.apps.isEmpty) {
        _errorMessage = 'Firebase no está conectado en este entorno.';
        return false;
      }
      _currentUser = await _repository.registrar(
        nombre: name,
        correo: email,
        contrasena: password,
      );
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = AuthRepository.mensajeDeError(e);
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'No se pudo crear la cuenta. Intenta de nuevo.';
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    if (Firebase.apps.isNotEmpty) {
      await _repository.cerrarSesion();
    }
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Permite asignar una sesión en memoria (para pruebas o demo sin red).
  void setLocalUser(AppUser? user) {
    _currentUser = user;
    _errorMessage = null;
    _initialized = true;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
