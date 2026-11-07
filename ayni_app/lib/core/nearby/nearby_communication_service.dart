import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../db/ayni_database.dart';
import 'almacen_nearby.dart';
import 'protocolo_nearby.dart';
import 'transporte_nearby.dart';

/// Fase de un teléfono cercano, desde que se detecta hasta que habla Ayni.
enum FasePar {
  /// Detectado; no hay conexión.
  encontrado,

  /// Este teléfono pidió conectar; esperando el código.
  solicitando,

  /// Hay código: el usuario debe compararlo con el del otro teléfono y
  /// aceptar. Nada se intercambia antes de aceptar.
  porConfirmar,

  /// Aceptado aquí; esperando que el otro también acepte.
  aceptado,

  /// Canal abierto y cifrado; aún sin presentación Ayni (`hola`).
  conectado,

  /// El otro teléfono se presentó: ya se pueden intercambiar SOS.
  listo,
}

class ParNearby {
  const ParNearby({
    required this.endpointId,
    required this.alias,
    required this.fase,
    this.codigo,
    this.entrante = false,
    this.dispositivo,
  });

  final String endpointId;
  final String alias;
  final FasePar fase;

  /// Código de emparejamiento de Nearby (igual en ambos teléfonos).
  final String? codigo;
  final bool entrante;

  /// Id aleatorio Ayni del otro teléfono (tras `hola`).
  final String? dispositivo;

  ParNearby copia({
    String? alias,
    FasePar? fase,
    String? codigo,
    bool? entrante,
    String? dispositivo,
  }) => ParNearby(
    endpointId: endpointId,
    alias: alias ?? this.alias,
    fase: fase ?? this.fase,
    codigo: codigo ?? this.codigo,
    entrante: entrante ?? this.entrante,
    dispositivo: dispositivo ?? this.dispositivo,
  );
}

class EstadoNearby {
  const EstadoNearby({
    this.activo = false,
    this.alias,
    this.pares = const {},
    this.error,
  });

  final bool activo;

  /// Nombre visible de este teléfono (`Ayni-XXXX`); nunca el nombre real.
  final String? alias;
  final Map<String, ParNearby> pares;
  final String? error;

  EstadoNearby copia({
    bool? activo,
    String? alias,
    Map<String, ParNearby>? pares,
    String? error,
    bool limpiarError = false,
  }) => EstadoNearby(
    activo: activo ?? this.activo,
    alias: alias ?? this.alias,
    pares: pares ?? this.pares,
    error: limpiarError ? null : (error ?? this.error),
  );
}

/// Límites ante teléfonos ajenos (inundación o mensajes basura).
const int maxMensajesPorMinuto = 30;
const int maxRechazosAntesDeCortar = 10;
const Duration ttlAck = Duration(hours: 1);

/// Comunicación DIRECTA entre teléfonos cercanos con Nearby Connections.
///
/// Desacoplado de la UI y de Supabase: depende solo de [TransporteNearby]
/// (plugin o falso) y de [AlmacenNearby] (SQLite cifrado).
///
/// Garantías de esta versión:
/// - Solo se comparten SOS que su autor autorizó ([compartirSos]).
/// - Nada se intercambia hasta que el usuario acepta tras comparar el código.
/// - Cada mensaje entrante se valida (estructura, tamaño, TTL, id) y su
///   origen debe ser el teléfono conectado: v1 no acepta ni hace
///   retransmisiones.
/// - Estados por teléfono: pendiente → enviado (transporte) → confirmado
///   (ACK de la app receptora). «Confirmado» es solo ese salto directo.
class NearbyCommunicationService {
  NearbyCommunicationService({
    required this.transporte,
    required this.almacen,
    DateTime Function()? reloj,
    String Function()? nuevoId,
  }) : _reloj = reloj ?? DateTime.now,
       _nuevoId = nuevoId ?? const Uuid().v4;

