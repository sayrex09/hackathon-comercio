import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/perfil.dart';
import '../domain/sesion.dart';

/// Contrato de autenticación; la UI y los tests no dependen de Supabase.
abstract interface class AuthRepository {
  Sesion? get sesionActual;

  /// Emite la sesión cada vez que cambia el usuario o su tipo.
  Stream<Sesion?> get cambios;

  /// Devuelve la sesión persistida o crea una anónima (igual que la PWA).
  Future<Sesion> asegurarSesion();

  Future<Perfil?> miPerfil();

  /// Convierte la sesión anónima en cuenta con correo (conserva el id).
  Future<void> verificarConCorreo({
    required String correo,
    required String clave,
    String? nombre,
  });

  Future<void> iniciarSesionConCorreo({
    required String correo,
    required String clave,
  });

  Future<void> cerrarSesion();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._cliente);

  final SupabaseClient _cliente;

  static Sesion? _desde(User? u) =>
      u == null ? null : Sesion(usuarioId: u.id, anonima: u.isAnonymous);

  @override
  Sesion? get sesionActual => _cliente.auth.currentSession == null
      ? null
      : _desde(_cliente.auth.currentUser);

  @override
  Stream<Sesion?> get cambios => _cliente.auth.onAuthStateChange
      .map((e) => _desde(e.session?.user))
      .distinct();

  @override
  Future<Sesion> asegurarSesion() async {
    final actual = sesionActual;
    if (actual != null) return actual;
    final r = await _cliente.auth.signInAnonymously();
    final s = _desde(r.user);
    if (s == null) throw const AuthException('No se pudo crear la sesión');
    return s;
  }

  @override
  Future<Perfil?> miPerfil() async {
    final fila = await _cliente.rpc<dynamic>('mi_perfil').maybeSingle();
    return fila == null ? null : Perfil.fromMap(fila);
  }

  @override
  Future<void> verificarConCorreo({
    required String correo,
    required String clave,
    String? nombre,
  }) async {
    final n = nombre?.trim();
    await _cliente.auth.updateUser(
      UserAttributes(
        email: correo.trim(),
        password: clave,
        data: (n == null || n.isEmpty) ? null : {'full_name': n},
      ),
    );
  }

  @override
  Future<void> iniciarSesionConCorreo({
    required String correo,
    required String clave,
  }) => _cliente.auth.signInWithPassword(email: correo.trim(), password: clave);

  @override
  Future<void> cerrarSesion() => _cliente.auth.signOut();
}
