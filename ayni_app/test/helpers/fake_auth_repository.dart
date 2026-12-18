import 'dart:async';

import 'package:ayni_app/features/auth/data/auth_repository.dart';
import 'package:ayni_app/features/auth/domain/perfil.dart';
import 'package:ayni_app/features/auth/domain/sesion.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

/// Repositorio en memoria con las mismas reglas que Supabase local:
/// el anónimo conserva su id al verificar y pasa a verificado.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.fallarAlCrear = false, this.rol = 'vecino'});

  final bool fallarAlCrear;

  /// Simula «Confirm email» activo (como el proyecto en la nube): GoTrue
  /// guarda la contraseña pero el correo queda pendiente y el usuario sigue
  /// anónimo hasta abrir el enlace. Con false se comporta como local
  /// (`enable_confirmations = false`): queda verificado al instante.
  bool confirmarCorreo = false;

  /// Rol que "devuelve" mi_perfil (en el servidor lo decide la BD).
  String rol;
  final _ctrl = StreamController<Sesion?>.broadcast();
  final cuentas = <String, ({String clave, String id})>{};
  Sesion? _sesion;
  int _n = 0;
  int anonimasCreadas = 0;
  final _nombres = <String, String>{};

  @override
  Sesion? get sesionActual => _sesion;

  @override
  Stream<Sesion?> get cambios => _ctrl.stream;

  void _set(Sesion? s) {
    _sesion = s;
    _ctrl.add(s);
  }

  @override
  Future<Sesion> asegurarSesion() async {
    if (_sesion != null) return _sesion!;
    if (fallarAlCrear) throw const AuthException('sin red');
    anonimasCreadas++;
    _set(Sesion(usuarioId: 'anon-${++_n}', anonima: true));
    return _sesion!;
  }

  @override
  Future<Perfil?> miPerfil() async {
    final s = _sesion;
    if (s == null) return null;
    return Perfil(
      id: s.usuarioId,
      nombre: _nombres[s.usuarioId] ?? 'Vecino',
      rol: rol,
      verificado: !s.anonima,
    );
  }

  @override
  Future<void> verificarConCorreo({
    required String correo,
    required String clave,
    String? nombre,
  }) async {
    final s = _sesion!;
    if (cuentas.containsKey(correo)) {
      throw const AuthException('A user with this email already exists');
    }
    if (nombre != null && nombre.isNotEmpty) _nombres[s.usuarioId] = nombre;
    if (confirmarCorreo) return; // sigue anónima: falta abrir el enlace
    cuentas[correo] = (clave: clave, id: s.usuarioId);
    _set(Sesion(usuarioId: s.usuarioId, anonima: false));
  }

  @override
  Future<void> iniciarSesionConCorreo({
    required String correo,
    required String clave,
  }) async {
    final c = cuentas[correo];
    if (c == null || c.clave != clave) {
      throw const AuthException('Invalid login credentials');
    }
    _set(Sesion(usuarioId: c.id, anonima: false));
  }

  @override
  Future<void> cerrarSesion() async => _set(null);
}
