import 'dart:convert';
import 'dart:typed_data';

/// Protocolo de mensajes Ayni entre dos teléfonos conectados directamente
/// (Nearby Connections). Versión 1: **solo comunicación directa**, sin
/// retransmisión (`s == 0` y `ms == 0` obligatorios).
///
/// Sobre (JSON compacto, claves cortas para caber en pocos bytes):
///
/// ```json
/// {"v":1,"t":"sos","id":"<uuid v4>","o":"<dispositivo origen>",
///  "c":<creado ms>,"e":<expira ms>,"s":0,"ms":0,"d":{...}}
/// ```
///
/// Este archivo es Dart puro (sin Flutter ni plugins) para poder probarlo y
/// reutilizarlo desde el futuro `MeshRelayEngine`.
const int versionProtocolo = 1;

/// Tamaño máximo de un mensaje en bytes (UTF-8), antes de decodificar.
const int tamanoMaximoMensaje = 4096;

/// Ningún mensaje puede vivir más que esto, aunque el emisor lo pida.
const Duration ttlMaximo = Duration(hours: 24);

/// Vigencia por defecto de un SOS compartido con teléfonos cercanos.
const Duration ttlSos = Duration(hours: 6);

/// Margen por relojes desajustados entre teléfonos sin red.
const Duration toleranciaReloj = Duration(minutes: 10);

/// Longitud máxima de la descripción de un SOS que viaja por Nearby.
const int maxDescripcion = 280;

/// Decimales con que viaja la zona (2 ≈ 1,1 km). Nunca coordenadas exactas.
const int decimalesZona = 2;

/// Categorías de SOS admitidas (catálogo cerrado; igual que la app).
const categoriasSos = {
  'herido',
  'atrapado',
  'adulto_mayor',
  'sin_agua',
  'sin_alimentos',
  'derrumbe',
  'desaparecido',
  'otro',
};

enum TipoMensaje {
  /// Presentación tras conectar: transmite el id estable del dispositivo.
  hola('hola'),

  /// Alerta SOS autorizada por su autor para compartir con cercanos.
  sos('sos'),

  /// Confirmación de recepción de un mensaje (`d.ref`).
  ack('ack');

  const TipoMensaje(this.codigo);
  final String codigo;

  static TipoMensaje? deCodigo(String c) {
    for (final t in values) {
      if (t.codigo == c) return t;
    }
    return null;
  }
}

/// Resultado que el receptor devuelve en un ACK.
enum ResultadoAck {
  /// Validado y guardado en su SQLite.
  guardado,

  /// Ya lo tenía (mismo id): también cuenta como recibido.
  duplicado,

  /// Llegó caducado: no se guardó.
  caducado,

  /// Inválido o no autorizado: no se guardó.
  rechazado;

  bool get recibido => this == guardado || this == duplicado;

  static ResultadoAck? deNombre(String n) {
    for (final r in values) {
      if (r.name == n) return r;
    }
    return null;
  }
}

/// Datos de un SOS tal como viajan. Solo lo mínimo para pedir ayuda: sin
/// nombre, teléfono, fotos ni coordenadas exactas.
class DatosSos {
  DatosSos({
    required this.categoria,
    required this.urgencia,
    this.descripcion,
    required double lat,
    required double lng,
    this.emergenciaId,
  }) : lat = redondearZona(lat),
       lng = redondearZona(lng);

  final String categoria;
  final int urgencia;
  final String? descripcion;

  /// Zona aproximada (ya redondeada a [decimalesZona]).
  final double lat;
  final double lng;
  final String? emergenciaId;

  Map<String, Object?> aJson() => {
    'cat': categoria,
    'u': urgencia,
    if (descripcion != null && descripcion!.isNotEmpty) 'txt': descripcion,
    'lat': lat,
    'lng': lng,
    if (emergenciaId != null) 'em': emergenciaId,
  };

