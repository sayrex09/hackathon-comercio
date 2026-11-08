import 'dart:convert';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/location/geo.dart';
import 'package:ayni_app/core/location/proveedor_gps.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';
import '../helpers/gps_falso.dart';

/// D2: «GPS activo» solo con una lectura de ESTA sesión y permiso vigente.
/// D1: la barra de conexión + ubicación de Inicio no desborda con pantalla
/// pequeña ni con letra al 150 % / 200 %, y no expone un «|» al lector.
void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  final indicador = find.byKey(const Key('indicador-ubicacion'));
  String textoIndicador(WidgetTester tester) => tester
      .widgetList<Text>(
        find.descendant(of: indicador, matching: find.byType(Text)),
      )
      .map((t) => t.data)
      .join();

  /// Arranca la app con una ubicación GPS ya guardada en la base local
  /// (como tras un uso anterior) y el permiso en el estado indicado.
  Future<AppPrueba> arrancarConGuardada(
    WidgetTester tester,
    GpsFalso gps,
    DateTime tomadaEn,
  ) async {
    final app = AppPrueba(gps: gps);
    await app.db.guardarEstado(
      DatoSync.ubicacionRef,
      jsonEncode({
        'lat': -12.12,
        'lng': -77.03,
        'fuente': 'gps',
        'precision': 8.0,
        'reducida': false,
        'en': tomadaEn.toUtc().toIso8601String(),
      }),
      DateTime.now(),
    );
    await app.arrancar(tester);
    return app;
  }

  group('D2 · indicador de ubicación', () {
    testApp(
      'permiso concedido y lectura actual: «GPS activo»',
      (tester, app) async {
        expect(textoIndicador(tester), 'GPS activo');
      },
      gps: () => GpsFalso(
        permiso: PermisoGps.concedido,
        lectura: LecturaGps(
          lat: -12.12,
          lng: -77.03,
          precisionM: 8,
          tomadaEn: DateTime.now(),
        ),
      ),
    );

    for (final permiso in [PermisoGps.denegado, PermisoGps.denegadoSiempre]) {
      testWidgets(
        'permiso ${permiso.name} con ubicación guardada: «Última ubicación» '
        'y su hora, sin pedir permiso ni abrir Ajustes',
        (tester) async {
          final gps = GpsFalso(permiso: permiso);
          final tomada = DateTime(2026, 11, 8, 0, 51);
          final app = await arrancarConGuardada(tester, gps, tomada);
          try {
            final t = textoIndicador(tester);
            expect(t, contains('Última ubicación'));
            expect(t, contains(horaCorta(tomada)));
            expect(t, isNot(contains('GPS activo')));
            expect(gps.solicitudes, 0, reason: 'no muestra el diálogo');
            expect(gps.ajustesAbiertos, 0, reason: 'no abre Ajustes');
          } finally {
            await app.cerrar(tester);
          }
        },
      );
    }

    testWidgets(
      'permiso concedido pero sin lectura nueva: la guardada NO es «GPS activo»',
      (tester) async {
        final gps = GpsFalso(permiso: PermisoGps.concedido); // leer() → null
        final app = await arrancarConGuardada(
          tester,
          gps,
          DateTime(2026, 11, 8, 0, 51),
        );
        try {
          expect(textoIndicador(tester), contains('Última ubicación'));
        } finally {
          await app.cerrar(tester);
        }
      },
    );

    for (final permiso in [PermisoGps.denegado, PermisoGps.denegadoSiempre]) {
      testApp(
        'permiso ${permiso.name} sin nada guardado: «Ubicación no disponible»',
        (tester, app) async {
          expect(textoIndicador(tester), 'Ubicación no disponible');
          expect(app.gps.solicitudes, 0);
          expect(app.gps.ajustesAbiertos, 0);
        },
        gps: () => GpsFalso(permiso: permiso),
      );
    }

    testApp('el lector de pantalla explica que se usa una zona de referencia', (
      tester,
      app,
    ) async {
      final handle = tester.ensureSemantics();
      expect(
        find.bySemanticsLabel(RegExp('Ubicación no disponible.*referencia')),
        findsOneWidget,
      );
      handle.dispose();
    });
  });

  group('D1 · barra de estado en pantalla pequeña', () {
    for (final (ancho, escala) in [
      (360.0, 1.0),
      (360.0, 1.5),
      (360.0, 2.0),
      (320.0, 2.0),
    ]) {
      testWidgets('${ancho.toInt()} dp, letra ${(escala * 100).toInt()} %: '
          'sin desborde y sin «|»', (tester) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = Size(ancho * 2, 760 * 2);
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        // Solo se juzga la barra de estado (lo autorizado en D1). Otros
        // desbordes de la pantalla se anotan para el informe: la fuente de
        // pruebas (1 em por carácter) es más ancha que la real y se
        // comprueban aparte en el emulador.
        final errores = <FlutterErrorDetails>[];
        final previo = FlutterError.onError;
        FlutterError.onError = errores.add;
        final gps = GpsFalso(permiso: PermisoGps.denegadoSiempre);
        // El texto más largo posible del indicador: «Última ubicación · hh:mm».
        late final AppPrueba app;
        try {
          app = await arrancarConGuardada(
            tester,
            gps,
            DateTime(2026, 11, 8, 23, 59),
          );
        } finally {
          FlutterError.onError = previo;
        }
        try {
          final handle = tester.ensureSemantics();
          bool enBarra(FlutterErrorDetails e) {
            final s = e.toString();
            return s.contains('_BarraEstadoCombinada') ||
                s.contains('_Pastilla') ||
                s.contains('indicadores.dart');
          }

          for (final e in errores.where((e) => !enBarra(e))) {
            final donde = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch('$e');
            // ignore: avoid_print
            print('FUERA DE D1 · ${e.exceptionAsString()} · ${donde?[0]}');
          }
          expect(errores.where(enBarra), isEmpty);
          final conexion = find.byKey(const Key('indicador-conexion'));
          expect(conexion, findsOneWidget);
          expect(indicador, findsOneWidget);
          // Ambas pastillas caben dentro de la pantalla.
          for (final f in [conexion, indicador]) {
            final r = tester.getRect(f);
            expect(r.left, greaterThanOrEqualTo(0));
            expect(r.right, lessThanOrEqualTo(ancho));
          }
          expect(find.text('|'), findsNothing);
          expect(find.bySemanticsLabel('|'), findsNothing);
          handle.dispose();
        } finally {
          await app.cerrar(tester);
        }
      });
    }
  });
}