  final TransporteNearby transporte;
  final AlmacenNearby almacen;
  final DateTime Function() _reloj;
  final String Function() _nuevoId;

  final _estados = StreamController<EstadoNearby>.broadcast();
  EstadoNearby _estado = const EstadoNearby();
  StreamSubscription<EventoTransporte>? _sub;
  String? _yo;
  final _ventanas = <String, List<DateTime>>{};
  final _rechazos = <String, int>{};
  final _envios = <String, Future<void>>{};

  EstadoNearby get estado => _estado;
  Stream<EstadoNearby> get estados => _estados.stream;

  DateTime get _ahora => _reloj().toUtc();

  void _emitir(EstadoNearby e) {
    _estado = e;
    if (!_estados.isClosed) _estados.add(e);
  }

  void _par(String endpointId, ParNearby Function(ParNearby?) cambio) {
    final pares = {..._estado.pares};
    pares[endpointId] = cambio(pares[endpointId]);
    _emitir(_estado.copia(pares: pares));
  }

  void _quitar(String endpointId) {
    final pares = {..._estado.pares}..remove(endpointId);
    _ventanas.remove(endpointId);
    _rechazos.remove(endpointId);
    _emitir(_estado.copia(pares: pares));
  }

  // ---- ciclo de vida ------------------------------------------------------

  Future<void> iniciar() async {
    if (_estado.activo) return;
    await almacen.purgarCaducados(_ahora);
    final yo = _yo ??= await almacen.idDispositivo(_ahora);
    final alias = 'Ayni-${yo.substring(0, 4).toUpperCase()}';
    _sub ??= transporte.eventos.listen(_alEvento);
    try {
      await transporte.iniciar(alias);
      _emitir(
        _estado.copia(
          activo: true,
          alias: alias,
          pares: const {},
          limpiarError: true,
        ),
      );
    } catch (e) {
      _emitir(_estado.copia(activo: false, error: '$e'));
      rethrow;
    }
  }

  Future<void> detener() async {
    await transporte.detener();
    _ventanas.clear();
    _rechazos.clear();
    _envios.clear();
    _emitir(const EstadoNearby());
  }

  Future<void> cerrar() async {
    await _sub?.cancel();
    _sub = null;
    await _estados.close();
  }

  // ---- acciones del usuario -----------------------------------------------

  Future<void> conectar(String endpointId) async {
    final par = _estado.pares[endpointId];
    if (par == null || par.fase != FasePar.encontrado) return;
    _par(endpointId, (p) => p!.copia(fase: FasePar.solicitando));
    try {
      await transporte.solicitarConexion(_estado.alias!, endpointId);
    } catch (e) {
      _par(endpointId, (p) => p!.copia(fase: FasePar.encontrado));
      _emitir(_estado.copia(error: '$e'));
    }
  }

  /// El usuario comparó el código en ambos teléfonos y coincide.
  Future<void> aceptar(String endpointId) async {
    final par = _estado.pares[endpointId];
    if (par == null || par.fase != FasePar.porConfirmar) return;
    _par(endpointId, (p) => p!.copia(fase: FasePar.aceptado));
    await transporte.aceptar(endpointId);
  }

  Future<void> rechazar(String endpointId) async {
    await transporte.rechazar(endpointId);
    if (!_estado.pares.containsKey(endpointId)) return;
    _par(endpointId, (p) => p!.copia(fase: FasePar.encontrado));
  }

  Future<void> desconectar(String endpointId) async {
    await transporte.desconectar(endpointId);
    _quitar(endpointId);
  }

  /// Registra la autorización del autor para compartir [sos] con teléfonos
  /// cercanos y lo envía a los que ya estén listos. Viaja SOLO categoría,
  /// urgencia, zona aproximada (~1 km) y, si el autor la escribe aquí, una
  /// descripción corta sin teléfonos. Nunca fotos ni coordenadas exactas.
  Future<String> compartirSos(
    ReporteSosLocal sos, {
    String? descripcion,
  }) async {
    final yo = _yo ??= await almacen.idDispositivo(_ahora);
    final fila = await almacen.autorizarSos(
      sos: sos,
      idMensaje: _nuevoId(),
      origen: yo,
      ahora: _ahora,
      descripcion: descripcion,
    );
    for (final p in _estado.pares.values) {
      if (p.fase == FasePar.listo) unawaited(_enviarPendientes(p.endpointId));
    }
    return fila.id;
  }

