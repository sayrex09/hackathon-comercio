import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../data/auth_repository.dart';
import '../domain/perfil.dart';
import '../domain/sesion.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
);

final sesionProvider = AsyncNotifierProvider<SesionController, Sesion>(
  SesionController.new,
);

class SesionController extends AsyncNotifier<Sesion> {
  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<Sesion> build() async {
    final repo = ref.watch(authRepositoryProvider);
    final sub = repo.cambios.listen((s) {
      if (s != null && s != state.value) state = AsyncData(s);
    });
    ref.onDispose(sub.cancel);
    return repo.asegurarSesion();
  }

  Future<void> verificarConCorreo({
    required String correo,
    required String clave,
    String? nombre,
  }) async {
    await _repo.verificarConCorreo(
      correo: correo,
      clave: clave,
      nombre: nombre,
    );
    _publicarActual();
  }

  Future<void> iniciarSesionConCorreo({
    required String correo,
    required String clave,
  }) async {
    await _repo.iniciarSesionConCorreo(correo: correo, clave: clave);
    _publicarActual();
  }

  /// Igual que la PWA: al salir se vuelve a una sesión anónima nueva.
  Future<void> cerrarSesion() async {
    await _repo.cerrarSesion();
    ref.invalidateSelf();
    await future;
  }

  void _publicarActual() {
    final s = _repo.sesionActual;
    if (s != null && s != state.value) state = AsyncData(s);
  }
}

/// Perfil propio vía RPC; se recalcula cuando cambia la sesión.
/// Se lee de la sesión para que funcione sin red. El servidor marca como
/// verificada toda cuenta que deja de ser anónima.
final cuentaVerificadaProvider = Provider<bool>(
  (ref) => ref.watch(sesionProvider).value?.anonima == false,
);

final miPerfilProvider = FutureProvider<Perfil?>((ref) async {
  await ref.watch(sesionProvider.future);
  return ref.watch(authRepositoryProvider).miPerfil();
});
