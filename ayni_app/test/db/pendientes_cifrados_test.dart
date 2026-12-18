import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/nearby/almacen_nearby.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/almacen_claves_memoria.dart';

/// Requisito: los mensajes pendientes (SOS y publicaciones sin enviar, y SOS
/// autorizados para Nearby) se conservan en la base CIFRADA aunque la app se
/// cierre sin internet.
void main() {
  late Directory dir;
  late File archivo;
  late AlmacenClavesMemoria almacen;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ayni_pend');
    archivo = File('${dir.path}/ayni.db');
    almacen = AlmacenClavesMemoria();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('SOS y publicación pendientes + SOS para Nearby sobreviven al '
      'reinicio, cifrados', () async {
    const marca = 'PENDIENTE-EN-CLARO-91c2';
    final r1 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    final cola = ColaOffline(r1.db);
    final idSos = await cola.crearSos(
      autorId: 'yo',
      categoria: 'herido',
      lat: -12.05,
      lng: -77.04,
      descripcion: marca,
    );
    await cola.crearPublicacion(
      autorId: 'yo',
      tipo: 'servicio',
      titulo: 'Gasfitero a domicilio',
      lat: -12.05,
      lng: -77.04,
    );
    expect(await r1.db.vigilarSosPendientes().first, 1);
    final sos = await (r1.db.select(
      r1.db.reportesSos,
    )..where((t) => t.id.equals(idSos))).getSingle();
    final ahora = DateTime.now().toUtc();
    await AlmacenNearby(r1.db).autorizarSos(
      sos: sos,
      idMensaje: '0123456789abcdef0123456789abcdef',
      origen: 'a1b2c3d4a1b2c3d4a1b2c3d4a1b2c3d4',
      ahora: ahora,
      descripcion: marca,
    );
    await r1.db.close();

    final bytes = String.fromCharCodes(archivo.readAsBytesSync());
    expect(bytes.contains(marca), isFalse, reason: 'el archivo va cifrado');

    final r2 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    addTearDown(r2.db.close);
    expect(r2.reiniciada, isFalse);
    expect(await r2.db.vigilarPendientes().first, 2);
    expect(await r2.db.vigilarSosPendientes().first, 1);
    final pendNearby = await AlmacenNearby(r2.db)
        .pendientesPara('ffffffffffffffffffffffffffffffff', ahora);
    expect(pendNearby, hasLength(1));
  });

  test('vigilarSosPendientes ignora publicaciones y SOS fallidos', () async {
    final r = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    addTearDown(r.db.close);
    final cola = ColaOffline(r.db);
    await cola.crearPublicacion(
      autorId: 'yo',
      tipo: 'favor_ofrece',
      titulo: 'Presto escalera',
      lat: -12.05,
      lng: -77.04,
    );
    expect(await r.db.vigilarSosPendientes().first, 0);
    await cola.crearSos(autorId: 'yo', categoria: 'herido', lat: 0, lng: 0);
    expect(await r.db.vigilarSosPendientes().first, 1);
    await r.db.customStatement(
      "update outbox set estado = 'fallida' where tipo = 'sos'",
    );
    expect(await r.db.vigilarSosPendientes().first, 0);
  });
}
