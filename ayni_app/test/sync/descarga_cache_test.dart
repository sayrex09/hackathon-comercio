// Descarga (servidor → SQLite): la copia offline no se pierde por una
// respuesta vacía, truncada, sin sesión, con JWT caducado o cortada a mitad.
// Se recupera sola en la siguiente sincronización con datos fiables.
import 'dart:math';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:ayni_app/core/sync/sync_engine.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/servidor_falso.dart';

void main() {
  late AyniDatabase db;
  late ServidorFalso srv;
  late DateTime ahora;
  late SyncEngine motor;

  setUp(() async {
    db = AyniDatabase(NativeDatabase.memory());
    srv = ServidorFalso();
    ahora = DateTime.utc(2026, 11, 7, 12);
    motor = SyncEngine(db: db, api: srv, reloj: () => ahora, azar: Random(1));
    await motor.iniciar();
    await motor.fijarUbicacion(const Ubicacion(-12.06, -77.04));
  });
  tearDown(() async {
    await motor.cerrar();
    await db.close();
  });

  Map<String, dynamic> recurso(String id, String nombre) => {
    'id': id,
    'nombre': nombre,
    'tipo': 'hospital',
    'telefono': '01-000-0000',
    'orden': 1,
  };

  Future<List<String>> recursosLocales() async =>
      (await db.select(db.recursosEmergencia).get()).map((r) => r.id).toList()
        ..sort();

  /// Publicación de OTRO vecino en el servidor.
  void ajena(String cid) => srv.filas[cid] = {
    'id': 'srv-$cid',
    'client_id': cid,
    'autor_id': 'u2',
    'autor_nombre': 'Rosa',
    'tipo': 'servicio',
    'categoria': 'otro',
    'titulo': 'Publicación $cid',
    'descripcion': null,
    'lat': -12.06,
    'lng': -77.04,
    'radio_m': 1000,
    'estado': 'activa',
    'urgencia': null,
    'emergencia_id': null,
    'creado_en': '2026-11-07T10:00:00Z',
    'avales': 0,
    'avalado_por_mi': false,
    'es_mia': false,
  };

  Future<List<String>> tablon() async =>
      (await db.select(db.publicaciones).get()).map((p) => p.clientId).toList()
        ..sort();

  group('recursos de emergencia (copia offline)', () {
    test(
      'una respuesta vacía no borra hospitales ni refugios guardados',
      () async {
        srv.recursos = [recurso('r1', 'Hospital'), recurso('r2', 'Refugio')];
        await motor.sincronizar();
        expect(await recursosLocales(), ['r1', 'r2']);

        srv.recursos = [];
        final r = await motor.sincronizar();
        expect(r.conectividad, Conectividad.enLinea);
        expect(await recursosLocales(), ['r1', 'r2']);
      },
    );

    test(
      'recuperación: la siguiente respuesta con datos reemplaza la copia',
      () async {
        srv.recursos = [recurso('r1', 'Hospital'), recurso('r2', 'Refugio')];
        await motor.sincronizar();
        srv.recursos = [];
        await motor.sincronizar();
        srv.recursos = [recurso('r3', 'Posta nueva')];
        await motor.sincronizar();
        expect(await recursosLocales(), ['r3']);
      },
    );

    test('pérdida de conexión durante la descarga conserva la copia', () async {
      srv.recursos = [recurso('r1', 'Hospital')];
      await motor.sincronizar();
      srv.errorRecursos = ErrorRemoto(ClaseError.red, 'socket cerrado');
      srv.recursos = [recurso('r9', 'No debería llegar')];
      await motor.sincronizar();
      expect(await recursosLocales(), ['r1']);

      srv.errorRecursos = null; // vuelve la red
      await motor.sincronizar();
      expect(await recursosLocales(), ['r9']);
    });

    test('sesión caducada (PGRST301) no toca la copia', () async {
      srv.recursos = [recurso('r1', 'Hospital')];
      await motor.sincronizar();
      srv.errorRecursos = ErrorRemoto(
        ClaseError.transitorio,
        'JWT expired',
        codigo: 'PGRST301',
      );
      await motor.sincronizar();
      expect(await recursosLocales(), ['r1']);
    });

    test('una fila inválida no deja la tabla a medias', () async {
      srv.recursos = [recurso('r1', 'Hospital')];
      await motor.sincronizar();
      srv.recursos = [
        recurso('r2', 'Refugio'),
        {'id': 'r3'}, // sin nombre ni tipo
      ];
      await motor.sincronizar();
      expect(await recursosLocales(), ['r1']);
    });
  });

  group('tablón de publicaciones (caché de la zona)', () {
    test('respuesta normal: se depuran las ajenas que ya no llegan', () async {
      ajena('a');
      ajena('b');
      await motor.sincronizar();
      srv.filas.remove('a'); // cerrada o fuera de la zona
      await motor.sincronizar();
      expect(await tablon(), ['b']);
    });

    test('respuesta vacía con sesión: se conserva durante un tiempo y se '
        'depura si la zona sigue vacía', () async {
      ajena('a');
      ajena('b');
      await motor.sincronizar();

      srv.filas.clear();
      ahora = ahora.add(const Duration(hours: 1));
      await motor.sincronizar();
      expect(await tablon(), ['a', 'b'], reason: 'un [] puntual no vacía');

      ahora = ahora.add(const Duration(hours: 25));
      await motor.sincronizar();
      expect(await tablon(), isEmpty, reason: 'vacía de verdad: se depura');
    });

    test(
      'sin sesión (caducada o cerrada) no se depura; al recuperarla, sí',
      () async {
        ajena('a');
        ajena('b');
        await motor.sincronizar();

        srv.usuario = null;
        srv.filas.remove('a');
        await motor.sincronizar();
        expect(await tablon(), ['a', 'b']);

        srv.usuario = 'u1';
        await motor.sincronizar();
        expect(await tablon(), ['b']);
      },
    );

    test(
      'RLS sin sesión devuelve [] con HTTP 200: el tablón no se vacía',
      () async {
        ajena('a');
        ajena('b');
        await motor.sincronizar();

        srv
          ..usuario = null
          ..zonaVaciaSinSesion = true;
        ahora = ahora.add(const Duration(days: 3));
        await motor.sincronizar();
        expect(await tablon(), ['a', 'b']);
      },
    );

    test('JWT caducado (PGRST301) en la descarga: caché intacta y se '
        'recupera al refrescarse', () async {
      ajena('a');
      ajena('b');
      await motor.sincronizar();

      srv.filas.remove('a');
      srv.errorPublicaciones = ErrorRemoto(
        ClaseError.transitorio,
        'JWT expired',
        codigo: 'PGRST301',
      );
      final r = await motor.sincronizar();
      expect(r.conectividad, Conectividad.enLinea);
      expect(await tablon(), ['a', 'b']);

      srv.errorPublicaciones = null;
      await motor.sincronizar();
      expect(await tablon(), ['b']);
    });

    test(
      'pérdida de red a mitad de la descarga: se conserva y se recupera',
      () async {
        ajena('a');
        await motor.sincronizar();
        ajena('b');
        srv.errorPublicaciones = ErrorRemoto(ClaseError.red, 'socket cerrado');
        await motor.sincronizar();
        expect(await tablon(), ['a']);

        srv.errorPublicaciones = null;
        await motor.sincronizar();
        expect(await tablon(), ['a', 'b']);
      },
    );

    test('respuesta truncada en el límite no se usa para depurar', () async {
      ajena('viejo');
      await motor.sincronizar();
      srv.filas.remove('viejo');
      for (var i = 0; i < limitePublicacionesCercanas; i++) {
        ajena('n${i.toString().padLeft(3, '0')}');
      }
      await motor.sincronizar();
      final t = await tablon();
      expect(t.length, limitePublicacionesCercanas + 1);
      expect(t, contains('viejo'));
    });

    test(
      'lo propio ya enviado nunca se depura aunque la zona quede vacía',
      () async {
        final cid = await ColaOffline(db, reloj: () => ahora).crearPublicacion(
          autorId: 'u1',
          tipo: 'servicio',
          titulo: 'Gasfitero a domicilio',
          lat: -12.06,
          lng: -77.04,
        );
        // Se envía y el servidor la devuelve como mía.
        await motor.sincronizar();
        expect(await tablon(), [cid]);
        srv.filas.clear();
        ahora = ahora.add(const Duration(days: 3));
        await motor.sincronizar();
        expect(await tablon(), [cid], reason: 'es mía: no se depura');
      },
    );
  });
}
