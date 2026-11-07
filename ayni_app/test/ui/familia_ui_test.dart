import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('Mi familia sin red: registrar, editar, contactos, perfil de '
      'búsqueda con ficha autorizada y eliminar; nada sale a la red', (
    tester,
    app,
  ) async {
    final llamadasAntes = app.srv.llamadasPublicar;
    await tester.tap(find.byKey(const Key('ir-familia')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('aviso-privacidad-familia')), findsOneWidget);

    // Registrar
    await tester.tap(find.byKey(const Key('agregar-integrante')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('m-nombre')), 'Abuela Rosa');
    await tester.enterText(find.byKey(const Key('m-parentesco')), 'Abuela');
    await tester.enterText(find.byKey(const Key('m-anio')), '1948');
    await tester.enterText(find.byKey(const Key('m-condiciones')), 'Diabetes');
    await tocar(tester, find.byKey(const Key('guardar-integrante')));
    expect(find.byKey(const Key('miembro-Abuela Rosa')), findsOneWidget);

    final repo = FamiliaRepository(app.familia);
    expect((await repo.miembros()).single.condicionesMedicas, 'Diabetes');

    // Editar
    await tester.tap(find.byKey(const Key('miembro-Abuela Rosa')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('m-nombre')), 'Rosa Quispe');
    await tocar(tester, find.byKey(const Key('guardar-integrante')));
    expect(find.byKey(const Key('miembro-Rosa Quispe')), findsOneWidget);
    expect((await repo.miembros()).single.nombre, 'Rosa Quispe');

    // Contacto del integrante + perfil de búsqueda
    await tester.tap(find.byKey(const Key('miembro-Rosa Quispe')));
    await tester.pumpAndSettle();
    final idRosa = (await repo.miembros()).single.id;
    await tocar(tester, find.byKey(Key('agregar-contacto-$idRosa')));
    await tester.enterText(find.byKey(const Key('c-nombre')), 'Hijo Juan');
    await tester.enterText(find.byKey(const Key('c-telefono')), '12');
    await tester.tap(find.byKey(const Key('guardar-contacto')));
    await tester.pumpAndSettle();
    expect(find.text('Teléfono inválido'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('c-telefono')), '987 654 321');
    await tester.tap(find.byKey(const Key('guardar-contacto')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('contacto-Hijo Juan')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('pb-descripcion')),
      'Cabello blanco, usa bastón',
    );
    await tocar(tester, find.byKey(const Key('autoriza-descripcionFisica')));
    await tocar(tester, find.byKey(const Key('guardar-perfil-busqueda')));
    final ficha = find.byKey(const Key('ficha-autorizada'));
    expect(ficha, findsOneWidget);
    // Solo lo autorizado: nombre y descripción; NUNCA lo médico por defecto.
    expect(
      find.descendant(of: ficha, matching: find.textContaining('Diabetes')),
      findsNothing,
    );
    expect(
      find.descendant(of: ficha, matching: find.textContaining('bastón')),
      findsOneWidget,
    );

    // Eliminar (cascada de contactos y perfil)
    await tester.tap(find.byKey(const Key('eliminar-integrante')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-borrado')));
    await tester.pumpAndSettle();
    expect(await repo.miembros(), isEmpty);
    expect(await repo.contactos(), isEmpty);

    // Contacto del hogar, editar y eliminar
    await tester.tap(find.text('Contactos del hogar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('agregar-contacto-hogar')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('c-nombre')), 'Vecina Ana');
    await tester.enterText(find.byKey(const Key('c-telefono')), '912345678');
    await tester.tap(find.byKey(const Key('guardar-contacto')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('contacto-Vecina Ana')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('c-nombre')), 'Ana Torres');
    await tester.tap(find.byKey(const Key('guardar-contacto')));
    await tester.pumpAndSettle();
    expect((await repo.contactos()).single.nombre, 'Ana Torres');
    await tester.tap(find.byKey(const Key('eliminar-contacto-Ana Torres')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-borrado')));
    await tester.pumpAndSettle();
    expect(await repo.contactos(), isEmpty);

    // Nada de esto pasó por el servidor ni por la cola.
    expect(app.srv.llamadasPublicar, llamadasAntes);
    expect(app.srv.filas, isEmpty);
    expect(await app.db.select(app.db.outbox).get(), isEmpty);
  }, hayRed: false);
}
