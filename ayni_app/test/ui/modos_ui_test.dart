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
    expect(find.byKey(const Key('banda-emergencia')), findsNothing);
  });

  testApp('sin internet: opción visible, 1.ª vez explica; luego reconectar '
      'es un toque sin diálogos; y NO se trata como emergencia', (
    tester,
    app,
  ) async {
    expect(find.byKey(const Key('banda-emergencia')), findsNothing);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).colorScheme.primary, isNot(const Color(0xFFDC2626)));

    expect(banda, findsOneWidget);
    expect(
      find.textContaining('Sin internet: puedes compartir SOS'),
      findsOneWidget,
    );
    expect(find.text('Nearby desactivado'), findsOneWidget);
    expect(app.nearby.alias, isNull, reason: 'nunca se enciende solo');
    expect(
      find.descendant(of: encender, matching: find.text('Activar')),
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
    expect(find.text('Nearby: buscando teléfonos…'), findsOneWidget);

    await tester.tap(apagar);
    await tester.pumpAndSettle();
    expect(app.nearby.detenido, isTrue);
    expect(find.text('Nearby desactivado'), findsOneWidget);
    expect(
      find.descendant(of: encender, matching: find.text('Reconectar')),
      findsOneWidget,
    );

    await tester.tap(encender);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('dialogo-nearby')), findsNothing);
    expect(app.permisosNearby.pedidos, 1, reason: 'sin volver a preguntar');
    expect(find.text('Nearby: buscando teléfonos…'), findsOneWidget);
  }, hayRed: false);

  testApp('emergencia declarada: SOS primero y Nearby a un toque, aun con '
      'internet; sin encenderlo solo', (tester, app) async {
    app.srv.emergencia = {
      'id': 'e1',
      'titulo': 'Sismo en Lima',
      'tipo': 'sismo',
      'lat': -12.1196,
      'lng': -77.03,
      'radio_m': 5000,
    };
    await tester.tap(find.byKey(const Key('sincronizar-ahora')));
    await tester.pumpAndSettle();
    final emerg = find.byKey(const Key('banda-emergencia'));
    expect(emerg, findsOneWidget);
    expect(banda, findsOneWidget);
    expect(
      tester.getTopLeft(emerg).dy,
      lessThan(tester.getTopLeft(banda).dy),
      reason: 'el SOS va antes que Nearby',
    );
    expect(find.byKey(const Key('acceso-sos')), findsOneWidget);
    expect(
      find.textContaining('Emergencia: conéctate con teléfonos'),
      findsOneWidget,
    );
    expect(app.nearby.alias, isNull);
  });
}
