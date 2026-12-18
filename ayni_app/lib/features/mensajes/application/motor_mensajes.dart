import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show OrderingTerm, Value;
import 'package:uuid/uuid.dart';

import '../../../core/db/ayni_database.dart';
import '../../../core/nearby/extension_nearby.dart';
import '../../../core/nearby/nearby_communication_service.dart';
import '../../../core/nearby/protocolo_nearby.dart' show recortarSeguro;
import '../data/almacen_mensajes.dart';
import '../data/canal_mensajes.dart';
import '../data/relevo_sobres.dart';
import '../domain/cripto_mensajes.dart';
import '../domain/protocolo_mensajes.dart';
import '../domain/sobres.dart';

/// Con menos batería que esto, «Cuidar mi batería» deja de llevar sobres.
const int bateriaMinima = 20;

/// Un lote no pasa de esto (Nearby admite mucho más; así no se traba).
const int bytesPorLote = 24 * 1024;

/// Alguien cercano que tocó «Agregar contacto de confianza» y mostró su
/// código. Solo vive en memoria.
class CandidatoContacto {
  const CandidatoContacto({
    required this.dispositivo,
    required this.nombre,
    required this.llave,
    required this.visto,
  });
  final String dispositivo;
  final String nombre;
  final LlavePublica llave;
  final DateTime visto;
}

/// «Volvió el internet»: lo que salió y lo que entregaste por otros.
class ResumenVuelta {
  const ResumenVuelta({
    required this.en,
    this.enviados = 0,
    this.entregados = const [],
    this.ajenos = 0,
  });

  final DateTime en;

  /// Mensajes propios que estaban esperando y se subieron.
  final int enviados;

  /// Mensajes que se supo que llegaron gracias a internet.
  final List<({String nombre, DateTime en})> entregados;

  /// Sobres de vecinos entregados o subidos desde el último resumen.
  final int ajenos;

  bool get vacio => enviados == 0 && entregados.isEmpty && ajenos == 0;

  String aJson() => jsonEncode({
    'en': en.toUtc().toIso8601String(),
    'n': enviados,
    'a': ajenos,
    'e': [
      for (final e in entregados)
        {'n': e.nombre, 'en': e.en.toUtc().toIso8601String()},
    ],
  });

  static ResumenVuelta? deJson(String? t) {
    if (t == null) return null;
    try {
      final j = jsonDecode(t) as Map<String, Object?>;
      return ResumenVuelta(
        en: DateTime.parse(j['en']! as String),
        enviados: j['n']! as int,
        ajenos: j['a']! as int,
        entregados: [
          for (final e in (j['e']! as List).cast<Map<String, Object?>>())
            (nombre: e['n']! as String, en: DateTime.parse(e['en']! as String)),
        ],
      );
    } on Object {
      return null;
    }
  }
}

class _Par {
  _Par(this.dispositivo);
  final String dispositivo;

  /// Etiqueta que dijo tener (en `hola`). Sin verificar.
  String? etiqueta;
  bool lleva = false;

  /// Ids que el otro ya tiene (por su inventario, por un lote o un ack).
  final conocidos = <String>{};

  /// Sobres ofrecidos esperando ack → copias que se le dieron.
  final ofrecidos = <String, int>{};
}

/// «Mensajes sin internet» (flujo 11).
///
/// - Privados: solo con contactos de confianza, sellados de punta a punta.
///   Salen por internet si hay (buzón de Supabase) y, a la vez, por la red
///   cercana: directo al destinatario si está conectado o a vecinos que
///   llevan mensajes, con «rocía y espera» ([copiasIniciales] copias; quien
///   lleva varias le pasa la mitad a otro que lleva).
/// - Barrio: público, firmado, hasta [maxSaltosBarrio] saltos y [ttlBarrio].
///   No pasa por el servidor (no tiene moderación).
/// - El destinatario responde con un recibo firmado: solo eso marca
///   «Entregado».
class MotorMensajes implements ExtensionNearby {
  MotorMensajes({
    required this.almacen,
    required this.servicio,
    required this.relevo,
    required this.nativo,
    required this._miDispositivo,
    DateTime Function()? reloj,
    String Function()? nuevoId,
  }) : _reloj = reloj ?? DateTime.now,
       _nuevoId = nuevoId ?? const Uuid().v4;

