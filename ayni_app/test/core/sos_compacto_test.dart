import 'package:ayni_app/features/emergencia/domain/sos_compacto.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = '3f2a9c1e-7b44-4d10-9a55-0c1d2e3f4a5b';

const _reporte = SosCompacto(
  id: _id,
  tipo: 'emergencia_reporte',
  categoria: 'otro',
  urgencia: 3,
  lat: -12.12,
  lng: -77.03,
  creadoEn: 1794100000,
  titulo: 'SOS: Vida en riesgo',
  descripcion: 'Vida en riesgo',
);

const _recurso = SosCompacto(
  id: _id,
  tipo: 'emergencia_recurso',
  categoria: 'albergue',
  urgencia: 1,
  lat: -12.5,
  lng: -77.25,
  creadoEn: 1794100000,
  titulo: 'Tengo albergue ñandú',
  contacto: '987654321',
  ttl: 2,
);

void main() {
  group('compatibilidad con la PWA', () {
    // Generadas con src/lib/sos-codec.ts (commit 3160db5).
    const tramaReporte =
        'AYNI1.AQI_Kpwee0RNEJpVDB0uP0pb_0cQQPtonZBq78sgwAYTU09TOiBWaWRhIGVuIHJp'
        'ZXNnbw5WaWRhIGVuIHJpZXNnb9SN';
    const tramaRecurso =
        'AYNI1.AQU_Kpwee0RNEJpVDB0uP0pb_0FD4PtlQjBq78sgSQIWVGVuZ28gYWxiZXJndWUg'
        'w7FhbmTDugk5ODc2NTQzMjE3eQ';

    test('produce exactamente la misma trama', () {
      expect(empaquetarSos(_reporte), tramaReporte);
      expect(empaquetarSos(_recurso), tramaRecurso);
    });

    test('lee lo que produce la PWA', () {
      final s = desempaquetarSos(tramaRecurso)!;
      expect(s.id, _id);
      expect(s.tipo, 'emergencia_recurso');
      expect(s.categoria, 'albergue');
      expect(s.urgencia, 1);
      expect(s.lat, -12.5);
      expect(s.lng, -77.25);
      expect(s.creadoEn, 1794100000);
      expect(s.titulo, 'Tengo albergue ñandú');
      expect(s.contacto, '987654321');
      expect(s.descripcion, isNull);
      expect(s.ttl, 2);
    });
  });

  test('encuentra el código dentro de un mensaje legible', () {
    final s = desempaquetarSos(
      'AYNI SOS. Necesito ayuda.\n${empaquetarSos(_reporte)}',
    );
    expect(s?.titulo, 'SOS: Vida en riesgo');
  });

  test('recorta sin partir un carácter', () {
    final s = desempaquetarSos(
      empaquetarSos(
        SosCompacto(
          id: _id,
          tipo: 'emergencia_reporte',
          categoria: 'otro',
          urgencia: 3,
          lat: 0,
          lng: 0,
          creadoEn: 0,
          titulo: 'ñ' * 60,
        ),
      ),
    )!;
    expect(s.titulo, 'ñ' * 40);
  });

  group('rechaza lo que no es válido, sin lanzar', () {
    final buena = empaquetarSos(_reporte);

    test('sin código, o base64 roto', () {
      expect(desempaquetarSos('hola'), isNull);
      expect(desempaquetarSos('AYNI1.%%%'), isNull);
      expect(desempaquetarSos('AYNI1.AA'), isNull);
    });

    test('un byte alterado no pasa el CRC', () {
      final final_ = buena.endsWith('A') ? 'B' : 'A';
      expect(
        desempaquetarSos(buena.substring(0, buena.length - 1) + final_),
        isNull,
      );
      final medio = buena.length ~/ 2;
      final otra = buena[medio] == 'A' ? 'B' : 'A';
      expect(
        desempaquetarSos(buena.replaceRange(medio, medio + 1, otra)),
        isNull,
      );
    });
  });
}
