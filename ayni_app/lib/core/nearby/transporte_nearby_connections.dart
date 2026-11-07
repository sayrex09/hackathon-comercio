import 'dart:async';

import 'package:flutter/services.dart';
import 'package:nearby_connections/nearby_connections.dart';

import 'transporte_nearby.dart';

/// Adaptador de [TransporteNearby] sobre `nearby_connections` 4.3.0
/// (Google Nearby Connections, solo Android).
///
/// - Estrategia `P2P_CLUSTER`: cualquier teléfono puede conectar con
///   cualquiera (M a N), sin roles fijos.
/// - Nearby cifra el canal (UKEY2) y entrega un token corto igual en ambos
///   lados; se muestra al usuario para que lo compare antes de aceptar.
///
/// Límites comprobados en el código del plugin 4.3.0 y en el jar de
/// `play-services-nearby` 19.2.0 que trae (ver docs/ayni-2.0/nearby-limites.md):
/// - `ConnectionsClient.MAX_BYTES_DATA_SIZE` = 1 047 552 bytes; el protocolo
///   Ayni corta antes, en 4 096 ([tamanoMaximoMensaje]).
/// - El SDK tiene `setLowPower` y conexión no disruptiva, pero el plugin no
///   los expone: con Wi-Fi, Nearby puede cortar el internet por Wi-Fi.
/// - Los errores llegan como `PlatformException(code: 'Failure')` y el código
///   numérico solo va en el mensaje («8001: STATUS_ALREADY_ADVERTISING»).
///
/// Limitación del plugin: `sendBytesPayload` no devuelve el `payloadId` ni
/// informa errores. Para saber si UN envío concreto llegó, los envíos a cada
/// endpoint se serializan y se toma el siguiente informe de transferencia
/// saliente (id que no corresponde a un payload recibido) de ese endpoint.
/// **Pendiente de comprobar con dos teléfonos reales.**
class TransporteNearbyConnections implements TransporteNearby {
  TransporteNearbyConnections({
    Nearby? nearby,
    this.servicio = 'pe.ayni.app.nearby.v1',
    this.esperaInforme = const Duration(seconds: 15),
  }) : _nearby = nearby ?? Nearby();

  final Nearby _nearby;
  final String servicio;
  final Duration esperaInforme;

  final _eventos = StreamController<EventoTransporte>.broadcast();
  final _recibidos = <int>{};
  final _colas = <String, Future<void>>{};
  final _esperando = <String, Completer<ResultadoEnvio>>{};

  @override
  Stream<EventoTransporte> get eventos => _eventos.stream;

  void _iniciada(String id, ConnectionInfo info) => _eventos.add(
    ConexionIniciada(
      id,
      alias: info.endpointName,
      codigo: info.authenticationToken,
      entrante: info.isIncomingConnection,
    ),
  );

  void _resultado(String id, Status s) =>
      _eventos.add(ConexionResultado(id, conectado: s == Status.CONNECTED));

  void _desconectado(String id) {
    _esperando.remove(id)?.complete(ResultadoEnvio.fallido);
    _eventos.add(Desconectado(id));
  }

  bool _buscando = false;

  @override
  Future<void> iniciar(String alias) async {
    try {
      await _iniciarUnaVez(alias);
    } on EstadoNearbyException catch (e) {
      // 8001/8002: quedó anunciando/buscando de antes (reinicio en caliente,
      // la app volvió del fondo). Se limpia y se reintenta UNA vez.
      if (!e.yaActivo) rethrow;
      try {
        await detener();
      } on PlatformException {
        // Si ni siquiera se puede detener, el reintento dará el error real.
      }
      await _iniciarUnaVez(alias);
    }
  }

  Future<void> _iniciarUnaVez(String alias) async {
    try {
      final anuncia = await _nearby.startAdvertising(
        alias,
        Strategy.P2P_CLUSTER,
        serviceId: servicio,
        onConnectionInitiated: _iniciada,
        onConnectionResult: _resultado,
        onDisconnected: _desconectado,
      );
      if (!anuncia) {
        throw const EstadoNearbyException(null, 'Nearby no inició el anuncio');
      }
    } on PlatformException catch (e) {
      throw EstadoNearbyException.desde(e);
    }
    try {
      await _buscar(alias);
    } catch (_) {
      await _nearby.stopAdvertising();
      rethrow;
    }
  }

  Future<void> _buscar(String alias) async {
    try {
      final busca = await _nearby.startDiscovery(
        alias,
        Strategy.P2P_CLUSTER,
        serviceId: servicio,
        onEndpointFound: (id, nombre, _) =>
            _eventos.add(EndpointEncontrado(id, nombre)),
        onEndpointLost: (id) {
          if (id != null) _eventos.add(EndpointPerdido(id));
        },
      );
      if (!busca) {
        throw const EstadoNearbyException(null, 'Nearby no inició la búsqueda');
      }
      _buscando = true;
    } on PlatformException catch (e) {
      final error = EstadoNearbyException.desde(e);
      if (error.codigo == 8002) {
        _buscando = true; // ya estaba buscando: es lo que se pedía
        return;
      }
      throw error;
    }
  }