  final AlmacenMensajes almacen;
  final NearbyCommunicationService servicio;
  final RelevoSobres relevo;
  final NativoMensajes nativo;
  final Future<String> Function() _miDispositivo;
  final DateTime Function() _reloj;
  final String Function() _nuevoId;

  final _pares = <String, _Par>{};
  final _candidatos = <String, CandidatoContacto>{};
  final _cambiosCandidatos =
      StreamController<List<CandidatoContacto>>.broadcast();
  final _cambiosCerca = StreamController<Set<String>>.broadcast();
  Future<void> _fila = Future<void>.value();
  Future<IdentidadMensajes>? _yo;
  String? _dispositivo;

  /// Avisa que hay algo para subir (la app pide una sincronización).
  void Function()? alHaberQueSubir;

  DateTime get _ahora => _reloj().toUtc();

  /// Todo lo que toca la base o el estado de los pares va en fila: llegan
  /// paquetes de varios teléfonos a la vez.
  Future<T> _serie<T>(Future<T> Function() f) {
    final r = _fila.then((_) => f());
    _fila = r.then<void>((_) {}, onError: (Object _) {});
    return r;
  }

  Future<IdentidadMensajes> identidad() =>
      _yo ??= almacen.identidad(_ahora).catchError((Object e) {
        _yo = null;
        throw e;
      });

  Future<String> _disp() async => _dispositivo ??= await _miDispositivo();

  Future<String> miNombre() async =>
      await almacen.db.leerEstado(DatoSync.mensajesNombre) ?? 'Vecino';

  /// Guarda el nombre corto con que se firma en el barrio («Carlos M.»).
  Future<void> recordarNombre(String nombreCompleto) async {
    final n = nombreCorto(nombreCompleto);
    if (n.isEmpty) return;
    await almacen.db.guardarEstado(DatoSync.mensajesNombre, n, _ahora);
  }

  // ---- ajustes ----------------------------------------------------------------

  Stream<bool> vigilarLlevar() =>
      almacen.vigilarAjuste(DatoSync.mensajesLlevar, porDefecto: false);
  Stream<bool> vigilarCompartirInternet() => almacen.vigilarAjuste(
    DatoSync.mensajesCompartirInternet,
    porDefecto: false,
  );
  Stream<bool> vigilarCuidarBateria() =>
      almacen.vigilarAjuste(DatoSync.mensajesCuidarBateria, porDefecto: true);

  Future<void> fijarLlevar(bool v) async {
    await almacen.fijarAjuste(DatoSync.mensajesLlevar, v, _ahora);
    await _saludarATodos();
  }

  Future<void> fijarCompartirInternet(bool v) async {
    await almacen.fijarAjuste(DatoSync.mensajesCompartirInternet, v, _ahora);
    if (v) alHaberQueSubir?.call();
  }

  Future<void> fijarCuidarBateria(bool v) async {
    await almacen.fijarAjuste(DatoSync.mensajesCuidarBateria, v, _ahora);
    await _saludarATodos();
  }

  /// Lleva sobres de vecinos si la persona lo activó y, con «Cuidar mi
  /// batería», si le queda al menos [bateriaMinima] %.
  Future<bool> puedoLlevar() async {
    if (!await almacen.ajuste(DatoSync.mensajesLlevar, porDefecto: false)) {
      return false;
    }
    if (!await almacen.ajuste(
      DatoSync.mensajesCuidarBateria,
      porDefecto: true,
    )) {
      return true;
    }
    final b = await nativo.bateria();
    return b == null || b >= bateriaMinima;
  }

  Future<void> borrarLoQueLlevo() => _serie(almacen.borrarAjenos);

  // ---- contactos ----------------------------------------------------------------

  /// Etiquetas de los celulares conectados ahora (según su `hola`): sirve
  /// para decir «cerca de ti» en una conversación.
  Set<String> get etiquetasCerca => {
    for (final p in _pares.values) ?p.etiqueta,
  };

