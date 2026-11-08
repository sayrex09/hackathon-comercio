import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

Map<String, dynamic> _fila(
  String id, {
  String tipo = 'emergencia_reporte',
  String categoria = 'otro',
  String titulo = 'Pedido',
  int? urgencia,
  String creado = '2026-11-07T12:00:00Z',
  String? contacto,
  bool esMia = false,
}) => {
  'id': id,
  'client_id': 'cid-$id',
  'autor_id': esMia ? 'yo' : 'otro-vecino',
  'autor_nombre': 'Rosa Quispe',
  'autor_verificado': true,
  'tipo': tipo,
  'categoria': categoria,
  'titulo': titulo,
  'descripcion': null,
  'lat': -12.1201,
  'lng': -77.0305,
  'radio_m': 1000,
  'estado': 'activa',
  'urgencia': urgencia,
  'emergencia_id': null,
  'creado_en': creado,
  'avales': 0,
  'avalado_por_mi': false,
  'es_mia': esMia,
  'contacto': contacto,
};

void _cargar(AppPrueba app, Map<String, dynamic> f) {
  app.srv.filas[f['client_id'] as String] = f;
  app.api.detalles[f['id'] as String] = f;
}

Future<void> _emergencia(WidgetTester t, AppPrueba app) async {
  app.srv.emergencia = {
    'id': 'e1',
    'titulo': 'Sismo',
    'tipo': 'sismo',
    'lat': -12.1196,
    'lng': -77.03,
    'radio_m': 5000,
  };
  await arriba(t);
}

Future<void> _verificar(WidgetTester t, AppPrueba app) async {
  await app.auth.verificarConCorreo(correo: 'a@b.pe', clave: 'clave-1234');
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('la migración de BUG-01 tiene rollback y prueba pgTAP', () {
    const base = '20261108050000_responder_exige_cuenta_verificada';
    final up = File('../supabase/migrations/$base.sql').readAsStringSync();
    expect(File('../supabase/rollback/$base.down.sql').existsSync(), isTrue);
    expect(
      File('../supabase/tests/responder_verificada.test.sql').existsSync(),
      isTrue,
    );
    expect(up, contains("errcode = 'AY020'"));
    expect('or yo.verificado and exists'.allMatches(up), hasLength(2));
  });

  testApp('«Más recientes» ordena por fecha y funciona sin red', (
    t,
    app,
  ) async {
    _cargar(app, _fila('a', titulo: 'Grave y antiguo', urgencia: 3));
    _cargar(
      app,
      _fila(
        'b',
        titulo: 'Leve y nuevo',
        urgencia: 1,
        creado: '2026-11-07T15:00:00Z',
      ),
    );
    await _emergencia(t, app);
    await irA(t, 'Tablero');
    double y(String s) => t.getTopLeft(find.text(s)).dy;
    expect(y('Grave y antiguo'), lessThan(y('Leve y nuevo')));

    app.cambiarRed(false);
    await t.pumpAndSettle();
    await tocar(t, find.text('Más recientes'));
    expect(y('Leve y nuevo'), lessThan(y('Grave y antiguo')));
    expect(find.text('Emergencia sin confirmar: Sismo'), findsOneWidget);
  });

  testApp('sin cuenta verificada, «Voy» pide verificar y no envía nada', (
    t,
    app,
  ) async {
    _cargar(app, _fila('a', titulo: 'Don Pedro'));
    await _emergencia(t, app);
    await irA(t, 'Tablero');
    await tocar(t, find.text('Voy'));
    expect(find.byKey(const Key('voy-verificar')), findsOneWidget);
    expect(find.byKey(const Key('voy-confirmar')), findsNothing);
    expect(app.srv.respuestas, isEmpty);
    expect(await app.db.select(app.db.outbox).get(), isEmpty);
  });

  testApp('la ubicación exacta aparece solo cuando el servidor la autoriza', (
    t,
    app,
  ) async {
    _cargar(app, _fila('a', titulo: 'Don Pedro'));
    await _verificar(t, app);
    await _emergencia(t, app);
    await irA(t, 'Tablero');
    app.api.detalles['a'] = _fila(
      'a',
      titulo: 'Don Pedro',
      contacto: '987654321',
    );
    await tocar(t, find.text('Voy'));
    expect(find.textContaining('ubicación exacta'), findsOneWidget);
    await tocar(t, find.byKey(const Key('voy-confirmar')));
    await t.pumpAndSettle();

    expect(app.srv.respuestas.values.single['tipo'], 'voy_en_camino');
    expect(find.text('Vas en camino'), findsOneWidget);
    await tocar(t, find.byKey(const Key('voy-samu')));
    expect(app.enlacesAbiertos.last.toString(), 'tel:106');

    await tocar(t, find.byKey(const Key('voy-mapa')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tarjeta-cid-a')), findsOneWidget);
  });

  testApp('sin red, «Voy» queda guardado y no dice que ya llegó', (
    t,
    app,
  ) async {
    _cargar(app, _fila('a', titulo: 'Don Pedro'));
    await _verificar(t, app);
    await _emergencia(t, app);
    await irA(t, 'Tablero');
    app.cambiarRed(false);
    await t.pumpAndSettle();
    await tocar(t, find.text('Voy'));
    await tocar(t, find.byKey(const Key('voy-confirmar')));
    await t.pumpAndSettle();
    expect(find.text('Aviso guardado'), findsOneWidget);
    expect(find.text('Vas en camino'), findsNothing);
    expect(find.textContaining('ya puede ver'), findsNothing);
    expect(app.srv.respuestas, isEmpty);
  });

  testApp('en mi propio pedido no aparece «Voy»', (t, app) async {
    _cargar(app, _fila('a', titulo: 'Mi pedido', esMia: true));
    await _emergencia(t, app);
    await irA(t, 'Tablero');
    expect(find.text('Mi pedido'), findsOneWidget);
    expect(find.text('Voy'), findsNothing);
  });

  testApp('Recursos sigue disponible sin red', (t, app) async {
    _cargar(
      app,
      _fila(
        'r',
        tipo: 'emergencia_recurso',
        categoria: 'agua',
        titulo: 'Agua potable',
      ),
    );
    await _emergencia(t, app);
    await irA(t, 'Recursos');
    app.cambiarRed(false);
    await t.pumpAndSettle();
    expect(find.text('Agua potable'), findsOneWidget);
    expect(find.byKey(const Key('ofrecer-recurso')), findsOneWidget);
  });

  testApp('en el detalle, sin verificar se puede comentar pero no ofrecer '
      'ayuda', (t, app) async {
    _cargar(app, _fila('a', tipo: 'favor_pide', titulo: 'Cargar bolsas'));
    await arriba(t);
    await irA(t, 'Favores');
    await tocar(t, find.text('Cargar bolsas'));
    await ver(t, find.byKey(const Key('ir-verificar-ayuda')));
    expect(find.byKey(const Key('ofrezco-ayuda')), findsNothing);
    await ver(t, find.byKey(const Key('comentar')));
  });
}
