import 'dart:async';

import 'package:ayni_app/core/nearby/transporte_nearby.dart';
import 'package:ayni_app/core/nearby/transporte_nearby_connections.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Prueba el adaptador contra el lado Dart REAL del plugin
/// `nearby_connections`, simulando solo el lado nativo (MethodChannel y
/// EventChannel). No ejercita Bluetooth/Wi-Fi: eso queda para hardware.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final mensajero =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const metodos = MethodChannel('nearby_connections');
  const eventos = EventChannel('nearby_connections/events');

  final llamadas = <MethodCall>[];
  MockStreamHandlerEventSink? nativo;
  Object? Function(MethodCall c) respuesta = (_) => true;

  setUpAll(() {
    mensajero.setMockStreamHandler(
      eventos,
      MockStreamHandler.inline(onListen: (_, sink) => nativo = sink),
    );
  });

  setUp(() {
    llamadas.clear();
    respuesta = (_) => true;
    mensajero.setMockMethodCallHandler(metodos, (c) async {
      llamadas.add(c);
      return respuesta(c);
    });
  });

  void desdeNativo(Map<String, Object?> m) => nativo!.success(m);

  Future<List<EventoTransporte>> capturar(
    TransporteNearbyConnections t,
    FutureOr<void> Function() accion,
  ) async {
    final lista = <EventoTransporte>[];
    final sub = t.eventos.listen(lista.add);
    await accion();
    await pumpEventQueue();
    await sub.cancel();
    return lista;
  }

  test('anuncia y busca con P2P_CLUSTER y el servicio de Ayni', () async {
    final t = TransporteNearbyConnections();
    await t.iniciar('Ayni-AB12');
    final ad = llamadas.firstWhere((c) => c.method == 'startAdvertising');
    final dis = llamadas.firstWhere((c) => c.method == 'startDiscovery');
    for (final c in [ad, dis]) {
      expect(c.arguments, {
        'userNickName': 'Ayni-AB12',
        'strategy': 0, // P2P_CLUSTER
        'serviceId': 'pe.ayni.app.nearby.v1',
      });
    }
  });

  test(
    'si el plugin devuelve false o lanza, falla con error legible',
    () async {
      final t = TransporteNearbyConnections();
      respuesta = (c) => c.method == 'startAdvertising' ? false : true;
      await expectLater(
        t.iniciar('Ayni-1'),
        throwsA(isA<EstadoNearbyException>()),
      );

      respuesta = (c) => c.method == 'startDiscovery' ? false : true;
      await expectLater(
        t.iniciar('Ayni-1'),
        throwsA(isA<EstadoNearbyException>()),
      );
      expect(llamadas.last.method, 'stopAdvertising');

      // Formato real del plugin: code 'Failure', el número en el mensaje.
      respuesta = (c) => throw PlatformException(
        code: 'Failure',
        message: '8007: STATUS_BLUETOOTH_ERROR',
      );
      await expectLater(
        t.iniciar('Ayni-1'),
        throwsA(
          isA<EstadoNearbyException>()
              .having((e) => e.codigo, 'codigo', 8007)
              .having((e) => '$e', 'texto', contains('Bluetooth')),
        ),
      );
    },
  );

  test(
    'si quedó anunciando de antes (8001) detiene y reintenta una sola vez',
    () async {
      final t = TransporteNearbyConnections();
      var intentos = 0;
      respuesta = (c) {
        if (c.method == 'startAdvertising' && intentos++ == 0) {
          throw PlatformException(
            code: 'Failure',
            message: '8001: STATUS_ALREADY_ADVERTISING',
          );
        }
        return true;
      };
      await t.iniciar('Ayni-1');
      expect(llamadas.map((c) => c.method), [
        'startAdvertising',
        'stopAdvertising',
        'stopDiscovery',
        'stopAllEndpoints',
        'startAdvertising',
        'startDiscovery',
      ]);
    },
  );

  test(
    'pausar/reanudar la búsqueda solo toca discovery y es idempotente',
    () async {
      final t = TransporteNearbyConnections();
      await t.iniciar('Ayni-1');
      llamadas.clear();
      await t.pausarBusqueda();
      await t.pausarBusqueda();
      await t.reanudarBusqueda('Ayni-1');
      await t.reanudarBusqueda('Ayni-1');
      expect(llamadas.map((c) => c.method), [
        'stopDiscovery',
        'startDiscovery',
      ]);
    },
  );

  test('traduce los eventos nativos', () async {
    final t = TransporteNearbyConnections();
    await t.iniciar('Ayni-1');
    // Los callbacks `dis.*` de conexión solo existen tras pedir conectar.
    await t.solicitarConexion('Ayni-1', 'E2');
    expect(llamadas.last.method, 'requestConnection');
    final ev = await capturar(t, () {
      desdeNativo({
        'method': 'dis.onEndpointFound',
        'endpointId': 'E1',
        'endpointName': 'Ayni-B',
        'serviceId': 'pe.ayni.app.nearby.v1',
      });
      desdeNativo({
        'method': 'ad.onConnectionInitiated',
        'endpointId': 'E1',
        'endpointName': 'Ayni-B',
        'authenticationToken': '7KQ2',
        'isIncomingConnection': true,
      });
      desdeNativo({
        'method': 'ad.onConnectionResult',
        'endpointId': 'E1',
        'statusCode': 0,
      });
      desdeNativo({
        'method': 'dis.onConnectionResult',
        'endpointId': 'E2',
        'statusCode': 1,
      });
      desdeNativo({'method': 'ad.onDisconnected', 'endpointId': 'E1'});
      desdeNativo({'method': 'dis.onEndpointLost', 'endpointId': 'E1'});
    });
    expect(
      ev[0],
      isA<EndpointEncontrado>().having((e) => e.alias, 'a', 'Ayni-B'),
    );
    expect(
      ev[1],
      isA<ConexionIniciada>()
          .having((e) => e.codigo, 'codigo', '7KQ2')
          .having((e) => e.entrante, 'entrante', true),
    );
    expect(
      ev[2],
      isA<ConexionResultado>().having((e) => e.conectado, 'c', true),
    );
    expect(
      ev[3],
      isA<ConexionResultado>().having((e) => e.conectado, 'c', false),
    );
    expect(ev[4], isA<Desconectado>());
    expect(ev[5], isA<EndpointPerdido>());
  });

  group('envío y su informe de transporte', () {
    late TransporteNearbyConnections t;
    setUp(() async {
      t = TransporteNearbyConnections(
        esperaInforme: const Duration(milliseconds: 200),
      );
      await t.iniciar('Ayni-1');
      await t.aceptar('E1');
    });

    void informe(int payloadId, int status) => desdeNativo({
      'method': 'onPayloadTransferUpdate',
      'endpointId': 'E1',
      'payloadId': payloadId,
      'status': status,
      'bytesTransferred': 10,
      'totalBytes': 10,
    });

    test(
      'bytes recibidos se entregan; su informe no confunde al envío',
      () async {
        final recibidos = <EventoTransporte>[];
        final sub = t.eventos.listen(recibidos.add);
        final envio = t.enviar('E1', Uint8List.fromList([1, 2, 3]));
        await pumpEventQueue();
        expect(llamadas.last.method, 'sendPayload');
        expect(llamadas.last.arguments['endpointId'], 'E1');

        // Llega un payload del otro lado y su informe SUCCESS (id 7).
        desdeNativo({
          'method': 'onPayloadReceived',
          'endpointId': 'E1',
          'type': 1, // BYTES
          'bytes': Uint8List.fromList([9, 9]),
          'payloadId': 7,
        });
        informe(7, 1);
        await pumpEventQueue();
        var listo = false;
        unawaited(envio.then((_) => listo = true));
        await pumpEventQueue();
        expect(listo, isFalse, reason: 'el SUCCESS de lo recibido no cuenta');

        informe(99, 3); // IN_PROGRESS de lo enviado: aún nada
        await pumpEventQueue();
        expect(listo, isFalse);
        informe(99, 1); // SUCCESS de lo enviado
        expect(await envio, ResultadoEnvio.transferido);
        expect(
          recibidos.whereType<BytesRecibidos>().single.bytes,
          Uint8List.fromList([9, 9]),
        );
        await sub.cancel();
      },
    );

    test('FAILURE o CANCELED → fallido', () async {
      final a = t.enviar('E1', Uint8List(1));
      await pumpEventQueue();
      informe(100, 2);
      expect(await a, ResultadoEnvio.fallido);
      final b = t.enviar('E1', Uint8List(1));
      await pumpEventQueue();
      informe(101, 4);
      expect(await b, ResultadoEnvio.fallido);
    });

    test('sin informe a tiempo → sinInforme (no se asume entregado)', () async {
      expect(await t.enviar('E1', Uint8List(1)), ResultadoEnvio.sinInforme);
    });

    test('la desconexión resuelve el envío en curso como fallido', () async {
      final a = t.enviar('E1', Uint8List(1));
      await pumpEventQueue();
      desdeNativo({'method': 'ad.onDisconnected', 'endpointId': 'E1'});
      expect(await a, ResultadoEnvio.fallido);
    });

    test('envíos al mismo endpoint se serializan', () async {
      final a = t.enviar('E1', Uint8List.fromList([1]));
      final b = t.enviar('E1', Uint8List.fromList([2]));
      await pumpEventQueue();
      expect(llamadas.where((c) => c.method == 'sendPayload'), hasLength(1));
      informe(1, 1);
      expect(await a, ResultadoEnvio.transferido);
      await pumpEventQueue();
      expect(llamadas.where((c) => c.method == 'sendPayload'), hasLength(2));
      informe(2, 2);
      expect(await b, ResultadoEnvio.fallido);
    });

    test('archivos o streams entrantes se ignoran', () async {
      final ev = await capturar(t, () {
        desdeNativo({
          'method': 'onPayloadReceived',
          'endpointId': 'E1',
          'type': 2, // FILE
          'payloadId': 8,
          'filePath': '/sdcard/x.jpg',
        });
      });
      expect(ev.whereType<BytesRecibidos>(), isEmpty);
    });
  });
}
