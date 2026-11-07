import 'dart:convert';
import 'dart:typed_data';

import 'package:ayni_app/core/nearby/mesh_relay_engine.dart';
import 'package:ayni_app/core/nearby/protocolo_nearby.dart';
import 'package:flutter_test/flutter_test.dart';

final ahora = DateTime.utc(2026, 11, 8, 12);

MensajeNearby sos({Duration vida = const Duration(hours: 1)}) => MensajeNearby(
  tipo: TipoMensaje.sos,
  id: '11111111-2222-4333-8444-555555555555',
  origen: '0123456789abcdef0123456789abcdef',
  creadoEn: ahora,
  expiraEn: ahora.add(vida),
  datos: DatosSos(
    categoria: 'herido',
    urgencia: 3,
    lat: -12.05,
    lng: -77.04,
  ).aJson(),
);

void main() {
  group('MeshRelayEngine (fase futura, hoy deshabilitada)', () {
    const motor = MeshRelayDeshabilitado();

    test('nunca retransmite, aunque haya vecinos conectados', () async {
      final d = await motor.alRecibir(
        sos(),
        deVecino: 'a',
        vecinosConectados: const ['b', 'c', 'd'],
        ahora: ahora,
      );
      expect(d, isA<SoloEntregarLocal>());
      expect(
        (d as SoloEntregarLocal).motivo,
        MotivoNoRetransmitir.meshDeshabilitado,
      );
    });

    test('descarta lo caducado', () async {
      final d = await motor.alRecibir(
        sos(vida: const Duration(seconds: 1)),
        deVecino: 'a',
        vecinosConectados: const ['b'],
        ahora: ahora.add(const Duration(seconds: 2)),
      );
      expect(d, isA<Descartar>());
    });

    test('límite de saltos de la política', () {
      const p = PoliticaMesh(maxSaltos: 3);
      expect(superaLimiteSaltos(2, p), isFalse);
      expect(superaLimiteSaltos(3, p), isTrue);
    });

    test('la política por defecto es conservadora', () {
      const p = PoliticaMesh();
      expect(p.maxSaltos, lessThanOrEqualTo(3));
      expect(p.ttlMaximo, lessThanOrEqualTo(ttlMaximo));
      expect(p.bateriaMinimaPorcentaje, greaterThan(0));
    });
  });

  test('el protocolo v1 rechaza un mensaje con saltos (mesh apagada)', () {
    final m = jsonDecode(utf8.decode(sos().codificar())) as Map;
    m['s'] = 1;
    m['ms'] = 3;
    expect(
      () => decodificarMensaje(
        Uint8List.fromList(utf8.encode(jsonEncode(m))),
        ahora: ahora,
      ),
      throwsA(
        isA<ErrorProtocolo>().having(
          (e) => e.motivo,
          'motivo',
          MotivoRechazo.retransmisionNoAutorizada,
        ),
      ),
    );
  });
}
