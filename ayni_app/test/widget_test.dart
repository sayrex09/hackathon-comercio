import 'package:ayni_app/app/app.dart';
import 'package:ayni_app/features/auth/application/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_auth_repository.dart';

Future<FakeAuthRepository> _arrancar(
  WidgetTester tester, {
  FakeAuthRepository? repo,
}) async {
  final r = repo ?? FakeAuthRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(r)],
      child: const AyniApp(),
    ),
  );
  await tester.pumpAndSettle();
  return r;
}

void main() {
  setUpAll(() => WidgetController.hitTestWarningShouldBeFatal = true);

  testWidgets('arranca con sesión anónima y tema verde', (tester) async {
    final repo = await _arrancar(tester);
    expect(find.text('Sesión anónima'), findsOneWidget);
    expect(find.text('Hola, Vecino · rol: vecino'), findsOneWidget);
    expect(repo.anonimasCreadas, 1);
    final ctx = tester.element(find.byType(NavigationBar));
    expect(Theme.of(ctx).colorScheme.primary, const Color(0xFF059669));
  });

  testWidgets('sin servidor muestra error, no se cuelga', (tester) async {
    await _arrancar(tester, repo: FakeAuthRepository(fallarAlCrear: true));
    expect(find.textContaining('Sin sesión'), findsOneWidget);
  });

  testWidgets('las 5 pestañas navegan', (tester) async {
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

  testWidgets('verificar con correo conserva el id y marca verificado', (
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

  testWidgets('clave corta se rechaza sin llamar al servidor', (tester) async {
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

  testWidgets('cerrar sesión vuelve a una sesión anónima nueva', (
    tester,
  ) async {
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
