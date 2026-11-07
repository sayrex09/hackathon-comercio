import 'package:flutter/material.dart';

/// Colores tomados de la PWA (`manifest.ts` theme_color y app-shell).
abstract final class AyniColors {
  /// emerald-700: con texto blanco da 5,5:1 (WCAG AA). El emerald-600 de la
  /// PWA daba 3,8:1 y no llegaba al 4,5:1 exigido para texto normal.
  static const verde = Color(0xFF047857);
  static const rojo = Color(0xFFDC2626); // red-600 (4,8:1 con blanco)
  static const rojoOscuro = Color(0xFFB91C1C); // red-700, banda de emergencia
}

/// Tamaños mínimos de accesibilidad (RNF-02, pensado en adultos mayores).
abstract final class AyniA11y {
  /// Letra base del cuerpo de texto.
  static const letraBase = 18.0;

  /// Letra secundaria (pies de tarjeta, ayudas). Nunca menos de esto.
  static const letraMinima = 16.0;

  /// Lado mínimo de cualquier control táctil (puntos lógicos).
  static const toqueMinimo = 48.0;
}

/// Dos temas independientes del estado de red: la pérdida de conexión
/// nunca activa el rojo (ver docs/ayni-2.0/01-auditoria-y-matriz.md §7).
abstract final class AyniTheme {
  static final normal = _build(AyniColors.verde);
  static final emergencia = _build(AyniColors.rojo);

  static ThemeData _build(Color seed) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seed, primary: seed),
      // Áreas táctiles de 48 aunque el dibujo del control sea menor.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
    final t = base.textTheme;
    TextStyle? tam(TextStyle? s, double size) => s?.copyWith(fontSize: size);
    const minimo = Size(AyniA11y.toqueMinimo, AyniA11y.toqueMinimo);
    const texto = TextStyle(fontSize: AyniA11y.letraBase);
    return base.copyWith(
      textTheme: t.copyWith(
        bodyLarge: tam(t.bodyLarge, AyniA11y.letraBase),
        bodyMedium: tam(t.bodyMedium, AyniA11y.letraBase),
        bodySmall: tam(t.bodySmall, AyniA11y.letraMinima),
        titleLarge: tam(t.titleLarge, 24),
        titleMedium: tam(t.titleMedium, 20),
        titleSmall: tam(t.titleSmall, AyniA11y.letraBase),
        labelLarge: tam(t.labelLarge, AyniA11y.letraBase),
        labelMedium: tam(t.labelMedium, AyniA11y.letraMinima),
        labelSmall: tam(t.labelSmall, AyniA11y.letraMinima),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: minimo, textStyle: texto),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: minimo, textStyle: texto),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: minimo, textStyle: texto),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(minimumSize: minimo, textStyle: texto),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minimo),
      ),
      listTileTheme: const ListTileThemeData(minTileHeight: 56),
      navigationBarTheme: NavigationBarThemeData(
        labelTextStyle: WidgetStatePropertyAll(
          tam(t.labelMedium, AyniA11y.letraMinima),
        ),
      ),
    );
  }
}
