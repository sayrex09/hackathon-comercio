import 'package:ayni_app/features/mensajes/application/mensajes_providers.dart';
import 'package:ayni_app/features/mensajes/domain/cripto_mensajes.dart';
import 'package:ayni_app/features/mensajes/domain/sobres.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

ProviderContainer _contenedor(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

Future<void> _abrirMensajes(WidgetTester tester) async {
  await irA(tester, 'Perfil');
  await tocar(tester, find.byKey(const Key('perfil-mensajes')));
  expect(find.byKey(const Key('mensajes-titulo')), findsOneWidget);
}

Future<void> _escribir(WidgetTester tester, String clave, String texto) async {
  await tester.enterText(find.byKey(Key('$clave-texto')), texto);
  await tester.pump();
  await tocar(tester, find.byKey(Key('$clave-enviar')));
  // Se envió: la caja quedó vacía.
  expect(
    tester.widget<TextField>(find.byKey(Key('$clave-texto'))).controller!.text,
    isEmpty,
  );
}

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testApp('sin internet, Inicio ofrece el atajo Mensajes', (tester, app) async {
    await irA(tester, 'Inicio');
    await tocar(tester, find.byKey(const Key('ir-mensajes')));
    expect(find.byKey(const Key('mensajes-titulo')), findsOneWidget);
    expect(
      find.text(
        'Sin internet: tus mensajes van de celular en celular. Puede tardar.',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('ir-barrio')), findsOneWidget);
    // Sin contactos: no hay a quién escribir todavía.
    final escribir = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('escribir-contacto')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(escribir.onPressed, isNull);
  }, hayRed: false);

  testApp('contacto por QR: escanear, confirmar los números, escribir y ver el '
      'camino del mensaje', (tester, app) async {
    final carlos = IdentidadMensajes.nueva();
    app.camaraQr.fotos.add('foto-qr.jpg');
    app.nativoMensajes.qrs['foto-qr.jpg'] = qrDeContacto(
      carlos.publica,
      'Carlos Mendoza',
    );

    await _abrirMensajes(tester);
    await tocar(tester, find.byKey(const Key('agregar-contacto')));
    expect(find.byKey(const Key('mi-codigo')), findsOneWidget);
    expect(find.byKey(const Key('mi-qr')), findsOneWidget);

    await tocar(tester, find.byKey(const Key('escanear-codigo')));
    // La foto se leyó y se borró; se pide confirmar con su código.
    expect(app.camaraQr.descartadas, contains('foto-qr.jpg'));
    expect(find.textContaining(carlos.publica.codigo), findsOneWidget);
    await tocar(tester, find.byKey(const Key('mensajes-confirmar')));

    expect(find.byKey(const Key('conversacion-contacto')), findsOneWidget);
    expect(find.text('Carlos M.'), findsOneWidget);
    expect(
      find.text(
        'Cifrado: solo Carlos puede leerlo, ni los vecinos que lo llevan.',
      ),
      findsOneWidget,
    );

    await _escribir(tester, 'privado', '¿Tienes agua para mañana?');
    expect(find.text('¿Tienes agua para mañana?'), findsOneWidget);
    expect(find.text('Se enviará al volver el internet'), findsOneWidget);

    await tester.tap(find.text('¿Tienes agua para mañana?'));
    await tester.pumpAndSettle();
    expect(find.text('Camino del mensaje'), findsOneWidget);
    expect(find.text('Guardado en tu celular'), findsOneWidget);
    expect(find.text('Esperando a Carlos'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('camino-sms')));
    final sms = app.enlacesAbiertos.single;
    expect(sms.scheme, 'sms');
    expect(Uri.decodeComponent(sms.toString()), contains('agua'));

    // En la bandeja aparece la conversación con su estado.
    await irA(tester, 'Perfil');
    await tocar(tester, find.byKey(const Key('perfil-mensajes')));
    expect(find.byKey(const Key('conversacion-Carlos M.')), findsOneWidget);
  }, hayRed: false);

  testApp('comparar números sin nadie conectado explica qué hacer', (
    tester,
    app,
  ) async {
    await _abrirMensajes(tester);
    await tocar(tester, find.byKey(const Key('agregar-contacto')));
    await tocar(tester, find.byKey(const Key('numeros-coinciden')));
    expect(
      find.textContaining('Todavía no llega el código del otro celular'),
      findsOneWidget,
    );
  }, hayRed: false);

  testApp('mi propio código no se agrega como contacto', (tester, app) async {
    final yo = await _contenedor(tester).read(miLlaveProvider.future);
    app.camaraQr.fotos.add('propia.jpg');
    app.nativoMensajes.qrs['propia.jpg'] = qrDeContacto(yo, 'Yo');
    await _abrirMensajes(tester);
    await tocar(tester, find.byKey(const Key('agregar-contacto')));
    await tocar(tester, find.byKey(const Key('escanear-codigo')));
    await tocar(tester, find.byKey(const Key('mensajes-confirmar')));
    expect(find.text('Ese es tu propio código.'), findsOneWidget);
  }, hayRed: false);

  testApp('canal del barrio: sin teléfonos y con estado honesto', (
    tester,
    app,
  ) async {
    await _abrirMensajes(tester);
    await tocar(tester, find.byKey(const Key('ir-barrio')));
    expect(find.byKey(const Key('barrio-titulo')), findsOneWidget);
    await _escribir(tester, 'barrio', 'Se cortó el agua. Llamen al 987654321');
    expect(find.textContaining('Se cortó el agua'), findsOneWidget);
    expect(find.textContaining('987654321'), findsNothing);
    expect(find.textContaining('Esperando a alguien cerca'), findsOneWidget);
  }, hayRed: false);

  testApp('llevar mensajes de vecinos: viene apagado y se activa', (
    tester,
    app,
  ) async {
    await irA(tester, 'Perfil');
    await tocar(tester, find.byKey(const Key('perfil-llevar')));
    expect(find.text('Ayuda a que lleguen'), findsOneWidget);
    Switch interruptor(String k) => tester.widget<Switch>(
      find.descendant(of: find.byKey(Key(k)), matching: find.byType(Switch)),
    );
    expect(interruptor('llevar-mensajes').value, isFalse);
    expect(interruptor('compartir-internet').value, isFalse);
    expect(interruptor('cuidar-bateria').value, isTrue);
    await tocar(tester, find.byKey(const Key('llevar-mensajes')));
    expect(interruptor('llevar-mensajes').value, isTrue);
    expect(find.text('Ahora no llevas mensajes de vecinos.'), findsOneWidget);
    expect(
      await _contenedor(tester).read(motorMensajesProvider).puedoLlevar(),
      isTrue,
    );
  }, hayRed: false);

  testApp('volvió el internet: sale lo que esperaba y se ve «Todo al día»', (
    tester,
    app,
  ) async {
    final c = _contenedor(tester);
    final motor = c.read(motorMensajesProvider);
    final carlos = IdentidadMensajes.nueva();
    final contacto = await motor.agregarContacto(
      llave: carlos.publica,
      nombre: 'Carlos Mendoza',
      verificadoCon: 'qr',
    );
    await motor.enviarPrivado(contacto!.huella, 'Ya tengo señal');
    await tester.pumpAndSettle();
    expect(app.relevo.buzon, isEmpty);

    app.cambiarRed(true);
    await tester.pumpAndSettle();
    expect(app.relevo.buzon, hasLength(1));
    expect(app.relevo.buzon.values.single.sobre, isNot(contains('señal')));

    await _abrirMensajes(tester);
    expect(find.byKey(const Key('resumen-vuelta')), findsOneWidget);
    expect(find.text('Todo al día'), findsOneWidget);
    expect(
      find.text('Se envió 1 mensaje que estaba esperando.'),
      findsOneWidget,
    );
    expect(find.text('En camino · por internet'), findsOneWidget);
    await tocar(tester, find.byKey(const Key('resumen-ver')));
    expect(find.byKey(const Key('resumen-vuelta')), findsNothing);
  }, hayRed: false);
}
