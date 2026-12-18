import 'dart:math' as math;

import 'package:ayni_app/app/theme.dart';
import 'package:ayni_app/app/tokens.dart';
import 'package:ayni_app/shared/widgets/ayni_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

double _contraste(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

Future<void> _montar(WidgetTester tester, Widget hijo) => tester.pumpWidget(
  ProviderScope(
    child: MaterialApp(
      theme: AyniTheme.normal,
      home: Scaffold(body: Center(child: hijo)),
    ),
  ),
);

void main() {
  group('contraste AA de los pares de tokens', () {
    const pares = {
      'texto / fondo': (AyniColor.texto, AyniColor.fondo),
      'texto / superficie': (AyniColor.texto, AyniColor.superficie),
      'texto / neutro-suave': (AyniColor.texto, AyniColor.neutroSuave),
      'texto / aviso-suave': (AyniColor.texto, AyniColor.avisoSuave),
      'texto / primario-suave': (AyniColor.texto, AyniColor.primarioSuave),
      'texto / emergencia-suave': (AyniColor.texto, AyniColor.emergenciaSuave),
      'texto-sec / fondo': (AyniColor.textoSec, AyniColor.fondo),
      'texto-sec / superficie': (AyniColor.textoSec, AyniColor.superficie),
      'texto-sec / neutro-suave': (AyniColor.textoSec, AyniColor.neutroSuave),
      'primario / superficie': (AyniColor.primario, AyniColor.superficie),
      'primario / primario-suave': (
        AyniColor.primario,
        AyniColor.primarioSuave,
      ),
      'sobre-color / primario': (AyniColor.sobreColor, AyniColor.primario),
      'sobre-color / emergencia': (AyniColor.sobreColor, AyniColor.emergencia),
      'emergencia / superficie': (AyniColor.emergencia, AyniColor.superficie),
      'emergencia / emergencia-suave': (
        AyniColor.emergencia,
        AyniColor.emergenciaSuave,
      ),
      'aviso-texto / aviso-suave': (AyniColor.avisoTexto, AyniColor.avisoSuave),
    };

    pares.forEach((nombre, par) {
      test(nombre, () {
        expect(_contraste(par.$1, par.$2), greaterThanOrEqualTo(4.5));
      });
    });
  });

  test('todos los archivos de íconos están declarados una sola vez', () {
    final rutas = Icono.values.map((i) => i.ruta).toSet();
    expect(rutas, hasLength(37));
  });

  group('medidas de Figma', () {
    for (final estilo in EstiloBoton.values) {
      testWidgets('Botón ${estilo.name} mide 56 de alto', (tester) async {
        await _montar(
          tester,
          AyniBoton('Aceptar', alPresionar: () {}, estilo: estilo),
        );
        expect(tester.getSize(find.byType(AyniBoton)).height, 56);
      });
    }

    testWidgets('Segmento mide 56 de alto y anuncia si está activo', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _montar(tester, AyniSegmento('Agua', activo: true, alTocar: () {}));
      expect(tester.getSize(find.byType(AyniSegmento)).height, 56);
      expect(
        tester.getSemantics(find.byType(AyniSegmento)),
        matchesSemantics(
          label: 'Agua',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
        ),
      );
      handle.dispose();
    });

    for (final tono in TonoFila.values) {
      testWidgets('Fila ${tono.name} mide al menos 80 de alto', (tester) async {
        await _montar(
          tester,
          AyniFila(
            icono: Icono.home,
            titulo: 'Título',
            detalle: 'Detalle',
            tono: tono,
            alTocar: () {},
          ),
        );
        expect(
          tester.getSize(find.byType(AyniFila)).height,
          greaterThanOrEqualTo(80),
        );
      });
    }

    for (final tono in TonoAviso.values) {
      testWidgets('Aviso ${tono.name} se dibuja con su texto', (tester) async {
        await _montar(tester, AyniAviso('Mensaje', tono: tono));
        expect(find.text('Mensaje'), findsOneWidget);
      });
    }

    for (final tono in TonoEtiqueta.values) {
      testWidgets('Etiqueta ${tono.name} se dibuja con su texto', (
        tester,
      ) async {
        await _montar(tester, AyniEtiqueta('Urgente', tono: tono));
        expect(find.text('Urgente'), findsOneWidget);
      });
    }

    for (final tono in TonoBanda.values) {
      testWidgets('Banda ${tono.name} se dibuja con su texto', (tester) async {
        await _montar(tester, AyniBanda('Sin conexión', tono: tono));
        expect(find.text('Sin conexión'), findsOneWidget);
      });
    }

    testWidgets('Progreso indica el paso y pinta una barra por paso', (
      tester,
    ) async {
      await _montar(tester, const AyniProgreso(paso: 2));
      expect(find.text('Paso 2 de 3'), findsOneWidget);
      final barras = tester
          .widgetList<Container>(
            find.descendant(
              of: find.byType(AyniProgreso),
              matching: find.byType(Container),
            ),
          )
          .map((c) => (c.decoration! as BoxDecoration).color)
          .toList();
      expect(barras, [
        AyniColor.primario,
        AyniColor.primario,
        AyniColor.separador,
      ]);
    });

    testWidgets(
      'Encabezado interior muestra Volver y Escuchar con 56 de alto',
      (tester) async {
        await _montar(
          tester,
          AyniEncabezado.interior(lectura: 'Texto', alVolver: () {}),
        );
        expect(
          tester.getSize(find.byKey(const Key('encabezado-volver'))).height,
          56,
        );
        expect(
          tester.getSize(find.byKey(const Key('encabezado-escuchar'))).height,
          56,
        );
      },
    );
  });

  test('las iniciales salen de las dos primeras palabras', () {
    expect(inicialesDe('Rosa Quispe Mamani'), 'RQ');
    expect(inicialesDe('  ana  '), 'A');
  });
}
