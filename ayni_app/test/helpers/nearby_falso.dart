import 'dart:async';
import 'dart:typed_data';

import 'package:ayni_app/core/nearby/permisos_nearby.dart';
import 'package:ayni_app/core/nearby/transporte_nearby.dart';

/// Transporte falso controlable a mano: registra llamadas y deja inyectar
/// eventos. NO es hardware: sirve solo para probar la lógica del servicio.
class TransporteFalso implements TransporteNearby {
  final _ctl = StreamController<EventoTransporte>.broadcast(sync: true);
  final enviados = <(String, Uint8List)>[];
  final aceptados = <String>[];
  final rechazados = <String>[];
  final solicitados = <String>[];
  final desconectados = <String>[];
  String? alias;
  bool detenido = false;
  Object? errorAlIniciar;
  ResultadoEnvio resultadoEnvio = ResultadoEnvio.transferido;

  void emitir(EventoTransporte e) => _ctl.add(e);

  @override
  Stream<EventoTransporte> get eventos => _ctl.stream;

  @override
  Future<void> iniciar(String alias) async {
    if (errorAlIniciar != null) throw errorAlIniciar!;
    this.alias = alias;
    detenido = false;
    buscando = true;
  }

  @override
  Future<void> detener() async {
    detenido = true;
    buscando = false;
  }

  /// La búsqueda (discovery) está encendida en el «radio».
  bool buscando = false;
  int pausas = 0;

  @override
  Future<void> pausarBusqueda() async {
    pausas++;
    buscando = false;
  }

  @override
  Future<void> reanudarBusqueda(String alias) async => buscando = true;

  @override
  Future<void> solicitarConexion(String alias, String endpointId) async =>
      solicitados.add(endpointId);

  @override
  Future<void> aceptar(String endpointId) async {
    if (errorAlAceptar != null) throw errorAlAceptar!;
    aceptados.add(endpointId);
  }

  /// Simula un fallo del plugin al aceptar (p. ej. Bluetooth apagado).
  Object? errorAlAceptar;

  @override
  Future<void> rechazar(String endpointId) async => rechazados.add(endpointId);

  @override
  Future<void> desconectar(String endpointId) async =>
      desconectados.add(endpointId);

  @override
  Future<ResultadoEnvio> enviar(String endpointId, Uint8List bytes) async {
    enviados.add((endpointId, bytes));
    return resultadoEnvio;
  }
}

/// Radio en memoria que une dos [TransporteEnlazado] imitando la semántica de
/// Nearby: ambos ven el mismo código; la conexión se abre solo cuando ambos
/// aceptan; los bytes se entregan al otro extremo. SIMULACIÓN, no hardware.
class RadioFalsa {
  final _t = <String, TransporteEnlazado>{};
  final _aceptado = <String>{};
  bool entregar = true;

  TransporteEnlazado crear(String endpointId) =>
      _t[endpointId] = TransporteEnlazado._(this, endpointId);

  void _anunciar(TransporteEnlazado t) {
    for (final otro in _t.values) {
      if (otro == t || otro.alias == null) continue;
      otro._emitir(EndpointEncontrado(t.id, t.alias!));
      t._emitir(EndpointEncontrado(otro.id, otro.alias!));
    }
  }

  void _solicitar(TransporteEnlazado de, String a) {
    final otro = _t[a]!;
    const codigo = '4F2K';
    de._emitir(
      ConexionIniciada(a, alias: otro.alias!, codigo: codigo, entrante: false),
    );
    otro._emitir(
      ConexionIniciada(de.id, alias: de.alias!, codigo: codigo, entrante: true),
    );
  }

  void _aceptar(TransporteEnlazado de, String a) {
    _aceptado.add('${de.id}>$a');
    if (_aceptado.contains('$a>${de.id}')) {
      de._emitir(ConexionResultado(a, conectado: true));
      _t[a]!._emitir(ConexionResultado(de.id, conectado: true));
    }
  }

  void _cortar(TransporteEnlazado de, String a) {
    _aceptado
      ..remove('${de.id}>$a')
      ..remove('$a>${de.id}');
    de._emitir(Desconectado(a));
    _t[a]?._emitir(Desconectado(de.id));
  }

  Future<ResultadoEnvio> _enviar(
    TransporteEnlazado de,
    String a,
    Uint8List b,
  ) async {
    if (!_aceptado.contains('${de.id}>$a') ||
        !_aceptado.contains('$a>${de.id}')) {
      return ResultadoEnvio.fallido;
    }
    if (!entregar) return ResultadoEnvio.sinInforme;
    // Entrega asíncrona, como el canal real.
    scheduleMicrotask(() => _t[a]!._emitir(BytesRecibidos(de.id, b)));
    return ResultadoEnvio.transferido;
  }
}

class TransporteEnlazado implements TransporteNearby {
  TransporteEnlazado._(this._radio, this.id);
  final RadioFalsa _radio;
  final String id;
  final _ctl = StreamController<EventoTransporte>.broadcast();
  String? alias;

  void _emitir(EventoTransporte e) => _ctl.add(e);

  @override
  Stream<EventoTransporte> get eventos => _ctl.stream;

  @override
  Future<void> iniciar(String alias) async {
    this.alias = alias;
    _radio._anunciar(this);
  }

  @override
  Future<void> detener() async => alias = null;

  bool buscando = true;

  @override
  Future<void> pausarBusqueda() async => buscando = false;

  @override
  Future<void> reanudarBusqueda(String alias) async {
    buscando = true;
    _radio._anunciar(this);
  }

  @override
  Future<void> solicitarConexion(String alias, String endpointId) async =>
      _radio._solicitar(this, endpointId);

  @override
  Future<void> aceptar(String endpointId) async =>
      _radio._aceptar(this, endpointId);

  @override
  Future<void> rechazar(String endpointId) async =>
      _radio._cortar(this, endpointId);

  @override
  Future<void> desconectar(String endpointId) async =>
      _radio._cortar(this, endpointId);

  @override
  Future<ResultadoEnvio> enviar(String endpointId, Uint8List bytes) =>
      _radio._enviar(this, endpointId, bytes);
}

class PermisosFalsos implements PermisosNearby {
  ResultadoPermisos resultado = const ResultadoPermisos(concedidos: true);
  int pedidos = 0;

  /// Lo que Android diría sin preguntar (permisos ya concedidos antes).
  bool concedidosAntes = false;

  @override
  Future<ResultadoPermisos> solicitar() async {
    pedidos++;
    if (resultado.concedidos) concedidosAntes = true;
    return resultado;
  }

  @override
  Future<bool> yaConcedidos() async => concedidosAntes;
}
