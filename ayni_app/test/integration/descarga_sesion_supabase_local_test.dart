@Tags(['supabase-local'])
library;

import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/sync/api_supabase.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:ayni_app/core/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Descarga con RLS REAL (Supabase LOCAL, nunca remoto): perder la sesión no
/// vacía el tablón offline; al recuperarla, la caché se vuelve a depurar.
///   tool/dev_local.sh test
/// Los usuarios creados se anotan en build/prueba_local_uids.txt;
/// tool/limpiar_prueba_local.sh los borra (y en cascada sus publicaciones).
const _url = String.fromEnvironment('SUPABASE_URL');
const _clave = String.fromEnvironment('SUPABASE_ANON_KEY');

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

SupabaseClient _cliente() => SupabaseClient(
  _url,
  _clave,
  authOptions: AuthClientOptions(
    autoRefreshToken: false,
    pkceAsyncStorage: _MemoriaAsync(),
  ),
);

const _zona = Ubicacion(-12.0464, -77.0428);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final saltar = !_esLocal ? 'Requiere SUPABASE_URL local' : null;

  test(
    'sesión perdida: el tablón offline se conserva; al volver, se depura',
    () async {
      // Vecina A publica en la zona.
      final ca = _cliente();
      final uidA = (await ca.auth.signInAnonymously()).user!.id;
      _anotar(uidA);
      final dbA = AyniDatabase(NativeDatabase.memory());
      addTearDown(dbA.close);
      final motorA = SyncEngine(
        db: dbA,
        api: ApiSupabase(cliente: ca, url: _url, clavePublicable: _clave),
      );
      addTearDown(motorA.cerrar);
      await motorA.iniciar();
      await motorA.fijarUbicacion(_zona);
      final colaA = ColaOffline(dbA);
      final cid = await colaA.crearPublicacion(
        autorId: uidA,
        tipo: 'servicio',
        titulo: 'Prueba descarga con sesión perdida',
        lat: _zona.lat,
        lng: _zona.lng,
      );
      expect((await motorA.sincronizar()).enviadas, 1);
      final pubId = (await (dbA.select(
        dbA.publicaciones,
      )..where((p) => p.clientId.equals(cid))).getSingle()).id;

      // Vecino B la descarga a su caché SQLite.
      final cb = _cliente();
      _anotar((await cb.auth.signInAnonymously()).user!.id);
      final dbB = AyniDatabase(NativeDatabase.memory());
      addTearDown(dbB.close);
      final apiB = ApiSupabase(cliente: cb, url: _url, clavePublicable: _clave);
      final motorB = SyncEngine(db: dbB, api: apiB);
      addTearDown(motorB.cerrar);
      await motorB.iniciar();
      await motorB.fijarUbicacion(_zona);
      Future<bool> laTieneB() async =>
          (await (dbB.select(
            dbB.publicaciones,
          )..where((p) => p.clientId.equals(cid))).getSingleOrNull()) !=
          null;

      await motorB.sincronizar();
      expect(await laTieneB(), isTrue);
      final antes = await dbB.select(dbB.publicaciones).get();

      // A la cierra y B pierde la sesión: lo que responda el servidor real
      // (error o [] por RLS) no autoriza depurar la caché.
      await colaA.cambiarEstado(
        autorId: uidA,
        publicacionId: pubId,
        estado: 'cerrada',
      );
      await motorA.sincronizar(forzar: true);
      await cb.auth.signOut();
      expect(apiB.usuarioActual, isNull);
      await motorB.sincronizar();
      expect(await laTieneB(), isTrue, reason: 'sin sesión no se depura');
      expect(
        (await dbB.select(dbB.publicaciones).get()).length,
        greaterThanOrEqualTo(antes.length),
      );

      // Recupera la sesión: la respuesta vuelve a ser fiable y la cerrada
      // (ya no activa) sale de la caché de la zona.
      _anotar((await cb.auth.signInAnonymously()).user!.id);
      await motorB.sincronizar();
      expect(await laTieneB(), isFalse, reason: 'recuperado: se depura');
    },
    skip: saltar,
  );
}
