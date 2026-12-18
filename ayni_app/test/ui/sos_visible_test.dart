import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

final _sos = find.byKey(const Key('encabezado-sos'));

/// El SOS debe estar a un toque desde cualquier pestaña, no solo en Inicio.
void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('Inicio no repite el SOS arriba (ya tiene el botón grande)', (
    tester,
    app,
  ) async {
    expect(_sos, findsNothing);
  });

  for (final pestana in const ['Mapa', 'Publicar', 'Perfil']) {
    testApp('$pestana: SOS a un toque, también con TalkBack', (
      tester,
      app,
    ) async {
      final handle = tester.ensureSemantics();
      await irA(tester, pestana);
      expect(_sos, findsOneWidget);
      expect(tester.getSize(_sos).height, greaterThanOrEqualTo(48));
      final datos = tester
          .getSemantics(find.bySemanticsLabel('SOS, pedir ayuda urgente'))
          .getSemanticsData();
      expect(datos.hasAction(SemanticsAction.tap), isTrue);
      await tester.tap(_sos);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('boton-sos')), findsOneWidget);
      handle.dispose();
    });
  }

  for (final ancho in const [320.0, 360.0]) {
    testWidgets('Perfil a ${ancho.toInt()} dp y 200 %: SOS, título y '
        'Escuchar caben', (tester) async {
      tester.view.devicePixelRatio = 2;
      tester.view.physicalSize = Size(ancho * 2, 760 * 2);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final errores = <String>[];
      final previo = FlutterError.onError;
      FlutterError.onError = (e) => errores.add(e.toString());
      final app = AppPrueba();
      try {
        await app.arrancar(tester);
        await irA(tester, 'Perfil');
        expect(tester.getSize(_sos).height, greaterThanOrEqualTo(48));
        final escuchar = find.byKey(const Key('encabezado-escuchar'));
        expect(tester.getSize(escuchar).width, greaterThanOrEqualTo(48));
        expect(
          tester.getRect(_sos).right,
          lessThanOrEqualTo(tester.getRect(escuchar).left),
        );
      } finally {
        FlutterError.onError = previo;
        await app.cerrar(tester);
      }
      expect(errores.where((e) => e.contains('ayni_encabezado.dart')), isEmpty);
    });
  }
}
