@Tags(['supabase-local'])
library;

import 'dart:io';
import 'dart:math' as math;

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/core/sync/api_supabase.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:ayni_app/core/sync/sync_engine.dart';
import 'package:ayni_app/features/community/data/api_comunidad.dart';
import 'package:ayni_app/features/community/data/comunidad_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Paso 6 contra Supabase LOCAL (nunca remoto): SOS offline → servidor,
/// privacidad de ubicación/contacto, moderación con 42501 y edición de
/// perfil. Usa las RPC y RLS existentes; no cambia el esquema.
///   flutter test --tags supabase-local --dart-define-from-file=env/local.json
/// Usuarios → build/prueba_local_uids.txt; emergencias creadas →
/// build/prueba_local_emergencias.txt (ambos los borra
/// tool/limpiar_prueba_local.sh).
const _url = String.fromEnvironment('SUPABASE_URL');
const _clave = String.fromEnvironment('SUPABASE_ANON_KEY');
const _contenedor = 'supabase_db_hackathon-comercio';
const _exacta = Ubicacion(-12.0464, -77.0428);
const _cercaB = Ubicacion(-12.0470, -77.0431);

bool get _esLocal {
  final h = Uri.tryParse(_url)?.host ?? '';
  return h == '127.0.0.1' || h == 'localhost';
}

void _anotar(String archivo, String id) => File('build/$archivo')
  ..createSync(recursive: true)
  ..writeAsStringSync('$id\n', mode: FileMode.append);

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

