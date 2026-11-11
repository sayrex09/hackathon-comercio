import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:ayni_app/features/familia/rostro/data/camara_rostro.dart';
import 'package:ayni_app/features/familia/rostro/data/rostros_repositorio.dart';
import 'package:ayni_app/features/familia/rostro/domain/vector_facial.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';
import '../helpers/rostro_falso.dart';

Future<void> _volver(WidgetTester t) =>
    tocar(t, find.byKey(const Key('encabezado-volver')));

Future<String> _mateo(AppPrueba app) =>
    FamiliaRepository(app.familia)
        .agregarMiembro(nombre: 'Mateo Quispe', parentesco: 'Hijo/a');

List<List<double>> _tres(int persona) => [
  for (var t = 0; t < 3; t++) vectorDe(persona, ruido: 0.02, toma: t),
];

Future<void> _abrirFicha(WidgetTester t, String nombre) async {
  await tocar(t, find.byKey(const Key('ir-familia')));
  await tocar(t, find.byKey(Key('miembro-$nombre')));
}

/// Toda foto que se tomó se borró y la cámara quedó apagada.
void _sinFotosNiCamara(AppPrueba app) {
  expect(app.camaraRostro.descartadas, app.camaraRostro.tomadas.toSet());
  expect(app.camaraRostro.encendida, isFalse);
}

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('registrar el rostro de un familiar: pide activar, guarda 3 '
      'muestras, borra las fotos y nada sale a la red', (tester, app) async {
    final llamadasAntes = app.srv.llamadasPublicar;
    await _mateo(app);
    await tocar(tester, find.byKey(const Key('ir-familia')));
    // Apagado: la lista no habla de rostros.
    expect(find.textContaining('sin rostro'), findsNothing);
    await tocar(tester, find.byKey(const Key('miembro-Mateo Quispe')));
    expect(find.byKey(const Key('familiar-rostro')), findsNothing);

    await tocar(tester, find.byKey(const Key('familiar-registrar-rostro')));
    expect(find.byKey(const Key('rostro-activar')), findsOneWidget);
    expect(find.text('Marca la casilla para continuar.'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-activar-boton')));
    expect(find.byKey(const Key('rostro-activar')), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-acepto')));
    await tocar(tester, find.byKey(const Key('rostro-activar-boton')));

    expect(find.text('Registrar el rostro de Mateo'), findsOneWidget);
    app.motorRostro.resultados.addAll([
      for (var t = 0; t < 3; t++) caraDe(1, toma: t),
    ]);
    await tocar(tester, find.byKey(const Key('rostro-abrir-camara')));
    expect(find.text('Rostro de Mateo guardado'), findsOneWidget);
    expect(app.camaraRostro.tomadas, hasLength(3));
    _sinFotosNiCamara(app);

    await tocar(tester, find.byKey(const Key('rostro-listo')));
    expect(find.text('Rostro registrado'), findsOneWidget);
    expect(find.text('3 muestras, solo en este celular'), findsOneWidget);
    await _volver(tester);
    expect(find.textContaining('con rostro'), findsOneWidget);

    // Borrar su rostro: la ficha sigue igual.
    await tocar(tester, find.byKey(const Key('miembro-Mateo Quispe')));
    await tocar(tester, find.byKey(const Key('familiar-borrar-rostro')));
    expect(find.text('¿Borrar el rostro de Mateo?'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('confirmar-rostro')));
    expect(find.text('Sin rostro registrado'), findsOneWidget);
    expect(await app.familia.select(app.familia.muestrasRostro).get(), isEmpty);

    expect(app.srv.llamadasPublicar, llamadasAntes);
    expect(app.srv.filas, isEmpty);
    expect(await app.db.select(app.db.outbox).get(), isEmpty);
  }, hayRed: false);

  testApp('dos caras u otra persona a mitad del registro no se guardan', (
    tester,
    app,
  ) async {
    final id = await _mateo(app);
    await RostrosRepositorio(app.familia).activar();
    await _abrirFicha(tester, 'Mateo Quispe');
    await tocar(tester, find.byKey(const Key('familiar-registrar-rostro')));

    app.motorRostro.resultados.addAll([
      caraDe(1),
      caraDe(1, toma: 1, caras: 2),
    ]);
    await tocar(tester, find.byKey(const Key('rostro-abrir-camara')));
    expect(find.text('Hay más de una cara'), findsOneWidget);
    expect(find.byKey(const Key('rostro-consejo')), findsOneWidget);

    app.motorRostro.resultados.add(caraDe(2));
    await tocar(tester, find.byKey(const Key('rostro-reintentar')));
    expect(find.text('Parece otra persona'), findsOneWidget);

    app.motorRostro.resultados.addAll([
      for (var t = 3; t < 6; t++) caraDe(1, toma: t),
    ]);
    await tocar(tester, find.byKey(const Key('rostro-reintentar')));
    expect(find.text('Rostro de Mateo guardado'), findsOneWidget);
    final guardadas = await RostrosRepositorio(app.familia).muestras(id);
    expect(guardadas, hasLength(3));
    for (final g in guardadas) {
      expect(distancia(g, vectorDe(1)), lessThan(umbralParecidoAlto));
    }
    _sinFotosNiCamara(app);
  });

  testApp('¿Es de mi familia?: nadie registrado, se parece y no se parece', (
    tester,
    app,
  ) async {
    final id = await _mateo(app);
    final rostros = RostrosRepositorio(app.familia);
    await rostros.activar();
    await tocar(tester, find.byKey(const Key('ir-familia')));
    await tocar(tester, find.byKey(const Key('ir-reconocer')));
    expect(find.byKey(const Key('rostro-nadie-registrado')), findsOneWidget);
    expect(app.camaraRostro.abiertas, 0, reason: 'sin rostros no hay cámara');
    await _volver(tester);

    await rostros.guardarMuestras(id, _tres(1));
    await tocar(tester, find.byKey(const Key('ir-reconocer')));
    expect(find.byKey(const Key('vista-camara-falsa')), findsOneWidget);
    app.motorRostro.resultados.add(caraDe(1, toma: 7));
    await tocar(tester, find.byKey(const Key('rostro-comparar')));
    expect(find.text('Se parece a Mateo'), findsOneWidget);
    expect(find.text('Parecido: alto'), findsOneWidget);
    expect(app.camaraRostro.encendida, isFalse);
    await tocar(tester, find.byKey(const Key('rostro-es-el')));
    expect(find.byKey(const Key('familiar-rostro')), findsOneWidget);
    await _volver(tester);

    await tocar(tester, find.byKey(const Key('ir-reconocer')));
    app.motorRostro.resultados.add(sinCara);
    await tocar(tester, find.byKey(const Key('rostro-comparar')));
    expect(find.text('No vemos un rostro'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-comparar')));
    app.motorRostro.resultados.add(caraDe(5));
    await tocar(tester, find.byKey(const Key('rostro-comparar')));
    expect(find.byKey(const Key('rostro-no-se-parece')), findsOneWidget);
    await tocar(tester, find.text('Llamar al 105'));
    expect(app.enlacesAbiertos, contains(Uri(scheme: 'tel', path: '105')));
    _sinFotosNiCamara(app);
  });

  testApp('sin permiso de cámara: abre ajustes y al volver sigue; sin motor '
      'avisa', (tester, app) async {
    await _mateo(app);
    await RostrosRepositorio(app.familia).activar();
    await _abrirFicha(tester, 'Mateo Quispe');
    await tocar(tester, find.byKey(const Key('familiar-registrar-rostro')));

    app.camaraRostro.apertura = AperturaCamara.sinPermiso;
    await tocar(tester, find.byKey(const Key('rostro-abrir-camara')));
    expect(find.byKey(const Key('rostro-sin-permiso')), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-abrir-ajustes')));
    expect(app.camaraRostro.ajustes, 1);

    // Da el permiso en ajustes y vuelve a Ayni.
    app.camaraRostro.apertura = AperturaCamara.lista;
    app.motorRostro.resultados.addAll([
      for (var t = 0; t < 3; t++) caraDe(1, toma: t),
    ]);
    for (final e in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(e);
    }
    await tester.pumpAndSettle();
    expect(find.text('Rostro de Mateo guardado'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-listo')));

    await tocar(tester, find.byKey(const Key('familiar-borrar-rostro')));
    await tocar(tester, find.byKey(const Key('confirmar-rostro')));
    app.motorRostro.fallarAlPreparar = true;
    await tocar(tester, find.byKey(const Key('familiar-registrar-rostro')));
    await tocar(tester, find.byKey(const Key('rostro-abrir-camara')));
    expect(find.byKey(const Key('rostro-no-disponible')), findsOneWidget);
    _sinFotosNiCamara(app);
  });

  testApp('Mi rostro: registrar, verificar y desactivar borra todos', (
    tester,
    app,
  ) async {
    final id = await _mateo(app);
    await irA(tester, 'Perfil');
    expect(find.text('Reconocimiento facial apagado'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('perfil-rostro')));
    expect(find.byKey(const Key('mi-rostro-sin-registrar')), findsOneWidget);
    expect(find.byKey(const Key('rostro-desactivar')), findsNothing);

    await tocar(tester, find.byKey(const Key('mi-rostro-registrar')));
    await tocar(tester, find.byKey(const Key('rostro-acepto')));
    await tocar(tester, find.byKey(const Key('rostro-activar-boton')));
    expect(find.text('Registrar mi rostro'), findsWidgets);
    app.motorRostro.resultados.addAll([
      for (var t = 0; t < 3; t++) caraDe(9, toma: t),
    ]);
    await tocar(tester, find.byKey(const Key('rostro-abrir-camara')));
    expect(find.text('Tu rostro quedó guardado'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-listo')));
    expect(find.text('Registrado con 3 muestras'), findsOneWidget);

    app.motorRostro.resultados.add(caraDe(9, toma: 5));
    await tocar(tester, find.byKey(const Key('mi-rostro-verificar')));
    await tocar(tester, find.byKey(const Key('rostro-comparar')));
    expect(find.text('Eres tú.'), findsOneWidget);

    app.motorRostro.resultados.add(caraDe(4));
    await tocar(tester, find.byKey(const Key('mi-rostro-verificar')));
    await tocar(tester, find.byKey(const Key('rostro-comparar')));
    expect(find.textContaining('No coincide'), findsOneWidget);

    final rostros = RostrosRepositorio(app.familia);
    await rostros.guardarMuestras(id, _tres(1));
    await tocar(tester, find.byKey(const Key('rostro-desactivar')));
    await tocar(tester, find.byKey(const Key('confirmar-rostro')));
    expect(await rostros.activo(), isFalse);
    expect(await app.familia.select(app.familia.muestrasRostro).get(), isEmpty);
    expect(find.byKey(const Key('mi-rostro-sin-registrar')), findsOneWidget);
    expect(find.byKey(const Key('rostro-desactivar')), findsNothing);
    _sinFotosNiCamara(app);
  });

  testApp('Agregar familiar: «Registrar su rostro (opcional)» guarda al '
      'familiar y abre el registro de su rostro', (tester, app) async {
    await tocar(tester, find.byKey(const Key('ir-familia')));
    await tocar(tester, find.byKey(const Key('agregar-integrante')));
    final nombre = find.byKey(const Key('m-nombre'));
    await ver(tester, nombre);
    await tester.enterText(nombre, 'Mateo Quispe');
    await tocar(tester, find.byKey(const Key('m-parentesco')));
    await tester.tap(find.text('Hijo/a').last);
    await tester.pumpAndSettle();

    await tocar(tester, find.byKey(const Key('m-registrar-rostro')));
    final guardados = await FamiliaRepository(app.familia).miembros();
    expect(guardados.map((m) => m.nombre), ['Mateo Quispe']);
    // Apagado: primero el consentimiento, luego el registro de ESE familiar.
    expect(find.byKey(const Key('rostro-activar')), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-acepto')));
    await tocar(tester, find.byKey(const Key('rostro-activar-boton')));
    expect(find.text('Registrar el rostro de Mateo'), findsOneWidget);
    app.motorRostro.resultados.addAll([
      for (var t = 0; t < 3; t++) caraDe(1, toma: t),
    ]);
    await tocar(tester, find.byKey(const Key('rostro-abrir-camara')));
    expect(find.text('Rostro de Mateo guardado'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('rostro-listo')));
    // El formulario ya no está debajo: vuelve a Mi familia.
    expect(find.textContaining('con rostro'), findsOneWidget);
    expect(find.byKey(const Key('m-nombre')), findsNothing);
    _sinFotosNiCamara(app);

    // Al editar a alguien que ya tiene rostro, la fila no aparece.
    await tocar(tester, find.byKey(const Key('miembro-Mateo Quispe')));
    await tocar(tester, find.byKey(const Key('familiar-editar')));
    expect(find.byKey(const Key('m-registrar-rostro')), findsNothing);
  }, hayRed: false);
}
