import 'package:flutter/painting.dart';

/// Tokens del Rediseño v4 (Figma `ayni2`, colección «Ayni v4», modo Claro).
///
/// Reglas del sistema: verde para la acción principal, rojo solo para
/// emergencia, ámbar para avisos. Sin sombras ni bordes gruesos.
abstract final class AyniColor {
  static const fondo = Color(0xFFFAF7F2);
  static const superficie = Color(0xFFFFFFFF);
  static const texto = Color(0xFF1A2421);
  static const textoSec = Color(0xFF56625D);
  static const separador = Color(0xFFE8E3DA);
  static const primario = Color(0xFF0D6B5E);
  static const primarioSuave = Color(0xFFE3F0ED);
  static const emergencia = Color(0xFFC62F1B);
  static const emergenciaSuave = Color(0xFFFDE8E4);
  static const avisoSuave = Color(0xFFFFF1CF);
  static const avisoTexto = Color(0xFF6B4B00);
  static const neutroSuave = Color(0xFFF1ECE3);
  static const sobreColor = Color(0xFFFFFFFF);
}

abstract final class AyniEspacio {
  static const double e4 = 4;
  static const double e8 = 8;
  static const double e12 = 12;
  static const double e16 = 16;
  static const double e20 = 20;
  static const double e24 = 24;
}

abstract final class AyniRadio {
  static const double r8 = 8;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r40 = 40;
  static const double completo = 999;
}

/// Estilos de texto `v4/…`. No fijan color: lo pone el tema o quien los usa.
abstract final class AyniTexto {
  static const fuente = 'Figtree';

  static const protagonista = TextStyle(
    fontFamily: fuente,
    fontWeight: FontWeight.w800,
    fontSize: 56,
    height: 60 / 56,
  );
  static const titulo = TextStyle(
    fontFamily: fuente,
    fontWeight: FontWeight.w800,
    fontSize: 32,
    height: 38 / 32,
  );
  static const seccion = TextStyle(
    fontFamily: fuente,
    fontWeight: FontWeight.w700,
    fontSize: 22,
    height: 28 / 22,
  );
  static const cuerpo = TextStyle(
    fontFamily: fuente,
    fontWeight: FontWeight.w400,
    fontSize: 18,
    height: 26 / 18,
  );
  static const cuerpoFuerte = TextStyle(
    fontFamily: fuente,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    height: 26 / 18,
  );
  static const secundario = TextStyle(
    fontFamily: fuente,
    fontWeight: FontWeight.w400,
    fontSize: 16,
    height: 22 / 16,
  );
  static const secundarioFuerte = TextStyle(
    fontFamily: fuente,
    fontWeight: FontWeight.w600,
    fontSize: 16,
    height: 22 / 16,
  );
}
