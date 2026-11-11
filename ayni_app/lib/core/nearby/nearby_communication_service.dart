import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:uuid/uuid.dart';

import '../db/ayni_database.dart';
import 'almacen_nearby.dart';
import 'extension_nearby.dart';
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

/// Lo que se le muestra a la persona, en este orden de prioridad.
enum FaseNearby {
  /// Nearby apagado: no se anuncia ni se busca.
  desactivado,

  /// Encendido, sin ningún teléfono conectado todavía.
  buscando,

  /// Al menos un teléfono conectado y presentado (listo para SOS).
  conectado,

  /// Enviando SOS ahora mismo a un teléfono conectado.
  transmitiendo,
}

class EstadoNearby {
  const EstadoNearby({
    this.activo = false,
    this.alias,
    this.pares = const {},
    this.error,
    this.buscando = false,
    this.transmitiendo = 0,
  });

  final bool activo;

  /// La búsqueda (discovery) está encendida. Se pausa sola mientras haya un
  /// teléfono listo, para ahorrar batería; el anuncio sigue.
  final bool buscando;

  /// Envíos de SOS en curso.
  final int transmitiendo;

  /// Nombre visible de este teléfono (`Ayni-XXXX`); nunca el nombre real.
  final String? alias;
  final Map<String, ParNearby> pares;
  final String? error;

  int get conectados =>
      pares.values.where((p) => p.fase == FasePar.listo).length;

  FaseNearby get fase {
    if (!activo) return FaseNearby.desactivado;
    if (transmitiendo > 0) return FaseNearby.transmitiendo;
    if (conectados > 0) return FaseNearby.conectado;
    return FaseNearby.buscando;
  }

  EstadoNearby copia({
    bool? activo,
    String? alias,
    Map<String, ParNearby>? pares,
    String? error,
    bool limpiarError = false,
    bool? buscando,
    int? transmitiendo,
  }) => EstadoNearby(
    activo: activo ?? this.activo,
    alias: alias ?? this.alias,
    pares: pares ?? this.pares,
    error: limpiarError ? null : (error ?? this.error),
    buscando: buscando ?? this.buscando,
    transmitiendo: transmitiendo ?? this.transmitiendo,
  );
}

/// Límites ante teléfonos ajenos (inundación o mensajes basura).
const int maxMensajesPorMinuto = 30;
const int maxRechazosAntesDeCortar = 10;
const Duration ttlAck = Duration(hours: 1);

/// Paquetes por minuto que acepta la extensión (mensajes entre vecinos):
/// inventarios, lotes y confirmaciones son más que los SOS.
const int maxExtensionPorMinuto = 120;

/// Intentos de enviar `hola` si el transporte no confirma la transferencia.
const int intentosHola = 3;

