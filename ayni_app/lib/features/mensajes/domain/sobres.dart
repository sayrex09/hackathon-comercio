import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../../core/nearby/protocolo_nearby.dart'
    show esUuid, ocultarTelefonos, recortarSeguro, toleranciaReloj;
import 'cripto_mensajes.dart';

/// Reglas de «Mensajes sin internet» (Figma flujo 11).
const int maxTextoPrivado = 400;
const int maxTextoBarrio = 280;
const int maxNombre = 40;

/// Un sobre privado se intenta entregar durante 24 h.
const Duration ttlPrivado = Duration(hours: 24);

/// Un mensaje del barrio vive 6 horas y salta hasta 7 veces.
const Duration ttlBarrio = Duration(hours: 6);
const int maxSaltosBarrio = 7;

/// Copias con que sale un sobre propio («rocía y espera»): quien lleva
/// varias le pasa la mitad a otro que también lleva; con una sola, solo se
/// la da al destinatario.
const int copiasIniciales = 8;

/// Largo máximo del sobre en texto (lo que viaja y lo que guarda Supabase).
const int maxLargoSobre = 4096;

final _etiqueta = RegExp(r'^[0-9a-f]{16}$');
bool esEtiqueta(String s) => _etiqueta.hasMatch(s);

Uint8List _utf8(String s) => Uint8List.fromList(utf8.encode(s));

int _ms(DateTime t) => t.toUtc().millisecondsSinceEpoch;
DateTime _fecha(int ms) => DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

bool _clavesExactas(Map<String, Object?> m, Set<String> claves) =>
    m.length == claves.length && m.keys.every(claves.contains);

/// «Carlos Mendoza» → «Carlos M.». Nunca más de [maxNombre] caracteres.
String nombreCorto(String nombre) {
  final partes = nombre.trim().split(RegExp(r'\s+'))
    ..removeWhere((p) => p.isEmpty);
  if (partes.isEmpty) return '';
  if (partes.length == 1) return recortarSeguro(partes.first, maxNombre);
  final inicial = recortarSeguro(partes[1], 1).toUpperCase();
  return recortarSeguro('${partes.first} $inicial.', maxNombre);
}

/// Lo que ven quienes llevan un sobre: a quién va (etiqueta seudónima),
/// cuándo caduca y bytes que no pueden leer.
class SobreSellado {
  const SobreSellado({
    required this.id,
    required this.para,
    required this.creado,
    required this.expira,
    required this.cuerpo,
  });

  final String id;
  final String para;
  final DateTime creado;
  final DateTime expira;
  final Uint8List cuerpo;

  Map<String, Object?> aJson() => {
    'id': id,
    'p': para,
    'c': _ms(creado),
    'e': _ms(expira),
    'b': b64(cuerpo),
  };

  String get texto => jsonEncode(aJson());

  bool caducado(DateTime ahora) => !expira.isAfter(ahora.toUtc());

  /// Datos autenticados: si un intermediario cambia el destino o la
  /// caducidad, el sobre ya no abre.
  Uint8List get aad =>
      _utf8('ayni-sobre-v1|$id|$para|${_ms(creado)}|${_ms(expira)}');

  /// `null` si no es un sobre válido o ya caducó.
  static SobreSellado? deJson(Object? j, {required DateTime ahora}) {
    if (j is! Map<String, Object?>) return null;
    if (!_clavesExactas(j, const {'id', 'p', 'c', 'e', 'b'})) return null;
    final id = j['id'], p = j['p'], c = j['c'], e = j['e'], b = j['b'];
    if (id is! String || !esUuid(id)) return null;
    if (p is! String || !esEtiqueta(p)) return null;
    if (c is! int || e is! int || e <= c) return null;
    if (b is! String || b.length > maxLargoSobre) return null;
    final creado = _fecha(c), expira = _fecha(e);
    final hoy = ahora.toUtc();
    if (creado.isAfter(hoy.add(toleranciaReloj)) ||
        expira.difference(creado) > ttlPrivado ||
        !expira.isAfter(hoy)) {
      return null;
    }
    final Uint8List cuerpo;
    try {
      cuerpo = deB64(b);
    } on FormatException {
      return null;
    }
    return SobreSellado(
      id: id,
      para: p,
      creado: creado,
      expira: expira,
      cuerpo: cuerpo,
    );
  }

  static SobreSellado? deTexto(String t, {required DateTime ahora}) {
    if (t.length > maxLargoSobre) return null;
    try {
      return deJson(jsonDecode(t), ahora: ahora);
    } on FormatException {
      return null;
    }
  }
}

