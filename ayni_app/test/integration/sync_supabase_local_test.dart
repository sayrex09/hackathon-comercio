@Tags(['supabase-local'])
library;

import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/core/sync/api_supabase.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:ayni_app/core/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// SyncEngine + ApiSupabase contra Supabase LOCAL (nunca remoto):
///   flutter test --tags supabase-local --dart-define-from-file=env/local.json
/// Los usuarios creados se anotan en build/prueba_local_uids.txt;
/// tool/limpiar_prueba_local.sh los borra (y en cascada sus publicaciones).
const _url = String.fromEnvironment('SUPABASE_URL');
const _clave = String.fromEnvironment('SUPABASE_ANON_KEY');
const _contenedor = 'supabase_db_hackathon-comercio';

bool get _esLocal {
  final h = Uri.tryParse(_url)?.host ?? '';
  return h == '127.0.0.1' || h == 'localhost';
}

void _anotar(String uid) => File('build/prueba_local_uids.txt')
  ..createSync(recursive: true)
  ..writeAsStringSync('$uid\n', mode: FileMode.append);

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

/// Consulta de solo lectura directa a la base local, para contar filas
/// reales sin depender de RLS ni de la API.
Future<String> _psql(String sql) async {
  final r = await Process.run('docker', [
    'exec',
    _contenedor,
    'psql',
    '-U',
    'postgres',
    '-At',
    '-c',
    sql,
  ]);
  if (r.exitCode != 0) throw StateError('psql: ${r.stderr}');
  return (r.stdout as String).trim();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final saltar = !_esLocal ? 'Requiere SUPABASE_URL local' : null;

  late SupabaseClient c;
  late String uid;
  late AyniDatabase db;
  late ApiSupabase api;
  late SyncEngine motor;
  late ColaOffline cola;

  setUpAll(() async {
    if (saltar != null) return;
    c = SupabaseClient(
      _url,
      _clave,
      authOptions: AuthClientOptions(
        autoRefreshToken: false,
        pkceAsyncStorage: _MemoriaAsync(),
      ),
    );
    uid = (await c.auth.signInAnonymously()).user!.id;
    _anotar(uid);
    db = AyniDatabase(NativeDatabase.memory());
    api = ApiSupabase(cliente: c, url: _url, clavePublicable: _clave);
    motor = SyncEngine(db: db, api: api);
    cola = ColaOffline(db);
    await motor.iniciar();
    await motor.fijarUbicacion(const Ubicacion(-12.0464, -77.0428));
  });

  tearDownAll(() async {
    if (saltar != null) return;
    await motor.cerrar();
    await db.close();
  });

  test('ping real: Supabase local responde; un puerto cerrado no', () async {
    expect(await api.disponible(), isTrue);
    final caido = ApiSupabase(
      cliente: c,
      url: 'http://127.0.0.1:9',
      clavePublicable: _clave,
      tiempoPing: const Duration(seconds: 2),
    );
    expect(await caido.disponible(), isFalse);
  }, skip: saltar);

  test('cola offline -> reconexión -> sin duplicados en Postgres', () async {
    motor.notificarRedDelSistema(hayRed: false);
    final a = await cola.crearPublicacion(
      autorId: uid,
      tipo: 'servicio',
      titulo: 'Prueba sync Flutter A',
      lat: -12.0464,
      lng: -77.0428,
    );
    final sos = await cola.crearSos(
      autorId: uid,
      categoria: 'herido',
      lat: -12.0464,
      lng: -77.0428,
    );
    expect((await motor.sincronizar()).conectividad, Conectividad.sinRed);
    expect(
      await _psql("select count(*) from publicaciones where autor_id = '$uid'"),
      '0',
    );

    motor.notificarRedDelSistema(hayRed: true);
    final r = await motor.sincronizar();
    expect(r.conectividad, Conectividad.enLinea);
    // notificarRedDelSistema ya lanzó una sync; esta pudo compartirla.
    await motor.sincronizar();
    await motor.sincronizar(forzar: true);

    expect(
      await _psql("select count(*) from publicaciones where autor_id = '$uid'"),
      '2',
    );
    expect(await db.select(db.outbox).get(), isEmpty);

    // Reenvío explícito con el mismo client_id (simula respuesta perdida).
    final params = {
      'p_client_id': a,
      'p_tipo': 'servicio',
      'p_titulo': 'Prueba sync Flutter A',
      'p_lat': -12.0464,
      'p_lng': -77.0428,
    };
    final f1 = await api.publicar(params);
    final f2 = await api.publicar(params);
    expect(f1['id'], f2['id']);
    expect(
      await _psql("select count(*) from publicaciones where client_id = '$a'"),
      '1',
    );

    final locales = await db.select(db.publicaciones).get();
    final propias = locales.where((p) => p.clientId == a || p.clientId == sos);
    expect(propias, hasLength(2));
    expect(propias.every((p) => !p.pendiente), isTrue);
    final rep = await db.select(db.reportesSos).getSingle();
    expect(rep.estado, 'enviado');
    expect(
      await _psql("select tipo from publicaciones where client_id = '$sos'"),
      'emergencia_reporte',
    );
  }, skip: saltar);

  test(
    'respuesta: id del cliente; el reintento da 23505 = ya aplicada',
    () async {
      final pubId = await _psql(
        "select id from publicaciones where autor_id = '$uid' "
        "and tipo = 'servicio' limit 1",
      );
      final op = await cola.responder(
        autorId: uid,
        publicacionId: pubId,
        tipo: 'comentario',
        texto: 'Respuesta de prueba',
      );
      await motor.sincronizar(forzar: true);
      expect(await db.select(db.accionesPendientes).get(), isEmpty);
      expect(
        await _psql("select count(*) from respuestas where id = '$op'"),
        '1',
      );

      await expectLater(
        api.responder(id: op, publicacionId: pubId, tipo: 'comentario'),
        throwsA(
          isA<ErrorRemoto>().having(
            (e) => e.clase,
            'clase',
            ClaseError.yaAplicada,
          ),
        ),
      );
      expect(
        await _psql("select count(*) from respuestas where id = '$op'"),
        '1',
      );
    },
    skip: saltar,
  );

  test(
    'regla del servidor (AY001 sin verificar): fallida, sin reintentos',
    () async {
      final ajena = await _psql(
        "select id from publicaciones where autor_id <> '$uid' limit 1",
      );
      expect(ajena, isNotEmpty, reason: 'requiere datos semilla en local');
      await cola.avalar(
        autorId: uid,
        publicacionId: ajena,
        lat: -12.0464,
        lng: -77.0428,
      );
      final r = await motor.sincronizar(forzar: true);
      expect(r.fallidas, 1);
      final a = await db.select(db.accionesPendientes).getSingle();
      expect(a.estado, 'fallida');
      expect(a.ultimoError, contains('Verifica'));
      expect(
        await _psql("select count(*) from avales where usuario_id = '$uid'"),
        '0',
      );
    },
    skip: saltar,
  );

  test('cambio de estado propio llega al servidor', () async {
    final pubId = await _psql(
      "select id from publicaciones where autor_id = '$uid' "
      "and tipo = 'servicio' limit 1",
    );
    await cola.cambiarEstado(
      autorId: uid,
      publicacionId: pubId,
      estado: 'cerrada',
    );
    await motor.sincronizar(forzar: true);
    expect(
      await _psql("select estado from publicaciones where id = '$pubId'"),
      'cerrada',
    );
  }, skip: saltar);
}
