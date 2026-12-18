import 'package:ayni_app/core/modos/modo_app.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:flutter_test/flutter_test.dart';

const emergencia = Emergencia(
  id: 'e1',
  titulo: 'Sismo',
  tipo: 'sismo',
  lat: -12.05,
  lng: -77.04,
  radioM: 5000,
);

void main() {
  group('modoAppDe: perder internet NO es una emergencia', () {
    test('sin red y sin emergencia declarada → sinInternet', () {
      for (final c in [
        Conectividad.sinRed,
        Conectividad.servidorInalcanzable,
      ]) {
        expect(
          modoAppDe(ModoOperacion(conectividad: c)),
          ModoApp.sinInternet,
          reason: '$c',
        );
      }
    });

    test('solo el servidor la declara: con emergencia → emergencia, '
        'haya red o no (la de caché se marca «sin confirmar»)', () {
      for (final c in Conectividad.values) {
        final m = ModoOperacion(conectividad: c, emergencia: emergencia);
        expect(modoAppDe(m), ModoApp.emergencia, reason: '$c');
        expect(m.emergenciaSinConfirmar, c != Conectividad.enLinea);
      }
    });

    test('arrancando (conectividad desconocida) o null → normal', () {
      expect(modoAppDe(null), ModoApp.normal);
      expect(modoAppDe(const ModoOperacion()), ModoApp.normal);
      expect(
        modoAppDe(const ModoOperacion(conectividad: Conectividad.enLinea)),
        ModoApp.normal,
      );
    });
  });

  group('politicaPara: ahorrar batería sin perjudicar los SOS', () {
    PoliticaEnergia p(ModoApp m, {bool frente = true, int sos = 0}) =>
        politicaPara(modo: m, enPrimerPlano: frente, sosPendientes: sos);

    test('con internet, sync cada minuto (igual que antes)', () {
      expect(p(ModoApp.normal).intervaloSync, const Duration(minutes: 1));
      expect(p(ModoApp.emergencia).intervaloSync, const Duration(minutes: 1));
    });

    test('sin internet, cada 5 minutos', () {
      expect(p(ModoApp.sinInternet).intervaloSync, const Duration(minutes: 5));
    });

    test('en segundo plano no hay sync periódica…', () {
      for (final m in ModoApp.values) {
        expect(p(m, frente: false).intervaloSync, isNull, reason: '$m');
      }
    });

    test('…salvo que haya un SOS pendiente: entonces cada minuto, siempre', () {
      for (final m in ModoApp.values) {
        for (final frente in [true, false]) {
          expect(
            p(m, frente: frente, sos: 1).intervaloSync,
            const Duration(minutes: 1),
            reason: '$m frente=$frente',
          );
        }
      }
    });

    test('publicar reutiliza una lectura GPS de hasta 10 minutos', () {
      for (final m in ModoApp.values) {
        expect(p(m).gpsReutilizable, const Duration(minutes: 10));
      }
    });
  });
}
