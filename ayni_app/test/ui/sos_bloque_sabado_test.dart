import 'package:ayni_app/features/emergencia/application/sos_en_curso.dart';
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
      // Va bajo «¿Qué pasa?» (los tipos ya incluyen Bomberos y Policía).
      await ver(tester, find.byKey(const Key('aviso-oficial')));
      expect(find.byKey(const Key('aviso-oficial')), findsOneWidget);
      expect(find.textContaining('no reemplaza'), findsOneWidget);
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
      expect(find.textContaining('se enviará en 5 s'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.textContaining('se enviará en 3 s'), findsOneWidget);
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
      expect(find.textContaining('SOS guardado en este teléfono'), findsOne);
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