enum TipoContenido { texto, recibo }

/// Lo que va dentro del sobre. Solo lo lee el destinatario: quien lo lleva
/// no sabe ni quién lo manda.
class ContenidoSobre {
  const ContenidoSobre({
    required this.de,
    required this.tipo,
    this.texto,
    this.ref,
  });

  final LlavePublica de;
  final TipoContenido tipo;

  /// Solo en [TipoContenido.texto].
  final String? texto;

  /// Solo en [TipoContenido.recibo]: id del mensaje que llegó.
  final String? ref;
}

Uint8List _aFirmar(SobreSellado s, TipoContenido t, String valor) => _utf8(
  'ayni-firma-v1|${s.id}|${s.para}|${_ms(s.creado)}|${_ms(s.expira)}|'
  '${t.name}|$valor',
);

/// Sella un texto o un recibo para [para], firmado por [yo].
SobreSellado sellarMensaje({
  required IdentidadMensajes yo,
  required LlavePublica para,
  required String id,
  required TipoContenido tipo,
  required DateTime ahora,
  String? texto,
  String? ref,
  Duration ttl = ttlPrivado,
  Random? azar,
}) {
  final valor = switch (tipo) {
    TipoContenido.texto => recortarSeguro(texto!.trim(), maxTextoPrivado),
    TipoContenido.recibo => ref!,
  };
  final creado = DateTime.fromMillisecondsSinceEpoch(_ms(ahora), isUtc: true);
  final base = SobreSellado(
    id: id,
    para: para.etiqueta,
    creado: creado,
    expira: creado.add(ttl),
    cuerpo: Uint8List(0),
  );
  final firma = yo.firmar(_aFirmar(base, tipo, valor));
  final claro = jsonEncode({
    'de': yo.publica.texto,
    't': tipo.name,
    if (tipo == TipoContenido.texto) 'x': valor else 'r': valor,
    'f': b64(firma),
  });
  return SobreSellado(
    id: base.id,
    para: base.para,
    creado: base.creado,
    expira: base.expira,
    cuerpo: sellar(para: para, claro: _utf8(claro), aad: base.aad, azar: azar),
  );
}

/// Abre un sobre para [yo]. `null` si no es para mí, se alteró o la firma
/// no corresponde a quien dice mandarlo.
ContenidoSobre? abrirSobre(SobreSellado s, IdentidadMensajes yo) {
  if (s.para != yo.publica.etiqueta) return null;
  final claro = abrir(yo: yo, sellado: s.cuerpo, aad: s.aad);
  if (claro == null) return null;
  final Object? j;
  try {
    j = jsonDecode(utf8.decode(claro));
  } on FormatException {
    return null;
  }
  if (j is! Map<String, Object?>) return null;
  final t = j['t'];
  final tipo = TipoContenido.values.where((x) => x.name == t).firstOrNull;
  if (tipo == null) return null;
  final campo = tipo == TipoContenido.texto ? 'x' : 'r';
  if (!_clavesExactas(j, {'de', 't', campo, 'f'})) return null;
  final de = j['de'], valor = j[campo], f = j['f'];
  if (de is! String || valor is! String || f is! String) return null;
  if (tipo == TipoContenido.texto &&
      (valor.trim().isEmpty || valor.length > maxTextoPrivado)) {
    return null;
  }
  if (tipo == TipoContenido.recibo && !esUuid(valor)) return null;
  final LlavePublica llave;
  final Uint8List firma;
  try {
    llave = LlavePublica.deTexto(de);
    firma = deB64(f);
  } on FormatException {
    return null;
  }
  if (!llave.verificar(_aFirmar(s, tipo, valor), firma)) return null;
  return ContenidoSobre(
    de: llave,
    tipo: tipo,
    texto: tipo == TipoContenido.texto ? valor : null,
    ref: tipo == TipoContenido.recibo ? valor : null,
  );
}

/// Mensaje público del canal del barrio. Va firmado (nadie puede cambiarlo
/// al pasarlo), pero el nombre lo pone quien escribe: se muestra «sin
/// verificar».
class MensajeBarrio {
  const MensajeBarrio({
    required this.id,
    required this.llaveFirma,
    required this.nombre,
    required this.texto,
    required this.creado,
    required this.expira,
    required this.firma,
  });

  final String id;

