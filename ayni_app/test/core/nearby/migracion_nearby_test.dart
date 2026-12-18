import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// La base v1 (paso 6) y la v2 (Nearby), ya instaladas en teléfonos, deben
/// subir a la versión actual sin perder datos.
void main() {
  test(
    'migración v1 → v2 conserva los datos y crea las tablas Nearby',
    () async {
      final dir = await Directory.systemTemp.createTemp('migra');
      final archivo = File('${dir.path}/ayni.db');

      // Base v1: el esquema actual sin las tablas Nearby y user_version = 1.
      final v1 = AyniDatabase(NativeDatabase(archivo));
      await v1
          .into(v1.reportesSos)
          .insert(
            ReportesSosCompanion.insert(
              id: 'sos-previo',
              autorId: 'u1',
              categoria: 'herido',
              lat: -12.0,
              lng: -77.0,
              creadoEn: DateTime.utc(2026, 11, 1),
            ),
          );
      await _quitarMensajes(v1);
      await v1.customStatement('drop index mensajes_nearby_expira_idx');
      await v1.customStatement('drop table entregas_nearby');
      await v1.customStatement('drop table mensajes_nearby');
      await v1.customStatement('pragma user_version = 1');
      await v1.close();

      final v2 = AyniDatabase(NativeDatabase(archivo));
      final version = await v2
          .customSelect('pragma user_version')
          .getSingle()
          .then((r) => r.read<int>('user_version'));
      expect(version, v2.schemaVersion);
      expect((await v2.select(v2.reportesSos).get()).map((r) => r.id), [
        'sos-previo',
      ]);
      final tablas = await v2
          .customSelect(
            "select name from sqlite_master where type in ('table','index') "
            "and name like '%nearby%' and name not like 'sqlite_autoindex%' "
            'order by name',
          )
          .map((r) => r.read<String>('name'))
          .get();
      expect(tablas, [
        'entregas_nearby',
        'mensajes_nearby',
        'mensajes_nearby_expira_idx',
      ]);
      await v2.close();
      await dir.delete(recursive: true);
    },
  );

  test('migración v2 → v3 conserva los SOS Nearby y crea las tablas de mensajes', () async {
    final dir = await Directory.systemTemp.createTemp('migra3');
    final archivo = File('${dir.path}/ayni.db');
    final v2 = AyniDatabase(NativeDatabase(archivo));
    await v2
        .into(v2.mensajesNearby)
        .insert(
          MensajesNearbyCompanion.insert(
            id: 'm1',
            direccion: 'entrante',
            tipo: 'sos',
            dispositivoOrigen: 'd',
            datos: '{}',
            creadoEn: DateTime.utc(2026, 11, 9),
            expiraEn: DateTime.utc(2026, 11, 9, 6),
          ),
        );
    await _quitarMensajes(v2);
    await v2.customStatement('pragma user_version = 2');
    await v2.close();

    final v3 = AyniDatabase(NativeDatabase(archivo));
    expect((await v3.select(v3.mensajesNearby).get()).map((r) => r.id), ['m1']);
    final tablas = await v3
        .customSelect(
          "select name from sqlite_master where type in ('table','index') "
          "and (name like 'mensajes_%' or name like 'sobres_%' "
          "or name like 'contactos_%' or name like 'identidad_%' "
          "or name like 'entregas_mensajes%') "
          "and name not like 'sqlite_autoindex%' and name not like '%nearby%' "
          'order by name',
        )
        .map((r) => r.read<String>('name'))
        .get();
    expect(tablas, [
      'contactos_confianza',
      'entregas_mensajes',
      'identidad_mensajeria',
      'mensajes_chat',
      'mensajes_chat_canal_idx',
      'mensajes_vistos',
      'mensajes_vistos_expira_idx',
      'sobres_transito',
      'sobres_transito_para_idx',
    ]);
    await v3
        .into(v3.contactosConfianza)
        .insert(
          ContactosConfianzaCompanion.insert(
            huella: 'h',
            nombre: 'Carlos',
            llave: 'k',
            etiqueta: 'e',
            verificadoCon: 'qr',
            creadoEn: DateTime.utc(2026, 11, 10),
          ),
        );
    await v3.close();
    await dir.delete(recursive: true);
  });
}

/// Deja la base como antes del flujo 11 (sin sus tablas ni índices).
Future<void> _quitarMensajes(AyniDatabase db) async {
  for (final i in [
    'mensajes_chat_canal_idx',
    'sobres_transito_para_idx',
    'mensajes_vistos_expira_idx',
  ]) {
    await db.customStatement('drop index $i');
  }
  for (final t in [
    'identidad_mensajeria',
    'contactos_confianza',
    'mensajes_chat',
    'sobres_transito',
    'mensajes_vistos',
    'entregas_mensajes',
  ]) {
    await db.customStatement('drop table $t');
  }
}
