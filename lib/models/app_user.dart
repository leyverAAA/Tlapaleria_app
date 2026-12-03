/// Roles disponibles en Tlapalería App.
enum UserRole { admin, employee }

extension UserRoleX on UserRole {
  String get label => switch (this) {
    UserRole.admin => 'Administrador',
    UserRole.employee => 'Empleado',
  };

  String get storageValue => switch (this) {
    UserRole.admin => 'admin',
    UserRole.employee => 'empleado',
  };

  static UserRole fromString(String? value) {
    final normalized = value?.trim().toLowerCase() ?? '';
    if (normalized == 'admin' || normalized == 'administrador') {
      return UserRole.admin;
    }
    return UserRole.employee;
  }
}

/// Cuenta autenticada de empleado o administrador almacenada en Firebase.
class AppUser {
  final String uid;
  final String email;
  final String name;
  final UserRole role;
  final DateTime? createdAt;

  const AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
    this.createdAt,
  });

  bool get isAdmin => role == UserRole.admin;

  AppUser copyWith({
    String? uid,
    String? email,
    String? name,
    UserRole? role,
    DateTime? createdAt,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'nombre': name,
      'rol': role.storageValue,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  factory AppUser.fromMap(
    String uid,
    Map<String, dynamic> data, {
    bool forceAdmin = false,
  }) {
    final roleValue = data['rol'] ?? data['role'];
    final role = forceAdmin
        ? UserRole.admin
        : UserRoleX.fromString(roleValue as String?);
    final email = (data['email'] ?? data['correo'] ?? '') as String;
    final rawName = (data['nombre'] ?? data['name'] ?? '') as String;
    final fallbackName = email.contains('@')
        ? email.split('@').first
        : 'Usuario';

    DateTime? createdAt;
    final rawDate = data['createdAt'];
    if (rawDate is String) {
      createdAt = DateTime.tryParse(rawDate);
    }

    return AppUser(
      uid: uid,
      email: email,
      name: rawName.trim().isEmpty ? fallbackName : rawName.trim(),
      role: role,
      createdAt: createdAt,
    );
  }
}
