import 'package:ayni_app/core/location/proveedor_gps.dart';
import 'package:ayni_app/features/onboarding/application/onboarding_providers.dart';
import 'package:ayni_app/shared/widgets/ayni_ui.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_prueba.dart';
import '../helpers/gps_falso.dart';

Finder _k(String clave) => find.byKey(Key(clave));

Future<void> _hastaConsentimiento(WidgetTester tester) async {
  await tocar(tester, _k('bienvenida-empezar'));
  await tocar(tester, _k('tutorial-saltar'));
}

Future<void> _hastaUbicacion(WidgetTester tester) async {
  await _hastaConsentimiento(tester);
  await tocar(tester, _k('consentimiento-casilla'));
  await tocar(tester, _k('consentimiento-aceptar'));
}

VoidCallback? _accion(WidgetTester tester, String clave) => tester
    .widget<FilledButton>(
      find.descendant(of: _k(clave), matching: find.byType(FilledButton)),
    )
    .onPressed;

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('primer uso', () {
    testApp('sin consentimiento abre la bienvenida, no las pestañas', (
      tester,
      app,
    ) async {
      expect(find.text('La app de tu comunidad'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    }, primerUso: true);

    testApp('con consentimiento vigente abre directamente Inicio', (
      tester,
      app,
    ) async {
      expect(find.text('La app de tu comunidad'), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);
    });

    testApp('el tutorial avanza y retrocede por sus 3 pasos', (
      tester,
      app,
    ) async {
      await tocar(tester, _k('bienvenida-empezar'));
      expect(find.text('Paso 1 de 3'), findsOneWidget);
      await tocar(tester, _k('tutorial-siguiente'));
      expect(find.text('Paso 2 de 3'), findsOneWidget);
      await tocar(tester, _k('encabezado-volver'));
      expect(find.text('Paso 1 de 3'), findsOneWidget);
      await tocar(tester, _k('tutorial-siguiente'));
      await tocar(tester, _k('tutorial-siguiente'));
      expect(find.text('Paso 3 de 3'), findsOneWidget);
      await tocar(tester, _k('tutorial-siguiente'));
      expect(find.text('Antes de empezar'), findsOneWidget);
    }, primerUso: true);

    testApp('no se avanza sin aceptar; al aceptar guarda fecha y versión', (
      tester,
      app,
    ) async {
      await _hastaConsentimiento(tester);
      expect(_accion(tester, 'consentimiento-aceptar'), isNull);
      expect(find.text('Marca la casilla para continuar.'), findsOneWidget);
      expect(app.preferencias.getString(claveVersionConsentimiento), isNull);

      await tocar(tester, _k('consentimiento-casilla'));
      expect(_accion(tester, 'consentimiento-aceptar'), isNotNull);
      expect(find.text('Marca la casilla para continuar.'), findsNothing);
      await tocar(tester, _k('consentimiento-aceptar'));

      expect(find.text('Activa tu ubicación'), findsOneWidget);
      expect(
        app.preferencias.getString(claveVersionConsentimiento),
        versionConsentimiento,
      );
      expect(
        DateTime.tryParse(
          app.preferencias.getString(claveFechaConsentimiento)!,
        ),
        isNotNull,
      );
    }, primerUso: true);

    testApp('«Ahora no» llega a Inicio sin pedir el GPS', (tester, app) async {
      await _hastaUbicacion(tester);
      await tocar(tester, _k('permiso-ahora-no'));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(app.gps.solicitudes, 0);
    }, primerUso: true);

    testApp(
      'el GPS se pide solo al tocar y, concedido, va a Inicio',
      (tester, app) async {
        await _hastaUbicacion(tester);
        expect(app.gps.solicitudes, 0);
        await tocar(tester, _k('permiso-activar'));
        expect(app.gps.solicitudes, 1);
        expect(find.byType(NavigationBar), findsOneWidget);
      },
      primerUso: true,
      gps: () => GpsFalso(alSolicitar: PermisoGps.concedido),
    );

    testApp(
      'GPS bloqueado: avisa, ofrece Ajustes y deja continuar',
      (tester, app) async {
        await _hastaUbicacion(tester);
        await tocar(tester, _k('permiso-activar'));
        expect(find.text('Activa tu ubicación'), findsOneWidget);
        expect(find.byType(AyniAviso), findsOneWidget);
        await tocar(tester, _k('permiso-ajustes'));
        expect(app.gps.ajustesAbiertos, 1);
        await tocar(tester, _k('permiso-ahora-no'));
        expect(find.byType(NavigationBar), findsOneWidget);
      },
      primerUso: true,
      gps: () => GpsFalso(alSolicitar: PermisoGps.denegadoSiempre),
    );

    testApp('el SOS nunca queda detrás del consentimiento', (
      tester,
      app,
    ) async {
      await tocar(tester, _k('bienvenida-sos'));
      expect(_k('boton-sos'), findsOneWidget);
      await tocar(tester, _k('encabezado-volver'));
      expect(find.text('La app de tu comunidad'), findsOneWidget);
    }, primerUso: true);

    testApp('«Escuchar» lee el contenido de la pantalla', (tester, app) async {
      await tocar(tester, _k('encabezado-escuchar'));
      expect(app.lector.leidos.single, contains('La app de tu comunidad'));
    }, primerUso: true);
  });

  group('ingreso', () {
    testApp('tener cuenta no evita aceptar en este teléfono', (
      tester,
      app,
    ) async {
      app.auth.cuentas['rosa@ejemplo.pe'] = (
        clave: 'clave-segura-1',
        id: 'id-rosa',
      );
      await tocar(tester, _k('bienvenida-ingresar'));
      await tester.enterText(_k('ingresar-correo'), 'rosa@ejemplo.pe');
      await tester.enterText(_k('ingresar-clave'), 'clave-segura-1');
      await tocar(tester, _k('ingresar-enviar'));
      expect(app.auth.sesionActual!.usuarioId, 'id-rosa');
      expect(find.text('Antes de empezar'), findsOneWidget);
    }, primerUso: true);

    testApp('credenciales erróneas muestran el error en español', (
      tester,
      app,
    ) async {
      await tocar(tester, _k('bienvenida-ingresar'));
      await tester.enterText(_k('ingresar-correo'), 'no@existe.pe');
      await tester.enterText(_k('ingresar-clave'), 'clave-segura-1');
      await tocar(tester, _k('ingresar-enviar'));
      expect(find.text('Correo o clave incorrectos.'), findsOneWidget);
      expect(find.text('¡Hola de nuevo!'), findsOneWidget);
    }, primerUso: true);

    testApp('correo inválido se marca en su campo, sin llamar al servidor', (
      tester,
      app,
    ) async {
      final antes = app.auth.sesionActual;
      await tocar(tester, _k('bienvenida-ingresar'));
      await tester.enterText(_k('ingresar-correo'), 'sin-arroba');
      await tester.enterText(_k('ingresar-clave'), 'clave-segura-1');
      await tocar(tester, _k('ingresar-enviar'));
      expect(find.text('Escribe un correo válido.'), findsOneWidget);
      expect(app.auth.sesionActual, antes);
    }, primerUso: true);

    testApp('«Más tarde» vuelve al perfil sin verificar', (tester, app) async {
      await tester.tap(_k('ir-perfil'));
      await tester.pumpAndSettle();
      await tocar(tester, _k('ir-verificar'));
      expect(find.text('Mínimo 8 letras o números.'), findsOneWidget);
      await tocar(tester, _k('verificar-mas-tarde'));
      expect(_k('ir-verificar'), findsOneWidget);
      expect(app.auth.sesionActual!.anonima, isTrue);
    });
  });

  group('accesibilidad', () {
    final recorridos = <String, Future<void> Function(WidgetTester)>{
      'Bienvenida': (_) async {},
      'Consentimiento': _hastaConsentimiento,
      'Ubicación': _hastaUbicacion,
    };
    recorridos.forEach((nombre, ir) {
      testApp('$nombre: todos los botones miden al menos 48×48', (
        tester,
        app,
      ) async {
        final handle = tester.ensureSemantics();
        await ir(tester);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      }, primerUso: true);
    });
  });

  group('reglas', () {
    Uri u(String ruta) => Uri.parse(ruta);

    test('sin aceptar, desvía lo normal y deja pasar lo de emergencia', () {
      for (final ruta in [
        '/',
        '/mapa',
        '/perfil',
        '/publicar/nuevo?tipo=servicio',
        '/publicar/listo/abc?tipo=servicio',
      ]) {
        expect(
          redirigirPrimerUso(aceptado: false, destino: u(ruta)),
          '/bienvenida',
          reason: ruta,
        );
      }
      for (final ruta in [
        '/bienvenida',
        '/sos',
        '/cerca',
        '/cerca/recibido/abc',
        '/p/abc',
        '/publicar/nuevo?tipo=emergencia_reporte',
        '/publicar/nuevo/frase?tipo=emergencia_reporte',
        '/publicar/listo/abc?tipo=emergencia_recurso',
        '/sos/que-pasa',
        '/sos/enviando',
        '/sos/estado/abc',
        '/sos/codigo/abc',
      ]) {
        expect(
          redirigirPrimerUso(aceptado: false, destino: u(ruta)),
          isNull,
          reason: ruta,
        );
      }
    });

    test('aceptado, nunca desvía', () {
      expect(redirigirPrimerUso(aceptado: true, destino: u('/')), isNull);
    });

    test('una versión anterior del texto ya no vale', () async {
      SharedPreferences.setMockInitialValues(const {
        claveVersionConsentimiento: 'version-anterior',
        claveFechaConsentimiento: '2026-01-01T00:00:00.000Z',
      });
      final preferencias = await SharedPreferences.getInstance();
      final c = ProviderContainer(
        overrides: [preferenciasProvider.overrideWithValue(preferencias)],
      );
      addTearDown(c.dispose);
      expect(c.read(consentimientoProvider)!.version, 'version-anterior');
      expect(c.read(consentimientoProvider.notifier).vigente, isFalse);
      await c.read(consentimientoProvider.notifier).aceptar();
      expect(c.read(consentimientoProvider.notifier).vigente, isTrue);
    });
  });
}