  @override
  Future<void> pausarBusqueda() async {
    if (!_buscando) return;
    await _nearby.stopDiscovery();
    _buscando = false;
  }

  @override
  Future<void> reanudarBusqueda(String alias) async {
    if (_buscando) return;
    await _buscar(alias);
  }

  @override
  Future<void> detener() async {
    _buscando = false;
    await _nearby.stopAdvertising();
    await _nearby.stopDiscovery();
    await _nearby.stopAllEndpoints();
    for (final c in _esperando.values) {
      c.complete(ResultadoEnvio.fallido);
    }
    _esperando.clear();
    _colas.clear();
    _recibidos.clear();
  }

  @override
  Future<void> solicitarConexion(String alias, String endpointId) async {
    try {
      await _nearby.requestConnection(
        alias,
        endpointId,
        onConnectionInitiated: _iniciada,
        onConnectionResult: _resultado,
        onDisconnected: _desconectado,
      );
    } on PlatformException catch (e) {
      throw EstadoNearbyException.desde(e);
    }
  }

  @override
  Future<void> aceptar(String endpointId) => _nearby.acceptConnection(
    endpointId,
    onPayLoadRecieved: (id, payload) {
      _recibidos.add(payload.id);
      final b = payload.bytes;
      if (payload.type == PayloadType.BYTES && b != null) {
        _eventos.add(BytesRecibidos(id, b));
      }
      // Archivos y streams no se aceptan: el protocolo es solo bytes.
    },
    onPayloadTransferUpdate: (id, u) {
      if (_recibidos.contains(u.id)) return; // informe de algo recibido
      final r = switch (u.status) {
        PayloadStatus.SUCCESS => ResultadoEnvio.transferido,
        PayloadStatus.FAILURE ||
        PayloadStatus.CANCELED => ResultadoEnvio.fallido,
        _ => null,
      };
      if (r != null) _esperando.remove(id)?.complete(r);
    },
  );

  @override
  Future<void> rechazar(String endpointId) =>
      _nearby.rejectConnection(endpointId);

  @override
  Future<void> desconectar(String endpointId) =>
      _nearby.disconnectFromEndpoint(endpointId);

  @override
  Future<ResultadoEnvio> enviar(String endpointId, Uint8List bytes) {
    final previo = _colas[endpointId] ?? Future<void>.value();
    final hecho = Completer<ResultadoEnvio>();
    _colas[endpointId] = previo.then((_) async {
      final espera = Completer<ResultadoEnvio>();
      _esperando[endpointId] = espera;
      try {
        await _nearby.sendBytesPayload(endpointId, bytes);
        hecho.complete(
          await espera.future.timeout(
            esperaInforme,
            onTimeout: () => ResultadoEnvio.sinInforme,
          ),
        );
      } on PlatformException {
        hecho.complete(ResultadoEnvio.fallido);
      } finally {
        if (identical(_esperando[endpointId], espera)) {
          _esperando.remove(endpointId);
        }
      }
    });
    return hecho.future;
  }
}

/// Error de Nearby con el código de `ConnectionsStatusCodes` (si vino) y un
/// texto que una persona puede entender y resolver.
class EstadoNearbyException implements Exception {
  const EstadoNearbyException(this.codigo, this.detalle);

  /// El plugin manda `code: 'Failure'` y el número va al inicio del mensaje.
  factory EstadoNearbyException.desde(PlatformException e) {
    final m = RegExp(r'^\s*(\d{1,5})').firstMatch(e.message ?? '');
    return EstadoNearbyException(
      m == null ? int.tryParse(e.code) : int.parse(m.group(1)!),
      e.message,
    );
  }

  final int? codigo;
  final String? detalle;

  /// 8001 STATUS_ALREADY_ADVERTISING · 8002 STATUS_ALREADY_DISCOVERING.
  bool get yaActivo => codigo == 8001 || codigo == 8002;

  @override
  String toString() => switch (codigo) {
    8007 =>
      'No se pudo usar el Bluetooth. Enciéndelo (y el Wi-Fi) y vuelve a '
          'intentar.',
    8000 => 'Enciende el Wi-Fi del teléfono (no hace falta internet).',
    8001 || 8002 => 'Nearby ya estaba activo. Apágalo y vuelve a activarlo.',
    _ =>
      'No se pudo activar la conexión con teléfonos cercanos'
          '${codigo == null ? '' : ' (código $codigo)'}. Revisa que el '
          'Bluetooth, el Wi-Fi y la ubicación estén encendidos.',
  };
}