double _metros(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371000.0;
  double rad(double g) => g * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

SupabaseClient _cliente() => SupabaseClient(
  _url,
  _clave,
  authOptions: AuthClientOptions(
    autoRefreshToken: false,
    pkceAsyncStorage: _MemoriaAsync(),
  ),
);

/// Un vecino: sesión anónima real + base local + motor de sync propios.
class _Vecino {
  _Vecino._(this.c, this.uid, this.db, this.motor, this.api);
  final SupabaseClient c;
  final String uid;
  final AyniDatabase db;
  final SyncEngine motor;
  final ApiComunidadSupabase api;
  late final cola = ColaOffline(db);

  static Future<_Vecino> crear(Ubicacion donde) async {
    final c = _cliente();
    final uid = (await c.auth.signInAnonymously()).user!.id;
    _anotar('prueba_local_uids.txt', uid);
    final db = AyniDatabase(NativeDatabase.memory());
    final motor = SyncEngine(
      db: db,
      api: ApiSupabase(cliente: c, url: _url, clavePublicable: _clave),
    );
    await motor.iniciar();
    await motor.fijarUbicacion(donde);
    return _Vecino._(c, uid, db, motor, ApiComunidadSupabase(c));
  }

  Future<String> rol() async {
    final r = await c.rpc<dynamic>('mi_perfil') as List;
    return (r.single as Map)['rol'] as String;
  }

  Future<void> cerrar() async {
    await motor.cerrar();
    await db.close();
  }
}

Matcher _codigo(String c) =>
    isA<ErrorRemoto>().having((e) => e.codigo, 'codigo', c);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final saltar = !_esLocal ? 'Requiere SUPABASE_URL local' : null;

  late _Vecino a; // autor del SOS
  late _Vecino b; // vecino que ayuda
  late _Vecino m; // moderador
  late String sosCliente;
  late String sosServidor;

  setUpAll(() async {
    if (saltar != null) return;
    a = await _Vecino.crear(_exacta);
    b = await _Vecino.crear(_cercaB);
    m = await _Vecino.crear(_exacta);
  });

  tearDownAll(() async {
    if (saltar != null) return;
    await a.cerrar();
    await b.cerrar();
    await m.cerrar();
  });

  group('SOS', () {
    test('sin red queda solo en el teléfono: ni «enviado» ni fila remota; '
        'al reconectar llega una sola vez', () async {
      a.motor.notificarRedDelSistema(hayRed: false);
      sosCliente = await a.cola.crearSos(
        autorId: a.uid,
        categoria: 'herido',
        descripcion: 'Prueba paso 6',
        lat: _exacta.lat,
        lng: _exacta.lng,
      );
      expect((await a.motor.sincronizar()).conectividad, Conectividad.sinRed);
      final local = await a.db.select(a.db.reportesSos).getSingle();
      expect(local.estado, isNot('enviado'));
      expect(local.publicacionId, isNull);
      expect(
        await _psql(
          "select count(*) from publicaciones where client_id = '$sosCliente'",
        ),
        '0',
      );

      a.motor.notificarRedDelSistema(hayRed: true);
      await a.motor.sincronizar();
      await a.motor.sincronizar();
      await a.motor.sincronizar(forzar: true);
      expect(
        await _psql(
          "select count(*) from publicaciones where client_id = '$sosCliente'",
        ),
        '1',
      );
      sosServidor = await _psql(
        "select id from publicaciones where client_id = '$sosCliente'",
      );
      expect(
        await _psql("select tipo from publicaciones where id = '$sosServidor'"),
        'emergencia_reporte',
      );
      final enviado = await a.db.select(a.db.reportesSos).getSingle();
      expect(enviado.estado, 'enviado');
      expect(enviado.publicacionId, sosServidor);
      expect(await a.db.select(a.db.outbox).get(), isEmpty);
    }, skip: saltar);

    test('otro vecino ve ubicación aproximada (50–150 m) y no lee la '
        'columna exacta por REST', () async {
      final d = await b.api.detalle(
        id: sosServidor,
        lat: _cercaB.lat,
        lng: _cercaB.lng,
      );
      expect(d, isNotNull);
      final desvio = _metros(
        (d!['lat'] as num).toDouble(),
        (d['lng'] as num).toDouble(),
        _exacta.lat,
        _exacta.lng,
      );
      expect(desvio, inInclusiveRange(45, 155));
      await expectLater(
        b.c.from('publicaciones').select('ubicacion').eq('id', sosServidor),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
    }, skip: saltar);

    test('ofrecer ayuda autoriza la ubicación exacta; «voy en camino» pasa '
        'el SOS a en_atencion y el autor lo ve al refrescar', () async {
      // BUG-01 (migración 20261108050000): una cuenta SIN verificar no puede
      // ofrecer ayuda. El servidor lo rechaza (AY020), la operación queda
      // como fallida y la ubicación sigue aproximada.
      await _psql(
        "update perfiles set verificado = false where id = '${b.uid}'",
      );
      await b.cola.responder(
        autorId: b.uid,
        publicacionId: sosServidor,
        tipo: 'ofrezco_ayuda',
      );
      final rechazo = await b.motor.sincronizar(forzar: true);
      expect(rechazo.fallidas, 1, reason: 'AY020 es un rechazo definitivo');
      expect(
        await _psql(
          "select count(*) from respuestas where publicacion_id = '$sosServidor'",
        ),
        '0',
      );
      final sinVerificar = await b.api.detalle(
        id: sosServidor,
        lat: _cercaB.lat,
        lng: _cercaB.lng,
      );
      expect(
        _metros(
          (sinVerificar!['lat'] as num).toDouble(),
          (sinVerificar['lng'] as num).toDouble(),
          _exacta.lat,
          _exacta.lng,
        ),
        inInclusiveRange(45, 155),
        reason: 'sin verificar, la ubicación sigue aproximada',
      );

      // Ya verificada: ofrecer ayuda sí autoriza la ubicación exacta.
      await _psql(
        "update perfiles set verificado = true where id = '${b.uid}'",
      );
      await b.cola.responder(
        autorId: b.uid,
        publicacionId: sosServidor,
        tipo: 'ofrezco_ayuda',
      );
      await b.motor.sincronizar(forzar: true);
      final d = await b.api.detalle(
        id: sosServidor,
        lat: _cercaB.lat,
        lng: _cercaB.lng,
      );
      final desvio = _metros(
        (d!['lat'] as num).toDouble(),
        (d['lng'] as num).toDouble(),
        _exacta.lat,
        _exacta.lng,
      );
      expect(desvio, lessThan(1));

      await b.cola.responder(
        autorId: b.uid,
        publicacionId: sosServidor,
        tipo: 'voy_en_camino',
      );
      await b.motor.sincronizar(forzar: true);
      await b.motor.sincronizar(forzar: true);
      expect(
        await _psql(
          "select count(*) from respuestas where publicacion_id = '$sosServidor'",
        ),
        '2',
        reason: 'sin respuestas duplicadas',
      );
      expect(
        await _psql(
          "select estado from publicaciones where id = '$sosServidor'",
        ),
        'en_atencion',
      );

      final repoA = ComunidadRepositorio(a.db, a.api);
      expect(await repoA.refrescarPropias(_exacta), greaterThanOrEqualTo(1));
      final local = await repoA.vigilarPublicacion(sosServidor).first;
      expect(local?.estado, 'en_atencion');
    }, skip: saltar);

    test('contacto de un pedido: oculto hasta ofrecer ayuda', () async {
      final cid = await a.cola.crearPublicacion(
        autorId: a.uid,
        tipo: 'favor_pide',
        titulo: 'Prueba paso 6: necesito agua',
        lat: _exacta.lat,
        lng: _exacta.lng,
        contacto: '999111222',
      );
      await a.motor.sincronizar(forzar: true);
      final id = await _psql(
        "select id from publicaciones where client_id = '$cid'",
      );
      var d = await b.api.detalle(id: id, lat: _cercaB.lat, lng: _cercaB.lng);
      expect(d!['contacto'], isNull);
      // Ofrecer ayuda exige cuenta verificada (AY020, BUG-01).
      await _psql(
        "update perfiles set verificado = true where id = '${b.uid}'",
      );
      await b.cola.responder(
        autorId: b.uid,
        publicacionId: id,
        tipo: 'ofrezco_ayuda',
      );
      await b.motor.sincronizar(forzar: true);
      d = await b.api.detalle(id: id, lat: _cercaB.lat, lng: _cercaB.lng);
      expect(d!['contacto'], '999111222');
    }, skip: saltar);
  });

  group('moderación', () {
    test('un vecino recibe 42501 al declarar y no puede ascenderse', () async {
      expect(await a.rol(), 'vecino');
      final antes = await _psql('select count(*) from emergencias');
      await expectLater(
        a.api.declararEmergencia(
          titulo: 'Prueba paso 6 (no debe crearse)',
          tipo: 'sismo',
          lat: _exacta.lat,
          lng: _exacta.lng,
          radioM: 2000,
        ),
        throwsA(_codigo('42501')),
      );
      expect(await _psql('select count(*) from emergencias'), antes);

      await expectLater(
        a.c.from('perfiles').update({'rol': 'moderador'}).eq('id', a.uid),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
      expect(await a.rol(), 'vecino');
    }, skip: saltar);

    test('el moderador declara y cierra; el vecino no puede cerrar', () async {
      // El rol lo asigna un administrador en la base (aquí: psql local).
      await _psql(
        "update perfiles set rol = 'moderador' where id = '${m.uid}'",
      );
      expect(await m.rol(), 'moderador');

      final id = await m.api.declararEmergencia(
        titulo: 'Prueba paso 6: simulacro',
        tipo: 'sismo',
        lat: _exacta.lat,
        lng: _exacta.lng,
        radioM: 2000,
      );
      _anotar('prueba_local_emergencias.txt', id);
      expect(
        (await m.api.emergencias()).firstWhere((e) => e.id == id).activa,
        isTrue,
      );

      await expectLater(a.api.cerrarEmergencia(id), throwsA(_codigo('42501')));
      expect(
        await _psql("select activa from emergencias where id = '$id'"),
        't',
      );

      await m.api.cerrarEmergencia(id);
      expect(
        await _psql("select activa from emergencias where id = '$id'"),
        'f',
      );
    }, skip: saltar);
  });

  group('perfil', () {
    test('editar nombre y teléfono; el teléfono no es legible por otros ni '
        'por anon', () async {
      await a.api.actualizarPerfil(
        nombre: 'Prueba Paso6',
        telefono: '987654321',
      );
      final r = await a.c.rpc<dynamic>('mi_perfil') as List;
      final yo = r.single as Map;
      expect(yo['nombre'], 'Prueba Paso6');
      expect(yo['telefono'], '987654321');

      final publico = await b.c
          .from('perfiles')
          .select('nombre')
          .eq('id', a.uid)
          .single();
      expect(publico['nombre'], 'Prueba Paso6');
      await expectLater(
        b.c.from('perfiles').select('telefono').eq('id', a.uid),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
      final anonimo = _cliente();
      await expectLater(
        anonimo.from('perfiles').select('telefono').eq('id', a.uid),
        throwsA(
          isA<PostgrestException>().having((e) => e.code, 'code', '42501'),
        ),
      );
      expect(
        await _psql(
          "select ubicacion is null from perfiles where id = '${a.uid}'",
        ),
        't',
        reason: 'la app no guarda la ubicación en el perfil',
      );
    }, skip: saltar);
  });
}
