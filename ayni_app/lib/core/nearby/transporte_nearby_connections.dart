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

  @override
  Future<void> iniciar(String alias) async {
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
        throw const EstadoNearbyException('anuncio', 'Nearby no inició');
      }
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
        await _nearby.stopAdvertising();
        throw const EstadoNearbyException('busqueda', 'Nearby no inició');
      }
    } on PlatformException catch (e) {
      // Ej. 8002 STATUS_ALREADY_ADVERTISING, falta de permisos, sin Google
      // Play Services. Se propaga legible.
      throw EstadoNearbyException(e.code, e.message);
    }
  }

  @override
  Future<void> detener() async {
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
      throw EstadoNearbyException(e.code, e.message);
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

class EstadoNearbyException implements Exception {
  const EstadoNearbyException(this.codigo, this.detalle);
  final String codigo;
  final String? detalle;

  @override
  String toString() => 'Nearby no disponible ($codigo): ${detalle ?? ''}';
}
