import 'package:ayni_app/features/emergencia/application/sos_en_curso.dart';
import 'package:ayni_app/features/emergencia/domain/sos_compacto.dart';
import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:ayni_app/core/sync/modo.dart' show Ubicacion;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

/// Bloque sábado noche: aviso oficial, «Oír», SOS sostenido con
/// cancelación y SMS de respaldo. Voz y enlaces externos son falsos: se
/// prueba QUÉ se pediría al sistema, no el marcador ni el motor TTS.
void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('aviso de servicios oficiales', () {
    testApp('dice que Ayni no los reemplaza y cada botón marca su número '
        'sin llamar solo', (tester, app) async {
      await irA(tester, 'SOS');
      await tocar(tester, find.byKey(const Key('llamar-emergencias')));
      await ver(tester, find.byKey(const Key('aviso-oficial')));
      expect(
        tester.widget<Text>(find.byKey(const Key('aviso-oficial'))).data,
        contains('no reemplaza'),
      );
      for (final n in ['105', '116', '106', '115']) {
        await tocar(tester, find.byKey(Key('llamar-$n')));
      }
      expect(app.enlacesAbiertos.map((u) => u.toString()), [
        'tel:105',
        'tel:116',
        'tel:106',
        'tel:115',
      ]);
    });

    testApp('con lector de pantalla, el doble toque también marca', (
      tester,
      app,
    ) async {
      final handle = tester.ensureSemantics();
      await irA(tester, 'SOS');
      await tocar(tester, find.byKey(const Key('llamar-emergencias')));
      await ver(tester, find.byKey(const Key('llamar-105')));
      final etiqueta = RegExp(r'^Llamar a .*105$');
      expect(
        tester.getSemantics(find.bySemanticsLabel(etiqueta)),
        isSemantics(hasTapAction: true, isButton: true),
      );
      tester.semantics.tap(find.semantics.byLabel(etiqueta));
      await tester.pump();
      expect(app.enlacesAbiertos.map((u) => u.toString()), ['tel:105']);
      handle.dispose();
    });

    testApp('«Oír este aviso» lo lee con los números dígito a dígito', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await tocar(tester, find.byKey(const Key('llamar-emergencias')));
      await tocar(tester, find.byKey(const Key('oir-aviso')));
      expect(app.lector.leidos, hasLength(1));
      final t = app.lector.leidos.single;
      expect(t, contains('no reemplaza'));
      expect(t, contains('Policía: 1 0 5'));
      expect(t, contains('SAMU: 1 0 6'));
    });
  });

  group('SOS sostenido', () {
    testApp('soltar antes de 3 s NO abre nada y explica qué hacer', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      final boton = find.byKey(const Key('boton-sos'));
      await ver(tester, boton);
      await mantenerPresionado(
        tester,
        boton,
        const Duration(milliseconds: 1500),
      );
      expect(find.byKey(const Key('sos-herido')), findsNothing);
      expect(find.textContaining('Mantén presionado el botón 3'), findsOne);
      expect(await app.db.select(app.db.reportesSos).get(), isEmpty);
    });

    testApp('sostener los 3 s abre las categorías sin regañar al soltar', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await mantenerPresionado(
        tester,
        find.byKey(const Key('boton-sos')),
        const Duration(milliseconds: 3200),
      );
      expect(find.byKey(const Key('sos-herido')), findsOneWidget);
      expect(find.textContaining('Mantén presionado el botón 3'), findsNothing);
    });

    testApp('CANCELAR dentro de los 5 s no guarda ni envía nada', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      final boton = find.byKey(const Key('boton-sos'));
      await ver(tester, boton);
      await mantenerPresionado(
        tester,
        boton,
        const Duration(milliseconds: 3200),
      );
      await tester.tap(find.byKey(const Key('sos-herido')));
      await tester.pumpAndSettle();
      expect(find.text('Se enviará en 5 s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Se enviará en 3 s'), findsOneWidget);
      await tocar(tester, find.byKey(const Key('sos-cancelar')));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sos-en-curso')), findsNothing);
      expect(await app.db.select(app.db.reportesSos).get(), isEmpty);
      expect(app.srv.filas, isEmpty);
    });

    testApp('sin cancelar, a los 5 s se guarda solo (una vez)', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await pedirSos(tester, 'herido', esperar: true);
      expect(find.textContaining('Guardado en tu celular'), findsNothing);
      expect(find.text('Tus vecinos ya pueden verlo'), findsOne);
      expect(await app.db.select(app.db.reportesSos).get(), hasLength(1));
      await tester.pump(const Duration(seconds: 6));
      expect(await app.db.select(app.db.reportesSos).get(), hasLength(1));
    });

    testApp('alternativa accesible: sin pulsación sostenida, con '
        'confirmación y los mismos 5 s', (tester, app) async {
      await irA(tester, 'SOS');
      await tocar(tester, find.byKey(const Key('sos-sin-mantener')));
      expect(find.text('¿Pedir ayuda a tus vecinos?'), findsOneWidget);
      await tocar(tester, find.byKey(const Key('sos-confirmar-sin-mantener')));
      await tocar(tester, find.byKey(const Key('sos-otra-urgencia')));
      await tocar(tester, find.byKey(const Key('sos-atrapado')));
      expect(find.byKey(const Key('sos-cancelar')), findsOneWidget);
      await tocar(tester, find.byKey(const Key('sos-enviar-ya')));
      expect(await app.db.select(app.db.reportesSos).get(), hasLength(1));
    });

    testApp('TalkBack: la acción larga del lector abre las categorías', (
      tester,
      app,
    ) async {
      final sem = tester.ensureSemantics();
      await irA(tester, 'SOS');
      final boton = find.byKey(const Key('boton-sos'));
      await ver(tester, boton);
      expect(
        tester.getSemantics(boton).label,
        contains('Mantén presionado 3 segundos'),
      );
      tester.semantics.longPress(
        find.semantics.byLabel(RegExp('Mantén presionado 3 segundos')),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sos-herido')), findsOneWidget);
      sem.dispose();
    });
  });

  group('flujo v4', () {
    testApp('Vida en riesgo viaja como motivo legible, no como «otro»', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await pedirSos(tester, 'vida');
      final fila = app.srv.filas.values.single;
      expect(fila['categoria'], 'otro');
      expect(fila['titulo'], 'SOS: Vida en riesgo');
      expect(fila['descripcion'], 'Vida en riesgo');
      expect(fila['urgencia'], 3);
    });

    testApp('Volver durante la cuenta atrás cancela: no se envía nada', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      final boton = find.byKey(const Key('boton-sos'));
      await mantenerPresionado(
        tester,
        boton,
        const Duration(milliseconds: 3200),
      );
      await tocar(tester, find.byKey(const Key('sos-herido')));
      await tocar(tester, find.byKey(const Key('encabezado-volver')));
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(await app.db.select(app.db.reportesSos).get(), isEmpty);
      expect(find.byKey(const Key('boton-sos')), findsOneWidget);
    });

    testApp('sin internet ofrece otras vías y permite retirar el SOS', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await pedirSos(tester, 'herido');
      expect(find.text('Tu SOS está guardado'), findsOneWidget);
      expect(find.byKey(const Key('sos-codigo-qr')), findsOneWidget);
      await ver(tester, find.byKey(const Key('sos-retirar')));
      await tocar(tester, find.byKey(const Key('sos-retirar')));
      expect(await app.db.select(app.db.reportesSos).get(), isEmpty);
      expect(await app.db.select(app.db.outbox).get(), isEmpty);
    }, hayRed: false);

    testApp('el mensaje con código lleva el SOS y la zona, no la casa', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await pedirSos(tester, 'derrumbe');
      await tocar(tester, find.byKey(const Key('sos-codigo-sms')));
      expect(find.byKey(const Key('sos-qr')), findsOneWidget);
      await tocar(tester, find.byKey(const Key('sos-compartir')));
      final texto = app.textosCompartidos.single;
      expect(texto, contains('Mi casa se dañó'));
      final sos = desempaquetarSos(texto)!;
      expect(sos.categoria, 'derrumbe');
      expect(sos.lat, closeTo(double.parse(sos.lat.toStringAsFixed(3)), 1e-9));

      await tocar(tester, find.byKey(const Key('sos-abrir-mensaje')));
      expect(app.enlacesAbiertos.single.scheme, 'sms');
      expect(
        Uri.decodeComponent(app.enlacesAbiertos.single.query),
        contains('AYNI1.'),
      );
    }, hayRed: false);

    testApp('confirmado: muestra quién va en camino y permite cerrarlo', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await pedirSos(tester, 'herido');
      expect(find.byKey(const Key('sos-confirmado')), findsOneWidget);
      expect(find.text('Aún nadie ha avisado que va en camino.'), findsOne);
      for (final prohibido in ['entregado', 'Entregado', 'ya lo ven']) {
        expect(find.textContaining(prohibido), findsNothing);
      }
      await tocar(tester, find.byKey(const Key('sos-a-salvo')));
      await tocar(tester, find.byKey(const Key('sos-a-salvo-confirmar')));
      await tester.pumpAndSettle();
      expect(app.srv.estados.values.single, 'resuelta');
    });

    testApp('un SOS abierto se puede retomar desde el inicio del SOS', (
      tester,
      app,
    ) async {
      await irA(tester, 'SOS');
      await pedirSos(tester, 'herido');
      await irA(tester, 'SOS');
      await tocar(tester, find.byKey(const Key('sos-abierto')));
      expect(find.byKey(const Key('sos-confirmado')), findsOneWidget);
    });
  });

  group('SMS de respaldo', () {
    testApp('abre la app de mensajes con contactos de Mi familia y texto '
        'prellenado; no envía nada', (tester, app) async {
      await FamiliaRepository(app.familia)
          .agregarContacto(nombre: 'Rosa', telefono: '987654321');
      await irA(tester, 'SOS');
      await tocar(tester, find.byKey(const Key('sms-respaldo')));
      expect(app.enlacesAbiertos, hasLength(1));
      final u = app.enlacesAbiertos.single;
      expect(u.scheme, 'sms');
      expect(u.path, '987654321');
      expect(Uri.decodeComponent(u.query), contains('AYNI SOS'));
      expect(find.textContaining('toca Enviar'), findsOneWidget);
    });

    test('texto del SMS: ubicación propia redondeada a ~100 m y solo si '
        'es GPS', () {
      final con = textoSmsSos(
        categoria: 'herido',
        ubicacion: const Ubicacion(-12.1234567, -77.0298765),
        esGps: true,
      );
      expect(con, contains('-12.123,-77.030'));
      expect(con, isNot(contains('-12.1234')));
      final sin = textoSmsSos(ubicacion: const Ubicacion(-12.12, -77.03));
      expect(sin, contains('No tengo mi ubicación GPS'));
      expect(sin, isNot(contains('maps.google')));
    });

    test('uriSms: espacios como %20 (no +), sin duplicados, máx 5', () {
      final u = uriSms([
        '987 654 321',
        '987654321',
        '+51 912345678',
        'x',
      ], 'a b');
      expect(u.toString(), 'sms:987654321,+51912345678?body=a%20b');
      expect(
        uriSms(List.generate(8, (i) => '90000000$i'), '').path.split(','),
        hasLength(5),
      );
    });
  });
}