  Stream<Set<String>> get cerca async* {
    yield etiquetasCerca;
    yield* _cambiosCerca.stream;
  }

  void _avisarCerca() {
    if (!_cambiosCerca.isClosed) _cambiosCerca.add(etiquetasCerca);
  }

  Stream<List<CandidatoContacto>> get candidatos async* {
    yield candidatosAhora;
    yield* _cambiosCandidatos.stream;
  }

  List<CandidatoContacto> get candidatosAhora {
    final limite = _ahora.subtract(const Duration(minutes: 10));
    return [
      for (final c in _candidatos.values)
        if (c.visto.isAfter(limite)) c,
    ];
  }

  /// Muestra la llave propia a los teléfonos conectados (pantalla
  /// «Contacto de confianza»). Ellos la ven como candidato; solo se guarda
  /// si la persona confirma que los números coinciden.
  Future<int> presentarme() async {
    final yo = await identidad();
    final b = codificarPaquete(
      PaqueteSoy(nombre: await miNombre(), llave: yo.publica),
      dispositivo: await _disp(),
    );
    final listos = servicio.listos.keys.toList();
    await Future.wait([
      for (final ep in listos) servicio.enviarExtension(ep, b),
    ]);
    return listos.length;
  }

  /// Guarda un contacto de confianza. `null` si la llave es la propia.
  Future<ContactoConfianzaFila?> agregarContacto({
    required LlavePublica llave,
    required String nombre,
    required String verificadoCon,
  }) async {
    final yo = await identidad();
    if (llave == yo.publica) return null;
    final c = await almacen.guardarContacto(
      llave: llave,
      nombre: nombreCorto(nombre).isEmpty ? 'Contacto' : nombreCorto(nombre),
      verificadoCon: verificadoCon,
      ahora: _ahora,
    );
    // Sobres que llevaba para esta persona ahora pueden darse directo.
    unawaited(_empujarATodos());
    return c;
  }

  // ---- enviar ---------------------------------------------------------------------

  /// Sella un mensaje para un contacto. Sale por internet en la próxima
  /// sincronización y por la red cercana en cuanto haya alguien.
  Future<String> enviarPrivado(String huella, String texto) async {
    final limpio = recortarSeguro(texto.trim(), maxTextoPrivado);
    if (limpio.isEmpty) throw ArgumentError('Mensaje vacío');
    final id = await _serie(() async {
      final contacto = await almacen.contacto(huella);
      if (contacto == null) throw StateError('No es un contacto de confianza');
      final yo = await identidad();
      final ahora = _ahora;
      final id = _nuevoId();
      final sobre = sellarMensaje(
        yo: yo,
        para: LlavePublica.deTexto(contacto.llave),
        id: id,
        tipo: TipoContenido.texto,
        texto: limpio,
        ahora: ahora,
      );
      await almacen.db.transaction(() async {
        await almacen.guardarMensaje(
          MensajesChatCompanion.insert(
            id: id,
            canal: 'privado',
            contacto: Value(huella),
            direccion: 'saliente',
            texto: limpio,
            creadoEn: sobre.creado,
            expiraEn: sobre.expira,
          ),
        );
        await almacen.guardarSobre(
          sobre: sobre,
          copias: copiasIniciales,
          propio: true,
          ahora: ahora,
        );
      });
      return id;
    });
    alHaberQueSubir?.call();
    unawaited(_empujarATodos());
    return id;
  }

  /// Publica en el canal del barrio (sin teléfonos; firmado).
  Future<String> enviarBarrio(String texto) async {
    final id = await _serie(() async {
      final yo = await identidad();
      final ahora = _ahora;
      final m = MensajeBarrio.crear(
        yo: yo,
        id: _nuevoId(),
        nombre: await miNombre(),
        texto: texto,
        ahora: ahora,
      );
      if (m.texto.isEmpty) throw ArgumentError('Mensaje vacío');
      await almacen.guardarMensaje(
        MensajesChatCompanion.insert(
          id: m.id,
          canal: 'barrio',
          direccion: 'saliente',
          autor: Value(m.nombre),
          texto: m.texto,
          creadoEn: m.creado,
          expiraEn: m.expira,
          estado: const Value('en_camino'),
          firmado: Value(m.textoJson),
          leido: const Value(true),
        ),
      );
      await almacen.marcarVisto(m.id, ahora);
      return m.id;
    });
    unawaited(_empujarATodos());
    return id;
  }