/// Bytes que se guardan mientras se espera el ConexionResultado (ver
/// [NearbyCommunicationService._alRecibir]).
const int maxBuferPrevio = 8;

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

  /// Bytes llegados en fase `aceptado`: el plugin solo entrega datos de una
  /// conexión que ambos aceptaron, pero puede hacerlo antes del callback de
  /// resultado. Se procesan al pasar a `conectado`.
  final _buferPrevio = <String, List<Uint8List>>{};

  /// Paquetes de la extensión llegados antes del `hola` v1 del otro: se le
  /// entregan cuando el teléfono queda listo.
  final _buferExtension = <String, List<Uint8List>>{};
  final _ventanasExtension = <String, List<DateTime>>{};
  ExtensionNearby? _extension;

  /// Conecta «Mensajes sin internet» (u otra extensión). Solo una.
  void conectarExtension(ExtensionNearby e) => _extension = e;

  /// El usuario pidió «buscar más teléfonos»: no se pausa la búsqueda hasta
  /// que se conecte uno nuevo.
  bool _busquedaManual = false;

  EstadoNearby get estado => _estado;
  Stream<EstadoNearby> get estados => _estados.stream;

  DateTime get _ahora => _reloj().toUtc();

  void _emitir(EstadoNearby e) {
    _estado = e;
    if (!_estados.isClosed) _estados.add(e);
  }

  void _par(String endpointId, ParNearby Function(ParNearby?) cambio) {
    final pares = {..._estado.pares};
    final antes = pares[endpointId]?.fase;
    pares[endpointId] = cambio(pares[endpointId]);
    if (antes != FasePar.listo && pares[endpointId]!.fase == FasePar.listo) {
      _busquedaManual = false;
    }
    _emitir(_estado.copia(pares: pares));
    _ajustarBusqueda();
  }

  void _quitar(String endpointId) {
    final pares = {..._estado.pares}..remove(endpointId);
    _buferPrevio.remove(endpointId);
    _buferExtension.remove(endpointId);
    _ventanas.remove(endpointId);
    _ventanasExtension.remove(endpointId);
    _rechazos.remove(endpointId);
    _extension?.alSalir(endpointId);
    _emitir(_estado.copia(pares: pares));
    _ajustarBusqueda();
  }

  /// Ahorro de batería: buscar solo mientras no haya ningún teléfono listo.
  /// Con uno conectado se sigue ANUNCIANDO, así que otros pueden conectarse
  /// con este teléfono (P2P_CLUSTER acepta conexiones entrantes).
  void _ajustarBusqueda() {
    final e = _estado;
    if (!e.activo || e.alias == null) return;
    final debeBuscar = _busquedaManual || e.conectados == 0;
    if (debeBuscar == e.buscando) return;
    _emitir(e.copia(buscando: debeBuscar));
    final f = debeBuscar
        ? transporte.reanudarBusqueda(e.alias!)
        : transporte.pausarBusqueda();
    unawaited(
      f.catchError((Object err) {
        // No se pudo cambiar: se refleja lo real (sigue como estaba).
        if (_estado.activo) {
          _emitir(_estado.copia(buscando: !debeBuscar, error: '$err'));
        }
      }),
    );
  }

  /// Vuelve a buscar aunque ya haya teléfonos conectados.
  void buscarMas() {
    if (!_estado.activo) return;
    _busquedaManual = true;
    _ajustarBusqueda();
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
      _busquedaManual = false;
      _emitir(
        _estado.copia(
          activo: true,
          alias: alias,
          pares: const {},
          limpiarError: true,
          buscando: true,
          transmitiendo: 0,
        ),
      );
    } catch (e) {
      _emitir(_estado.copia(activo: false, error: '$e'));
      rethrow;
    }
  }

  Future<void> detener() async {
    await transporte.detener();
    _busquedaManual = false;
    for (final id in _estado.pares.keys) {
      _extension?.alSalir(id);
    }
    _ventanas.clear();
    _ventanasExtension.clear();
    _rechazos.clear();
    _envios.clear();
    _buferPrevio.clear();
    _buferExtension.clear();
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
    try {
      await transporte.aceptar(endpointId);
    } catch (e) {
      // Sin esto el par quedaba en «aceptado» para siempre.
      if (_estado.pares[endpointId]?.fase == FasePar.aceptado) {
        _par(endpointId, (p) => p!.copia(fase: FasePar.porConfirmar));
      }
      _emitir(_estado.copia(error: '$e'));
    }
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
          _buferPrevio.remove(endpointId);
          if (_estado.pares.containsKey(endpointId)) {
            _par(endpointId, (p) => p!.copia(fase: FasePar.encontrado));
          }
          return;
        }
        final previo = _estado.pares[endpointId];
        // Solo cuenta si pasó por la confirmación del código.
        if (previo == null || previo.fase != FasePar.aceptado) return;
        _par(endpointId, (p) => p!.copia(fase: FasePar.conectado));
        // El hola se encola primero; lo que llegó antes se procesa después.
        final hola = _enviarHola(endpointId);
        for (final b
            in _buferPrevio.remove(endpointId) ?? const <Uint8List>[]) {
          await _alRecibir(endpointId, b);
        }
        await hola;
      case Desconectado(:final endpointId):
        _quitar(endpointId);
      case BytesRecibidos(:final endpointId, :final bytes):
        await _alRecibir(endpointId, bytes);
      case ErrorTransporte(:final mensaje):
        _emitir(_estado.copia(error: mensaje));
    }
  }

  bool _dentroDeLimite(
    String endpointId, {
    Map<String, List<DateTime>>? ventanas,
    int maximo = maxMensajesPorMinuto,
  }) {
    final ahora = _ahora;
    final v = (ventanas ?? _ventanas).putIfAbsent(endpointId, () => [])
      ..removeWhere((t) => ahora.difference(t) > const Duration(minutes: 1))
      ..add(ahora);
    return v.length <= maximo;
  }

  /// Paquete de la extensión: con su propio límite y solo de teléfonos
  /// listos (antes de eso se guarda, como mucho [maxBuferPrevio]).
  Future<void> _alRecibirExtension(
    ExtensionNearby ext,
    String endpointId,
    ParNearby par,
    Uint8List bytes,
  ) async {
    if (!_dentroDeLimite(
      endpointId,
      ventanas: _ventanasExtension,
      maximo: maxExtensionPorMinuto,
    )) {
      return _rechazo(endpointId);
    }
    final disp = par.dispositivo;
    if (par.fase != FasePar.listo || disp == null) {
      final b = _buferExtension.putIfAbsent(endpointId, () => []);
      if (b.length < maxBuferPrevio) b.add(bytes);
      return;
    }
    if (!await ext.alRecibir(endpointId, disp, bytes)) {
      return _rechazo(endpointId);
    }
  }

  Future<void> _avisarListo(String endpointId, String disp) async {
    final ext = _extension;
    if (ext == null) return;
    await ext.alListo(endpointId, disp);
    for (final b in _buferExtension.remove(endpointId) ?? const <Uint8List>[]) {
      final par = _estado.pares[endpointId];
      if (par == null) return;
      await _alRecibirExtension(ext, endpointId, par, b);
    }
  }

  Future<void> _rechazo(String endpointId) async {
    final n = (_rechazos[endpointId] ?? 0) + 1;
    _rechazos[endpointId] = n;
    if (n >= maxRechazosAntesDeCortar) await desconectar(endpointId);
  }

  Future<void> _alRecibir(String endpointId, Uint8List bytes) async {
    final par = _estado.pares[endpointId];
    if (par != null && par.fase == FasePar.aceptado) {
      final b = _buferPrevio.putIfAbsent(endpointId, () => []);
      if (b.length < maxBuferPrevio) b.add(bytes);
      return;
    }
    // Solo se escucha a conexiones que el usuario aceptó.
    if (par == null ||
        (par.fase != FasePar.conectado && par.fase != FasePar.listo)) {
      return;
    }
    final ext = _extension;
    if (ext != null && ext.reconoce(bytes)) {
      return _alRecibirExtension(ext, endpointId, par, bytes);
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
        await _avisarListo(endpointId, m.origen);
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

  /// Presentación con reintento: sin `hola` el otro teléfono nunca pasa a
  /// «listo» y no podría intercambiar SOS.
  Future<void> _enviarHola(String endpointId) async {
    for (var i = 0; i < intentosHola; i++) {
      final f = _estado.pares[endpointId]?.fase;
      if (f != FasePar.conectado && f != FasePar.listo) return;
      final r = await _enviar(
        endpointId,
        _mensaje(TipoMensaje.hola, const {}, ttlAck),
      );
      if (r == ResultadoEnvio.transferido) return;
    }
  }

  Future<ResultadoEnvio> _enviar(String endpointId, MensajeNearby m) =>
      transporte.enviar(endpointId, m.codificar());

  Future<void> _ack(String endpointId, String ref, ResultadoAck r) => _enviar(
    endpointId,
    _mensaje(TipoMensaje.ack, {'ref': ref, 'r': r.name}, ttlAck),
  );

  /// Envía bytes de la extensión a un teléfono listo, en la misma fila que
  /// los SOS (detrás de los que ya estén por salir). `true` si Nearby
  /// informó que llegaron; nunca significa que el otro los procesó.
  Future<bool> enviarExtension(String endpointId, Uint8List bytes) {
    final hecho = Completer<bool>();
    final previo = _envios[endpointId] ?? Future<void>.value();
    final siguiente = previo.then((_) async {
      if (_estado.pares[endpointId]?.fase != FasePar.listo) {
        hecho.complete(false);
        return;
      }
      final r = await transporte.enviar(endpointId, bytes);
      hecho.complete(r == ResultadoEnvio.transferido);
    });
    _envios[endpointId] = siguiente.catchError((Object _) {
      if (!hecho.isCompleted) hecho.complete(false);
    });
    return hecho.future;
  }

  /// Teléfonos listos ahora mismo (endpoint → dispositivo).
  Map<String, String> get listos => {
    for (final p in _estado.pares.values)
      if (p.fase == FasePar.listo && p.dispositivo != null)
        p.endpointId: p.dispositivo!,
  };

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
    final pendientes = await almacen.pendientesPara(disp, _ahora);
    if (pendientes.isEmpty) return;
    _emitir(_estado.copia(transmitiendo: _estado.transmitiendo + 1));
    try {
      await _enviarLista(endpointId, disp, pendientes);
    } finally {
      if (_estado.activo) {
        _emitir(_estado.copia(transmitiendo: _estado.transmitiendo - 1));
      }
    }
  }

  Future<void> _enviarLista(
    String endpointId,
    String disp,
    List<MensajeNearbyFila> pendientes,
  ) async {
    for (final f in pendientes) {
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
