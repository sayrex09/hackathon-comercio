@Tags(['supabase-local'])
library;

import 'dart:io';

import 'package:ayni_app/features/auth/data/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Integración real contra Supabase LOCAL (nunca remoto):
///   flutter test --tags supabase-local --dart-define-from-file=env/local.json
/// Cada usuario creado se anota en build/prueba_local_uids.txt y
/// tool/limpiar_prueba_local.sh borra exactamente esos ids.
const _url = String.fromEnvironment('SUPABASE_URL');
const _clave = String.fromEnvironment('SUPABASE_ANON_KEY');

bool get _esLocal {
  final h = Uri.tryParse(_url)?.host ?? '';
  return h == '127.0.0.1' || h == 'localhost' || h == '10.0.2.2';
}

void _anotar(String uid) => File('build/prueba_local_uids.txt')
  ..createSync(recursive: true)
  ..writeAsStringSync('$uid\n', mode: FileMode.append);

/// Misma configuración que `Supabase.initialize` (flujo PKCE), con
/// almacenamiento en memoria en lugar de SharedPreferences.
class _MemoriaAsync extends GotrueAsyncStorage {
  final _m = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _m[key];

  @override
  Future<void> removeItem({required String key}) async => _m.remove(key);

  @override
  Future<void> setItem({required String key, required String value}) async =>
      _m[key] = value;
}

SupabaseClient _cliente() => SupabaseClient(
  _url,
  _clave,
  authOptions: AuthClientOptions(
    autoRefreshToken: false,
    pkceAsyncStorage: _MemoriaAsync(),
  ),
);

void main() {
  final saltar = !_esLocal
      ? 'Requiere SUPABASE_URL local (127.0.0.1/localhost/10.0.2.2)'
      : null;
  final sufijo = DateTime.now().millisecondsSinceEpoch;
  final correo = 'prueba-flutter-$sufijo@ayni.test';
  const clave = 'clave-prueba-123';

  test('anónimo -> mi_perfil -> verificar conserva id -> login', () async {
    final c = _cliente();
    final repo = SupabaseAuthRepository(c);

    final anon = await repo.asegurarSesion();
    _anotar(anon.usuarioId);
    expect(anon.anonima, isTrue);
    expect(
      (await repo.asegurarSesion()).usuarioId,
      anon.usuarioId,
      reason: 'segunda llamada reutiliza la sesión',
    );

    final p0 = (await repo.miPerfil())!;
    expect(p0.id, anon.usuarioId);
    expect(p0.verificado, isFalse);
    expect(p0.rol, 'vecino');

    await repo.verificarConCorreo(
      correo: correo,
      clave: clave,
      nombre: 'Prueba Flutter',
    );
    expect(repo.sesionActual!.anonima, isFalse);
    expect(repo.sesionActual!.usuarioId, anon.usuarioId);
    final p1 = (await repo.miPerfil())!;
    expect(p1.verificado, isTrue, reason: 'trigger de perfiles');

    await repo.cerrarSesion();
    expect(repo.sesionActual, isNull);

    final otro = SupabaseAuthRepository(_cliente());
    await otro.iniciarSesionConCorreo(correo: correo, clave: clave);
    expect(otro.sesionActual!.usuarioId, anon.usuarioId);
    expect((await otro.miPerfil())!.verificado, isTrue);
  }, skip: saltar);

  test('credenciales erróneas lanzan AuthException', () async {
    final repo = SupabaseAuthRepository(_cliente());
    await expectLater(
      repo.iniciarSesionConCorreo(correo: correo, clave: 'incorrecta-999'),
      throwsA(isA<AuthException>()),
    );
  }, skip: saltar);

  test('seguridad: el cliente no puede escalar a moderador ni leer '
      'teléfonos/ubicación ajenos', () async {
    final c = _cliente();
    await SupabaseAuthRepository(c).asegurarSesion();
    final uid = c.auth.currentUser!.id;
    _anotar(uid);

    await expectLater(
      c.from('perfiles').update({'rol': 'moderador'}).eq('id', uid),
      throwsA(isA<PostgrestException>()),
    );
    expect((await SupabaseAuthRepository(c).miPerfil())!.rol, 'vecino');

    await expectLater(
      c.from('perfiles').select('telefono').limit(1),
      throwsA(isA<PostgrestException>()),
    );
    await expectLater(
      c.from('perfiles').select('ubicacion').limit(1),
      throwsA(isA<PostgrestException>()),
    );
  }, skip: saltar);
}
