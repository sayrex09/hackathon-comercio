import 'package:ayni_app/features/familia/data/familia_database.dart';
import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

Future<void> _volver(WidgetTester t) => tocar(t, find.text('Volver'));

Future<void> _escribir(WidgetTester t, String clave, String texto) async {
  final f = find.byKey(Key(clave));
  await ver(t, f);
  await t.enterText(f, texto);
  await t.pump();
}

Future<String> _familiar(
  AppPrueba app, {
  required String nombre,
  int? anio,
  String? senas,
  String? condiciones,
}) async {
  final repo = FamiliaRepository(app.familia);
  final id = await repo.agregarMiembro(
    nombre: nombre,
    parentesco: 'Papá/Mamá',
    anioNacimiento: anio,
    condicionesMedicas: condiciones,
  );
  await repo.guardarPerfilBusqueda(
    miembroId: id,
    senasParticulares: senas,
    autorizados: {CampoCompartible.nombre},
  );
  return id;
}

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('Mi familia sin red: registrar, editar, contactos y eliminar; nada '
      'sale a la red', (tester, app) async {
    final llamadasAntes = app.srv.llamadasPublicar;
    await tocar(tester, find.byKey(const Key('ir-familia')));
    expect(find.byKey(const Key('aviso-privacidad-familia')), findsOneWidget);

    // Registrar
    // Formulario local (foto, fecha exacta o aproximada, contacto): ver
    // test/ui/familiar_form_ui_test.dart para el detalle.
    await tocar(tester, find.byKey(const Key('agregar-integrante')));
    await _escribir(tester, 'm-nombre', 'Abuela Rosa');
    await tocar(tester, find.byKey(const Key('m-parentesco')));
    await tester.tap(find.text('Abuelo/a').last);
    await tester.pumpAndSettle();
    await tocar(tester, find.byKey(const Key('modo-edad')));
    await _escribir(tester, 'm-edad', '78');
    await _escribir(tester, 'm-senas', 'Usa bastón');
    await _escribir(tester, 'm-condiciones', 'Diabetes');
    await tocar(tester, find.byKey(const Key('guardar-integrante')));
    expect(find.byKey(const Key('miembro-Abuela Rosa')), findsOneWidget);

    final repo = FamiliaRepository(app.familia);
    final m = (await repo.miembros()).single;
    expect(m.condicionesMedicas, 'Diabetes');
    expect(m.parentesco, 'Abuelo/a');
    expect(FamiliaRepository.edadEn(m, DateTime.now()), 78);
    expect((await repo.perfilBusqueda(m.id))!.senasParticulares, 'Usa bastón');

    // Editar
    await tocar(tester, find.byKey(const Key('miembro-Abuela Rosa')));
    expect(find.text('Usa bastón'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('familiar-editar')));
    await _escribir(tester, 'm-nombre', 'Rosa Quispe');
    await tocar(tester, find.byKey(const Key('guardar-integrante')));
    await _volver(tester);
    expect(find.byKey(const Key('miembro-Rosa Quispe')), findsOneWidget);
    expect((await repo.miembros()).single.nombre, 'Rosa Quispe');
    expect(
      FamiliaRepository.edadEn((await repo.miembros()).single, DateTime.now()),
      78,
    );

    // Contacto del familiar
    await tocar(tester, find.byKey(const Key('miembro-Rosa Quispe')));
    await tocar(tester, find.byKey(const Key('familiar-editar')));
    await tocar(tester, find.byKey(Key('agregar-contacto-${m.id}')));
    await tester.enterText(find.byKey(const Key('c-nombre')), 'Hijo Juan');
    await tester.enterText(find.byKey(const Key('c-telefono')), '12');
    await tocar(tester, find.byKey(const Key('guardar-contacto')));
    expect(find.text('Teléfono inválido'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('c-telefono')), '987 654 321');
    await tocar(tester, find.byKey(const Key('guardar-contacto')));
    expect(find.byKey(const Key('contacto-Hijo Juan')), findsOneWidget);

    // Eliminar (cascada de contactos y perfil)
    await tocar(tester, find.byKey(const Key('eliminar-integrante')));
    await tocar(tester, find.byKey(const Key('confirmar-borrado')));
    expect(await repo.miembros(), isEmpty);
    expect(await repo.contactos(), isEmpty);

    // Contacto del hogar, editar y eliminar
    await tocar(tester, find.byKey(const Key('ir-contactos-hogar')));
    await tocar(tester, find.byKey(const Key('agregar-contacto-hogar')));
    await tester.enterText(find.byKey(const Key('c-nombre')), 'Vecina Ana');
    await tester.enterText(find.byKey(const Key('c-telefono')), '912345678');
    await tocar(tester, find.byKey(const Key('guardar-contacto')));
    await tocar(tester, find.byKey(const Key('contacto-Vecina Ana')));
    await tester.enterText(find.byKey(const Key('c-nombre')), 'Ana Torres');
    await tocar(tester, find.byKey(const Key('guardar-contacto')));
    expect((await repo.contactos()).single.nombre, 'Ana Torres');
    await tocar(tester, find.byKey(const Key('eliminar-contacto-Ana Torres')));
    await tocar(tester, find.byKey(const Key('confirmar-borrado')));
    expect(await repo.contactos(), isEmpty);

    // Nada de esto pasó por el servidor ni por la cola.
    expect(app.srv.llamadasPublicar, llamadasAntes);
    expect(app.srv.filas, isEmpty);
    expect(await app.db.select(app.db.outbox).get(), isEmpty);
  }, hayRed: false);

  group('Se perdió', () {
    testApp('solo se publica lo marcado en la hoja, nunca lo médico', (
      tester,
      app,
    ) async {
      final id = await _familiar(
        app,
        nombre: 'Juan Pérez',
        anio: DateTime.now().year - 65,
        senas: 'Gorra azul',
        condiciones: 'Diabetes',
      );
      await tester.pumpAndSettle();
      await tocar(tester, find.byKey(const Key('ir-familia')));
      await tocar(tester, find.byKey(const Key('miembro-Juan Pérez')));
      await tocar(tester, find.byKey(const Key('familiar-se-perdio')));

      expect(find.text('¿Publicar que Juan se perdió?'), findsOneWidget);
      expect(find.textContaining('Diabetes'), findsNothing);
      // Privacidad por defecto: nada viene marcado y no se puede publicar
      // hasta que la familia elija qué datos salen.
      final confirmar = find.byKey(const Key('perdido-confirmar'));
      await ver(tester, confirmar);
      await tester.tap(confirmar, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(app.srv.filas, isEmpty);
      await tocar(tester, find.byKey(const Key('perdido-nombre')));
      await tocar(tester, find.byKey(const Key('perdido-senasParticulares')));
      await tocar(tester, confirmar);
      await tester.pumpAndSettle();

      final fila = app.srv.filas.values.single;
      expect(fila['categoria'], 'desaparecido');
      expect(fila['titulo'], 'Desaparecido/a: Juan Pérez');
      expect(fila['descripcion'], contains('Gorra azul'));
      expect(fila['titulo'], isNot(contains('65')));
      expect(fila.toString(), isNot(contains('Diabetes')));
      expect(fila['contacto'], isNull);
      expect(find.text('Juan se perdió'), findsOneWidget);
      expect(find.textContaining('ya pueden verlo'), findsOneWidget);

      await tocar(tester, find.byKey(const Key('familiar-aparecio')));
      await tester.pumpAndSettle();
      final repo = FamiliaRepository(app.familia);
      expect(await repo.solicitudAbierta(id), isNull);
      expect(app.srv.estados.values.single, 'resuelta');
      expect(find.byKey(const Key('familiar-se-perdio')), findsOneWidget);
    });

    testApp('de un menor no se ofrece publicar el nombre', (tester, app) async {
      await _familiar(
        app,
        nombre: 'Mateo Quispe',
        anio: DateTime.now().year - 8,
        senas: 'Polo rojo',
      );
      await tester.pumpAndSettle();
      await tocar(tester, find.byKey(const Key('ir-familia')));
      await tocar(tester, find.byKey(const Key('miembro-Mateo Quispe')));
      await tocar(tester, find.byKey(const Key('familiar-se-perdio')));
      expect(find.byKey(const Key('perdido-nombre')), findsNothing);
      expect(find.textContaining('es menor de edad'), findsOneWidget);
      await tocar(tester, find.byKey(const Key('perdido-senasParticulares')));
      await tocar(tester, find.byKey(const Key('perdido-confirmar')));
      await tester.pumpAndSettle();
      expect(app.srv.filas.values.single.toString(), isNot(contains('Mateo')));
    });

    testApp('sin internet queda guardado y se puede retirar sin que salga', (
      tester,
      app,
    ) async {
      final id = await _familiar(
        app,
        nombre: 'Juan Pérez',
        anio: DateTime.now().year - 65,
        senas: 'Gorra azul',
      );
      await tester.pumpAndSettle();
      await tocar(tester, find.byKey(const Key('ir-familia')));
      await tocar(tester, find.byKey(const Key('miembro-Juan Pérez')));
      await tocar(tester, find.byKey(const Key('familiar-se-perdio')));
      await tocar(tester, find.byKey(const Key('perdido-nombre')));
      await tocar(tester, find.byKey(const Key('perdido-confirmar')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('familiar-sos-pendiente')), findsOneWidget);
      expect(find.textContaining('ya pueden verlo'), findsNothing);

      await tocar(tester, find.byKey(const Key('familiar-aparecio')));
      await tester.pumpAndSettle();
      expect(await FamiliaRepository(app.familia).solicitudAbierta(id), isNull);
      expect(await app.db.select(app.db.outbox).get(), isEmpty);
      expect(app.srv.filas, isEmpty);
    }, hayRed: false);

    testApp('con un aviso abierto, la ficha lleva a su SOS y no deja otro', (
      tester,
      app,
    ) async {
      await _familiar(
        app,
        nombre: 'Juan Pérez',
        anio: DateTime.now().year - 65,
        senas: 'Gorra azul',
      );
      await tester.pumpAndSettle();
      await tocar(tester, find.byKey(const Key('ir-familia')));
      await tocar(tester, find.byKey(const Key('miembro-Juan Pérez')));
      await tocar(tester, find.byKey(const Key('familiar-se-perdio')));
      await tocar(tester, find.byKey(const Key('perdido-nombre')));
      await tocar(tester, find.byKey(const Key('perdido-confirmar')));
      await tester.pumpAndSettle();
      await _volver(tester);
      expect(find.byKey(const Key('familiar-se-perdio')), findsNothing);
      await tocar(tester, find.byKey(const Key('familiar-ver-sos')));
      expect(find.text('Juan se perdió'), findsOneWidget);
    });
  });
}
