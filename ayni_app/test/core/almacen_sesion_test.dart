import 'package:ayni_app/core/db/cifrado.dart';
import 'package:ayni_app/core/supabase/almacen_sesion.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/almacen_claves_memoria.dart';

/// Almacén que falla a voluntad (simula un Keystore inutilizable).
class AlmacenRoto extends AlmacenClavesMemoria {
  bool fallaLeer = false;
  bool fallaEscribir = false;
  bool corrompe = false;

  @override
  Future<String?> leer(String nombre) async {
    if (fallaLeer) throw ErrorBaseCifrada('ilegible');
    return super.leer(nombre);
  }

  @override
  Future<void> escribir(String nombre, String valor) async {
    if (fallaEscribir) throw ErrorBaseCifrada('no escribe');
    return super.escribir(nombre, corrompe ? '$valor-x' : valor);
  }
}

const k = 'sb-10-auth-token';
const sesion = '{"access_token":"A","refresh_token":"R"}';

void main() {
  test('la clave coincide con la que usa supabase_flutter por defecto', () {
    expect(claveSesionSupabase('http://10.0.2.2:54321'), 'sb-10-auth-token');
    expect(
      claveSesionSupabase('https://abcd.supabase.co'),
      'sb-abcd-auth-token',
    );
  });

  group('migración desde SharedPreferences en claro', () {
    test(
      'copia, comprueba y borra la copia en claro; conserva la sesión',
      () async {
        final seguro = AlmacenClavesMemoria();
        final anterior = AlmacenClavesMemoria()..valores[k] = sesion;
        final s = AlmacenSesionSegura(
          clave: k,
          seguro: seguro,
          anterior: anterior,
        );
        await s.initialize();
        expect(s.migracion, MigracionSesion.migrada);
        expect(seguro.valores[k], sesion);
        expect(anterior.valores, isEmpty);
        expect(await s.hasAccessToken(), isTrue);
        expect(await s.accessToken(), sesion);
      },
    );

    test('sin sesión anterior no escribe nada', () async {
      final seguro = AlmacenClavesMemoria();
      final s = AlmacenSesionSegura(
        clave: k,
        seguro: seguro,
        anterior: AlmacenClavesMemoria(),
      );
      await s.initialize();
      expect(s.migracion, MigracionSesion.sinSesionAnterior);
      expect(seguro.valores, isEmpty);
      expect(await s.hasAccessToken(), isFalse);
    });

    test('si el almacén seguro ya tiene sesión, esa gana y se borra la '
        'copia en claro', () async {
      final seguro = AlmacenClavesMemoria()..valores[k] = 'nueva';
      final anterior = AlmacenClavesMemoria()..valores[k] = 'vieja';
      final s = AlmacenSesionSegura(
        clave: k,
        seguro: seguro,
        anterior: anterior,
      );
      await s.initialize();
      expect(s.migracion, MigracionSesion.copiaAnteriorEliminada);
      expect(await s.accessToken(), 'nueva');
      expect(anterior.valores, isEmpty);
    });

    test('si el almacén seguro no escribe, NO borra la sesión anterior y '
        'la sigue usando sin reescribirla en claro', () async {
      final seguro = AlmacenRoto()..fallaEscribir = true;
      final anterior = AlmacenClavesMemoria()..valores[k] = sesion;
      final s = AlmacenSesionSegura(
        clave: k,
        seguro: seguro,
        anterior: anterior,
      );
      await s.initialize();
      expect(s.migracion, MigracionSesion.fallida);
      expect(anterior.valores[k], sesion);
      expect(await s.accessToken(), sesion);
    });

    test('si la relectura no coincide, no borra la copia anterior', () async {
      final seguro = AlmacenRoto()..corrompe = true;
      final anterior = AlmacenClavesMemoria()..valores[k] = sesion;
      final s = AlmacenSesionSegura(
        clave: k,
        seguro: seguro,
        anterior: anterior,
      );
      await s.initialize();
      expect(s.migracion, MigracionSesion.fallida);
      expect(anterior.valores[k], sesion);
    });

    test(
      'tras una migración correcta no vuelve a leer la copia en claro',
      () async {
        final seguro = AlmacenClavesMemoria();
        final anterior = AlmacenClavesMemoria()..valores[k] = sesion;
        final s = AlmacenSesionSegura(
          clave: k,
          seguro: seguro,
          anterior: anterior,
        );
        await s.initialize();
        await s.removePersistedSession();
        anterior.valores[k] = 'reaparecida';
        expect(await s.accessToken(), isNull);
      },
    );
  });

  group('persistencia', () {
    test(
      'persistir escribe solo en el almacén seguro y limpia el anterior',
      () async {
        final seguro = AlmacenClavesMemoria();
        final anterior = AlmacenClavesMemoria()..valores[k] = 'vieja';
        final s = AlmacenSesionSegura(
          clave: k,
          seguro: seguro,
          anterior: anterior,
        );
        await s.persistSession(sesion);
        expect(seguro.valores[k], sesion);
        expect(anterior.valores, isEmpty);
      },
    );

    test('si el almacén seguro falla al persistir, el error sube y no se '
        'escribe en claro', () async {
      final seguro = AlmacenRoto()..fallaEscribir = true;
      final anterior = AlmacenClavesMemoria();
      final s = AlmacenSesionSegura(
        clave: k,
        seguro: seguro,
        anterior: anterior,
      );
      await expectLater(s.persistSession(sesion), throwsA(anything));
      expect(anterior.valores, isEmpty);
    });

    test('cerrar sesión borra ambas copias', () async {
      final seguro = AlmacenClavesMemoria()..valores[k] = sesion;
      final anterior = AlmacenClavesMemoria()..valores[k] = sesion;
      final s = AlmacenSesionSegura(
        clave: k,
        seguro: seguro,
        anterior: anterior,
      );
      await s.removePersistedSession();
      expect(seguro.valores, isEmpty);
      expect(anterior.valores, isEmpty);
      expect(await s.hasAccessToken(), isFalse);
    });

    test('una sesión ilegible se trata como ausente y no se borra', () async {
      final seguro = AlmacenRoto()
        ..valores[k] = sesion
        ..fallaLeer = true;
      final s = AlmacenSesionSegura(clave: k, seguro: seguro);
      await s.initialize();
      expect(await s.hasAccessToken(), isFalse);
      expect(seguro.valores[k], sesion);
    });
  });

  test('PKCE usa el almacén seguro con prefijo propio', () async {
    final seguro = AlmacenClavesMemoria();
    final p = AlmacenPkceSeguro(seguro);
    await p.setItem(key: 'v', value: 'x');
    expect(seguro.valores, {'pkce.v': 'x'});
    expect(await p.getItem(key: 'v'), 'x');
    await p.removeItem(key: 'v');
    expect(seguro.valores, isEmpty);
  });
}