  Future<void> borrarMensaje(String id) =>
      _serie(() => almacen.borrarMensaje(id));

  // ---- red cercana -----------------------------------------------------------

  @override
  bool reconoce(Uint8List bytes) => pareceV2(bytes);

  @override
  Future<void> alListo(String endpointId, String dispositivo) async {
    _pares[endpointId] = _Par(dispositivo);
    await _serie(() => almacen.purgar(_ahora));
    await _saludar(endpointId);
  }

  @override
  void alSalir(String endpointId) {
    if (_pares.remove(endpointId) != null) _avisarCerca();
  }

  Future<void> _saludarATodos() async {
    for (final ep in [..._pares.keys]) {
      await _saludar(ep);
    }
  }

  Future<void> _saludar(String endpointId) async {
    final yo = await identidad();
    final b = codificarPaquete(
      PaqueteHola(etiqueta: yo.publica.etiqueta, lleva: await puedoLlevar()),
      dispositivo: await _disp(),
    );
    await servicio.enviarExtension(endpointId, b);
  }

  @override
  Future<bool> alRecibir(
    String endpointId,
    String dispositivo,
    Uint8List bytes,
  ) async {
    final PaqueteRecibido r;
    try {
      r = decodificarPaquete(bytes, ahora: _ahora);
    } on ErrorPaquete {
      return false;
    }
    if (r.dispositivo != dispositivo) return false;
    final par = _pares[endpointId] ??= _Par(dispositivo);
    switch (r.paquete) {
      case final PaqueteHola h:
        par
          ..etiqueta = h.etiqueta
          ..lleva = h.lleva;
        _avisarCerca();
        await _enviarInventario(endpointId);
      case final PaqueteInventario i:
        par.conocidos
          ..addAll(i.barrio)
          ..addAll(i.sobres);
        await _empujar(endpointId);
      case final PaqueteLote l:
        // Lo inválido o caducado de un lote se descarta sin castigar al
        // otro: sin internet los relojes pueden no coincidir.
        final nuevos = await _serie(() => _recibirLote(endpointId, par, l));
        if (nuevos) await _empujarATodos();
      case final PaqueteAck a:
        await _serie(() => _recibirAck(par, a));
      case final PaqueteSoy s:
        if (s.llave == (await identidad()).publica) return true;
        _candidatos[dispositivo] = CandidatoContacto(
          dispositivo: dispositivo,
          nombre: s.nombre,
          llave: s.llave,
          visto: _ahora,
        );
        if (!_cambiosCandidatos.isClosed) {
          _cambiosCandidatos.add(candidatosAhora);
        }
    }
    return true;
  }

  Future<void> _enviarInventario(String endpointId) async {
    final ids = await _serie(() async {
      final ahora = _ahora;
      final sobres = [
        for (final s in await almacen.sobresVigentes(ahora)) s.id,
      ];
      final barrio = [for (final m in await almacen.barrioVigente(ahora)) m.id];
      final vistos =
          await (almacen.db.select(almacen.db.mensajesVistos)
                ..orderBy([(t) => OrderingTerm.desc(t.expiraEn)])
                ..limit(maxInventario))
              .get();
      return (
        sobres: {
          ...sobres,
          ...vistos.map((v) => v.id),
        }.take(maxInventario).toList(),
        barrio: barrio.take(maxInventario).toList(),
      );
    });
    await servicio.enviarExtension(
      endpointId,
      codificarPaquete(
        PaqueteInventario(barrio: ids.barrio, sobres: ids.sobres),
        dispositivo: await _disp(),
      ),
    );
  }

  Future<void> _empujarATodos() async {
    for (final ep in [..._pares.keys]) {
      await _empujar(ep);
    }
  }

