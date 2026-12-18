import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/nearby/activacion_nearby.dart';
import 'package:ayni_app/core/nearby/almacen_nearby.dart';
import 'package:ayni_app/core/nearby/nearby_communication_service.dart';
import 'package:ayni_app/core/nearby/permisos_nearby.dart';
import 'package:ayni_app/core/nearby/transporte_nearby_connections.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/nearby_falso.dart';

void main() {
  late AyniDatabase db;
  late TransporteFalso transporte;
  late PermisosFalsos permisos;
  late NearbyCommunicationService servicio;
  late ActivacionNearby activacion;

  setUp(() {
    db = AyniDatabase(NativeDatabase.memory());
    transporte = TransporteFalso();
    permisos = PermisosFalsos();
    servicio = NearbyCommunicationService(
      transporte: transporte,
      almacen: AlmacenNearby(db),
    );
    activacion = ActivacionNearby(
      servicio: servicio,
      permisos: permisos,
      db: db,
    );
  });
  tearDown(() async {
    await servicio.cerrar();
    await db.close();
  });

  test('la primera vez NO se enciende solo: pide explicar antes', () async {
    expect(await activacion.activar(), ResultadoActivacion.faltaConsentimiento);
    expect(permisos.pedidos, 0, reason: 'ni siquiera el diálogo de Android');
    expect(transporte.alias, isNull);
    expect(servicio.estado.activo, isFalse);
    expect(await activacion.reconexionDirecta(), isFalse);
  });

  test('con consentimiento: permisos, enciende y lo recuerda', () async {
    expect(
      await activacion.activar(conConsentimiento: true),
      ResultadoActivacion.activado,
    );
    expect(permisos.pedidos, 1);
    expect(servicio.estado.activo, isTrue);
    expect(await db.leerEstado(DatoSync.nearbyConsentido), isNotNull);
    expect(await activacion.activar(), ResultadoActivacion.yaActivo);
  });

  test('reconectar después es UN toque: sin diálogos', () async {
    await activacion.activar(conConsentimiento: true);
    await activacion.desactivar();
    expect(servicio.estado.activo, isFalse);
    expect(await activacion.reconexionDirecta(), isTrue);

    expect(await activacion.activar(), ResultadoActivacion.activado);
    expect(permisos.pedidos, 1, reason: 'no se volvió a preguntar');
    expect(servicio.estado.activo, isTrue);
  });

  test('si Android retiró los permisos, se vuelven a pedir', () async {
    await activacion.activar(conConsentimiento: true);
    await activacion.desactivar();
    permisos.concedidosAntes = false; // el usuario los quitó en Ajustes
    expect(await activacion.reconexionDirecta(), isFalse);
    expect(await activacion.activar(), ResultadoActivacion.activado);
    expect(permisos.pedidos, 2);
  });

  test('permisos negados o bloqueados: no enciende', () async {
    permisos.resultado = const ResultadoPermisos(concedidos: false);
    expect(
      await activacion.activar(conConsentimiento: true),
      ResultadoActivacion.sinPermisos,
    );
    permisos.resultado = const ResultadoPermisos(
      concedidos: false,
      bloqueados: true,
    );
    expect(
      await activacion.activar(conConsentimiento: true),
      ResultadoActivacion.permisosBloqueados,
    );
    expect(servicio.estado.activo, isFalse);
    expect(await db.leerEstado(DatoSync.nearbyConsentido), isNull);
  });

  test('Bluetooth apagado (8007): queda apagado y con texto útil', () async {
    transporte.errorAlIniciar = const EstadoNearbyException(8007, 'x');
    expect(
      await activacion.activar(conConsentimiento: true),
      ResultadoActivacion.error,
    );
    expect(servicio.estado.activo, isFalse);
    expect(servicio.estado.error, contains('Bluetooth'));
  });
}
