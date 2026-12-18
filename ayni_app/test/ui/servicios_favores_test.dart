import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/features/community/domain/oficios_v4.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

Map<String, dynamic> _fila(
  String id, {
  String tipo = 'servicio',
  String categoria = 'gasfiteria',
  String titulo = 'Gasfitería a domicilio',
  String? contacto = '987654321',
  bool esMia = false,
}) => {
  'id': id,
  'client_id': 'cid-$id',
  'autor_id': esMia ? 'yo' : 'otro-vecino',
  'autor_nombre': 'Rosa Quispe',
  'tipo': tipo,
  'categoria': categoria,
  'titulo': titulo,
  'descripcion': null,
  'lat': -12.1201,
  'lng': -77.0305,
  'radio_m': 1000,
  'estado': 'activa',
  'urgencia': null,
  'emergencia_id': null,
  'creado_en': '2026-11-07T12:00:00Z',
  'avales': 24,
  'avalado_por_mi': false,
  'es_mia': esMia,
  'contacto': contacto,
};

void _cargar(AppPrueba app, Map<String, dynamic> f) {
  app.srv.filas[f['client_id'] as String] = f;
  app.api.detalles[f['id'] as String] = f;
}

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('cada oficio apunta a una categoría que acepta el servidor', () {
    const aceptadas = {
      'gasfiteria',
      'electricidad',
      'carpinteria',
      'cerrajeria',
      'mascotas',
      'clases',
      'limpieza',
      'comida',
      'bodega',
      'salud',
      'otro',
    };
    for (final o in oficios) {
      expect(aceptadas, contains(o.categoria), reason: o.id);
    }
  });

  testApp('elegir un oficio lista solo esa categoría, con Llamar', (
    tester,
    app,
  ) async {
    _cargar(app, _fila('gas'));
    _cargar(
      app,
      _fila('luz', categoria: 'electricidad', titulo: 'Electricista'),
    );
    await arriba(tester);
    await irA(tester, 'Servicios');
    await tocar(tester, find.byKey(const Key('oficio-gasfiteria')));
    expect(find.text('Gasfitería a domicilio'), findsOneWidget);
    expect(find.text('Electricista'), findsNothing);
    expect(find.text('24 vistos buenos'), findsOneWidget);
    expect(find.text('Llamar'), findsOneWidget);
  });

  testApp('Costura busca por texto dentro de «otro»', (tester, app) async {
    _cargar(app, _fila('c1', categoria: 'otro', titulo: 'Costura y arreglos'));
    _cargar(app, _fila('c2', categoria: 'otro', titulo: 'Paseo perros'));
    await arriba(tester);
    await irA(tester, 'Servicios');
    await tocar(tester, find.byKey(const Key('oficio-costura')));
    expect(find.text('Costura y arreglos'), findsOneWidget);
    expect(find.text('Paseo perros'), findsNothing);
  });

  testApp('los filtros de Favores funcionan sin red', (tester, app) async {
    _cargar(
      app,
      _fila('f1', tipo: 'favor_pide', categoria: 'otro', titulo: 'Necesito'),
    );
    _cargar(
      app,
      _fila('f2', tipo: 'favor_ofrece', categoria: 'otro', titulo: 'Presto'),
    );
    await arriba(tester);
    app.cambiarRed(false);
    await tester.pumpAndSettle();
    await irA(tester, 'Favores');
    expect(find.text('Necesito'), findsOneWidget);
    expect(find.text('Presto'), findsOneWidget);
    await tocar(tester, find.text('Ofrecen'));
    expect(find.text('Necesito'), findsNothing);
    expect(find.text('Presto'), findsOneWidget);
  });

  testApp('sin cuenta verificada se pide verificar en vez de avalar', (
    tester,
    app,
  ) async {
    _cargar(app, _fila('gas'));
    await arriba(tester);
    await irA(tester, 'Servicios');
    await tocar(tester, find.byKey(const Key('oficio-gasfiteria')));
    await tocar(tester, find.text('Gasfitería a domicilio'));
    await ver(tester, find.byKey(const Key('ir-verificar-aval')));
    expect(find.byKey(const Key('avalar')), findsNothing);
  });

  testApp('el rechazo del servidor por distancia (AY004) se explica', (
    tester,
    app,
  ) async {
    _cargar(app, _fila('gas'));
    await app.auth.verificarConCorreo(correo: 'a@b.pe', clave: 'clave-1234');
    await tester.pumpAndSettle();
    await arriba(tester);
    await irA(tester, 'Servicios');
    await tocar(tester, find.byKey(const Key('oficio-gasfiteria')));
    await tocar(tester, find.text('Gasfitería a domicilio'));

    app.srv.erroresProximos.add(
      ErrorRemoto(
        ClaseError.permanente,
        'Solo vecinos de la zona (a menos de 3 km) pueden avalar',
        codigo: 'AY004',
      ),
    );
    await ver(tester, find.byKey(const Key('avalar')));
    await tocar(tester, find.byKey(const Key('avalar')));
    await ver(tester, find.byKey(const Key('aval-lejos')));
    expect(find.textContaining('menos de 3 km'), findsWidgets);
    expect(app.srv.avales, isEmpty);
  });

  testApp('Mi favor: quien lo pidió lo marca resuelto', (tester, app) async {
    _cargar(
      app,
      _fila(
        'mio',
        tipo: 'favor_pide',
        categoria: 'otro',
        titulo: 'Cargar bolsas',
        contacto: null,
        esMia: true,
      ),
    );
    await arriba(tester);
    await irA(tester, 'Favores');
    await tocar(tester, find.text('Cargar bolsas'));
    expect(find.text('Mi favor'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('estado-resuelta')));
    expect(app.srv.estados['mio'], 'resuelta');
  });
}
