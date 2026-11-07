import 'dart:async';

import 'package:ayni_app/app/app.dart';
import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/db/db_providers.dart';
import 'package:ayni_app/core/sync/sync_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:ayni_app/features/auth/application/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_repository.dart';
import 'helpers/servidor_falso.dart';

class RedFalsa implements FuenteRed {
  RedFalsa(this.hay);
  bool hay;
  final _c = StreamController<bool>.broadcast();
  void cambiar(bool h) {
    hay = h;
    _c.add(h);
  }

  @override
  Future<bool> hayRed() async => hay;
  @override
  Stream<bool> get cambios => _c.stream;
}

late AyniDatabase _db;
late ServidorFalso _srv;
late RedFalsa _red;

Future<FakeAuthRepository> _arrancar(
  WidgetTester tester, {
  FakeAuthRepository? repo,
  bool hayRed = true,
}) async {
  final r = repo ?? FakeAuthRepository();
  _srv = ServidorFalso(usuario: null);
  _red = RedFalsa(hayRed);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(r),
        ayniDatabaseProvider.overrideWithValue(_db),
        apiRemotaProvider.overrideWithValue(_srv),
        fuenteRedProvider.overrideWithValue(_red),
      ],
      child: const AyniApp(),
    ),
  );
  await tester.pumpAndSettle();
  _srv.usuario = r.sesionActual?.usuarioId;
  return r;
}

/// testWidgets que al final desmonta la app y deja correr los timers de
/// cierre de los streams de drift (si no, flutter_test los ve pendientes).
void testApp(String nombre, Future<void> Function(WidgetTester) cuerpo) =>
    testWidgets(nombre, (tester) async {
      await cuerpo(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(milliseconds: 10));
    });

void main() {
  setUpAll(() {
    WidgetController.hitTestWarningShouldBeFatal = true;
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });
  setUp(() => _db = AyniDatabase(NativeDatabase.memory()));
  tearDown(() => _db.close());

  testApp('sin red: modo local en gris, sin banner de emergencia, '
      'la publicación queda pendiente y se envía al volver la red', (
    tester,
  ) async {
    await _arrancar(tester, hayRed: false);
    expect(find.text('Sin conexión · modo local'), findsOneWidget);
    expect(find.byKey(const Key('banner-emergencia')), findsNothing);

    await tester.tap(find.byKey(const Key('nueva-publicacion')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('campo-titulo')),
      'Clases de quechua',
    );
    await tester.tap(find.byKey(const Key('publicar-guardar')));
    await tester.pumpAndSettle();

    expect(find.text('Clases de quechua'), findsOneWidget);
    expect(find.text('servicio · pendiente'), findsOneWidget);
    expect(find.textContaining('1 pendientes de enviar'), findsOneWidget);
    expect(_srv.llamadasPublicar, 0);

    _red.cambiar(true);
    await tester.pumpAndSettle();
    expect(find.text('En línea'), findsOneWidget);
    expect(find.text('servicio · enviada'), findsOneWidget);
    expect(find.textContaining('0 pendientes de enviar'), findsOneWidget);
    expect(_srv.filas, hasLength(1));
    expect(
      find.text('Clases de quechua'),
      findsOneWidget,
      reason: 'sin duplicar',
    );
  });

  testApp('emergencia declarada por el servidor: banner rojo', (tester) async {
    await _arrancar(tester);
    _srv.emergencia = {
      'id': 'e1',
      'titulo': 'Huaico en Chosica',
      'tipo': 'huaico',
      'lat': -12.1196,
      'lng': -77.03,
      'radio_m': 5000,
    };
    await tester.tap(find.byKey(const Key('sincronizar-ahora')));
    await tester.pumpAndSettle();
    expect(
      find.text('Emergencia declarada: Huaico en Chosica'),
      findsOneWidget,
    );
    expect(find.text('Confirmada por la red Ayni'), findsOneWidget);

    _red.cambiar(false);
    await tester.pumpAndSettle();
    expect(find.text('Sin conexión · modo local'), findsOneWidget);
    expect(
      find.textContaining('Sin conexión: última confirmación'),
      findsOneWidget,
    );
  });

  testApp('arranca con sesión anónima y tema verde', (tester) async {
    final repo = await _arrancar(tester);
    expect(find.text('Sesión anónima'), findsOneWidget);
    expect(find.text('Hola, Vecino · rol: vecino'), findsOneWidget);
    expect(repo.anonimasCreadas, 1);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).colorScheme.primary, const Color(0xFF059669));
  });

  testApp('sin servidor muestra error, no se cuelga', (tester) async {
    await _arrancar(tester, repo: FakeAuthRepository(fallarAlCrear: true));
    expect(find.textContaining('Sin sesión'), findsOneWidget);
  });

  testApp('las 5 pestañas navegan', (tester) async {
    await _arrancar(tester);
    for (final (pestana, titulo) in [
      ('Mapa', 'Mapa'),
      ('Servicios', 'Servicios'),
      ('Favores', 'Cadena de Favores'),
      ('SOS', 'Emergencia y SOS'),
    ]) {
      await tester.tap(find.text(pestana));
      await tester.pumpAndSettle();
      expect(find.text(titulo), findsWidgets, reason: pestana);
    }
    await tester.tap(find.text('Inicio'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('estado-sesion')), findsOneWidget);
  });

  testApp('verificar con correo conserva el id y marca verificado', (
    tester,
  ) async {
    final repo = await _arrancar(tester);
    final idAnonimo = repo.sesionActual!.usuarioId;
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    expect(find.text('Vecino · sin verificar'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('verificar-nombre')), 'Rosa');
    await tester.enterText(
      find.byKey(const Key('verificar-correo')),
      'rosa@ejemplo.pe',
    );
    await tester.enterText(
      find.byKey(const Key('verificar-clave')),
      'clave-segura-1',
    );
    await tester.ensureVisible(find.byKey(const Key('verificar-enviar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('verificar-enviar')));
    await tester.pumpAndSettle();

    expect(repo.sesionActual!.usuarioId, idAnonimo);
    expect(find.text('Vecino · verificado'), findsOneWidget);
    expect(find.text('Rosa'), findsOneWidget);
  });

  testApp('clave corta se rechaza sin llamar al servidor', (tester) async {
    final repo = await _arrancar(tester);
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('ingresar-correo')), 'a@b.pe');
    await tester.enterText(find.byKey(const Key('ingresar-clave')), '123');
    await tester.ensureVisible(find.byKey(const Key('ingresar-enviar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ingresar-enviar')));
    await tester.pumpAndSettle();
    expect(find.textContaining('8+ caracteres'), findsOneWidget);
    expect(repo.sesionActual!.anonima, isTrue);
  });

  testApp('cerrar sesión vuelve a una sesión anónima nueva', (tester) async {
    final repo = await _arrancar(tester);
    final idAnonimo = repo.sesionActual!.usuarioId;
    await tester.tap(find.byKey(const Key('ir-perfil')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('verificar-correo')), 'x@y.pe');
    await tester.enterText(
      find.byKey(const Key('verificar-clave')),
      'clave-segura-1',
    );
    await tester.ensureVisible(find.byKey(const Key('verificar-enviar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('verificar-enviar')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(repo.sesionActual!.anonima, isTrue);
    expect(repo.sesionActual!.usuarioId, isNot(idAnonimo));
    expect(find.text('Vecino · sin verificar'), findsOneWidget);
  });
}