  /// Le da al otro lo que le falta: mensajes del barrio, sobres para él y,
  /// si lleva mensajes, la mitad de las copias de los demás sobres.
  Future<void> _empujar(String endpointId) async {
    final lotes = await _serie(() async {
      final par = _pares[endpointId];
      if (par == null) return const <PaqueteLote>[];
      final ahora = _ahora;
      final barrio = <ItemBarrio>[];
      for (final f in await almacen.barrioVigente(ahora)) {
        if (par.conocidos.contains(f.id)) continue;
        final m = MensajeBarrio.deTexto(f.firmado!, ahora: ahora);
        if (m == null) continue;
        barrio.add(ItemBarrio(m, f.saltos));
        par.conocidos.add(f.id);
      }
      final sobres = <ItemSobre>[];
      if (par.etiqueta != null) {
        for (final f in await almacen.sobresVigentes(ahora)) {
          if (par.conocidos.contains(f.id)) continue;
          final int k;
          if (f.para == par.etiqueta) {
            k = 1;
          } else if (par.lleva && f.copias > 1) {
            k = f.copias ~/ 2;
          } else {
            continue;
          }
          final s = SobreSellado.deTexto(f.sobre, ahora: ahora);
          if (s == null) continue;
          sobres.add(ItemSobre(s, k));
          par.conocidos.add(f.id);
          par.ofrecidos[f.id] = k;
        }
      }
      return _armarLotes(barrio, sobres);
    });
    if (lotes.isEmpty) return;
    final disp = await _disp();
    for (final l in lotes) {
      await servicio.enviarExtension(
        endpointId,
        codificarPaquete(l, dispositivo: disp),
      );
    }
  }

  List<PaqueteLote> _armarLotes(List<ItemBarrio> b, List<ItemSobre> s) {
    final lotes = <PaqueteLote>[];
    var lb = <ItemBarrio>[], ls = <ItemSobre>[];
    var bytes = 0;
    void cerrar() {
      if (lb.isEmpty && ls.isEmpty) return;
      lotes.add(PaqueteLote(barrio: lb, sobres: ls));
      lb = [];
      ls = [];
      bytes = 0;
    }

    // Los sobres privados primero: el barrio es lo menos urgente.
    for (final i in s) {
      final t = i.sobre.texto.length + 16;
      if (lb.length + ls.length >= maxPorLote || bytes + t > bytesPorLote) {
        cerrar();
      }
      ls.add(i);
      bytes += t;
    }
    for (final i in b) {
      final t = i.mensaje.textoJson.length + 16;
      if (lb.length + ls.length >= maxPorLote || bytes + t > bytesPorLote) {
        cerrar();
      }
      lb.add(i);
      bytes += t;
    }
    cerrar();
    return lotes;
  }

  /// `true` si se guardó algo nuevo que haya que repartir.
  Future<bool> _recibirLote(String endpointId, _Par par, PaqueteLote l) async {
    final yo = await identidad();
    final miFirma = llaveFirmaDe(yo.publica);
    final ahora = _ahora;
    final ackB = <String>[], ackS = <String>[];
    var nuevos = false;
    for (final i in l.barrio) {
      final m = i.mensaje;
      par.conocidos.add(m.id);
      ackB.add(m.id);
      if (await almacen.visto(m.id)) continue;
      await almacen.marcarVisto(m.id, ahora);
      if (m.llaveFirma == miFirma) continue;
      await almacen.guardarMensaje(
        MensajesChatCompanion.insert(
          id: m.id,
          canal: 'barrio',
          direccion: 'entrante',
          autor: Value(m.nombre),
          texto: m.texto,
          creadoEn: m.creado,
          expiraEn: m.expira,
          estado: const Value('entregado'),
          recibidoEn: Value(ahora),
          firmado: Value(m.textoJson),
          saltos: Value(i.saltos + 1),
        ),
      );
      nuevos = true;
    }
    final llevo = l.sobres.isEmpty ? false : await puedoLlevar();
    for (final i in l.sobres) {
      final s = i.sobre;
      par.conocidos.add(s.id);
      if (await almacen.visto(s.id) || await almacen.sobre(s.id) != null) {
        ackS.add(s.id);
        continue;
      }
      if (s.para == yo.publica.etiqueta) {
        ackS.add(s.id);
        await _abrirParaMi(yo, s, via: 'cercana');
        nuevos = true;
      } else if (llevo) {
        await almacen.guardarSobre(
          sobre: s,
          copias: i.copias,
          propio: false,
          ahora: ahora,
          recibidoDe: par.dispositivo,
        );
        await almacen.recortarAjenos();
        ackS.add(s.id);
        nuevos = true;
        alHaberQueSubir?.call();
      }
      // Si no lleva mensajes, no confirma: el otro conserva sus copias.
    }
    if (ackB.isNotEmpty || ackS.isNotEmpty) {
      unawaited(
        _disp().then(
          (d) => servicio.enviarExtension(
            endpointId,
            codificarPaquete(
              PaqueteAck(barrio: ackB, sobres: ackS),
              dispositivo: d,
            ),
          ),
        ),
      );
    }
    return nuevos;
  }

