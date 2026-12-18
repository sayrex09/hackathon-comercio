import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

/// A 200 % los accesos de Inicio quedan bajo el pliegue (lista perezosa):
/// se desplaza hasta ellos en vez de usar irA, que no los ve.
Future<void> _ir(
  WidgetTester tester,
  String destino, {
  required bool red,
}) async {
  const interiores = {
    'SOS': 'ir-sos',
    'Servicios': 'ir-servicios',
    'Favores': 'ir-favores',
  };
  final clave = interiores[destino];
  if (clave == null) return irA(tester, destino);
  await irA(tester, 'Inicio');
  if (destino != 'SOS') {
    // Sin internet, Servicios y Favores se eligen en una hoja.
    final hoja = find.byKey(const Key('ir-servicios-favores'));
    final acceso = red ? find.byKey(Key(clave)) : hoja;
    await ver(tester, acceso);
    await tocar(tester, acceso);
    if (!red) await tocar(tester, find.byKey(Key(clave)));
    return;
  }
  final sos = find.byKey(const Key('ir-sos'));
  if (sos.evaluate().isEmpty) await ver(tester, sos);
  await tocar(tester, sos);
}

/// Letra al 200 % en un celular angosto: ninguna pantalla principal puede
/// desbordar (franjas amarillas/negras) ni perder sus botones.
void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  const destinos = [
    'Inicio',
    'Mapa',
    'Publicar',
    'Perfil',
    'SOS',
    'Servicios',
    'Favores',
  ];

  for (final ancho in const [320.0, 360.0]) {
    for (final red in const [true, false]) {
      for (final destino in destinos) {
        testWidgets('$destino a ${ancho.toInt()} dp, 200 %, '
            '${red ? 'con' : 'sin'} red: sin desbordes', (tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = Size(ancho * 2, 720 * 2);
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final errores = <String>[];
          final previo = FlutterError.onError;
          FlutterError.onError = (e) => errores.add(
            '${e.exceptionAsString().split('\n').first} @ '
            '${e.informationCollector?.call().take(3).join(' | ')}',
          );
          final app = AppPrueba(hayRed: red);
          try {
            await app.arrancar(tester);
            await _ir(tester, destino, red: red);
            // En pantallas interiores, lo fijo no puede tapar el contenido.
            final contenido = find.byKey(const Key('pantalla-contenido'));
            if (contenido.evaluate().isNotEmpty) {
              expect(
                tester.getSize(contenido.first).height,
                greaterThanOrEqualTo(160),
                reason: 'el contenido desplazable debe verse',
              );
            }
          } finally {
            FlutterError.onError = previo;
            await app.cerrar(tester);
          }
          expect(errores, isEmpty, reason: errores.join('\n'));
        });
      }
    }
  }
}
