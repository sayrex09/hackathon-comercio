import 'dart:convert';

import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:ayni_app/features/familia/data/selector_foto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/app_prueba.dart';

/// PNG válido de 1×1 (la vista previa lo decodifica de verdad).
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// La lista que se ve ahora (formulario o reporte), no la de la pantalla
/// de abajo ni la interna de un campo de varias líneas.
Finder _lista() {
  for (final k in const ['formulario-reporte', 'formulario-familiar']) {
    final f = find.descendant(
      of: find.byKey(Key(k)),
      matching: find.byType(Scrollable),
    );
    if (f.evaluate().isNotEmpty) return f.first;
  }
  return find.byType(Scrollable).first;
}

/// Como `ver`, pero sirve aunque el widget haya quedado ARRIBA: sube al
/// inicio y baja hasta encontrarlo.
Future<void> _ver(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    // Se desplaza por programa y no arrastrando: un arrastre que empieza
    // sobre un campo de varias líneas lo toma ese campo y la lista no se
    // mueve (depende de dónde caiga el centro, o sea, del diseño).
    final posicion = tester.state<ScrollableState>(_lista()).position;
    posicion.jumpTo(0);
    await tester.pump();
    while (f.evaluate().isEmpty &&
        posicion.pixels < posicion.maxScrollExtent) {
      posicion.jumpTo(
        (posicion.pixels + 300).clamp(0, posicion.maxScrollExtent).toDouble(),
      );
      await tester.pump();
    }
  }
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _tocar(WidgetTester tester, Finder f) async {
  for (final e in find.byType(ScaffoldMessenger).evaluate()) {
    ((e as StatefulElement).state as ScaffoldMessengerState)
        .removeCurrentSnackBar();
  }
  await tester.pumpAndSettle();
  await _ver(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _escribir(WidgetTester tester, String clave, String texto) async {
  final f = find.byKey(Key(clave));
  await _ver(tester, f);
  await tester.enterText(f, texto);
  await tester.pump();
}

Future<void> _abrirFamilia(WidgetTester tester) =>
    tocar(tester, find.byKey(const Key('ir-familia')));

/// Con letra al 200 % el ícono «Mi familia» de Inicio queda fuera de la
/// pantalla (desborde PREVIO de inicio_screen.dart, no de este formulario):
/// estas pruebas entran por la ruta para juzgar solo el formulario.
Future<void> _abrirFamiliaPorRuta(WidgetTester tester) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/familia');
  await tester.pumpAndSettle();
}

/// Rediseño v4: tocar un familiar abre su ficha; «Editar datos» abre el
/// formulario.
Future<void> _editar(WidgetTester tester, String nombre) async {
  await tocar(tester, find.byKey(Key('miembro-$nombre')));
  await tocar(tester, find.byKey(const Key('familiar-editar')));
}

/// Del formulario se vuelve a la ficha; de la ficha, a la lista.
Future<void> _salirDeFicha(WidgetTester tester) async {
  expect(find.byKey(const Key('familiar-editar')), findsOneWidget);
  await tocar(tester, find.byKey(const Key('encabezado-volver')));
}

Future<void> _elegirParentesco(WidgetTester tester, String p) async {
  await _tocar(tester, find.byKey(const Key('m-parentesco')));
  await tester.tap(find.text(p).last);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('Agregar familiar sin red: valida, guarda con foto y contacto, '
      'edita, cancela, evita duplicados y elimina; nada sale a la red', (
    tester,
    app,
  ) async {
    final llamadasAntes = app.srv.llamadasPublicar;
    final repo = FamiliaRepository(app.familia);
    await _abrirFamilia(tester);
    expect(find.byKey(const Key('aviso-privacidad-familia')), findsOneWidget);

    // ---- Agregar ---------------------------------------------------------
    await tester.tap(find.byKey(const Key('agregar-integrante')));
    await tester.pumpAndSettle();
    expect(find.text('Agregar familiar'), findsOneWidget);
    expect(find.text('Datos básicos'), findsOneWidget);
    expect(find.text('Información principal del familiar'), findsOneWidget);
    // La base de prueba NO está cifrada: el aviso no lo afirma.
    final aviso = find.byKey(const Key('aviso-guardado-local'));
    expect(
      find.descendant(
        of: aviso,
        matching: find.text('Se guarda solo en este teléfono y sin Internet.'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: aviso, matching: find.textContaining('cifrado')),
      findsNothing,
    );

    // Obligatorios.
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    await _ver(tester, find.byKey(const Key('m-nombre')));
    expect(find.text('Escribe su nombre.'), findsOneWidget);
    expect(find.text('Elige el parentesco.'), findsOneWidget);
    expect(await repo.miembros(), isEmpty);

    await _escribir(tester, 'm-nombre', '  Abuela   Rosa ');
    await _elegirParentesco(tester, 'Abuelo/a');
    // Fecha imposible → mensaje claro; luego edad aproximada.
    await _escribir(tester, 'm-fecha', '31/02/1950');
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    await _ver(tester, find.byKey(const Key('m-fecha')));
    expect(find.text('Esa fecha no existe.'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('modo-edad')));
    await _escribir(tester, 'm-edad', '78');
    await _escribir(tester, 'm-descripcion', 'Cabello blanco, usa bastón');
    await _escribir(tester, 'm-senas', 'Lunar en la mejilla');

    // Foto: cancelar no cambia nada; elegir muestra la vista previa.
    await _tocar(tester, find.byKey(const Key('foto-camara')));
    expect(find.byKey(const Key('foto-vista-previa')), findsNothing);
    app.fotosElegidas.add(_png);
    await _tocar(tester, find.byKey(const Key('foto-galeria')));
    await _ver(tester, find.byKey(const Key('foto-vista-previa')));
    expect(app.origenesFoto, [OrigenFoto.camara, OrigenFoto.galeria]);

    // Contacto del hogar: teléfono validado.
    await _tocar(tester, find.byKey(const Key('hogar-telefono')));
    await _escribir(tester, 'm-contacto-tel', '12');
    await _escribir(tester, 'm-condiciones', 'Diabetes');
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    await _ver(tester, find.byKey(const Key('m-contacto-tel')));
    expect(find.text('Escribe un teléfono de 6 a 15 números.'), findsOneWidget);
    expect(await repo.miembros(), isEmpty, reason: 'no guarda a medias');
    // Los datos ingresados siguen ahí tras el error.
    await _ver(tester, find.byKey(const Key('m-descripcion')));
    expect(find.text('Cabello blanco, usa bastón'), findsOneWidget);
    await _escribir(tester, 'm-contacto-tel', '987 654 321');
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    expect(find.byKey(const Key('miembro-Abuela Rosa')), findsOneWidget);

    final rosa = (await repo.miembros()).single;
    expect(rosa.nombre, 'Abuela Rosa');
    expect(rosa.parentesco, 'Abuelo/a');
    expect(rosa.nacimientoAproximado, isTrue);
    expect(FamiliaRepository.edadEn(rosa, DateTime.now()), 78);
    expect(rosa.condicionesMedicas, 'Diabetes');
    expect(rosa.contactoTipo, 'telefono');
    expect(rosa.contactoTelefono, '987654321');
    expect(await repo.foto(rosa.id), _png);
    final perfil = (await repo.perfilBusqueda(rosa.id))!;
    expect(perfil.descripcionFisica, 'Cabello blanco, usa bastón');
    expect(perfil.senasParticulares, 'Lunar en la mejilla');

    // ---- Cancelar sin cambios: sale sin preguntar --------------------------
    await _editar(tester, 'Abuela Rosa');
    expect(find.text('Editar familiar'), findsOneWidget);
    await _ver(tester, find.byKey(const Key('foto-vista-previa')));
    await _tocar(tester, find.byKey(const Key('cancelar-integrante')));
    expect(find.byKey(const Key('confirmar-descartar')), findsNothing);
    await _salirDeFicha(tester);
    expect(find.text('Mi familia'), findsWidgets);

    // ---- Cancelar con cambios: advierte y no guarda ----------------------
    await _editar(tester, 'Abuela Rosa');
    await _escribir(tester, 'm-nombre', 'Otro nombre');
    await _tocar(tester, find.byKey(const Key('cancelar-integrante')));
    expect(find.byKey(const Key('confirmar-descartar')), findsOneWidget);
    await _tocar(tester, find.text('Seguir editando'));
    expect(find.text('Otro nombre'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('cancelar-integrante')));
    await _tocar(tester, find.byKey(const Key('confirmar-descartar')));
    expect((await repo.miembros()).single.nombre, 'Abuela Rosa');
    await _salirDeFicha(tester);

    // ---- Editar: precarga, conserva id, quita la foto --------------------
    await _editar(tester, 'Abuela Rosa');
    expect(find.text('Abuela Rosa'), findsWidgets);
    await _ver(tester, find.byKey(const Key('m-contacto-tel')));
    expect(find.text('987654321'), findsOneWidget);
    await _escribir(tester, 'm-nombre', 'Rosa Quispe');
    await _tocar(tester, find.byKey(const Key('foto-quitar')));
    expect(find.byKey(const Key('foto-vista-previa')), findsNothing);
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    await _salirDeFicha(tester);
    expect(find.byKey(const Key('miembro-Rosa Quispe')), findsOneWidget);
    final editada = (await repo.miembros()).single;
    expect(editada.id, rosa.id);
    expect(editada.nombre, 'Rosa Quispe');
    expect(await repo.foto(rosa.id), isNull);

    // ---- Contactos de emergencia + perfil de búsqueda --------------------
    await _editar(tester, 'Rosa Quispe');
    await _tocar(tester, find.byKey(Key('agregar-contacto-${rosa.id}')));
    await tester.enterText(find.byKey(const Key('c-nombre')), 'Hijo Juan');
    await tester.enterText(find.byKey(const Key('c-telefono')), '12');
    await tester.tap(find.byKey(const Key('guardar-contacto')));
    await tester.pumpAndSettle();
    expect(find.text('Teléfono inválido'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('c-telefono')), '987 654 321');
    await tester.tap(find.byKey(const Key('guardar-contacto')));
    await tester.pumpAndSettle();
    await _ver(tester, find.byKey(const Key('contacto-Hijo Juan')));

    await _tocar(tester, find.byKey(const Key('autoriza-descripcionFisica')));
    await _tocar(tester, find.byKey(const Key('guardar-perfil-busqueda')));
    final ficha = find.byKey(const Key('ficha-autorizada'));
    await _ver(tester, ficha);
    expect(
      find.descendant(of: ficha, matching: find.textContaining('Diabetes')),
      findsNothing,
    );
    expect(
      find.descendant(of: ficha, matching: find.textContaining('bastón')),
      findsOneWidget,
    );
    // Guardar el perfil extra no borró la descripción del formulario.
    expect(
      (await repo.perfilBusqueda(rosa.id))!.descripcionFisica,
      'Cabello blanco, usa bastón',
    );
    await _tocar(tester, find.byKey(const Key('cancelar-integrante')));
    await _salirDeFicha(tester);

    // ---- Duplicado: avisa antes de crear otro igual -------------------------
    await tester.tap(find.byKey(const Key('agregar-integrante')));
    await tester.pumpAndSettle();
    await _escribir(tester, 'm-nombre', 'rosa  quispe');
    await _elegirParentesco(tester, 'Madre');
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    expect(find.byKey(const Key('confirmar-duplicado')), findsOneWidget);
    await _tocar(tester, find.text('Cancelar').last);
    expect(await repo.miembros(), hasLength(1));
    await _tocar(tester, find.byKey(const Key('cancelar-integrante')));
    await _tocar(tester, find.byKey(const Key('confirmar-descartar')));

    // ---- Eliminar: acción aparte, con confirmación ----------------------
    app.fotosElegidas.add(_png);
    await _editar(tester, 'Rosa Quispe');
    await _tocar(tester, find.byKey(const Key('foto-galeria')));
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    expect(await repo.foto(rosa.id), _png);
    await _salirDeFicha(tester);
    await _editar(tester, 'Rosa Quispe');
    await tester.tap(find.byKey(const Key('eliminar-integrante')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-borrado')));
    await tester.pumpAndSettle();
    expect(await repo.miembros(), isEmpty);
    expect(await repo.contactos(), isEmpty);
    expect(
      await app.familia.select(app.familia.fotosFamiliares).get(),
      isEmpty,
    );

    // ---- Contacto del hogar (pestaña), editar y eliminar ---------------
    await tester.tap(find.byKey(const Key('ir-contactos-hogar')));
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

  testApp('«Otro familiar» como contacto: solo ofrece a los demás y '
      'mantiene la selección al editar', (tester, app) async {
    final repo = FamiliaRepository(app.familia);
    final ana = await repo.guardarFamiliar(
      const DatosFamiliar(nombre: 'Ana', parentesco: 'Madre'),
    );
    await _abrirFamilia(tester);
    await tester.tap(find.byKey(const Key('agregar-integrante')));
    await tester.pumpAndSettle();
    await _escribir(tester, 'm-nombre', 'Beto');
    await _elegirParentesco(tester, 'Hijo/a');
    await _tocar(tester, find.byKey(const Key('hogar-familiar')));
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    await _ver(tester, find.byKey(const Key('m-contacto-familiar')));
    expect(find.text('Elige al familiar de contacto.'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('m-contacto-familiar')));
    await tester.tap(find.text('Ana · Madre').last);
    await tester.pumpAndSettle();
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    final beto = (await repo.miembros()).firstWhere((m) => m.nombre == 'Beto');
    expect(beto.contactoMiembroId, ana);
    expect(beto.contactoTipo, 'familiar');

    // Al editar se mantiene la elección.
    await _editar(tester, 'Beto');
    await _ver(tester, find.byKey(const Key('m-contacto-familiar')));
    expect(find.text('Ana · Madre'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('cancelar-integrante')));
    await _salirDeFicha(tester);

    // Ana no puede elegir a Beto (sería circular): no hay a quién elegir.
    await _editar(tester, 'Ana');
    await _tocar(tester, find.byKey(const Key('hogar-familiar')));
    expect(find.byKey(const Key('m-contacto-familiar')), findsNothing);
    expect(find.textContaining('Aún no hay otro familiar'), findsOneWidget);
  }, hayRed: false);

  testApp('con la base cifrada de verdad, el aviso dice «cifrado»', (
    tester,
    app,
  ) async {
    await _abrirFamilia(tester);
    await tester.tap(find.byKey(const Key('agregar-integrante')));
    await tester.pumpAndSettle();
    expect(
      find.text('Se guarda solo en este teléfono, cifrado y sin Internet.'),
      findsOneWidget,
    );
  }, familiaCifrada: true);

  testApp('Reportar como desaparecido: explica, pide autorización, usa el '
      'flujo de búsqueda y muestra el estado real', (tester, app) async {
    final repo = FamiliaRepository(app.familia);
    final id = await repo.guardarFamiliar(
      DatosFamiliar(
        nombre: 'Rosa Quispe',
        parentesco: 'Madre',
        edadAproximada: 70,
        descripcionFisica: 'Cabello blanco',
        condicionesMedicas: 'Diabetes',
        contacto: ContactoHogar.telefono,
        contactoTelefono: '987654321',
        fotoNueva: _png,
      ),
    );
    await _abrirFamilia(tester);

    // Al crear todavía no se puede reportar.
    await tester.tap(find.byKey(const Key('agregar-integrante')));
    await tester.pumpAndSettle();
    await _ver(tester, find.textContaining('Guarda primero al familiar'));
    expect(find.byKey(const Key('reportar-desaparecido')), findsNothing);
    await _tocar(tester, find.byKey(const Key('cancelar-integrante')));

    await _editar(tester, 'Rosa Quispe');
    await _ver(tester, find.byKey(const Key('estado-reporte')));
    expect(find.text('No tiene avisos de búsqueda.'), findsOneWidget);
    await _tocar(tester, find.byKey(const Key('reportar-desaparecido')));
    expect(find.text('Reportar desaparecido'), findsOneWidget);

    // Sin autorización no se puede publicar ni sale nada.
    final publicar = find.byKey(const Key('publicar-aviso'));
    await _ver(tester, publicar);
    expect(
      tester
          .widget<ButtonStyleButton>(
            find.descendant(
              of: publicar,
              matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
            ),
          )
          .onPressed,
      isNull,
    );
    expect(await app.db.select(app.db.outbox).get(), isEmpty);

    // Vista previa: solo lo marcado.
    await _tocar(
      tester,
      find.byKey(const Key('aviso-campo-descripcionFisica')),
    );
    final previa = find.byKey(const Key('vista-previa-aviso'));
    await _ver(tester, previa);
    expect(
      find.descendant(of: previa, matching: find.textContaining('Cabello')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: previa, matching: find.textContaining('Diabetes')),
      findsNothing,
    );
    expect(
      find.byKey(const Key('aviso-campo-condicionesMedicas')),
      findsNothing,
    );

    await _tocar(tester, find.byKey(const Key('autorizo-aviso')));
    await _tocar(tester, publicar);
    await _tocar(tester, find.byKey(const Key('confirmar-publicar-aviso')));
    await _ver(tester, find.byKey(const Key('aviso-estado')));

    // Creado con el flujo de búsqueda: aviso local + SOS en la cola.
    final s = (await repo.solicitudAbierta(id))!;
    expect(s.publicacionId, isNotNull);
    final cola = await app.db.select(app.db.outbox).get();
    expect(cola, hasLength(1));
    expect(cola.single.tipo, 'sos');
    final payload = cola.single.payload;
    expect(payload, contains('Cabello blanco'));
    for (final privado in ['Diabetes', '987654321', 'Madre']) {
      expect(payload, isNot(contains(privado)), reason: privado);
    }

    // Cerrar: «ya apareció» revoca la autorización.
    await _tocar(tester, find.byKey(const Key('aviso-encontrado')));
    await _tocar(tester, find.byKey(const Key('confirmar-cerrar-aviso')));
    expect(await repo.solicitudAbierta(id), isNull);
    final auts = await repo.autorizaciones(id);
    expect(auts.single.revocadaEn, isNotNull);

    await tester.tap(find.byType(BackButton)); // pageBack busca «Back» (inglés)
    await tester.pumpAndSettle();
    await _ver(tester, find.byKey(const Key('estado-reporte')));
    expect(find.text('Último aviso: ya apareció.'), findsOneWidget);
  }, hayRed: false);

  testApp('un familiar con solo el año se edita como año, sin volverlo '
      'edad aproximada', (tester, app) async {
    final repo = FamiliaRepository(app.familia);
    await repo.guardarFamiliar(
      const DatosFamiliar(
        nombre: 'Tío Pedro',
        parentesco: 'Otro',
        anioNacimiento: 1975,
      ),
    );
    await _abrirFamilia(tester);
    await _editar(tester, 'Tío Pedro');
    await _ver(tester, find.byKey(const Key('m-anio')));
    expect(find.text('1975'), findsOneWidget);
    // Año imposible: mensaje claro y no guarda.
    await _escribir(tester, 'm-anio', '1800');
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    await _ver(tester, find.byKey(const Key('m-anio')));
    expect(find.textContaining('Escribe un año entre'), findsOneWidget);
    await _escribir(tester, 'm-anio', '1976');
    await _tocar(tester, find.byKey(const Key('guardar-integrante')));
    final m = (await repo.miembros()).single;
    expect(m.anioNacimiento, 1976);
    expect(m.nacimientoAproximado, isFalse);
    expect(m.fechaNacimiento, isNull);
  });

  group('formulario con letra grande, sin desbordes', () {
    for (final (ancho, escala) in [
      (360.0, 1.0),
      (360.0, 1.5),
      (360.0, 2.0),
      (320.0, 2.0),
    ]) {
      testWidgets('${ancho.toInt()} dp, ${(escala * 100).toInt()} %', (
        tester,
      ) async {
        tester.view.devicePixelRatio = 2;
        tester.view.physicalSize = Size(ancho * 2, 760 * 2);
        tester.platformDispatcher.textScaleFactorTestValue = escala;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        // Se describe cada error AL MOMENTO (después, con el árbol
        // desmontado, describirlo vuelve a fallar).
        final errores = <String>[];
        final previo = FlutterError.onError;
        FlutterError.onError = (e) => errores.add(e.toString());
        final app = AppPrueba(hayRed: false);
        try {
          final repo = FamiliaRepository(app.familia);
          await repo.guardarFamiliar(
            const DatosFamiliar(
              nombre: 'Ana Lucía Mamani',
              parentesco: 'Madre',
            ),
          );
          await app.arrancar(tester);
          await _abrirFamiliaPorRuta(tester);
          await _editar(tester, 'Ana Lucía Mamani');
          app.fotosElegidas.add(_png);
          await _tocar(tester, find.byKey(const Key('foto-galeria')));
          await _tocar(tester, find.byKey(const Key('hogar-telefono')));
          await _tocar(tester, find.byKey(const Key('modo-edad')));
          await _ver(tester, find.byKey(const Key('reportar-desaparecido')));
          await _ver(tester, find.byKey(const Key('guardar-perfil-busqueda')));

          // Botones de al menos 48 dp.
          for (final k in ['guardar-integrante', 'cancelar-integrante']) {
            final t = tester.getSize(find.byKey(Key(k)));
            expect(t.height, greaterThanOrEqualTo(48), reason: k);
          }

          // Teclado abierto (300 dp): «Guardar» sigue visible encima.
          tester.view.viewInsets = const FakeViewPadding(bottom: 300 * 2);
          await tester.pumpAndSettle();
          final g = tester.getRect(find.byKey(const Key('guardar-integrante')));
          expect(g.bottom, lessThanOrEqualTo(760 - 300));
          tester.view.resetViewInsets();
          await tester.pumpAndSettle();

          await _tocar(tester, find.byKey(const Key('reportar-desaparecido')));
          await _ver(tester, find.byKey(const Key('publicar-aviso')));
          await tester.tap(
            find.byType(BackButton),
          ); // pageBack busca «Back» (inglés)
          await tester.pumpAndSettle();
          await _tocar(tester, find.byKey(const Key('cancelar-integrante')));
          await _tocar(tester, find.byKey(const Key('confirmar-descartar')));
          await _salirDeFicha(tester);

          await tocar(tester, find.byKey(const Key('agregar-integrante')));
          await tester.pumpAndSettle();
          await _ver(tester, find.textContaining('Guarda primero al familiar'));
        } finally {
          FlutterError.onError = previo;
          await app.cerrar(tester);
        }
        bool delFormulario(String s) =>
            s.contains('features/familia/') || s.contains('features/busqueda/');
        for (final e in errores.where((e) => !delFormulario(e))) {
          final linea = RegExp(r'lib/[^ ):]+:\d+').firstMatch(e)?[0];
          // ignore: avoid_print
          print(
            'FUERA DEL FORMULARIO · ${e.split('\n').firstWhere((l) => l.contains('overflowed'), orElse: () => 'error')} · $linea',
          );
        }
        final propios = errores.where(delFormulario).toList();
        expect(propios, isEmpty, reason: propios.join('\n---\n'));
      });
    }
  });
}