  /// Abre un sobre para este teléfono. Solo se aceptan textos y recibos de
  /// contactos de confianza. Devuelve el id del mensaje propio que quedó
  /// entregado (si era un recibo).
  Future<String?> _abrirParaMi(
    IdentidadMensajes yo,
    SobreSellado s, {
    required String via,
  }) async {
    final ahora = _ahora;
    await almacen.marcarVisto(s.id, ahora);
    final c = abrirSobre(s, yo);
    if (c == null) return null;
    final contacto = await almacen.contacto(c.de.huella);
    if (contacto == null) return null;
    switch (c.tipo) {
      case TipoContenido.texto:
        await almacen.guardarMensaje(
          MensajesChatCompanion.insert(
            id: s.id,
            canal: 'privado',
            contacto: Value(contacto.huella),
            direccion: 'entrante',
            texto: c.texto!,
            creadoEn: s.creado,
            expiraEn: s.expira,
            estado: const Value('entregado'),
            recibidoEn: Value(ahora),
            entregadoPor: Value(via),
          ),
        );
        final recibo = sellarMensaje(
          yo: yo,
          para: c.de,
          id: _nuevoId(),
          tipo: TipoContenido.recibo,
          ref: s.id,
          ahora: ahora,
        );
        await almacen.guardarSobre(
          sobre: recibo,
          copias: copiasIniciales,
          propio: true,
          ahora: ahora,
        );
        await almacen.marcarVisto(recibo.id, ahora);
        alHaberQueSubir?.call();
        return null;
      case TipoContenido.recibo:
        final m = await almacen.mensaje(c.ref!);
        if (m == null ||
            m.direccion != 'saliente' ||
            m.contacto != contacto.huella ||
            m.estado == 'entregado') {
          return null;
        }
        await almacen.actualizarMensaje(
          m.id,
          MensajesChatCompanion(
            estado: const Value('entregado'),
            entregadoEn: Value(ahora),
            entregadoPor: Value(via),
          ),
        );
        // Ya llegó: nadie más necesita llevar la copia propia.
        await almacen.quitarSobre(m.id);
        return m.id;
    }
  }

  Future<void> _recibirAck(_Par par, PaqueteAck a) async {
    final ahora = _ahora;
    for (final id in a.barrio) {
      par.conocidos.add(id);
      final m = await almacen.mensaje(id);
      if (m != null) {
        await almacen.registrarEntrega(id, par.dispositivo, 'vecino', ahora);
      }
    }
    for (final id in a.sobres) {
      par.conocidos.add(id);
      final k = par.ofrecidos.remove(id);
      if (k == null) continue;
      final s = await almacen.sobre(id);
      if (s == null) continue;
      if (s.para == par.etiqueta) {
        // Llegó al celular de su destinatario (según lo que él dijo).
        await almacen.registrarEntrega(
          id,
          par.dispositivo,
          s.propio ? 'destinatario' : 'llevado',
          ahora,
        );
        if (!s.propio) await almacen.quitarSobre(id);
      } else {
        await almacen.registrarEntrega(id, par.dispositivo, 'portador', ahora);
        await almacen.fijarCopias(id, (s.copias - k).clamp(1, copiasIniciales));
      }
      if (s.propio) await _enCamino(id);
    }
  }

