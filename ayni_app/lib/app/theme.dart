import 'package:flutter/material.dart';

/// Colores tomados de la PWA (`manifest.ts` theme_color y app-shell).
abstract final class AyniColors {
  static const verde = Color(0xFF059669); // emerald-600, modo normal
  static const rojo = Color(0xFFDC2626); // red-600, modo emergencia
  static const rojoOscuro = Color(0xFFB91C1C); // red-700, banda de emergencia
}

/// Dos temas independientes del estado de red: la pérdida de conexión
/// nunca activa el rojo (ver docs/ayni-2.0/01-auditoria-y-matriz.md §7).
abstract final class AyniTheme {
  static final normal = _build(AyniColors.verde);
  static final emergencia = _build(AyniColors.rojo);

  static ThemeData _build(Color seed) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: seed, primary: seed),
  );
}
