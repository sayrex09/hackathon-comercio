import 'package:ayni_app/core/modos/planificador_sync.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // testWidgets da un reloj falso: tester.pump(d) avanza los Timer.
  testWidgets('reprograma solo cuando cambia el intervalo', (tester) async {
    var n = 0;
    final p = PlanificadorSync(() async => n++);
    p.actualizar(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 3));
    expect(n, 3);

    // Pedir el mismo intervalo no reinicia la cuenta.
    await tester.pump(const Duration(seconds: 30));
    p.actualizar(const Duration(minutes: 1));
    await tester.pump(const Duration(seconds: 30));
    expect(n, 4);

    p.actualizar(const Duration(minutes: 5));
    await tester.pump(const Duration(minutes: 4));
    expect(n, 4, reason: 'el ritmo de 1 min ya no corre');
    await tester.pump(const Duration(minutes: 1));
    expect(n, 5);

    p.actualizar(null);
    await tester.pump(const Duration(hours: 1));
    expect(n, 5, reason: 'pausado en segundo plano');

    p.ahora();
    await tester.pump();
    expect(n, 6);

    p.actualizar(const Duration(minutes: 1));
    p.cerrar();
    await tester.pump(const Duration(minutes: 10));
    expect(n, 6);
  });

  testWidgets('un error de sync no detiene el planificador', (tester) async {
    var n = 0;
    final p = PlanificadorSync(() async {
      n++;
      throw StateError('sin red');
    });
    p.actualizar(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 2));
    expect(n, 2);
    p.cerrar();
  });
}
