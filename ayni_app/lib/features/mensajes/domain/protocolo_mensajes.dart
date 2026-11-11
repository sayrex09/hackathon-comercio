import 'dart:convert';
import 'dart:typed_data';

import '../../../core/nearby/protocolo_nearby.dart'
    show esIdDispositivo, esUuid, recortarSeguro;
import 'cripto_mensajes.dart' show LlavePublica;
import 'sobres.dart';

/// Protocolo v2 de Nearby: mensajes entre vecinos (flujo 11).
///
/// Viaja por la misma conexión que el v1 (SOS), solo entre teléfonos ya
/// «listos». Cada paquete es JSON compacto:
///
/// ```json
/// {"v":2,"t":"inv","o":"<dispositivo>","d":{...}}
/// ```
///
/// - `hola`: `{"p": etiqueta propia, "l": lleva mensajes de otros}`.
/// - `inv`: ids que tengo: `{"b": [barrio], "s": [sobres]}`.
/// - `lote`: `{"b": [{"m": mensaje, "s": saltos}], "s": [{"m": sobre, "k": copias}]}`.
/// - `ack`: ids recibidos: `{"b": [...], "s": [...]}`.
/// - `soy`: `{"n": nombre, "k": llave}`, solo cuando la persona toca
///   «Mostrar mi código a quien está cerca».
const int versionMensajes = 2;

/// Un paquete v2 cabe holgado en un payload de Nearby.
const int tamanoMaximoPaquete = 32 * 1024;

/// Máximo de mensajes por lote y de ids por inventario.
const int maxPorLote = 12;
const int maxInventario = 200;

enum TipoPaquete { hola, inv, lote, ack, soy }

class ErrorPaquete implements Exception {
  const ErrorPaquete(this.motivo);
  final String motivo;
  @override
  String toString() => 'ErrorPaquete($motivo)';
}

sealed class Paquete {
  const Paquete();
}

class PaqueteHola extends Paquete {
  const PaqueteHola({required this.etiqueta, required this.lleva});
  final String etiqueta;
  final bool lleva;
}

class PaqueteInventario extends Paquete {
  const PaqueteInventario({required this.barrio, required this.sobres});
  final List<String> barrio;
  final List<String> sobres;
}

class ItemBarrio {
  const ItemBarrio(this.mensaje, this.saltos);
  final MensajeBarrio mensaje;
  final int saltos;
}

class ItemSobre {
  const ItemSobre(this.sobre, this.copias);
  final SobreSellado sobre;
  final int copias;
}

class PaqueteLote extends Paquete {
  const PaqueteLote({
    this.barrio = const [],
    this.sobres = const [],
    this.descartados = 0,
  });
  final List<ItemBarrio> barrio;
  final List<ItemSobre> sobres;

  /// Elementos inválidos que se dejaron caer (firma, caducidad, formato).
  final int descartados;
}

class PaqueteAck extends Paquete {
  const PaqueteAck({this.barrio = const [], this.sobres = const []});
  final List<String> barrio;
  final List<String> sobres;
}

class PaqueteSoy extends Paquete {
  const PaqueteSoy({required this.nombre, required this.llave});
  final String nombre;
  final LlavePublica llave;
}

/// ¿Es un paquete v2? Mira solo el comienzo, sin decodificar todo.
bool pareceV2(Uint8List bytes) {
  if (bytes.length < 8 || bytes.length > tamanoMaximoPaquete) return false;
  final inicio = ascii.decode(bytes.sublist(0, 8), allowInvalid: true);
  return inicio.startsWith('{"v":2,');
}

Uint8List codificarPaquete(Paquete p, {required String dispositivo}) {
  final (tipo, d) = switch (p) {
    PaqueteHola(:final etiqueta, :final lleva) => (
      TipoPaquete.hola,
      {'p': etiqueta, 'l': lleva},
    ),
    PaqueteInventario(:final barrio, :final sobres) => (
      TipoPaquete.inv,
      {'b': barrio, 's': sobres},
    ),
    PaqueteLote(:final barrio, :final sobres) => (
      TipoPaquete.lote,
      {
        'b': [
          for (final i in barrio) {'m': i.mensaje.aJson(), 's': i.saltos},
        ],
        's': [
          for (final i in sobres) {'m': i.sobre.aJson(), 'k': i.copias},
        ],
      },
    ),
    PaqueteAck(:final barrio, :final sobres) => (
      TipoPaquete.ack,
      {'b': barrio, 's': sobres},
    ),
    PaqueteSoy(:final nombre, :final llave) => (
      TipoPaquete.soy,
      {'n': nombre, 'k': llave.texto},
    ),
  };
  return Uint8List.fromList(
    utf8.encode(
      jsonEncode({
        'v': versionMensajes,
        't': tipo.name,
        'o': dispositivo,
        'd': d,
      }),
    ),
  );
}

