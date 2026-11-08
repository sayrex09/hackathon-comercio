import 'package:ayni_app/app/tokens.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/app_prueba.dart';

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('sin red: banda gris, sin estado de emergencia, '
      'la publicación queda pendiente y se envía al volver la red', (
    tester,
    app,
  ) async {
    expect(find.text('Sin internet · Red apagada'), findsOneWidget);
    expect(find.textContaining('Emergencia'), findsNothing);

    await irA(tester, 'Perfil');
    await ver(tester, find.text('Sin conexión · modo local'));
    expect(find.text('Sin conexión · modo local'), findsOneWidget);

    await tocar(tester, find.byKey(const Key('nueva-publicacion')));
    await tester.enterText(
      find.byKey(const Key('campo-titulo')),
      'Clases de quechua',
    );
    await tester.tap(find.byKey(const Key('publicar-guardar')));
    await tester.pumpAndSettle();

    await ver(tester, find.text('servicio · pendiente'));
    expect(find.text('servicio · pendiente'), findsOneWidget);
    await arriba(tester);
    await ver(tester, find.textContaining('1 pendientes de enviar'));
    expect(find.textContaining('1 pendientes de enviar'), findsOneWidget);
    expect(app.srv.llamadasPublicar, 0);

    app.cambiarRed(true);
    await tester.pumpAndSettle();
    expect(find.text('En línea'), findsOneWidget);
    expect(find.text('Sin internet · Red apagada'), findsNothing);
    expect(find.textContaining('0 pendientes de enviar'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('servicio · enviada'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('servicio · enviada'), findsOneWidget);
    expect(app.srv.filas, hasLength(1), reason: 'sin duplicar');
  }, hayRed: false);

  testApp('emergencia declarada por el servidor: estado rojo y acceso a SOS, '
      'sin teñir el tema; sin red pasa a «sin confirmar», nunca a rojo', (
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
    await arriba(tester);
    final activa = find.text('Emergencia activa: Huaico en Chosica');
    expect(activa, findsOneWidget);
    expect(tester.widget<Text>(activa).style?.color, AyniColor.emergencia);
    expect(find.byKey(const Key('acceso-sos')), findsOneWidget);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).colorScheme.primary, AyniColor.primario);

    app.cambiarRed(false);
    await tester.pumpAndSettle();
    final sinConfirmar = find.text('Emergencia sin confirmar');
    expect(sinConfirmar, findsOneWidget);
    expect(
      tester.widget<Text>(sinConfirmar).style?.color,
      AyniColor.avisoTexto,
    );
    expect(activa, findsNothing);
    expect(find.textContaining('Sin internet no sabemos'), findsOneWidget);
    expect(find.byKey(const Key('acceso-sos')), findsOneWidget);
  });

  testApp('arranca con sesión anónima y tema verde', (tester, app) async {
    expect(find.text('Hola, Vecino'), findsOneWidget);
    expect(app.auth.anonimasCreadas, 1);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).colorScheme.primary, AyniColor.primario);
    expect(find.byKey(const Key('ir-moderacion')), findsNothing);
  });

  testApp('sin servidor muestra error, no se cuelga', (tester, app) async {
    expect(find.textContaining('Sin sesión'), findsOneWidget);
  }, fallarAuth: true);

  testApp('las 4 pestañas y los accesos de Inicio abren sus pantallas', (
    tester,
    app,
  ) async {
    for (final (pestana, clave) in [
      ('Mapa', 'mapa-conteo'),
      ('Publicar', 'publicar-tipo-servicio'),
      ('Perfil', 'ir-verificar'),
      ('Servicios', 'publicar-servicios'),
      ('Favores', 'publicar-favores'),
      ('SOS', 'boton-sos'),
    ]) {
      await irA(tester, pestana);
      expect(find.byKey(Key(clave)), findsOneWidget, reason: pestana);
    }
    await irA(tester, 'Inicio');
    expect(find.byKey(const Key('ir-sos')), findsOneWidget);
  });

  testApp('verificar con correo conserva el id y marca verificado', (
    tester,
    app,
  ) async {
    final idAnonimo = app.auth.sesionActual!.usuarioId;
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    expect(find.text('Vecino · sin verificar'), findsOneWidget);

    await tocar(tester, find.byKey(const Key('ir-verificar')));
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
    await arriba(tester);
    expect(find.text('Vecino · verificado'), findsOneWidget);
  });

  testApp('clave corta se rechaza sin llamar al servidor', (tester, app) async {
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    await tocar(tester, find.byKey(const Key('ir-ingresar')));
    await tester.enterText(find.byKey(const Key('ingresar-correo')), 'a@b.pe');
    await tester.enterText(find.byKey(const Key('ingresar-clave')), '123');
    await tocar(tester, find.byKey(const Key('ingresar-enviar')));
    expect(find.text('Mínimo 8 letras o números.'), findsOneWidget);
    expect(app.auth.sesionActual!.anonima, isTrue);
  });

  testApp('cerrar sesión vuelve a una sesión anónima nueva', (
    tester,
    app,
  ) async {
    final idAnonimo = app.auth.sesionActual!.usuarioId;
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    await tocar(tester, find.byKey(const Key('ir-verificar')));
    await tester.enterText(find.byKey(const Key('verificar-correo')), 'x@y.pe');
    await tester.enterText(
      find.byKey(const Key('verificar-clave')),
      'clave-segura-1',
    );
    await tocar(tester, find.byKey(const Key('verificar-enviar')));
    await tocar(tester, find.text('Cerrar sesión'));
    expect(app.auth.sesionActual!.anonima, isTrue);
    expect(app.auth.sesionActual!.usuarioId, isNot(idAnonimo));
    await arriba(tester);
    expect(find.text('Vecino · sin verificar'), findsOneWidget);
  });
}
