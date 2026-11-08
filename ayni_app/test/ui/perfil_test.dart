import 'dart:convert';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/location/proveedor_gps.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';
import '../helpers/gps_falso.dart';

/// «Mi perfil»: cabecera, tarjeta «Protege tu cuenta», flujo de cuenta
/// separado, accesos por sección, GPS honesto, cierre de sesión con
/// confirmación y letra al 100 / 150 / 200 % sin desbordes.
/// La lista es perezosa: se vuelve arriba y se lleva el elemento a la
/// vista antes de mirarlo (`ver` solo desplaza hacia abajo).
Future<Finder> visible(WidgetTester tester, Finder f) async {
  tester
      .state<ScrollableState>(find.byType(Scrollable).first)
      .position
      .jumpTo(0);
  await tester.pumpAndSettle();
  await ver(tester, f);
  return f;
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  Future<void> abrirPerfil(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
  }

  Future<void> verificar(
    WidgetTester tester, {
    String correo = 'r@a.pe',
  }) async {
    await tocar(tester, find.byKey(const Key('abrir-verificar')));
    for (final (k, v) in [
      ('verificar-correo', correo),
      ('verificar-clave', 'clave-segura-1'),
    ]) {
      await ver(tester, find.byKey(Key(k)));
      await tester.enterText(find.byKey(Key(k)), v);
    }
    await tocar(tester, find.byKey(const Key('verificar-enviar')));
  }

  Future<String> textoUbicacion(WidgetTester tester) async {
    final f = find.byKey(const Key('perfil-ubicacion-texto'));
    await visible(tester, f);
    return tester.widget<Text>(f).data!;
  }

  Future<void> guardarUbicacion(AppPrueba app) => app.db.guardarEstado(
    DatoSync.ubicacionRef,
    jsonEncode({
      'lat': -12.12,
      'lng': -77.03,
      'fuente': 'gps',
      'precision': 8.0,
      'reducida': false,
      'en': DateTime(2026, 11, 8, 9, 30).toUtc().toIso8601String(),
    }),
    DateTime.now(),
  );

  group('cabecera y cuenta', () {
    testApp('anónimo: rol real, «sin verificar», tarjeta y sin cerrar sesión', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      expect(find.byKey(const Key('perfil-cabecera')), findsOneWidget);
      expect(find.byKey(const Key('perfil-nombre')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('perfil-rol')),
          matching: find.text('Vecino'),
        ),
        findsOneWidget,
      );
      expect(find.text('Cuenta sin verificar'), findsOneWidget);
      expect(find.byKey(const Key('tarjeta-proteger')), findsOneWidget);
      // El formulario ya no está incrustado en el perfil.
      expect(find.byKey(const Key('verificar-correo')), findsNothing);
      // Cerrar una sesión anónima la perdería: no se ofrece.
      expect(find.byKey(const Key('cerrar-sesion')), findsNothing);
      expect(find.byKey(const Key('perfil-moderacion')), findsNothing);
      // Sin funciones inventadas.
      expect(find.textContaining('Google'), findsNothing);
    });

    testApp('moderador: muestra su rol y el acceso a Moderación', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      expect(
        find.descendant(
          of: find.byKey(const Key('perfil-rol')),
          matching: find.text('Moderador'),
        ),
        findsOneWidget,
      );
      await tocar(tester, find.byKey(const Key('perfil-moderacion')));
      expect(find.byKey(const Key('em-titulo')), findsOneWidget);
    }, rol: 'moderador');

    testApp('con «Confirm email» (nube) no se declara verificada: '
        'pide revisar el correo', (tester, app) async {
      app.auth.confirmarCorreo = true;
      final id = app.auth.sesionActual!.usuarioId;
      await abrirPerfil(tester);
      await verificar(tester);
      expect(find.byKey(const Key('verificar-pendiente')), findsOneWidget);
      expect(find.textContaining('r@a.pe'), findsOneWidget);
      expect(app.auth.sesionActual!.anonima, isTrue);
      expect(app.auth.sesionActual!.usuarioId, id);
      await tocar(tester, find.text('Volver a mi perfil'));
      expect(
        await visible(tester, find.text('Cuenta sin verificar')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('tarjeta-proteger')), findsOneWidget);
    });

    testApp('el flujo de cuenta tiene «volver» y no cambia nada al salir', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      await tocar(tester, find.byKey(const Key('abrir-verificar')));
      expect(find.text('Proteger mi cuenta'), findsWidgets);
      await tocar(tester, find.byKey(const Key('volver')));
      expect(find.byKey(const Key('perfil-cabecera')), findsOneWidget);
      expect(app.auth.sesionActual!.anonima, isTrue);
    });

    testApp('cancelar el cierre de sesión conserva la cuenta', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      await verificar(tester);
      final id = app.auth.sesionActual!.usuarioId;
      expect(find.byKey(const Key('tarjeta-proteger')), findsNothing);
      await tocar(tester, find.byKey(const Key('cerrar-sesion')));
      expect(find.text('¿Cerrar sesión?'), findsOneWidget);
      await tocar(tester, find.text('Cancelar'));
      expect(app.auth.sesionActual!.usuarioId, id);
      expect(app.auth.sesionActual!.anonima, isFalse);
      expect(
        await visible(tester, find.text('Cuenta verificada')),
        findsOneWidget,
      );
    });
  });

  group('accesos', () {
    testApp('Mi familia abre su pantalla (base local cifrada)', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      await tocar(tester, find.byKey(const Key('perfil-familia')));
      expect(find.byKey(const Key('aviso-privacidad-familia')), findsOneWidget);
    });

    testApp('la distancia de búsqueda es el ajuste real (radioProvider)', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      expect(await visible(tester, find.text('Hasta 1 km')), findsOneWidget);
      await tocar(tester, find.byKey(const Key('perfil-radio')));
      await tocar(tester, find.byKey(const Key('radio-3000')));
      expect(find.text('Hasta 3 km'), findsOneWidget);
    });
  });

  group('ubicación', () {
    testApp('sin permiso: no dice «GPS activo» y no pide permiso al abrir', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      expect(await textoUbicacion(tester), 'Ubicación no disponible');
      expect(find.text('GPS activo'), findsNothing);
      expect(app.gps.solicitudes, 0);
      await tocar(tester, find.byKey(const Key('perfil-usar-gps')));
      expect(app.gps.solicitudes, 1);
    });

    testApp('permiso denegado para siempre: lleva a Ajustes', (
      tester,
      app,
    ) async {
      await abrirPerfil(tester);
      expect(find.byKey(const Key('perfil-usar-gps')), findsNothing);
      await tocar(tester, find.byKey(const Key('perfil-abrir-ajustes')));
      expect(app.gps.ajustesAbiertos, 1);
    }, gps: () => GpsFalso(permiso: PermisoGps.denegadoSiempre));

    testApp(
      'permiso y lectura actual: «GPS activo»',
      (tester, app) async {
        await abrirPerfil(tester);
        expect(await textoUbicacion(tester), 'GPS activo');
        expect(find.text('Actualizar mi ubicación'), findsOneWidget);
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

    testWidgets('ubicación guardada sin permiso: «Última ubicación», no '
        '«GPS activo»', (tester) async {
      final app = AppPrueba(gps: GpsFalso(permiso: PermisoGps.denegado));
      await guardarUbicacion(app);
      await app.arrancar(tester);
      try {
        await abrirPerfil(tester);
        expect(await textoUbicacion(tester), startsWith('Última ubicación'));
        expect(
          await visible(tester, find.textContaining('No es la de ahora')),
          findsOneWidget,
        );
        expect(find.text('GPS activo'), findsNothing);
        expect(app.gps.solicitudes, 0);
      } finally {
        await app.cerrar(tester);
      }
    });
  });

  group('letra grande sin desbordes', () {
    for (final (ancho, escala) in [
      (360.0, 1.0),
      (360.0, 1.5),
      (360.0, 2.0),
      (320.0, 2.0),
    ]) {
      for (final moderador in [false, true]) {
        final quien = moderador ? 'moderador verificado' : 'anónimo';
        testWidgets('${ancho.toInt()} dp, ${(escala * 100).toInt()} %, '
            '$quien', (tester) async {
          tester.view.devicePixelRatio = 2;
          tester.view.physicalSize = Size(ancho * 2, 760 * 2);
          tester.platformDispatcher.textScaleFactorTestValue = escala;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

          final errores = <FlutterErrorDetails>[];
          final previo = FlutterError.onError;
          FlutterError.onError = errores.add;
          final app = AppPrueba(
            rol: moderador ? 'moderador' : 'vecino',
            gps: GpsFalso(permiso: PermisoGps.denegadoSiempre),
          );
          try {
            await guardarUbicacion(app);
            await app.arrancar(tester);
            await abrirPerfil(tester);
            if (moderador) {
              await verificar(tester);
            } else {
              // El flujo de cuenta también se juzga con letra grande.
              await tocar(tester, find.byKey(const Key('abrir-verificar')));
              await ver(tester, find.byKey(const Key('verificar-enviar')));
              await tocar(tester, find.byKey(const Key('volver')));
            }
            // Recorre toda la pantalla, con «Mis datos» abierto.
            await tocar(tester, find.byKey(const Key('editar-perfil')));
            final ultimo = moderador ? 'cerrar-sesion' : 'perfil-radio';
            await ver(tester, find.byKey(Key(ultimo)));
            if (moderador) {
              await tocar(tester, find.byKey(const Key('cerrar-sesion')));
              await ver(
                tester,
                find.byKey(const Key('confirmar-cerrar-sesion')),
              );
              await tocar(tester, find.text('Cancelar'));
            }
          } finally {
            FlutterError.onError = previo;
          }
          try {
            bool delPerfil(FlutterErrorDetails e) {
              final s = e.toString();
              return s.contains('perfil_screen.dart') ||
                  s.contains('cuenta_screen.dart');
            }

            for (final e in errores.where((e) => !delPerfil(e))) {
              final donde = RegExp(r'lib/[\w/]+\.dart:\d+').firstMatch('$e');
              // ignore: avoid_print
              print(
                'FUERA DEL PERFIL · ${e.exceptionAsString()} · ${donde?[0]}',
              );
            }
            expect(
              errores.where(delPerfil).map((e) => e.exceptionAsString()),
              isEmpty,
            );
            for (final k in ['perfil-cabecera', 'perfil-ubicacion-estado']) {
              await visible(tester, find.byKey(Key(k)));
              final r = tester.getRect(find.byKey(Key(k)));
              expect(r.left, greaterThanOrEqualTo(0), reason: k);
              expect(r.right, lessThanOrEqualTo(ancho), reason: k);
            }
          } finally {
            await app.cerrar(tester);
          }
        });
      }
    }
  });
}
