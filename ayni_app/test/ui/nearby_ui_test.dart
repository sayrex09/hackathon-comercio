import 'dart:convert';

import 'package:ayni_app/core/nearby/permisos_nearby.dart';
import 'package:ayni_app/core/nearby/protocolo_nearby.dart';
import 'package:ayni_app/core/nearby/transporte_nearby.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import '../helpers/app_prueba.dart';

const devB = 'b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0';

/// Bytes como los mandaría la app Ayni del teléfono B.
BytesRecibidos deB(TipoMensaje tipo, Map<String, Object?> d, {String? id}) {
  final ahora = DateTime.now().toUtc();
  return BytesRecibidos(
    'EB',
    MensajeNearby(
      tipo: tipo,
      id: id ?? const Uuid().v4(),
      origen: devB,
      creadoEn: ahora,
      expiraEn: ahora.add(const Duration(hours: 1)),
      datos: d,
    ).codificar(),
  );
}

/// Pantalla «Teléfonos cercanos» con transporte FALSO: prueba la UI y sus
/// textos, no la radio. La prueba entre teléfonos reales está PENDIENTE.
void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  testApp('SOS autorizado → código de emparejamiento → enviado → confirmado '
      'por el receptor; y alertas recibidas', (tester, app) async {
    await irA(tester, 'SOS');
    await pedirSos(tester, 'herido');

    // Autorización explícita: el diálogo dice qué viaja y qué no.
    final compartir = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('compartir-cerca-'),
    );
    await ver(tester, compartir);
    await tester.tap(compartir);
    await tester.pumpAndSettle();
    expect(find.textContaining('Zona aproximada (~1 km)'), findsOneWidget);
    expect(find.textContaining('No se envían tu nombre'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('nearby-descripcion')),
      'Escalera rota, llamar al 987654321',
    );
    await tester.tap(find.byKey(const Key('confirmar-compartir')));
    await tester.pumpAndSettle();

    // Ya en «Teléfonos cercanos».
    expect(find.byKey(const Key('aviso-prototipo')), findsOneWidget);
    expect(
      find.textContaining('Aún no se ha probado entre teléfonos reales'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('sin-entregas')), findsOneWidget);
    expect(app.nearby.alias, isNull, reason: 'no busca hasta que se pide');

    await tester.tap(find.byKey(const Key('nearby-encender')));
    await tester.pumpAndSettle();
    // Primera vez: se explica antes de pedir nada a Android.
    expect(find.byKey(const Key('dialogo-nearby')), findsOneWidget);
    expect(app.permisosNearby.pedidos, 0);
    await tester.tap(find.byKey(const Key('dialogo-nearby-aceptar')));
    // «Buscando…» tiene un indicador animado: pumpAndSettle no termina.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(app.permisosNearby.pedidos, 1);
    expect(find.text('Buscando celulares cercanos…'), findsOneWidget);
    expect(app.nearby.alias, matches(RegExp(r'^Ayni-[0-9A-F]{4}$')));
    expect(find.byKey(const Key('buscando')), findsOneWidget);

    app.nearby.emitir(const EndpointEncontrado('EB', 'Ayni-B0B0'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('conectar-EB')));
    await tester.pumpAndSettle();
    expect(app.nearby.solicitados, ['EB']);

    app.nearby.emitir(
      const ConexionIniciada(
        'EB',
        alias: 'Ayni-B0B0',
        codigo: '7KQ2',
        entrante: false,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('codigo-EB')), findsOneWidget);
    for (final c in ['7', 'K', 'Q', '2']) {
      expect(find.text(c), findsOneWidget);
    }
    expect(find.textContaining('Si no coincide'), findsOneWidget);
    expect(app.nearby.enviados, isEmpty);

    await tocar(tester, find.byKey(const Key('aceptar-EB')));
    expect(app.nearby.aceptados, ['EB']);
    app.nearby.emitir(const ConexionResultado('EB', conectado: true));
    await tester.pumpAndSettle();
    app.nearby.emitir(deB(TipoMensaje.hola, const {}));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('listo-EB')), findsOneWidget);
    // Con uno conectado deja de buscar (batería), pero se puede reanudar.
    expect(find.text('Conectada a 1 celular'), findsOneWidget);
    // D6: el SOS no se reenvía a terceros. Solo los mensajes del flujo 11
    // pasan de celular en celular, y la pantalla lo distingue.
    expect(find.textContaining('Tu SOS no se reenvía a terceros'), findsOne);
    expect(find.textContaining('SOS salta'), findsNothing);
    expect(app.nearby.buscando, isFalse);
    expect(find.byKey(const Key('nearby-ahorro')), findsOneWidget);

    // Se envió el SOS autorizado, sin el teléfono escrito en la nota.
    final sos = app.nearby.enviados
        .map((e) => jsonDecode(utf8.decode(e.$2)) as Map)
        .where((m) => m['t'] == 'sos')
        .single;
    expect(jsonEncode(sos), isNot(contains('987654321')));
    await ver(tester, find.byKey(const Key('entrega-$devB')));
    expect(find.text('Ayni-B0B0: enviado al dispositivo'), findsOneWidget);

    app.nearby.emitir(
      deB(TipoMensaje.ack, {'ref': sos['id'], 'r': 'guardado'}),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ayni-B0B0: confirmado por el receptor'), findsOneWidget);
    for (final prohibido in ['entregado', 'Entregado', 'llegó ayuda']) {
      expect(find.textContaining(prohibido), findsNothing);
    }

    // B comparte su propio SOS: aparece como alerta recibida.
    app.nearby.emitir(
      deB(
        TipoMensaje.sos,
        DatosSos(
          categoria: 'atrapado',
          urgencia: 5,
          lat: -12.12,
          lng: -77.03,
        ).aJson(),
      ),
    );
    await tester.pumpAndSettle();
    await ver(tester, find.textContaining('Atrapado'));
    await tocar(tester, find.textContaining('Atrapado'));
    expect(find.text('Sin verificar'), findsOneWidget);
    expect(find.textContaining('urgencia 5'), findsOneWidget);
    expect(find.textContaining('De Ayni-B0B0'), findsOneWidget);
    expect(find.textContaining('puede no ser real'), findsOneWidget);
    // Sin servidor no hay forma de avisar que vas: no se ofrece «Voy».
    expect(find.text('Voy'), findsNothing);
    await tocar(tester, find.text('Volver'));

    final buscarMas = find.byKey(
      const Key('nearby-buscar-mas'),
      skipOffstage: false,
    );
    await tester.ensureVisible(buscarMas);
    await tester.pumpAndSettle();
    await tester.tap(buscarMas);
    await tester.pumpAndSettle();
    expect(app.nearby.buscando, isTrue);

    final detener = find.byKey(const Key('nearby-apagar'), skipOffstage: false);
    await tester.ensureVisible(detener);
    await tester.pumpAndSettle();
    await tester.tap(detener);
    await tester.pumpAndSettle();
    expect(app.nearby.detenido, isTrue);
    expect(find.byKey(const Key('nearby-encender')), findsOneWidget);
    expect(find.text('Sin internet · Red apagada'), findsOneWidget);
  }, hayRed: false);

  testApp('estado del SOS: «recibido por 1 celular cercano» solo tras el ACK, '
      'y aclara que no es el servidor', (tester, app) async {
    await irA(tester, 'SOS');
    await pedirSos(tester, 'herido');
    expect(find.byKey(const Key('sos-cercano')), findsNothing);

    final compartir = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('compartir-cerca-'),
    );
    await ver(tester, compartir);
    await tester.tap(compartir);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar-compartir')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nearby-encender')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dialogo-nearby-aceptar')));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    app.nearby.emitir(const EndpointEncontrado('EB', 'Ayni-B0B0'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('conectar-EB')));
    await tester.pumpAndSettle();
    app.nearby.emitir(
      const ConexionIniciada(
        'EB',
        alias: 'Ayni-B0B0',
        codigo: '7KQ2',
        entrante: false,
      ),
    );
    await tester.pumpAndSettle();
    await tocar(tester, find.byKey(const Key('aceptar-EB')));
    app.nearby.emitir(const ConexionResultado('EB', conectado: true));
    await tester.pumpAndSettle();
    app.nearby.emitir(deB(TipoMensaje.hola, const {}));
    await tester.pumpAndSettle();

    // Bytes enviados pero sin ACK: todavía NO se dice que alguien lo recibió.
    await tocar(tester, find.text('Volver'));
    final aviso = find.byKey(const Key('sos-cercano'));
    await ver(tester, aviso);
    expect(find.textContaining('Aún ningún celular confirmó'), findsOneWidget);

    final sos = app.nearby.enviados
        .map((e) => jsonDecode(utf8.decode(e.$2)) as Map)
        .where((m) => m['t'] == 'sos')
        .single;
    app.nearby.emitir(
      deB(TipoMensaje.ack, {'ref': sos['id'], 'r': 'guardado'}),
    );
    await tester.pumpAndSettle();
    await ver(tester, aviso);
    expect(find.textContaining('Lo recibió 1 celular cercano'), findsOneWidget);
    expect(find.textContaining('no llegó al servidor'), findsOneWidget);
    expect(find.textContaining('Tu SOS fue confirmado'), findsNothing);
  }, hayRed: false);

  testApp('sin permisos no empieza a buscar', (tester, app) async {
    app.permisosNearby.resultado = const ResultadoPermisos(concedidos: false);
    await irA(tester, 'Perfil');
    await tocar(tester, find.byKey(const Key('perfil-cerca')));
    await tester.tap(find.byKey(const Key('nearby-encender')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('dialogo-nearby-aceptar')));
    await tester.pumpAndSettle();
    expect(app.nearby.alias, isNull);
    expect(find.textContaining('Sin esos permisos'), findsOneWidget);
  }, hayRed: false);
}
