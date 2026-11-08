import 'package:flutter/material.dart';

import 'tokens.dart';

/// Alias de los colores anteriores, mientras se migran las pantallas al
/// Rediseño v4. Código nuevo: usar [AyniColor].
abstract final class AyniColors {
  static const verde = AyniColor.primario;
  static const rojo = AyniColor.emergencia;
  static const rojoOscuro = AyniColor.emergencia;
}

/// Color principal y fondo suave de una función de la app.
class TonoFuncion {
  const TonoFuncion(this.principal, this.suave, {Color? texto})
    : texto = texto ?? principal;

  final Color principal;
  final Color suave;
  final Color texto;
}

/// Alias de la paleta anterior, mientras sus pantallas se migran al Rediseño
/// v4: verde para la acción, rojo solo para emergencia y sin sombras. Código
/// nuevo: usar [AyniColor].
abstract final class AyniPaleta {
  static const _verde = TonoFuncion(
    AyniColor.primario,
    AyniColor.primarioSuave,
  );
  static const marca = _verde;
  static const servicios = _verde;
  static const favores = _verde;
  static const buscar = _verde;
  static const emergencia = TonoFuncion(
    AyniColor.emergencia,
    AyniColor.emergenciaSuave,
  );
  static const texto = AyniColor.texto;
  static const textoSuave = AyniColor.textoSec;
  static const fondo = AyniColor.fondo;
  static const superficie = AyniColor.superficie;
  static const borde = AyniColor.separador;
  static const pendiente = AyniColor.avisoTexto;
}

/// Alias de las medidas anteriores. Código nuevo: usar los tokens v4.
abstract final class AyniMedidas {
  static const radioTarjeta = AyniRadio.r20;
  static const radioControl = AyniRadio.r16;
  static const radioChip = AyniRadio.r16;
  static const margen = AyniEspacio.e16;
  static const separacion = AyniEspacio.e12;
  static const sombra = <BoxShadow>[];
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

/// Tema único del Rediseño v4. La emergencia ya no tiñe toda la app: el rojo
/// aparece solo en los elementos que la comunican.
abstract final class AyniTheme {
  static final normal = _build();

  static ThemeData _build() {
    final esquema = ColorScheme.fromSeed(seedColor: AyniColor.primario)
        .copyWith(
          primary: AyniColor.primario,
          onPrimary: AyniColor.sobreColor,
          primaryContainer: AyniColor.primarioSuave,
          onPrimaryContainer: AyniColor.primario,
          secondary: AyniColor.primario,
          onSecondary: AyniColor.sobreColor,
          secondaryContainer: AyniColor.primarioSuave,
          onSecondaryContainer: AyniColor.primario,
          surface: AyniColor.superficie,
          onSurface: AyniColor.texto,
          onSurfaceVariant: AyniColor.textoSec,
          surfaceTint: Colors.transparent,
          outline: AyniColor.separador,
          outlineVariant: AyniColor.separador,
          error: AyniColor.emergencia,
          onError: AyniColor.sobreColor,
          errorContainer: AyniColor.emergenciaSuave,
          onErrorContainer: AyniColor.emergencia,
        );

    final textos = const TextTheme(
      displayLarge: AyniTexto.protagonista,
      headlineLarge: AyniTexto.titulo,
      headlineMedium: AyniTexto.titulo,
      headlineSmall: AyniTexto.titulo,
      titleLarge: AyniTexto.seccion,
      titleMedium: AyniTexto.cuerpoFuerte,
      titleSmall: AyniTexto.cuerpoFuerte,
      bodyLarge: AyniTexto.cuerpo,
      bodyMedium: AyniTexto.cuerpo,
      bodySmall: AyniTexto.secundario,
      labelLarge: AyniTexto.cuerpoFuerte,
      labelMedium: AyniTexto.secundarioFuerte,
      labelSmall: AyniTexto.secundario,
    ).apply(bodyColor: AyniColor.texto, displayColor: AyniColor.texto);

    const altoBoton = Size(AyniA11y.toqueMinimo, 56);
    const relleno = EdgeInsets.symmetric(horizontal: AyniEspacio.e24);
    final forma = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AyniRadio.r16),
    );
    OutlineInputBorder borde(Color color, {double ancho = 1}) =>
        OutlineInputBorder(
          gapPadding: 0,
          borderRadius: BorderRadius.circular(AyniRadio.r16),
          borderSide: BorderSide(color: color, width: ancho),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      fontFamily: AyniTexto.fuente,
      textTheme: textos,
      scaffoldBackgroundColor: AyniColor.fondo,
      canvasColor: AyniColor.fondo,
      // Áreas táctiles de 48 aunque el dibujo del control sea menor.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: AyniColor.fondo,
        foregroundColor: AyniColor.texto,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AyniTexto.seccion.copyWith(color: AyniColor.texto),
      ),
      cardTheme: CardThemeData(
        color: AyniColor.superficie,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AyniRadio.r20),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AyniColor.separador,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          disabledBackgroundColor: AyniColor.neutroSuave,
          disabledForegroundColor: AyniColor.textoSec,
          minimumSize: altoBoton,
          padding: relleno,
          shape: forma,
          textStyle: AyniTexto.cuerpoFuerte,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: altoBoton,
          padding: relleno,
          shape: forma,
          foregroundColor: AyniColor.texto,
          backgroundColor: AyniColor.superficie,
          side: const BorderSide(color: AyniColor.separador),
          textStyle: AyniTexto.cuerpoFuerte,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AyniA11y.toqueMinimo, AyniA11y.toqueMinimo),
          foregroundColor: AyniColor.primario,
          textStyle: AyniTexto.cuerpoFuerte,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: altoBoton,
          padding: relleno,
          shape: forma,
          elevation: 0,
          textStyle: AyniTexto.cuerpoFuerte,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(AyniA11y.toqueMinimo, AyniA11y.toqueMinimo),
        ),
      ),
      listTileTheme: const ListTileThemeData(minTileHeight: 56),
      chipTheme: ChipThemeData(
        backgroundColor: AyniColor.superficie,
        selectedColor: AyniColor.primarioSuave,
        side: const BorderSide(color: AyniColor.separador),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AyniRadio.r16),
        ),
        labelStyle: AyniTexto.secundario.copyWith(color: AyniColor.texto),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AyniColor.superficie,
        // 17 + 26 de línea + 17: la caja mide 60, como en Figma.
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AyniEspacio.e16,
          vertical: 17,
        ),
        border: borde(AyniColor.separador),
        enabledBorder: borde(AyniColor.separador),
        focusedBorder: borde(AyniColor.primario, ancho: 2),
        errorBorder: borde(AyniColor.emergencia, ancho: 2),
        focusedErrorBorder: borde(AyniColor.emergencia, ancho: 2),
        hintStyle: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
        helperStyle: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        helperMaxLines: 3,
        errorStyle: AyniTexto.secundario.copyWith(color: AyniColor.emergencia),
        errorMaxLines: 3,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 83,
        elevation: 0,
        backgroundColor: AyniColor.superficie,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AyniColor.primarioSuave,
        indicatorShape: const StadiumBorder(),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (e) => e.contains(WidgetState.selected)
              ? AyniTexto.secundarioFuerte.copyWith(color: AyniColor.primario)
              : AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (e) => IconThemeData(
            size: 24,
            color: e.contains(WidgetState.selected)
                ? AyniColor.primario
                : AyniColor.textoSec,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AyniColor.superficie,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: AyniColor.texto.withValues(alpha: 0.5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AyniRadio.r20),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AyniColor.superficie,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AyniRadio.r20),
        ),
      ),
    );
  }
}