  static DatosSos? deJson(Map<String, Object?> d) {
    const permitidas = {'cat', 'u', 'txt', 'lat', 'lng', 'em'};
    if (!d.keys.every(permitidas.contains)) return null;
    final cat = d['cat'];
    final u = d['u'];
    final txt = d['txt'];
    final lat = d['lat'];
    final lng = d['lng'];
    final em = d['em'];
    if (cat is! String || !categoriasSos.contains(cat)) return null;
    if (u is! int || u < 1 || u > 5) return null;
    if (txt != null && (txt is! String || txt.length > maxDescripcion)) {
      return null;
    }
    if (lat is! num || lng is! num) return null;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    // Más precisión que la permitida = posible ubicación exacta: rechazar.
    if (redondearZona(lat.toDouble()) != lat.toDouble() ||
        redondearZona(lng.toDouble()) != lng.toDouble()) {
      return null;
    }
    if (em != null && (em is! String || !esUuid(em))) return null;
    return DatosSos(
      categoria: cat,
      urgencia: u,
      descripcion: txt as String?,
      lat: lat.toDouble(),
      lng: lng.toDouble(),
      emergenciaId: em as String?,
    );
  }
}

double redondearZona(double v) =>
    double.parse(v.toStringAsFixed(decimalesZona));

/// Recorta la descripción a [maxDescripcion] caracteres y quita cosas que
/// parecen teléfonos (7+ dígitos seguidos, con o sin espacios/guiones).
String? limpiarDescripcion(String? texto) {
  if (texto == null) return null;
  var t = ocultarTelefonos(texto).trim();
  if (t.isEmpty) return null;
  return recortarSeguro(t, maxDescripcion);
}

/// Cambia lo que parece un teléfono (7+ dígitos seguidos, con o sin
/// espacios/guiones) por «[número oculto]».
String ocultarTelefonos(String texto) =>
    texto.replaceAll(RegExp(r'\+?\d[\d \-]{5,}\d'), '[número oculto]');

/// Recorta a [max] unidades UTF-16 sin partir un par sustituto (emoji):
/// si el corte cae entre las dos mitades, se retrocede una. Idea tomada de
/// happyface (`sos-codec.ts`), reimplementada.
String recortarSeguro(String t, int max) {
  if (t.length <= max) return t;
  var fin = max;
  final u = t.codeUnitAt(fin - 1);
  if (u >= 0xD800 && u <= 0xDBFF) fin--;
  return t.substring(0, fin);
}

final _uuid = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
);
bool esUuid(String s) => _uuid.hasMatch(s);

/// Id de dispositivo para Nearby: 32 hex aleatorios, sin relación con el
/// usuario de Supabase.
final _idDispositivo = RegExp(r'^[0-9a-f]{32}$');
bool esIdDispositivo(String s) => _idDispositivo.hasMatch(s);

/// Un mensaje del protocolo ya validado.
class MensajeNearby {
  const MensajeNearby({
    required this.tipo,
    required this.id,
    required this.origen,
    required this.creadoEn,
    required this.expiraEn,
    required this.datos,
    this.saltos = 0,
    this.maxSaltos = 0,
  });

  final TipoMensaje tipo;
  final String id;
  final String origen;
  final DateTime creadoEn;
  final DateTime expiraEn;
  final Map<String, Object?> datos;
  final int saltos;
  final int maxSaltos;

  bool caducado(DateTime ahora) => !expiraEn.isAfter(ahora);

  Uint8List codificar() => Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'v': versionProtocolo,
        't': tipo.codigo,
        'id': id,
        'o': origen,
        'c': creadoEn.toUtc().millisecondsSinceEpoch,
        'e': expiraEn.toUtc().millisecondsSinceEpoch,
        's': saltos,
        'ms': maxSaltos,
        'd': datos,
      }),
    ),
  );
}

/// Motivo de rechazo de un mensaje entrante (para registro y ACK).
enum MotivoRechazo {
  demasiadoGrande,
  noEsJson,
  estructura,
  version,
  tipoDesconocido,
  identificador,
  fechas,
  caducado,
  retransmisionNoAutorizada,
  datos,
}