typedef PaqueteRecibido = ({String dispositivo, Paquete paquete});

/// Lanza [ErrorPaquete] si algo no cuadra. Los elementos sueltos inválidos
/// de un lote se descartan sin tumbar el resto.
PaqueteRecibido decodificarPaquete(Uint8List bytes, {required DateTime ahora}) {
  if (bytes.length > tamanoMaximoPaquete) {
    throw const ErrorPaquete('demasiado grande');
  }
  final Object? j;
  try {
    j = jsonDecode(utf8.decode(bytes));
  } on FormatException {
    throw const ErrorPaquete('no es JSON');
  }
  if (j is! Map<String, Object?> ||
      j.length != 4 ||
      j['v'] != versionMensajes) {
    throw const ErrorPaquete('sobre inválido');
  }
  final o = j['o'], t = j['t'], d = j['d'];
  if (o is! String || !esIdDispositivo(o)) {
    throw const ErrorPaquete('dispositivo inválido');
  }
  if (d is! Map<String, Object?>) throw const ErrorPaquete('datos inválidos');
  final tipo = TipoPaquete.values.where((x) => x.name == t).firstOrNull;
  if (tipo == null) throw const ErrorPaquete('tipo desconocido');
  final paquete = switch (tipo) {
    TipoPaquete.hola => _hola(d),
    TipoPaquete.inv => PaqueteInventario(
      barrio: _ids(d['b']),
      sobres: _ids(d['s']),
    ),
    TipoPaquete.lote => _lote(d, ahora),
    TipoPaquete.ack => PaqueteAck(barrio: _ids(d['b']), sobres: _ids(d['s'])),
    TipoPaquete.soy => _soy(d),
  };
  return (dispositivo: o, paquete: paquete);
}

PaqueteHola _hola(Map<String, Object?> d) {
  final p = d['p'], l = d['l'];
  if (d.length != 2 || p is! String || !esEtiqueta(p) || l is! bool) {
    throw const ErrorPaquete('hola inválido');
  }
  return PaqueteHola(etiqueta: p, lleva: l);
}

List<String> _ids(Object? v) {
  if (v is! List || v.length > maxInventario) {
    throw const ErrorPaquete('lista de ids inválida');
  }
  return [
    for (final x in v)
      if (x is String && esUuid(x)) x else throw const ErrorPaquete('id'),
  ];
}

PaqueteLote _lote(Map<String, Object?> d, DateTime ahora) {
  final b = d['b'], s = d['s'];
  if (b is! List || s is! List || b.length + s.length > maxPorLote) {
    throw const ErrorPaquete('lote inválido');
  }
  var descartados = 0;
  final barrio = <ItemBarrio>[];
  for (final x in b) {
    final m = x is Map<String, Object?> && x.length == 2
        ? MensajeBarrio.deJson(x['m'], ahora: ahora)
        : null;
    final saltos = x is Map<String, Object?> ? x['s'] : null;
    if (m == null || saltos is! int || saltos < 0 || saltos > maxSaltosBarrio) {
      descartados++;
    } else {
      barrio.add(ItemBarrio(m, saltos));
    }
  }
  final sobres = <ItemSobre>[];
  for (final x in s) {
    final m = x is Map<String, Object?> && x.length == 2
        ? SobreSellado.deJson(x['m'], ahora: ahora)
        : null;
    final k = x is Map<String, Object?> ? x['k'] : null;
    if (m == null || k is! int || k < 1 || k > copiasIniciales) {
      descartados++;
    } else {
      sobres.add(ItemSobre(m, k));
    }
  }
  return PaqueteLote(barrio: barrio, sobres: sobres, descartados: descartados);
}

PaqueteSoy _soy(Map<String, Object?> d) {
  final n = d['n'], k = d['k'];
  if (d.length != 2 || n is! String || k is! String) {
    throw const ErrorPaquete('soy inválido');
  }
  final nombre = recortarSeguro(n.trim(), maxNombre);
  if (nombre.isEmpty) throw const ErrorPaquete('soy sin nombre');
  try {
    return PaqueteSoy(nombre: nombre, llave: LlavePublica.deTexto(k));
  } on FormatException {
    throw const ErrorPaquete('soy con llave inválida');
  }
}
