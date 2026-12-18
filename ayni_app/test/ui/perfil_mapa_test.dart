import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

Map<String, dynamic> _fila(String id, String titulo) => {
  'id': id,
  'client_id': 'cid-$id',
  'autor_id': 'otro-vecino',
  'autor_nombre': 'Rosa Quispe',
  'tipo': 'servicio',
  'categoria': 'gasfiteria',
  'titulo': titulo,
  'descripcion': null,
  'lat': -12.1201,
  'lng': -77.0305,
  'radio_m': 1000,
  'estado': 'activa',
  'urgencia': null,
  'emergencia_id': null,
  'creado_en': '2026-11-07T12:00:00Z',
  'avales': 0,
  'avalado_por_mi': false,
  'es_mia': false,
  'contacto': '987654321',
};

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('sin internet no hay mapa: se muestra la lista guardada', (
    tester,
    app,
  ) async {
    app.srv.filas['cid-gas'] = _fila('gas', 'Gasfitería a domicilio');
    app.api.detalles['gas'] = _fila('gas', 'Gasfitería a domicilio');
    await arriba(tester);
    await irA(tester, 'Mapa');
    expect(find.byType(FlutterMap), findsOneWidget);

    app.cambiarRed(false);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mapa-sin-internet')), findsOneWidget);
    expect(find.byType(FlutterMap), findsNothing);
    await tocar(tester, find.text('Gasfitería a domicilio'));
    expect(find.byKey(const Key('encabezado-volver')), findsOneWidget);
  });

  testApp('elegir el radio en el mapa lo guarda', (tester, app) async {
    await irA(tester, 'Mapa');
    await tocar(tester, find.text('3 km'));
    expect(find.textContaining('radio 3 km'), findsWidgets);
  });

  testApp('sin internet, Perfil conserva lo que está en el teléfono', (
    tester,
    app,
  ) async {
    await irA(tester, 'Perfil');
    for (final k in ['perfil-familia', 'perfil-cola', 'perfil-ayuda']) {
      await ver(tester, find.byKey(Key(k)));
    }
    await tocar(tester, find.byKey(const Key('perfil-ayuda')));
    expect(find.text('¿Funciona sin internet?'), findsOneWidget);
    expect(find.textContaining('aunque cierres'), findsNothing);
  }, hayRed: false);

  testApp('sin conexión, Editar mis datos explica el error y no se cierra', (
    tester,
    app,
  ) async {
    await irA(tester, 'Perfil');
    await tocar(tester, find.byKey(const Key('editar-perfil')));
    app.cambiarRed(false);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('perfil-editar-nombre')),
      'Rosa',
    );
    await tocar(tester, find.byKey(const Key('perfil-guardar')));
    expect(find.byKey(const Key('perfil-error')), findsOneWidget);
    expect(find.byKey(const Key('perfil-guardar')), findsOneWidget);
  });

  testApp('Editar mis datos valida antes de enviar', (tester, app) async {
    await irA(tester, 'Perfil');
    await tocar(tester, find.byKey(const Key('editar-perfil')));
    await tester.enterText(find.byKey(const Key('perfil-editar-nombre')), 'R');
    await tester.enterText(
      find.byKey(const Key('perfil-editar-telefono')),
      '12',
    );
    await tocar(tester, find.byKey(const Key('perfil-guardar')));
    expect(find.text('Nombre: 2 a 60 letras.'), findsOneWidget);
    expect(find.text('Teléfono inválido.'), findsOneWidget);
    expect(app.api.perfilActualizado, isNull);
  });

  testApp('rechazo al publicar: lleva a Ayuda, y en la cola se descarta con '
      'confirmación', (tester, app) async {
    app.srv.erroresProximos.add(
      ErrorRemoto(ClaseError.permanente, 'valor fuera de rango'),
    );
    await irA(tester, 'Servicios');
    await tocar(tester, find.byKey(const Key('publicar-servicios')));
    await tocar(tester, find.byKey(const Key('categoria-gasfiteria')));
    await tocar(tester, find.byKey(const Key('publicar-enviar')));
    await tester.pumpAndSettle();
    await ver(tester, find.byKey(const Key('publicar-pedir-ayuda')));
    await tocar(tester, find.byKey(const Key('publicar-pedir-ayuda')));
    expect(find.text('¿Funciona sin internet?'), findsOneWidget);

    await irA(tester, 'Perfil');
    await tocar(tester, find.byKey(const Key('perfil-cola')));
    expect(find.textContaining('valor fuera de rango'), findsOneWidget);
    await tocar(tester, find.text('Descartar'));
    await tocar(tester, find.byKey(const Key('confirmar-descartar')));
    expect(
      find.text('Todo lo que creaste ya fue confirmado por el servidor.'),
      findsOneWidget,
    );
    expect(app.srv.filas, isEmpty);
  });
}
