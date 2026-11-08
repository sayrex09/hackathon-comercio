import 'package:ayni_app/app/theme.dart';
import 'package:ayni_app/shared/ui/componentes.dart';
import 'package:ayni_app/shared/widgets/ayni_encabezado.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Con TalkBack, el doble toque envía la acción semántica «tap» al nodo.
/// Un Semantics con `excludeSemantics: true` descarta la acción del InkWell
/// hijo: el lector anuncia «botón» pero el doble toque no hace nada. Además
/// `androidTapTargetGuideline` solo mide nodos con acción, así que esos
/// botones mudos tampoco se medían.
void main() {
  Future<int> activarPorLector(
    WidgetTester tester,
    Widget Function(VoidCallback onTap) construir,
    String etiqueta,
  ) async {
    var toques = 0;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(width: 300, child: construir(() => toques++)),
          ),
        ),
      ),
    );
    final nodo = tester.getSemantics(find.bySemanticsLabel(RegExp(etiqueta)));
    expect(
      nodo.getSemanticsData().hasAction(SemanticsAction.tap),
      isTrue,
      reason: '«$etiqueta» debe exponer la acción tap al lector de pantalla',
    );
    tester.semantics.tap(find.semantics.byLabel(RegExp(etiqueta)));
    await tester.pump();
    handle.dispose();
    return toques;
  }

  testWidgets('TarjetaAccion se activa con el lector de pantalla', (
    tester,
  ) async {
    final n = await activarPorLector(
      tester,
      (onTap) => TarjetaAccion(
        titulo: 'Servicios',
        descripcion: 'Comercios cerca',
        icono: Icons.store,
        tono: AyniPaleta.servicios,
        onTap: onTap,
      ),
      'Servicios',
    );
    expect(n, 1);
  });

  testWidgets('TarjetaOpcion se activa con el lector de pantalla', (
    tester,
  ) async {
    final n = await activarPorLector(
      tester,
      (onTap) => TarjetaOpcion(
        titulo: 'Pedir',
        icono: Icons.front_hand,
        tono: AyniPaleta.favores,
        onTap: onTap,
      ),
      'Pedir',
    );
    expect(n, 1);
  });

  testWidgets('ChipCategoria se activa con el lector de pantalla', (
    tester,
  ) async {
    final n = await activarPorLector(
      tester,
      (onTap) => ChipCategoria(
        etiqueta: 'Gasfitería',
        seleccionado: false,
        tono: AyniPaleta.servicios,
        onTap: onTap,
      ),
      'Gasfitería',
    );
    expect(n, 1);
  });

  testWidgets('TarjetaOpcion deshabilitada no ofrece acción', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: TarjetaOpcion(
            titulo: 'Aún no disponible',
            icono: Icons.block,
            tono: AyniPaleta.buscar,
            onTap: null,
          ),
        ),
      ),
    );
    final datos = tester
        .getSemantics(find.bySemanticsLabel(RegExp('Aún no disponible')))
        .getSemanticsData();
    expect(datos.hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('Encabezado v4: Volver y Escuchar se activan con el lector', (
    tester,
  ) async {
    var vueltas = 0;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: AyniEncabezado.interior(
              lectura: 'Ficha',
              alVolver: () => vueltas++,
            ),
          ),
        ),
      ),
    );
    for (final etiqueta in ['Volver', 'Escuchar esta pantalla']) {
      final datos = tester
          .getSemantics(find.bySemanticsLabel(etiqueta))
          .getSemanticsData();
      expect(
        datos.hasAction(SemanticsAction.tap),
        isTrue,
        reason: '«$etiqueta» debe exponer la acción tap al lector',
      );
    }
    tester.semantics.tap(find.semantics.byLabel('Volver'));
    await tester.pump();
    expect(vueltas, 1);
    handle.dispose();
  });
}
