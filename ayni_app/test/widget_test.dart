import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_prueba.dart';

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('sin red: modo local en gris, sin banner de emergencia, '
      'la publicación queda pendiente y se envía al volver la red', (
    tester,
    app,
  ) async {
    expect(find.text('Sin conexión · modo local'), findsOneWidget);
    expect(find.byKey(const Key('banner-emergencia')), findsNothing);
    expect(find.byKey(const Key('banda-offline')), findsOneWidget);

    await tocar(tester, find.byKey(const Key('nueva-publicacion')));
    await tester.enterText(
      find.byKey(const Key('campo-titulo')),
      'Clases de quechua',
    );
    await tester.tap(find.byKey(const Key('publicar-guardar')));
    await tester.pumpAndSettle();

    expect(find.text('servicio · pendiente'), findsOneWidget);
    await arriba(tester);
    expect(find.textContaining('1 pendientes de enviar'), findsOneWidget);
    expect(app.srv.llamadasPublicar, 0);

    app.cambiarRed(true);
    await tester.pumpAndSettle();
    expect(find.text('En línea'), findsOneWidget);
    expect(find.byKey(const Key('banda-offline')), findsNothing);
    expect(find.textContaining('0 pendientes de enviar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('servicio · enviada'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('servicio · enviada'), findsOneWidget);
    expect(app.srv.filas, hasLength(1), reason: 'sin duplicar');
  }, hayRed: false);

  testApp('emergencia declarada por el servidor: banner rojo, tema rojo y '
      'acceso rápido a SOS; sin red conserva la última confirmación', (
    tester,
    app,
  ) async {
    app.srv.emergencia = {
      'id': 'e1',
      'titulo': 'Huaico en Chosica',
      'tipo': 'huaico',
      'lat': -12.1196,
      'lng': -77.03,
      'radio_m': 5000,
    };
    // Bajo la cuadrícula de Inicio: hay que llevarlo a la vista.
    await tocar(tester, find.byKey(const Key('sincronizar-ahora')));
    expect(
      find.text('Emergencia declarada: Huaico en Chosica'),
      findsOneWidget,
    );
    expect(find.text('Confirmada por la red Ayni'), findsOneWidget);
    expect(find.byKey(const Key('banda-emergencia')), findsOneWidget);
    expect(find.byKey(const Key('acceso-sos')), findsOneWidget);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).colorScheme.primary, const Color(0xFFDC2626));

    app.cambiarRed(false);
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión · modo local'), findsOneWidget);
    expect(
      find.textContaining('Sin conexión: última confirmación'),
      findsOneWidget,
    );
    // Perder la red NO quita el rojo: se conserva lo último confirmado.
    expect(find.byKey(const Key('banda-emergencia')), findsOneWidget);
  });

  testApp('arranca con sesión anónima y tema de marca', (tester, app) async {
    expect(find.text('Sesión anónima'), findsOneWidget);
    expect(find.text('Hola, Vecino · rol: vecino'), findsOneWidget);
    expect(app.auth.anonimasCreadas, 1);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(
      Theme.of(ctx).colorScheme.primary,
      const Color(0xFF0F766E),
    ); // marca AYNI teal-700 del rediseño (5,5:1 con blanco, AA)
    expect(find.byKey(const Key('ir-moderacion')), findsNothing);
  });

  testApp('sin servidor muestra error, no se cuelga', (tester, app) async {
    expect(find.textContaining('Sin sesión'), findsOneWidget);
  }, fallarAuth: true);

  testApp('las 5 pestañas navegan a las pantallas migradas', (
    tester,
    app,
  ) async {
    for (final (pestana, clave) in [
      ('Mapa', 'mapa-conteo'),
      ('Servicios', 'publicar-servicios'),
      ('Favores', 'publicar-favores'),
      ('SOS', 'boton-sos'),
    ]) {
      await irA(tester, pestana);
      expect(find.byKey(Key(clave)), findsOneWidget, reason: pestana);
    }
    await irA(tester, 'Inicio');
    expect(find.byKey(const Key('estado-sesion')), findsOneWidget);
  });

  testApp('verificar con correo conserva el id y marca verificado', (
    tester,
    app,
  ) async {
    final idAnonimo = app.auth.sesionActual!.usuarioId;
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    expect(find.text('Cuenta sin verificar'), findsOneWidget);
    expect(find.text('Vecino'), findsWidgets);

    // El formulario ya no está en el perfil: se abre en su propio flujo.
    expect(find.byKey(const Key('verificar-correo')), findsNothing);
    await tocar(tester, find.byKey(const Key('abrir-verificar')));
    await tester.enterText(find.byKey(const Key('verificar-nombre')), 'Rosa');
    await tester.enterText(
      find.byKey(const Key('verificar-correo')),
      'rosa@ejemplo.pe',
    );
    await tester.enterText(
      find.byKey(const Key('verificar-clave')),
      'clave-segura-1',
    );
    await tocar(tester, find.byKey(const Key('verificar-enviar')));

    expect(app.auth.sesionActual!.usuarioId, idAnonimo);
    // Vuelve solo al perfil, ya verificado y sin la tarjeta.
    await arriba(tester);
    await ver(tester, find.text('Cuenta verificada'));
    expect(find.text('Cuenta verificada'), findsOneWidget);
    expect(find.byKey(const Key('tarjeta-proteger')), findsNothing);
    expect(find.text('Rosa'), findsOneWidget);
  });

  testApp('clave corta se rechaza sin llamar al servidor', (tester, app) async {
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    await tocar(tester, find.byKey(const Key('abrir-ingresar')));
    await tester.enterText(find.byKey(const Key('ingresar-correo')), 'a@b.pe');
    await tester.enterText(find.byKey(const Key('ingresar-clave')), '123');
    await tocar(tester, find.byKey(const Key('ingresar-enviar')));
    expect(find.textContaining('8+ caracteres'), findsOneWidget);
    expect(app.auth.sesionActual!.anonima, isTrue);
  });

  testApp(
    'cerrar sesión (con confirmación) vuelve a una sesión anónima nueva',
    (tester, app) async {
      final idAnonimo = app.auth.sesionActual!.usuarioId;
      await tester.tap(find.byKey(const Key('ir-perfil')));
      await tester.pumpAndSettle();
      await tocar(tester, find.byKey(const Key('abrir-verificar')));
      await tester.enterText(
        find.byKey(const Key('verificar-correo')),
        'x@y.pe',
      );
      await tester.enterText(
        find.byKey(const Key('verificar-clave')),
        'clave-segura-1',
      );
      await tocar(tester, find.byKey(const Key('verificar-enviar')));
      await tocar(tester, find.byKey(const Key('cerrar-sesion')));
      await tocar(tester, find.byKey(const Key('confirmar-cerrar-sesion')));
      expect(app.auth.sesionActual!.anonima, isTrue);
      expect(app.auth.sesionActual!.usuarioId, isNot(idAnonimo));
      await arriba(tester);
      await ver(tester, find.text('Cuenta sin verificar'));
      expect(find.text('Cuenta sin verificar'), findsOneWidget);
    },
  );
}
