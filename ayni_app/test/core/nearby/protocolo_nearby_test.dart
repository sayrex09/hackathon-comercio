import 'dart:convert';
import 'dart:typed_data';

import 'package:ayni_app/core/nearby/protocolo_nearby.dart';
import 'package:flutter_test/flutter_test.dart';

final ahora = DateTime.utc(2026, 11, 8, 12);
const yo = '0123456789abcdef0123456789abcdef';
const idA = '11111111-2222-4333-8444-555555555555';

Map<String, Object?> sobre({
  Object? v = 1,
  Object? t = 'sos',
  Object? id = idA,
  Object? o = yo,
  Object? c,
  Object? e,
  Object? s = 0,
  Object? ms = 0,
  Object? d,
}) => {
  'v': v,
  't': t,
  'id': id,
  'o': o,
  'c': c ?? ahora.millisecondsSinceEpoch,
  'e': e ?? ahora.add(const Duration(hours: 1)).millisecondsSinceEpoch,
  's': s,
  'ms': ms,
  'd':
      d ??
      {'cat': 'herido', 'u': 4, 'lat': -12.05, 'lng': -77.04, 'txt': 'Ayuda'},
};

Uint8List bytes(Object? x) => Uint8List.fromList(utf8.encode(jsonEncode(x)));

MotivoRechazo motivo(Object? x) {
  try {
    decodificarMensaje(bytes(x), ahora: ahora);
  } on ErrorProtocolo catch (e) {
    return e.motivo;
  }
  fail('se aceptó un mensaje inválido: $x');
}

void main() {
  test('ida y vuelta de un SOS válido', () {
    final m = MensajeNearby(
      tipo: TipoMensaje.sos,
      id: idA,
      origen: yo,
      creadoEn: ahora,
      expiraEn: ahora.add(ttlSos),
      datos: DatosSos(
        categoria: 'atrapado',
        urgencia: 5,
        lat: -12.046374,
        lng: -77.042793,
      ).aJson(),
    );
    final r = decodificarMensaje(m.codificar(), ahora: ahora);
    expect(r.tipo, TipoMensaje.sos);
    expect(r.id, idA);
    expect(r.origen, yo);
    expect(r.expiraEn, ahora.add(ttlSos));
    final d = DatosSos.deJson(r.datos)!;
    expect(d.categoria, 'atrapado');
    // Solo viaja la zona (~1 km), nunca la coordenada exacta.
    expect(d.lat, -12.05);
    expect(d.lng, -77.04);
  });

  group('rechaza', () {
    test('mensajes demasiado grandes', () {
      final enorme = Uint8List(tamanoMaximoMensaje + 1);
      expect(
        () => decodificarMensaje(enorme, ahora: ahora),
        throwsA(
          isA<ErrorProtocolo>().having(
            (e) => e.motivo,
            'motivo',
            MotivoRechazo.demasiadoGrande,
          ),
        ),
      );
    });

    test('bytes que no son JSON', () {
      expect(
        () => decodificarMensaje(
          Uint8List.fromList([0xff, 0xfe, 0x00]),
          ahora: ahora,
        ),
        throwsA(isA<ErrorProtocolo>()),
      );
      expect(motivo('texto suelto'), MotivoRechazo.estructura);
    });

    test('claves de más o de menos en el sobre', () {
      expect(motivo({...sobre(), 'x': 1}), MotivoRechazo.estructura);
      expect(motivo(sobre()..remove('e')), MotivoRechazo.estructura);
    });

    test('versión, tipo e identificadores', () {
      expect(motivo(sobre(v: 2)), MotivoRechazo.version);
      expect(motivo(sobre(t: 'foto')), MotivoRechazo.tipoDesconocido);
      expect(motivo(sobre(id: 'no-uuid')), MotivoRechazo.identificador);
      expect(motivo(sobre(o: 'usuario@correo')), MotivoRechazo.identificador);
    });

    test('fechas imposibles o TTL excesivo', () {
      final futuro = ahora.add(const Duration(hours: 1));
      expect(
        motivo(
          sobre(
            c: futuro.millisecondsSinceEpoch,
            e: futuro.add(const Duration(hours: 1)).millisecondsSinceEpoch,
          ),
        ),
        MotivoRechazo.fechas,
      );
      expect(
        motivo(
          sobre(e: ahora.add(const Duration(hours: 25)).millisecondsSinceEpoch),
        ),
        MotivoRechazo.fechas,
      );
      expect(
        motivo(sobre(e: ahora.millisecondsSinceEpoch - 1)),
        MotivoRechazo.fechas,
      );
    });

    test('caducados, conservando el id para el ACK', () {
      final antes = ahora.subtract(const Duration(hours: 2));
      try {
        decodificarMensaje(
          bytes(
            sobre(
              c: antes.millisecondsSinceEpoch,
              e: antes.add(const Duration(hours: 1)).millisecondsSinceEpoch,
            ),
          ),
          ahora: ahora,
        );
        fail('aceptó un caducado');
      } on ErrorProtocolo catch (e) {
        expect(e.motivo, MotivoRechazo.caducado);
        expect(e.idMensaje, idA);
      }
    });

    test('cualquier pedido de retransmisión (v1 es solo directa)', () {
      expect(motivo(sobre(s: 1)), MotivoRechazo.retransmisionNoAutorizada);
      expect(motivo(sobre(ms: 3)), MotivoRechazo.retransmisionNoAutorizada);
    });

    test('datos de SOS fuera de esquema o con datos sensibles', () {
      Map<String, Object?> d([Map<String, Object?> extra = const {}]) => {
        'cat': 'herido',
        'u': 3,
        'lat': -12.05,
        'lng': -77.04,
        ...extra,
      };
      expect(motivo(sobre(d: d({'cat': 'fiesta'}))), MotivoRechazo.datos);
      expect(motivo(sobre(d: d({'u': 9}))), MotivoRechazo.datos);
      // Coordenadas exactas: más decimales que la zona.
      expect(motivo(sobre(d: d({'lat': -12.046374}))), MotivoRechazo.datos);
      expect(motivo(sobre(d: d({'lng': 500.0}))), MotivoRechazo.datos);
      // Campos no previstos (teléfono, foto, familia…).
      expect(
        motivo(sobre(d: d({'telefono': '999888777'}))),
        MotivoRechazo.datos,
      );
      expect(motivo(sobre(d: d({'foto': 'base64…'}))), MotivoRechazo.datos);
      expect(
        motivo(sobre(d: d({'txt': 'x' * (maxDescripcion + 1)}))),
        MotivoRechazo.datos,
      );
    });

    test('hola con datos y ACK mal formado', () {
      expect(motivo(sobre(t: 'hola', d: {'x': 1})), MotivoRechazo.datos);
      expect(
        motivo(sobre(t: 'ack', d: {'ref': 'zzz', 'r': 'guardado'})),
        MotivoRechazo.datos,
      );
      expect(
        motivo(sobre(t: 'ack', d: {'ref': idA, 'r': 'entregado_a_bomberos'})),
        MotivoRechazo.datos,
      );
    });
  });

  test('limpiarDescripcion oculta teléfonos y recorta', () {
    expect(
      limpiarDescripcion('Llamar al 987 654 321 o +51-1-4445566'),
      'Llamar al [número oculto] o [número oculto]',
    );
    expect(limpiarDescripcion('   '), isNull);
    expect(limpiarDescripcion('a' * 400)!.length, maxDescripcion);
    // Números cortos (piso, manzana) se conservan.
    expect(limpiarDescripcion('Mz B lote 12, piso 3'), 'Mz B lote 12, piso 3');
  });
}