  Future<void> dejarDeCompartir(String idMensaje) =>
      almacen.retirarSos(idMensaje);

  // ---- eventos del transporte ---------------------------------------------

  Future<void> _alEvento(EventoTransporte ev) async {
    switch (ev) {
      case EndpointEncontrado(:final endpointId, :final alias):
        _par(
          endpointId,
          (p) =>
              p ??
              ParNearby(
                endpointId: endpointId,
                alias: alias,
                fase: FasePar.encontrado,
              ),
        );
      case EndpointPerdido(:final endpointId):
        final p = _estado.pares[endpointId];
        if (p != null && p.fase == FasePar.encontrado) _quitar(endpointId);
      case ConexionIniciada(
        :final endpointId,
        :final alias,
        :final codigo,
        :final entrante,
      ):
        _par(
          endpointId,
          (p) =>
              (p ??
                      ParNearby(
                        endpointId: endpointId,
                        alias: alias,
                        fase: FasePar.porConfirmar,
                      ))
                  .copia(
                    fase: FasePar.porConfirmar,
                    codigo: codigo,
                    entrante: entrante,
                    alias: alias,
                  ),
        );
      case ConexionResultado(:final endpointId, :final conectado):
        if (!conectado) {
          if (_estado.pares.containsKey(endpointId)) {
            _par(endpointId, (p) => p!.copia(fase: FasePar.encontrado));
          }
          return;
        }
        final previo = _estado.pares[endpointId];
        // Solo cuenta si pasó por la confirmación del código.
        if (previo == null || previo.fase != FasePar.aceptado) return;
        _par(endpointId, (p) => p!.copia(fase: FasePar.conectado));
        await _enviar(endpointId, _mensaje(TipoMensaje.hola, const {}, ttlAck));
      case Desconectado(:final endpointId):
        _quitar(endpointId);
      case BytesRecibidos(:final endpointId, :final bytes):
        await _alRecibir(endpointId, bytes);
      case ErrorTransporte(:final mensaje):
        _emitir(_estado.copia(error: mensaje));
    }
  }

  bool _dentroDeLimite(String endpointId) {
    final ahora = _ahora;
    final v = _ventanas.putIfAbsent(endpointId, () => [])
      ..removeWhere((t) => ahora.difference(t) > const Duration(minutes: 1))
      ..add(ahora);
    return v.length <= maxMensajesPorMinuto;
  }

  Future<void> _rechazo(String endpointId) async {
    final n = (_rechazos[endpointId] ?? 0) + 1;
    _rechazos[endpointId] = n;
    if (n >= maxRechazosAntesDeCortar) await desconectar(endpointId);
  }