  Future<void> _enCamino(String id) async {
    final m = await almacen.mensaje(id);
    if (m != null && m.estado == 'guardado') {
      await almacen.actualizarMensaje(
        id,
        const MensajesChatCompanion(estado: Value('en_camino')),
      );
    }
  }

  // ---- internet -------------------------------------------------------------------

  /// Tarea de la sincronización en línea (después de los SOS): recoge los
  /// sobres propios del buzón, sube los que esperaban y, si la persona
  /// eligió «Compartir mi internet», los de vecinos.
  Future<ResumenVuelta?> sincronizarEnLinea() => _serie(() async {
    final yo = await identidad();
    final etiqueta = yo.publica.etiqueta;
    var ahora = _ahora;
    await almacen.purgar(ahora);
    final anterior = ResumenVuelta.deJson(
      await almacen.db.leerEstado(DatoSync.mensajesResumen),
    );

    // 1. Lo que dejaron para mí.
    final entregados = <({String nombre, DateTime en})>[];
    final remotos = await relevo.recoger([etiqueta]);
    for (final r in remotos) {
      final s = SobreSellado.deTexto(r.sobre, ahora: ahora);
      if (s == null || s.id != r.id || s.para != etiqueta) continue;
      if (await almacen.visto(s.id)) continue;
      final ref = await _abrirParaMi(yo, s, via: 'internet');
      if (ref != null) {
        final m = await almacen.mensaje(ref);
        final c = m?.contacto == null
            ? null
            : await almacen.contacto(m!.contacto!);
        entregados.add((nombre: c?.nombre ?? 'Contacto', en: _ahora));
      }
    }
    if (remotos.isNotEmpty) {
      await relevo.borrar([for (final r in remotos) r.id], [etiqueta]);
    }

    // 2. Lo propio que esperaba (mensajes y recibos).
    ahora = _ahora;
    var enviados = 0;
    final propios = await almacen.porSubir(ahora, ajenos: false);
    for (var i = 0; i < propios.length; i += 50) {
      final tanda = propios.skip(i).take(50).toList();
      await relevo.dejar([
        for (final s in tanda)
          (id: s.id, para: s.para, sobre: s.sobre, expira: s.expiraEn),
      ]);
      await almacen.marcarSubidos([for (final s in tanda) s.id]);
      for (final s in tanda) {
        final m = await almacen.mensaje(s.id);
        if (m == null) continue; // recibo
        enviados++;
        await _enCamino(s.id);
      }
    }

    // 3. Lo de vecinos, si la persona comparte su internet.
    var ajenosSubidos = 0;
    if (await almacen.ajuste(
      DatoSync.mensajesCompartirInternet,
      porDefecto: false,
    )) {
      final ajenos = await almacen.porSubir(ahora, ajenos: true);
      for (var i = 0; i < ajenos.length; i += 50) {
        final tanda = ajenos.skip(i).take(50).toList();
        await relevo.dejar([
          for (final s in tanda)
            (id: s.id, para: s.para, sobre: s.sobre, expira: s.expiraEn),
        ]);
        await almacen.marcarSubidos([for (final s in tanda) s.id]);
        ajenosSubidos += tanda.length;
      }
    }

    final llevados = await almacen.contarEntregasDesde(
      'llevado',
      anterior?.en ?? ahora.subtract(ttlPrivado),
    );
    final r = ResumenVuelta(
      en: ahora,
      enviados: enviados,
      entregados: entregados,
      ajenos: llevados + ajenosSubidos,
    );
    if (!r.vacio) {
      await almacen.db.guardarEstado(
        DatoSync.mensajesResumen,
        r.aJson(),
        ahora,
      );
    }
    return r;
  });

  /// «Ver mensajes»: el resumen ya se vio.
  Future<void> olvidarResumen() =>
      almacen.db.borrarEstado(DatoSync.mensajesResumen);

  Future<void> cerrar() async {
    await _fila;
    await _cambiosCandidatos.close();
    await _cambiosCerca.close();
  }
}
