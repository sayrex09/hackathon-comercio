import 'package:ayni_app/app/theme.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_prueba.dart';

/// RNF-02: letra base 18 y controles de al menos 48 × 48 puntos lógicos.
void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  test('el tema fija letra base 18 y mínimo 16 en textos secundarios', () {
    for (final tema in [AyniTheme.normal]) {
      final t = tema.textTheme;
      expect(t.bodyLarge!.fontSize, 18);
      expect(t.bodyMedium!.fontSize, 18);
      expect(t.labelLarge!.fontSize, 18);
      for (final s in [t.bodySmall, t.labelMedium, t.labelSmall]) {
        expect(s!.fontSize, greaterThanOrEqualTo(16));
      }
      expect(tema.materialTapTargetSize, MaterialTapTargetSize.padded);
    }
  });

  for (final pestana in [
    'Inicio',
    'Mapa',
    'Publicar',
    'Perfil',
    'Servicios',
    'Favores',
    'SOS',
  ]) {
    testApp('$pestana: todos los botones miden al menos 48×48', (
      tester,
      app,
    ) async {
      final handle = tester.ensureSemantics();
      await irA(tester, pestana);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      // Textos visibles: ninguno por debajo de 16.
      for (final e in find.byType(RichText).evaluate()) {
        final rt = e.widget as RichText;
        final size = rt.text.style?.fontSize;
        if (size != null) {
          expect(
            size,
            greaterThanOrEqualTo(16),
            reason: 'texto «${rt.text.toPlainText()}» en $pestana',
          );
        }
      }
      handle.dispose();
    });
  }
}
