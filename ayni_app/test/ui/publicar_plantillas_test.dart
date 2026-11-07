import 'dart:io';

import 'package:ayni_app/features/community/domain/catalogo.dart';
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
      final sql = File(
        '../supabase/migrations/20261108020000_publicar_validado.sql',
      ).readAsStringSync();
      final servidor = {
        for (final m in RegExp(r"\('([a-z_]+)', '([a-z_]+)'\)").allMatches(sql))
          (m.group(1)!, m.group(2)!),
      };
      final app = {
        for (final t in tipos.entries)
          for (final c in t.value.categorias) (t.key, c),
      };
      expect(servidor, app);
    });
  });

  group('publicar con plantillas', () {
    testApp('3 toques: Publicar → categoría → Publicar, sin teclado', (
      tester,
      app,
    ) async {
      await irA(tester, 'Servicios');
      await tocar(tester, find.byKey(const Key('publicar-servicios')));
      // Sin categoría no se puede publicar (ni se abre el teclado).
      // El botón está al final de una lista perezosa: hay que llevarlo a la
      // vista para que exista en el árbol.
      final enviar = find.byKey(const Key('publicar-enviar'));
      await ver(tester, enviar);
      expect(tester.widget<FilledButton>(enviar).onPressed, isNull);
      expect(find.text('Elige de qué se trata'), findsOneWidget);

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
      final titulo = find.byKey(const Key('publicar-titulo'));
      expect(
        tester.widget<TextField>(titulo).controller!.text,
        'Instalo tomacorrientes y luminarias',
      );

      await tester.enterText(titulo, 'Electricista Don Pepe');
      await tocar(tester, find.byKey(const Key('plantilla-0')));
      expect(
        tester.widget<TextField>(titulo).controller!.text,
        'Electricista Don Pepe',
      );

      // Cambiar de categoría con título propio tampoco lo borra.
      await tocar(tester, find.byKey(const Key('categoria-otro')));
      expect(
        tester.widget<TextField>(titulo).controller!.text,
        'Electricista Don Pepe',
      );
    });

    testApp('el servidor recibe la plantilla y la categoría al sincronizar', (
      tester,
      app,
    ) async {
      await irA(tester, 'Favores');
      await tocar(tester, find.byKey(const Key('publicar-favores')));
      await tocar(tester, find.byKey(const Key('categoria-ayuda_temporal')));
      await tocar(tester, find.byKey(const Key('publicar-enviar')));
      await tester.pumpAndSettle();
      final enviada = app.srv.filas.values.single;
      expect(enviada['tipo'], 'favor_pide');
      expect(enviada['categoria'], 'ayuda_temporal');
      expect(enviada['titulo'], 'Necesito ayuda con las compras');
    });
  });
}