class ErrorProtocolo implements Exception {
  const ErrorProtocolo(this.motivo, [this.idMensaje]);
  final MotivoRechazo motivo;

  /// Id del mensaje si llegó a leerse (para responder un ACK de rechazo).
  final String? idMensaje;

  @override
  String toString() => 'ErrorProtocolo(${motivo.name})';
}

/// Decodifica y valida un mensaje recibido. Lanza [ErrorProtocolo].
///
/// Valida: tamaño, JSON, claves exactas del sobre, versión, tipo, uuid,
/// id de dispositivo, fechas (no del futuro, TTL ≤ [ttlMaximo]), caducidad,
/// que no sea una retransmisión (v1 es solo directa) y el esquema de `d`.
MensajeNearby decodificarMensaje(Uint8List bytes, {required DateTime ahora}) {
  if (bytes.length > tamanoMaximoMensaje) {
    throw const ErrorProtocolo(MotivoRechazo.demasiadoGrande);
  }
  final Object? raiz;
  try {
    raiz = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    throw const ErrorProtocolo(MotivoRechazo.noEsJson);
  }
  if (raiz is! Map<String, Object?>) {
    throw const ErrorProtocolo(MotivoRechazo.estructura);
  }
  const claves = {'v', 't', 'id', 'o', 'c', 'e', 's', 'ms', 'd'};
  if (raiz.length != claves.length || !raiz.keys.every(claves.contains)) {
    throw const ErrorProtocolo(MotivoRechazo.estructura);
  }
  final id = raiz['id'];
  if (id is! String || !esUuid(id)) {
    throw const ErrorProtocolo(MotivoRechazo.identificador);
  }
  if (raiz['v'] != versionProtocolo) {
    throw ErrorProtocolo(MotivoRechazo.version, id);
  }
  final t = raiz['t'];
  final tipo = t is String ? TipoMensaje.deCodigo(t) : null;
  if (tipo == null) throw ErrorProtocolo(MotivoRechazo.tipoDesconocido, id);
  final o = raiz['o'];
  if (o is! String || !esIdDispositivo(o)) {
    throw ErrorProtocolo(MotivoRechazo.identificador, id);
  }
  final c = raiz['c'];
  final e = raiz['e'];
  if (c is! int || e is! int || e <= c) {
    throw ErrorProtocolo(MotivoRechazo.fechas, id);
  }
  final creado = DateTime.fromMillisecondsSinceEpoch(c, isUtc: true);
  final expira = DateTime.fromMillisecondsSinceEpoch(e, isUtc: true);
  if (creado.isAfter(ahora.add(toleranciaReloj)) ||
      expira.difference(creado) > ttlMaximo) {
    throw ErrorProtocolo(MotivoRechazo.fechas, id);
  }
  if (!expira.isAfter(ahora)) throw ErrorProtocolo(MotivoRechazo.caducado, id);
  if (raiz['s'] != 0 || raiz['ms'] != 0) {
    // v1: solo directa. Nada que pida ser retransmitido se acepta.
    throw ErrorProtocolo(MotivoRechazo.retransmisionNoAutorizada, id);
  }
  final d = raiz['d'];
  if (d is! Map<String, Object?> || !_datosValidos(tipo, d)) {
    throw ErrorProtocolo(MotivoRechazo.datos, id);
  }
  return MensajeNearby(
    tipo: tipo,
    id: id,
    origen: o,
    creadoEn: creado,
    expiraEn: expira,
    datos: d,
  );
}

bool _datosValidos(TipoMensaje tipo, Map<String, Object?> d) => switch (tipo) {
  TipoMensaje.hola => d.isEmpty,
  TipoMensaje.sos => DatosSos.deJson(d) != null,
  TipoMensaje.ack =>
    d.length == 2 &&
        d['ref'] is String &&
        esUuid(d['ref']! as String) &&
        d['r'] is String &&
        ResultadoAck.deNombre(d['r']! as String) != null,
};
