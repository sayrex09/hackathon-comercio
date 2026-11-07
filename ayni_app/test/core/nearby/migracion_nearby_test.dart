import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// La base v1 (paso 6, ya instalada en teléfonos) debe subir a v2 sin perder
/// datos y con las tablas Nearby nuevas.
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
      expect(version, 2);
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
}
