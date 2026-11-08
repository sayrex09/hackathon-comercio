import 'dart:io';

import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/features/community/application/publicar_borrador.dart';
import 'package:ayni_app/features/community/domain/catalogo.dart';
import 'package:ayni_app/features/community/domain/oficios_v4.dart';
import 'package:ayni_app/features/community/domain/plantillas.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

/// RF-07 / RNF-03: publicar sin escribir. Plantillas válidas para el
/// servidor y flujo de 3 toques desde la lista.
void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('plantillas', () {
    test('cada tipo×categoría del catálogo tiene plantilla propia de 3–80 '
        'letras', () {
      final con = combinacionesConPlantilla().toSet();
      for (final t in tipos.entries) {
        for (final c in t.value.categorias) {
          expect(con, contains((t.key, c)), reason: '${t.key}/$c');
          for (final pl in plantillasDe(t.key, c)) {
            expect(pl.trim().length, inInclusiveRange(3, 80), reason: pl);
          }
        }
      }
    });

    test('la lista tipo↔categoría del servidor es la del catálogo de la app '
        '(si no, el servidor rechazaría con AY010)', () {
      // Toda migración que añade filas a privado.categorias_publicacion.
      final sql = [
        '20261108020000_publicar_validado.sql',
        '20261108030000_sos_desaparecido.sql',
      ].map((f) => File('../supabase/migrations/$f').readAsStringSync()).join();
      final servidor = {
        for (final m in RegExp(r"\('([a-z_]+)', '([a-z_]+)'\)").allMatches(sql))
          (m.group(1)!, m.group(2)!),
      };
      final app = {
        for (final t in tipos.entries)
          for (final c in t.value.categorias) (t.key, c),
        ...categoriasDeFlujoPropio,
      };
      expect(servidor, app);
      // Las de flujo propio no aparecen en la cuadrícula genérica.
      for (final (t, c) in categoriasDeFlujoPropio) {
        expect(infoTipo(t).categorias, isNot(contains(c)));
        expect(etiquetaCategoria(c), isNot(c), reason: 'sin etiqueta: $c');
      }
    });
  });

  group('opciones de Figma (D3)', () {
    test('cada opción usa una categoría válida y frases de 3–80 letras', () {
      for (final tipo in tipos.keys) {
        final temas = temasDe(tipo);
        expect(temas, isNotEmpty, reason: tipo);
        expect(temas.map((t) => t.id).toSet().length, temas.length);
        for (final t in temas) {
          expect(
            infoTipo(tipo).categorias,
            contains(t.categoria),
            reason: t.id,
          );
          expect(t.plantillas, isNotEmpty, reason: t.id);
          for (final pl in t.plantillas) {
            expect(pl.trim().length, inInclusiveRange(3, 80), reason: pl);
          }
        }
      }
    });

    test('un servicio de costura se encuentra luego en Servicios', () {
      final costura = temasDe('servicio').singleWhere((t) => t.id == 'costura');
      final oficio = oficioPorId('costura')!;
      expect(costura.categoria, oficio.categoria);
      for (final pl in costura.plantillas) {
        expect(pl.toLowerCase(), contains(oficio.texto));
      }
    });

    test('Bodega no se ofrece como servicio: el servidor la rechazaría', () {
      expect(temasDe('servicio').map((t) => t.id), isNot(contains('bodega')));
    });
  });

  group('validación', () {
    test('cada rechazo del servidor marca su campo', () {
      final sql = File(
        '../supabase/migrations/20261108020000_publicar_validado.sql',
      ).readAsStringSync();
      final mensajes = {
        for (final m in RegExp(
          r"raise exception '([^']+)'[^;]*?errcode = '(AY01\d)'",
        ).allMatches(sql))
          m.group(2)!: m.group(1)!,
      };
      const esperado = {
        'AY010': CampoPublicar.seleccion,
        'AY011': CampoPublicar.titulo,
        'AY012': CampoPublicar.contacto,
        'AY013': CampoPublicar.precio,
        'AY014': CampoPublicar.seleccion,
        'AY015': CampoPublicar.descripcion,
      };
      expect(mensajes.keys.toSet(), esperado.keys.toSet());
      esperado.forEach((codigo, campo) {
        expect(campoDeRechazo(mensajes[codigo]), campo, reason: codigo);
      });
    });

    test('servicio: celular peruano; otros: la regla del servidor', () {
      for (final ok in ['987654321', '987 654-321', '+51 987654321']) {
        expect(errorTelefono('servicio', ok), isNull, reason: ok);
      }
      for (final mal in ['98 765 432', '4123456', '887654321']) {
        expect(errorTelefono('servicio', mal), isNotNull, reason: mal);
      }
      expect(errorTelefono('servicio', ''), isNull);
      expect(errorTelefono('emergencia_recurso', '4123456'), isNull);
      expect(errorTelefono('emergencia_recurso', '12'), isNotNull);
    });

    test('«¿Cuándo?» va en la descripción y cuenta para el límite', () {
      const b = BorradorPublicacion(
        tipo: 'favor_pide',
        titulo: 'Necesito algo',
        descripcion: 'Son dos bolsas',
        cuando: 'manana',
      );
      expect(b.descripcionFinal, 'Para mañana. Son dos bolsas');
      expect(validarBorrador(b.copiar(descripcion: 'x' * 995)).keys, [
        CampoPublicar.descripcion,
      ]);
    });
  });

  group('publicar con plantillas', () {
    final enviar = find.byKey(const Key('publicar-enviar'));

    TextField campo(WidgetTester t, String clave) =>
        t.widget<TextField>(find.byKey(Key(clave)));

    testApp('3 toques: Publicar → categoría → Publicar, sin teclado', (
      tester,
      app,
    ) async {
      await irA(tester, 'Servicios');
      await tocar(tester, find.byKey(const Key('publicar-servicios')));
      await tocar(tester, find.byKey(const Key('categoria-gasfiteria')));
      expect(find.text('Gasfitería a domicilio'), findsWidgets);
      expect(tester.testTextInput.isVisible, isFalse);
      await tocar(tester, enviar);

      final fila = (await app.db.select(app.db.publicaciones).get()).single;
      expect(fila.titulo, 'Gasfitería a domicilio');
      expect(fila.categoria, 'gasfiteria');
      expect(fila.tipo, 'servicio');
      expect(fila.descripcion, isNull);
      expect(fila.contacto, isNull);
    });

    testApp('otra plantilla cambia el título; lo escrito a mano no se pisa', (
      tester,
      app,
    ) async {
      await irA(tester, 'Servicios');
      await tocar(tester, find.byKey(const Key('publicar-servicios')));
      await tocar(tester, find.byKey(const Key('categoria-electricidad')));
      await tocar(tester, find.byKey(const Key('plantilla-1')));
      await tocar(tester, find.byKey(const Key('publicar-escribir')));
      expect(
        campo(tester, 'publicar-titulo').controller!.text,
        'Instalo tomacorrientes y luminarias',
      );

      await tester.enterText(
        find.byKey(const Key('publicar-titulo')),
        'Electricista Don Pepe',
      );
      await tocar(tester, find.byKey(const Key('plantilla-0')));
      expect(
        campo(tester, 'publicar-titulo').controller!.text,
        'Electricista Don Pepe',
      );

      // Cambiar de categoría con título propio tampoco lo borra.
      await tocar(tester, find.text('Volver'));
      await tocar(tester, find.byKey(const Key('categoria-otro')));
      await tocar(tester, find.byKey(const Key('publicar-escribir')));
      expect(
        campo(tester, 'publicar-titulo').controller!.text,
        'Electricista Don Pepe',
      );
    });

    testApp('«¡Listo!» solo tras confirmar el servidor; lleva categoría', (
      tester,
      app,
    ) async {
      await irA(tester, 'Favores');
      await tocar(tester, find.byKey(const Key('publicar-favores')));
      await tocar(tester, find.byKey(const Key('categoria-compras')));
      await tocar(tester, enviar);
      await tester.pumpAndSettle();
      final enviada = app.srv.filas.values.single;
      expect(enviada['tipo'], 'favor_pide');
      expect(enviada['categoria'], 'ayuda_temporal');
      expect(enviada['titulo'], 'Necesito ayuda con las compras del mercado');
      expect(enviada['descripcion'], 'Para hoy');
      expect(find.text('¡Listo!'), findsOneWidget);
      expect(find.text('Tus vecinos ya pueden ver tu pedido.'), findsOneWidget);
    });

    testApp('sin internet queda guardado, sin decir que se publicó', (
      tester,
      app,
    ) async {
      await irA(tester, 'Favores');
      await tocar(tester, find.byKey(const Key('publicar-favores')));
      app.cambiarRed(false);
      await tester.pumpAndSettle();
      await tocar(tester, find.byKey(const Key('categoria-cargar')));
      await tocar(tester, enviar);
      await tester.pumpAndSettle();
      expect(find.text('Lo guardamos'), findsOneWidget);
      expect(find.text('¡Listo!'), findsNothing);
      expect(find.byKey(const Key('ver-pendientes')), findsOneWidget);
      expect(app.srv.filas, isEmpty);
    });

    testApp('un teléfono mal escrito se marca sin enviar nada', (
      tester,
      app,
    ) async {
      await irA(tester, 'Servicios');
      await tocar(tester, find.byKey(const Key('publicar-servicios')));
      await tocar(tester, find.byKey(const Key('categoria-gasfiteria')));
      await tester.enterText(
        find.byKey(const Key('publicar-contacto')),
        '98 765 432',
      );
      await tocar(tester, enviar);
      expect(
        find.text('Debe tener 9 números y empezar con 9.'),
        findsOneWidget,
      );
      expect(await app.db.select(app.db.publicaciones).get(), isEmpty);
    });

    testApp('si el servidor rechaza, marca el campo y conserva lo escrito', (
      tester,
      app,
    ) async {
      await irA(tester, 'Servicios');
      await tocar(tester, find.byKey(const Key('publicar-servicios')));
      await tocar(tester, find.byKey(const Key('categoria-gasfiteria')));
      await tester.enterText(
        find.byKey(const Key('publicar-precio')),
        'S/ 30 por visita',
      );
      await tester.enterText(
        find.byKey(const Key('publicar-contacto')),
        '987654321',
      );
      await tester.pump();
      app.srv.erroresProximos.add(
        ErrorRemoto(
          ClaseError.permanente,
          'El teléfono debe tener entre 7 y 15 dígitos',
          codigo: 'AY012',
        ),
      );
      await tocar(tester, enviar);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('publicar-rechazo')), findsOneWidget);
      expect(
        find.text('El teléfono debe tener entre 7 y 15 dígitos'),
        findsOneWidget,
      );
      expect(
        campo(tester, 'publicar-precio').controller!.text,
        'S/ 30 por visita',
      );

      await tester.enterText(
        find.byKey(const Key('publicar-contacto')),
        '912345678',
      );
      await tester.pump();
      expect(
        find.text('El teléfono debe tener entre 7 y 15 dígitos'),
        findsNothing,
      );
      await tocar(tester, enviar);
      await tester.pumpAndSettle();
      expect(find.text('¡Listo!'), findsOneWidget);
      // El envío rechazado se reemplaza: no queda duplicado ni en la cola.
      expect(app.srv.filas, hasLength(1));
      expect(await app.db.select(app.db.outbox).get(), isEmpty);
      expect((await app.db.select(app.db.publicaciones).get()).length, 1);
    });

    testApp('el borrador se conserva al volver atrás', (tester, app) async {
      await irA(tester, 'Servicios');
      await tocar(tester, find.byKey(const Key('publicar-servicios')));
      await tocar(tester, find.byKey(const Key('categoria-gasfiteria')));
      await tester.enterText(find.byKey(const Key('publicar-precio')), 'S/ 30');
      await tester.pump();
      await tocar(tester, find.text('Volver'));
      await tocar(tester, find.byKey(const Key('categoria-gasfiteria')));
      expect(campo(tester, 'publicar-precio').controller!.text, 'S/ 30');
    });
  });
}