  Future<void> _alRecibir(String endpointId, Uint8List bytes) async {
    final par = _estado.pares[endpointId];
    // Solo se escucha a conexiones que el usuario aceptó.
    if (par == null ||
        (par.fase != FasePar.conectado && par.fase != FasePar.listo)) {
      return;
    }
    if (!_dentroDeLimite(endpointId)) return _rechazo(endpointId);
    final MensajeNearby m;
    try {
      m = decodificarMensaje(bytes, ahora: _ahora);
    } on ErrorProtocolo catch (e) {
      final id = e.idMensaje;
      if (id != null && par.fase == FasePar.listo) {
        await _ack(
          endpointId,
          id,
          e.motivo == MotivoRechazo.caducado
              ? ResultadoAck.caducado
              : ResultadoAck.rechazado,
        );
      }
      return _rechazo(endpointId);
    }

    switch (m.tipo) {
      case TipoMensaje.hola:
        if (m.origen == _yo) return _rechazo(endpointId);
        // Otro endpoint ya listo con el mismo id = suplantación o duplicado.
        final usado = _estado.pares.values.any(
          (p) => p.endpointId != endpointId && p.dispositivo == m.origen,
        );
        if (usado) return _rechazo(endpointId);
        _par(
          endpointId,
          (p) => p!.copia(fase: FasePar.listo, dispositivo: m.origen),
        );
        await _enviarPendientes(endpointId);
      case TipoMensaje.sos:
        // v1 es directa: el SOS debe venir del teléfono conectado.
        if (par.fase != FasePar.listo || m.origen != par.dispositivo) {
          if (par.fase == FasePar.listo) {
            await _ack(endpointId, m.id, ResultadoAck.rechazado);
          }
          return _rechazo(endpointId);
        }
        final r = await almacen.guardarEntrante(m, _ahora);
        await _ack(endpointId, m.id, r);
      case TipoMensaje.ack:
        final ref = m.datos['ref']! as String;
        final r = ResultadoAck.deNombre(m.datos['r']! as String)!;
        if (par.fase != FasePar.listo ||
            m.origen != par.dispositivo ||
            !await almacen.esSaliente(ref)) {
          return _rechazo(endpointId);
        }
        await almacen.marcarEntrega(
          ref,
          par.dispositivo!,
          r.recibido ? EstadoEntrega.confirmado : EstadoEntrega.rechazado,
          _ahora,
        );
    }
  }

  // ---- envío ----------------------------------------------------------------

  MensajeNearby _mensaje(
    TipoMensaje tipo,
    Map<String, Object?> datos,
    Duration ttl, {
    String? id,
    DateTime? creado,
    DateTime? expira,
  }) {
    final ahora = _ahora;
    return MensajeNearby(
      tipo: tipo,
      id: id ?? _nuevoId(),
      origen: _yo!,
      creadoEn: creado ?? ahora,
      expiraEn: expira ?? ahora.add(ttl),
      datos: datos,
    );
  }

  Future<ResultadoEnvio> _enviar(String endpointId, MensajeNearby m) =>
      transporte.enviar(endpointId, m.codificar());

  Future<void> _ack(String endpointId, String ref, ResultadoAck r) => _enviar(
    endpointId,
    _mensaje(TipoMensaje.ack, {'ref': ref, 'r': r.name}, ttlAck),
  );

  /// Envía, de a uno, los SOS autorizados que este teléfono aún no
  /// confirmó. Serializado por endpoint.
  Future<void> _enviarPendientes(String endpointId) {
    final previo = _envios[endpointId] ?? Future<void>.value();
    final siguiente = previo.then((_) => _enviarPendientesAhora(endpointId));
    _envios[endpointId] = siguiente.catchError((Object _) {});
    return siguiente;
  }

  Future<void> _enviarPendientesAhora(String endpointId) async {
    final par = _estado.pares[endpointId];
    final disp = par?.dispositivo;
    if (par == null || par.fase != FasePar.listo || disp == null) return;
    for (final f in await almacen.pendientesPara(disp, _ahora)) {
      if (_estado.pares[endpointId]?.fase != FasePar.listo) return;
      final m = _mensaje(
        TipoMensaje.sos,
        (jsonDecode(f.datos) as Map).cast<String, Object?>(),
        ttlSos,
        id: f.id,
        creado: f.creadoEn.toUtc(),
        expira: f.expiraEn.toUtc(),
      );
      await almacen.marcarEntrega(
        f.id,
        disp,
        EstadoEntrega.pendiente,
        _ahora,
        sumarIntento: true,
      );
      final r = await _enviar(endpointId, m);
      if (r == ResultadoEnvio.transferido) {
        await almacen.marcarEntrega(f.id, disp, EstadoEntrega.enviado, _ahora);
      }
    }
  }
}
