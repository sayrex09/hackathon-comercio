import 'package:ayni_app/shared/widgets/ayni_encabezado.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Defecto del Rediseño v4 (ayni_encabezado.dart:55): al 200 % «Escuchar»
/// ocupaba toda la fila y «Volver» quedaba con ancho cero. Un desborde aquí
/// debe hacer FALLAR la prueba, no quedar oculto.
void main() {
  for (final (ancho, escala) in [(320.0, 1.0), (320.0, 2.0), (360.0, 2.0)]) {
    testWidgets('encabezado interior ${ancho.toInt()} dp, '
        '${(escala * 100).toInt()} %: Volver y Escuchar tocables', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = Size(ancho * 2, 700 * 2);
      tester.platformDispatcher.textScaleFactorTestValue = escala;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: SafeArea(child: AyniEncabezado.interior(lectura: 'Ficha')),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      for (final k in ['encabezado-volver', 'encabezado-escuchar']) {
        final t = tester.getSize(find.byKey(Key(k)));
        expect(t.width, greaterThanOrEqualTo(48), reason: k);
        expect(t.height, greaterThanOrEqualTo(48), reason: k);
      }
      // TalkBack sigue anunciando ambos botones.
      expect(find.bySemanticsLabel('Volver'), findsOneWidget);
      expect(find.bySemanticsLabel('Escuchar esta pantalla'), findsOneWidget);
      // Con letra grande «Escuchar» queda solo con el ícono.
      expect(find.text('Escuchar'), escala >= 1.5 ? findsNothing : findsOne);
    });
  }
}
