import 'package:ayni_app/app/tokens.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:ayni_app/features/community/presentation/inicio_screen.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

/// Las variantes de Inicio. La pantalla es alta para que `findsNothing` no
/// pase solo porque la lista perezosa aún no construyó la fila.
Future<void> _pantallaAlta(WidgetTester tester) async {
  tester.view.physicalSize = const Size(400, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpAndSettle();
}

Finder _clave(String c) => find.byKey(Key(c));

void _hay(List<String> claves) {
  for (final c in claves) {
    expect(_clave(c), findsOneWidget, reason: c);
  }
}

void _noHay(List<String> claves) {
  for (final c in claves) {
    expect(_clave(c), findsNothing, reason: c);
  }
}

/// El servidor declara una emergencia y la app se entera al sincronizar.
Future<void> _declarar(WidgetTester tester, AppPrueba app) async {
  app.srv.emergencia = {
    'id': 'e1',
    'titulo': 'Huaico en Chosica',
    'tipo': 'huaico',
    'lat': -12.1196,
    'lng': -77.03,
    'radio_m': 5000,
  };
  await arriba(tester);
}

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('cada combinación de red y emergencia da una sola variante', () {
    const e = Emergencia(
      id: 'e1',
      titulo: 'Huaico',
      tipo: 'huaico',
      lat: 0,
      lng: 0,
      radioM: 1,
    );
    for (final (red, emergencia, esperada) in const [
      (Conectividad.enLinea, null, VarianteInicio.normal),
      (Conectividad.desconocida, null, VarianteInicio.normal),
      (Conectividad.sinRed, null, VarianteInicio.sinInternet),
      (Conectividad.servidorInalcanzable, null, VarianteInicio.sinInternet),
      (Conectividad.enLinea, e, VarianteInicio.emergenciaActiva),
      (Conectividad.sinRed, e, VarianteInicio.emergenciaSinConfirmar),
      (
        Conectividad.servidorInalcanzable,
        e,
        VarianteInicio.emergenciaSinConfirmar,
      ),
      (Conectividad.desconocida, e, VarianteInicio.emergenciaSinConfirmar),
    ]) {
      expect(
        varianteInicio(
          ModoOperacion(conectividad: red, emergencia: emergencia),
        ),
        esperada,
        reason: '$red, $emergencia',
      );
    }
  });

  testApp('vecino: SOS, Servicios, Favores y Mi familia; sin moderación', (
    tester,
    app,
  ) async {
    await _pantallaAlta(tester);
    // Inicio amigable: logo, saludo y cuatro botones grandes de color.
    expect(find.byKey(const Key('ayni-marca')), findsOneWidget);
    expect(find.text('Elige lo que necesitas'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
    expect(find.text('Conectado'), findsOneWidget);
    _hay(['ir-sos', 'ir-servicios', 'ir-favores', 'ir-buscar-persona']);
    _hay(['ir-familia', 'resumen-estado', 'resumen-cola', 'resumen-sesion']);
    expect(find.text('Vecino'), findsOneWidget);
    _noHay(['ir-moderacion', 'acceso-sos', 'banda-nearby']);
  });

  testApp('TalkBack puede abrir los pendientes desde el resumen', (
    tester,
    app,
  ) async {
    final handle = tester.ensureSemantics();
    await _pantallaAlta(tester);
    final datos = tester
        .getSemantics(_clave('resumen-cola'))
        .getSemanticsData();
    expect(datos.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testApp('moderadora: además, el panel de moderación', (tester, app) async {
    await _pantallaAlta(tester);
    expect(find.textContaining('· Moderación'), findsOneWidget);
    _hay(['ir-sos', 'ir-servicios', 'ir-favores', 'ir-familia']);
    _hay(['ir-moderacion']);
  }, rol: 'moderador');

  testApp('sin internet: atajos, sin rojo; Servicios y Favores en una hoja', (
    tester,
    app,
  ) async {
    await _pantallaAlta(tester);
    expect(find.textContaining('Solo falta señal'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
    expect(find.text('Nada en cola'), findsOneWidget);
    _hay(['ir-sos', 'ir-directorio', 'ir-familia', 'ir-cola']);
    _noHay(['ir-servicios', 'ir-favores']);
    expect(find.textContaining('Emergencia'), findsNothing);

    await tocar(tester, _clave('ir-servicios-favores'));
    _hay(['ir-servicios', 'ir-favores']);
    await tocar(tester, _clave('ir-favores'));
    _hay(['publicar-favores']);
  }, hayRed: false);

  testApp('emergencia activa: lo importante primero y sin Servicios ni '
      'Favores; al terminar, vuelven', (tester, app) async {
    await _pantallaAlta(tester);
    await _declarar(tester, app);

    expect(find.text('Emergencia activa: Huaico en Chosica'), findsOneWidget);
    expect(find.textContaining('Declarada por la moderación'), findsOneWidget);
    expect(find.text('Lo más importante ahora'), findsOneWidget);
    _hay(['acceso-sos', 'ir-tablero', 'ir-directorio', 'ir-recursos']);
    _noHay(['ir-sos', 'ir-servicios', 'ir-favores', 'ir-servicios-favores']);
    _noHay(['ir-moderacion']);
    expect(
      find.text('Servicios y Favores vuelven cuando termine la emergencia.'),
      findsOneWidget,
    );

    // Solo ve la ubicación exacta quien el servidor autoriza.
    expect(
      find.text('Quien te ayude verá tu ubicación exacta'),
      findsOneWidget,
    );
    expect(find.textContaining('Tus vecinos verán'), findsNothing);

    app.srv.emergencia = null;
    await arriba(tester);
    _hay(['ir-sos', 'ir-servicios', 'ir-favores']);
    _noHay(['acceso-sos', 'ir-tablero']);
  });

  testApp('la moderación conserva su panel durante la emergencia', (
    tester,
    app,
  ) async {
    await _pantallaAlta(tester);
    await _declarar(tester, app);
    _hay(['ir-moderacion']);
  }, rol: 'moderador');

  testApp('perder la red durante la emergencia la deja sin confirmar: '
      'nunca rojo, con SOS y sin Servicios', (tester, app) async {
    await _pantallaAlta(tester);
    await _declarar(tester, app);
    app.cambiarRed(false);
    await tester.pumpAndSettle();

    final estado = find.text('Emergencia sin confirmar');
    expect(estado, findsOneWidget);
    expect(tester.widget<Text>(estado).style?.color, AyniColor.avisoTexto);
    expect(find.textContaining('Emergencia activa'), findsNothing);
    expect(find.textContaining('Sin internet no sabemos'), findsOneWidget);
    expect(find.text('Sin internet · Red apagada'), findsOneWidget);
    expect(find.textContaining('Última copia guardada'), findsOneWidget);
    _hay(['acceso-sos', 'ir-tablero', 'ir-directorio']);
    _noHay(['ir-recursos', 'ir-servicios', 'ir-favores']);
    _noHay(['ir-servicios-favores']);
  });

  testApp('Escuchar lee el estado de la variante', (tester, app) async {
    await _declarar(tester, app);
    await tocar(tester, _clave('encabezado-escuchar'));
    expect(app.lector.leidos.last, contains('Emergencia activa'));
    expect(app.lector.leidos.last, contains('Huaico en Chosica'));
  });

  testApp('Buscar persona está en cada variante con red o emergencia', (
    tester,
    app,
  ) async {
    await _pantallaAlta(tester);
    _hay(['ir-buscar-persona']);
    await _declarar(tester, app);
    _hay(['ir-buscar-persona']);
    app.cambiarRed(false);
    await tester.pumpAndSettle();
    _hay(['ir-buscar-persona']);
  });

  testApp('Buscar persona también está sin internet', (tester, app) async {
    await _pantallaAlta(tester);
    _hay(['ir-buscar-persona']);
  }, hayRed: false);

  for (final (destino, contenido) in const [
    ('Buscar persona', 'bp-buscada'),
    ('Servicios', 'publicar-servicios'),
    ('Favores', 'publicar-favores'),
    ('SOS', 'boton-sos'),
  ]) {
    testApp('$destino se abre con un solo encabezado', (tester, app) async {
      await irA(tester, destino);
      _hay(['encabezado-volver', contenido]);
      _noHay(['volver']);
    });
  }

  // Inicio amigable: con letra grande y pantalla angosta no desborda y los
  // cuatro botones siguen siendo tocables.
  for (final ancho in const [320.0, 360.0]) {
    for (final escala in const [1.0, 1.5, 2.0]) {
      testWidgets('Inicio a ${ancho.toInt()} dp y ${(escala * 100).toInt()} %: '
          'sin desbordes', (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = Size(ancho * 2, 760 * 2);
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final errores = <String>[];
        final previo = FlutterError.onError;
        FlutterError.onError = (e) => errores.add(e.toString());
        final app = AppPrueba();
        try {
          await app.arrancar(tester);
          for (final c in [
            'ir-servicios',
            'ir-favores',
            'ir-sos',
            'ir-buscar-persona',
            'resumen-cola',
          ]) {
            await ver(tester, _clave(c));
            final t = tester.getSize(_clave(c));
            expect(t.height, greaterThanOrEqualTo(48), reason: c);
          }
        } finally {
          FlutterError.onError = previo;
          await app.cerrar(tester);
        }
        bool deInicio(String e) =>
            e.contains('inicio_screen.dart') ||
            e.contains('ayni_marca.dart') ||
            e.contains('ayni_encabezado.dart');
        expect(errores.where(deInicio), isEmpty);
      });
    }
  }
}
