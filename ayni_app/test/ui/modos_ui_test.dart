import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

/// Normal / sin internet / emergencia declarada, y la activación de Nearby
/// desde la banda del shell. Transporte y permisos FALSOS.
void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  final banda = find.byKey(const Key('banda-nearby'));
  final encender = find.descendant(
    of: banda,
    matching: find.byKey(const Key('nearby-encender')),
  );
  final apagar = find.descendant(
    of: banda,
    matching: find.byKey(const Key('nearby-apagar')),
  );

  testApp('con internet y sin emergencia no se muestra Nearby', (
    tester,
    app,
  ) async {
    expect(banda, findsNothing);
  });

  testApp('sin internet: opción visible, 1.ª vez explica; luego reconectar '
      'es un toque sin diálogos; y NO se trata como emergencia', (
    tester,
    app,
  ) async {
    expect(find.textContaining('Emergencia'), findsNothing);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).colorScheme.primary, isNot(const Color(0xFFDC2626)));

    expect(banda, findsOneWidget);
    expect(find.text('Sin internet · Red apagada'), findsOneWidget);
    expect(app.nearby.alias, isNull, reason: 'nunca se enciende solo');
    expect(
      find.descendant(of: encender, matching: find.text('Encender')),
      findsOneWidget,
    );

    await tester.tap(encender);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dialogo-nearby')), findsOneWidget);
    expect(find.textContaining('nombre al azar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('dialogo-nearby-aceptar')));
    await tester.pumpAndSettle();
    expect(app.permisosNearby.pedidos, 1);
    expect(app.nearby.alias, isNotNull);
    expect(find.text('Buscando celulares cercanos…'), findsOneWidget);

    await tester.tap(apagar);
    await tester.pumpAndSettle();
    expect(app.nearby.detenido, isTrue);
    expect(find.text('Sin internet · Red apagada'), findsOneWidget);

    await tester.tap(encender);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dialogo-nearby')), findsNothing);
    expect(app.permisosNearby.pedidos, 1, reason: 'sin volver a preguntar');
    expect(find.text('Buscando celulares cercanos…'), findsOneWidget);
  }, hayRed: false);

  testApp('emergencia declarada: la red cercana a un toque, aun con internet; '
      'sin encenderla sola', (tester, app) async {
    app.srv.emergencia = {
      'id': 'e1',
      'titulo': 'Sismo en Lima',
      'tipo': 'sismo',
      'lat': -12.1196,
      'lng': -77.03,
      'radio_m': 5000,
    };
    await arriba(tester);
    expect(banda, findsOneWidget);
    expect(find.byKey(const Key('acceso-sos')), findsOneWidget);
    expect(find.text('Emergencia · Red apagada'), findsOneWidget);
    expect(encender, findsOneWidget);
    expect(app.nearby.alias, isNull);
  });
}
