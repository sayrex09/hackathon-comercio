import 'dart:convert';
import 'dart:typed_data';

/// Formato compacto `AYNI1.<base64url>`, portado de la PWA (D4). Es
/// compatible byte a byte: una prueba lo compara con tramas de `sos-codec.ts`.
///
/// Trama (big-endian): versión, flags (bit0 contacto, bit1 descripción, bit2
/// recurso), UUID (16), lat y lng (int32, grados × 1e6), creado en (uint32,
/// segundos), urgencia << 6 | categoría, ttl, título (longitud + utf8),
/// [contacto], [descripción] y CRC16-CCITT.
const prefijoAyni = 'AYNI1.';
const ttlInicialSos = 6;

const _maxTitulo = 80;
const _maxContacto = 20;
const _maxDescripcion = 120;

const categoriasSosCompacto = [
  'otro',
  'desaparecido',
  'herido',
  'atrapado',
  'adulto_mayor',
  'sin_agua',
  'sin_alimentos',
  'derrumbe',
  'agua',
  'albergue',
  'medicinas',
  'alimentos',
  'movilidad',
  'herramientas',
];

class SosCompacto {
  const SosCompacto({
    required this.id,
    required this.tipo,
    required this.categoria,
    required this.urgencia,
    required this.lat,
    required this.lng,
    required this.creadoEn,
    required this.titulo,
    this.descripcion,
    this.contacto,
    this.ttl = ttlInicialSos,
  });

  /// `client_id` del SOS.
  final String id;
  final String tipo;
  final String categoria;
  final int urgencia;
  final double lat;
  final double lng;

  /// Segundos desde 1970.
  final int creadoEn;
  final String titulo;
  final String? descripcion;
  final String? contacto;
  final int ttl;
}

/// Recorta a [max] bytes sin partir un carácter.
Uint8List _recortar(String texto, int max) {
  final b = utf8.encode(texto.trim());
  if (b.length <= max) return b;
  var fin = max;
  while (fin > 0 && (b[fin] & 0xC0) == 0x80) {
    fin--;
  }
  return Uint8List.sublistView(b, 0, fin);
}

int _crc16(List<int> bytes) {
  var crc = 0xFFFF;
  for (final x in bytes) {
    crc ^= x << 8;
    for (var i = 0; i < 8; i++) {
      crc = crc & 0x8000 != 0
          ? ((crc << 1) ^ 0x1021) & 0xFFFF
          : (crc << 1) & 0xFFFF;
    }
  }
  return crc;
}

List<int> _uuidABytes(String uuid) {
  final h = uuid.replaceAll('-', '');
  if (!RegExp(r'^[0-9a-fA-F]{32}$').hasMatch(h)) {
    throw ArgumentError.value(uuid, 'uuid');
  }
  return [
    for (var i = 0; i < 32; i += 2) int.parse(h.substring(i, i + 2), radix: 16),
  ];
}

String _bytesAUuid(List<int> b) {
  final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-'
      '${h.substring(16, 20)}-${h.substring(20)}';
}

String empaquetarSos(SosCompacto s) {
  final titulo = _recortar(s.titulo, _maxTitulo);
  final contacto = s.contacto == null
      ? null
      : _recortar(s.contacto!, _maxContacto);
  final descripcion = s.descripcion == null
      ? null
      : _recortar(s.descripcion!, _maxDescripcion);
  final categoria = categoriasSosCompacto.indexOf(s.categoria);
  final fijo = ByteData(32)
    ..setUint8(0, 1)
    ..setUint8(
      1,
      (contacto != null ? 1 : 0) |
          (descripcion != null ? 2 : 0) |
          (s.tipo == 'emergencia_recurso' ? 4 : 0),
    )
    ..setInt32(18, (s.lat * 1e6).round())
    ..setInt32(22, (s.lng * 1e6).round())
    ..setUint32(26, s.creadoEn)
    ..setUint8(
      30,
      ((s.urgencia & 3) << 6) | (categoria < 0 ? 0 : categoria & 63),
    )
    ..setUint8(31, s.ttl.clamp(0, 255));
  final uuid = _uuidABytes(s.id);
  for (var i = 0; i < uuid.length; i++) {
    fijo.setUint8(2 + i, uuid[i]);
  }
  final cuerpo = <int>[
    ...fijo.buffer.asUint8List(),
    titulo.length,
    ...titulo,
    if (contacto != null) ...[contacto.length, ...contacto],
    if (descripcion != null) ...[descripcion.length, ...descripcion],
  ];
  final crc = _crc16(cuerpo);
  final trama = [...cuerpo, crc >> 8, crc & 0xFF];
  return prefijoAyni + base64Url.encode(trama).replaceAll('=', '');
}

/// El SOS contenido en [texto], o `null` si no hay una trama válida. Busca el
/// código dentro del texto, porque va junto a un mensaje legible. Nunca lanza.
SosCompacto? desempaquetarSos(String texto) {
  final m = RegExp(r'AYNI1\.([A-Za-z0-9_-]+)').firstMatch(texto);
  if (m == null) return null;
  try {
    final b = base64Url.decode(base64Url.normalize(m.group(1)!));
    if (b.length < 34 || b[0] != 1) return null;
    final fin = b.length - 2;
    if (_crc16(b.sublist(0, fin)) != (b[fin] << 8 | b[fin + 1])) return null;
    final d = ByteData.sublistView(b);
    final flags = b[1];
    final lat = d.getInt32(18) / 1e6;
    final lng = d.getInt32(22) / 1e6;
    if (lat < -90 || lat > 90 || lng < -180 || lng > 180) return null;
    final urgencia = b[30] >> 6;
    if (urgencia < 1) return null;
    final categoria = b[30] & 63;
    var o = 32;
    String leer(int max) {
      final n = b[o++];
      if (n > max || o + n > fin) throw const FormatException('longitud');
      final t = utf8.decode(b.sublist(o, o + n));
      o += n;
      return t;
    }

    final titulo = leer(_maxTitulo);
    if (titulo.length < 3) return null;
    final contacto = flags & 1 != 0 ? leer(_maxContacto) : null;
    final descripcion = flags & 2 != 0 ? leer(_maxDescripcion) : null;
    if (o != fin) return null;
    return SosCompacto(
      id: _bytesAUuid(b.sublist(2, 18)),
      tipo: flags & 4 != 0 ? 'emergencia_recurso' : 'emergencia_reporte',
      categoria: categoria < categoriasSosCompacto.length
          ? categoriasSosCompacto[categoria]
          : 'otro',
      urgencia: urgencia,
      lat: lat,
      lng: lng,
      creadoEn: d.getUint32(26),
      titulo: titulo,
      descripcion: descripcion,
      contacto: contacto,
      ttl: b[31],
    );
  } on Object {
    return null;
  }
}
