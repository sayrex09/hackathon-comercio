import 'package:flutter/material.dart';

/// Colores de estado heredados de la PWA (`manifest.ts` y app-shell).
/// Se siguen usando para «ok / emergencia» en tarjetas de estado.
abstract final class AyniColors {
  /// emerald-700: con texto blanco da 5,5:1 (WCAG AA). El emerald-600 de la
  /// PWA daba 3,8:1 y no llegaba al 4,5:1 exigido para texto normal.
  static const verde = Color(0xFF047857);
  static const rojo = Color(0xFFDC2626); // red-600 (4,8:1 con blanco)
  static const rojoOscuro = Color(0xFFB91C1C); // red-700, banda de emergencia
}

/// Una función de la app con su color principal y su fondo suave.
///
/// [texto] es el tono para TEXTO pequeño o para el fondo de un texto
/// pequeño. Coincide con [principal] salvo en Servicios: el verde #16A34A
/// con blanco da 3,3:1 y solo cumple AA en texto grande (≥ 18,66 px en
/// negrita); para texto normal se usa #15803D (5,0:1).
class TonoFuncion {
  const TonoFuncion(this.principal, this.suave, {Color? texto})
    : texto = texto ?? principal;

  final Color principal;
  final Color suave;
  final Color texto;
}

/// Tokens de diseño «Friendly Minimalist». Contraste con blanco (WCAG 2.2):
/// marca 5,5:1 · favores 5,7:1 · emergencia 4,8:1 · buscar 5,2:1 ·
/// servicios 3,3:1 (solo texto grande) / 5,0:1 en su tono de texto.
/// El rojo es SOLO para emergencias y errores.
abstract final class AyniPaleta {
  static const marca = TonoFuncion(Color(0xFF0F766E), Color(0xFFF0FDFA));
  static const servicios = TonoFuncion(
    Color(0xFF16A34A),
    Color(0xFFDCFCE7),
    texto: Color(0xFF15803D),
  );
  static const favores = TonoFuncion(Color(0xFF7C3AED), Color(0xFFF3E8FF));
  static const emergencia = TonoFuncion(Color(0xFFDC2626), Color(0xFFFEE2E2));
  static const buscar = TonoFuncion(Color(0xFF2563EB), Color(0xFFDBEAFE));

  static const texto = Color(0xFF172B3A);

  /// slate-600: 7,6:1 sobre blanco. Texto secundario.
  static const textoSuave = Color(0xFF475569);
  static const fondo = Color(0xFFF8FAFC);
  static const superficie = Colors.white;

  /// slate-200: bordes discretos de tarjetas y campos.
  static const borde = Color(0xFFE2E8F0);

  /// Pendiente / sin confirmar (amber-700, 5,0:1 sobre blanco).
  static const pendiente = Color(0xFFB45309);
}

/// Radios, márgenes y sombra (múltiplos de 4).
abstract final class AyniMedidas {
  static const radioTarjeta = 20.0;
  static const radioControl = 16.0;
  static const radioChip = 14.0;
  static const margen = 16.0;
  static const separacion = 12.0;

  /// Sombra muy suave: solo separa la tarjeta del fondo.
  static const sombra = [
    BoxShadow(color: Color(0x14172B3A), blurRadius: 12, offset: Offset(0, 4)),
  ];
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
  static final normal = _build(AyniPaleta.marca.principal);
  static final emergencia = _build(AyniColors.rojo);

  static ThemeData _build(Color seed) {
    final esquema = ColorScheme.fromSeed(
      seedColor: seed,
      primary: seed,
      surface: AyniPaleta.superficie,
      onSurface: AyniPaleta.texto,
      onSurfaceVariant: AyniPaleta.textoSuave,
      outlineVariant: AyniPaleta.borde,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: AyniPaleta.fondo,
      // Áreas táctiles de 48 aunque el dibujo del control sea menor.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
    final t = base.textTheme.apply(
      bodyColor: AyniPaleta.texto,
      displayColor: AyniPaleta.texto,
    );
    TextStyle? tam(TextStyle? s, double size, [FontWeight? peso]) =>
        s?.copyWith(fontSize: size, fontWeight: peso);
    const minimo = Size(AyniA11y.toqueMinimo, AyniA11y.toqueMinimo);
    const texto = TextStyle(
      fontSize: AyniA11y.letraBase,
      fontWeight: FontWeight.w600,
    );
    final redondo = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AyniMedidas.radioControl),
    );
    final borde = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AyniMedidas.radioControl),
      borderSide: const BorderSide(color: AyniPaleta.borde),
    );
    return base.copyWith(
      textTheme: t.copyWith(
        headlineSmall: tam(t.headlineSmall, 26, FontWeight.w800),
        bodyLarge: tam(t.bodyLarge, AyniA11y.letraBase),
        bodyMedium: tam(t.bodyMedium, AyniA11y.letraBase),
        bodySmall: tam(
          t.bodySmall,
          AyniA11y.letraMinima,
        )?.copyWith(color: AyniPaleta.textoSuave),
        titleLarge: tam(t.titleLarge, 24, FontWeight.w800),
        titleMedium: tam(t.titleMedium, 20, FontWeight.w700),
        titleSmall: tam(t.titleSmall, AyniA11y.letraBase, FontWeight.w700),
        labelLarge: tam(t.labelLarge, AyniA11y.letraBase, FontWeight.w600),
        labelMedium: tam(t.labelMedium, AyniA11y.letraMinima),
        labelSmall: tam(t.labelSmall, AyniA11y.letraMinima),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AyniPaleta.fondo,
        foregroundColor: AyniPaleta.texto,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AyniPaleta.texto,
        ),
      ),
      cardTheme: CardThemeData(
        color: AyniPaleta.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
          side: const BorderSide(color: AyniPaleta.borde),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        labelStyle: const TextStyle(
          fontSize: AyniA11y.letraMinima,
          color: AyniPaleta.texto,
        ),
        side: const BorderSide(color: AyniPaleta.borde),
        backgroundColor: AyniPaleta.superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AyniMedidas.radioChip),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AyniPaleta.superficie,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: borde,
        enabledBorder: borde,
        focusedBorder: borde.copyWith(
          borderSide: BorderSide(color: seed, width: 2),
        ),
        hintStyle: const TextStyle(color: AyniPaleta.textoSuave),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minimo,
          textStyle: texto,
          shape: redondo,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minimo,
          textStyle: texto,
          shape: redondo,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minimo,
          textStyle: texto,
          shape: redondo,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: minimo,
          textStyle: texto,
          shape: redondo,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minimo),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        extendedTextStyle: texto,
        shape: redondo,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          minimumSize: minimo,
          textStyle: const TextStyle(fontSize: AyniA11y.letraMinima),
        ),
      ),
      listTileTheme: const ListTileThemeData(minTileHeight: 56),
      dividerTheme: const DividerThemeData(color: AyniPaleta.borde),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AyniPaleta.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 76,
        indicatorColor: AyniPaleta.marca.suave,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AyniMedidas.radioControl),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 26,
            color: s.contains(WidgetState.selected)
                ? AyniPaleta.marca.principal
                : AyniPaleta.textoSuave,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => tam(t.labelMedium, AyniA11y.letraMinima)?.copyWith(
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: s.contains(WidgetState.selected)
                ? AyniPaleta.marca.principal
                : AyniPaleta.textoSuave,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: const TextStyle(fontSize: AyniA11y.letraMinima),
        shape: redondo,
      ),
    );
  }
}