  /// Llave de firma del autor (33 bytes en base64url).
  final String llaveFirma;
  final String nombre;
  final String texto;
  final DateTime creado;
  final DateTime expira;
  final Uint8List firma;

  static Uint8List _aFirmar(
    String id,
    String de,
    String n,
    String x,
    DateTime c,
    DateTime e,
  ) => _utf8('ayni-barrio-v1|$id|$de|$n|$x|${_ms(c)}|${_ms(e)}');

  /// Lo que se escribe pasa por [ocultarTelefonos]: no viajan teléfonos.
  static MensajeBarrio crear({
    required IdentidadMensajes yo,
    required String id,
    required String nombre,
    required String texto,
    required DateTime ahora,
  }) {
    final n = recortarSeguro(nombre.trim(), maxNombre);
    final x = recortarSeguro(ocultarTelefonos(texto).trim(), maxTextoBarrio);
    final c = DateTime.fromMillisecondsSinceEpoch(_ms(ahora), isUtc: true);
    final e = c.add(ttlBarrio);
    final de = llaveFirmaDe(yo.publica);
    return MensajeBarrio(
      id: id,
      llaveFirma: de,
      nombre: n,
      texto: x,
      creado: c,
      expira: e,
      firma: yo.firmar(_aFirmar(id, de, n, x, c, e)),
    );
  }

  Map<String, Object?> aJson() => {
    'id': id,
    'de': llaveFirma,
    'n': nombre,
    'x': texto,
    'c': _ms(creado),
    'e': _ms(expira),
    'f': b64(firma),
  };

  String get textoJson => jsonEncode(aJson());

  /// `null` si no es válido, caducó o la firma no cuadra.
  static MensajeBarrio? deJson(Object? j, {required DateTime ahora}) {
    if (j is! Map<String, Object?>) return null;
    if (!_clavesExactas(j, const {'id', 'de', 'n', 'x', 'c', 'e', 'f'})) {
      return null;
    }
    final id = j['id'], de = j['de'], n = j['n'], x = j['x'];
    final c = j['c'], e = j['e'], f = j['f'];
    if (id is! String || !esUuid(id)) return null;
    if (de is! String || de.length != 44) return null;
    if (n is! String || n.trim().isEmpty || n.length > maxNombre) return null;
    if (x is! String || x.trim().isEmpty || x.length > maxTextoBarrio) {
      return null;
    }
    // Un teléfono dentro de un mensaje público no se acepta ni se reenvía.
    if (ocultarTelefonos(x) != x) return null;
    if (c is! int || e is! int || e <= c || f is! String) return null;
    final creado = _fecha(c), expira = _fecha(e);
    final hoy = ahora.toUtc();
    if (creado.isAfter(hoy.add(toleranciaReloj)) ||
        expira.difference(creado) > ttlBarrio ||
        !expira.isAfter(hoy)) {
      return null;
    }
    final Uint8List firma;
    try {
      firma = deB64(f);
    } on FormatException {
      return null;
    }
    if (!verificarConLlaveFirma(
      de,
      _aFirmar(id, de, n, x, creado, expira),
      firma,
    )) {
      return null;
    }
    return MensajeBarrio(
      id: id,
      llaveFirma: de,
      nombre: n,
      texto: x,
      creado: creado,
      expira: expira,
      firma: firma,
    );
  }

  static MensajeBarrio? deTexto(String t, {required DateTime ahora}) {
    try {
      return deJson(jsonDecode(t), ahora: ahora);
    } on FormatException {
      return null;
    }
  }
}

/// Código QR de «Agregar contacto de confianza»: la llave y el nombre.
const prefijoQrContacto = 'AYNI-C1:';

String qrDeContacto(LlavePublica llave, String nombre) =>
    '$prefijoQrContacto${llave.texto}:${b64(_utf8(nombre))}';

typedef ContactoLeido = ({LlavePublica llave, String nombre});

/// `null` si el texto no es un código de contacto de Ayni.
ContactoLeido? leerQrContacto(String texto) {
  final t = texto.trim();
  if (!t.startsWith(prefijoQrContacto) || t.length > 400) return null;
  final partes = t.substring(prefijoQrContacto.length).split(':');
  if (partes.length != 2) return null;
  try {
    final llave = LlavePublica.deTexto(partes[0]);
    final nombre = recortarSeguro(utf8.decode(deB64(partes[1])).trim(), 40);
    if (nombre.isEmpty) return null;
    return (llave: llave, nombre: nombre);
  } on FormatException {
    return null;
  }
}
