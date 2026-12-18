import 'package:flutter/services.dart';

import '../domain/analisis_rostro.dart';

/// El motor no pudo cargar el modelo o el detector (falta memoria, el
/// archivo no está, o no es Android).
class MotorRostroNoDisponible implements Exception {
  const MotorRostroNoDisponible([this.detalle]);
  final String? detalle;
  @override
  String toString() => 'MotorRostroNoDisponible($detalle)';
}

/// Detecta la cara y calcula su vector. Todo ocurre en el teléfono.
abstract interface class MotorRostro {
  /// Carga el modelo y el detector (la primera vez tarda un poco).
  Future<void> preparar();

  /// Analiza la foto de [ruta]. No la borra: eso le toca a la cámara.
  Future<AnalisisRostro> analizar(String ruta);
}

/// Motor real: `RostroCanal.kt` (ML Kit + LiteRT).
class MotorRostroAndroid implements MotorRostro {
  const MotorRostroAndroid();

  static const _canal = MethodChannel('pe.ayni.app/rostro');

  @override
  Future<void> preparar() async {
    try {
      await _canal.invokeMethod<void>('preparar');
    } on PlatformException catch (e) {
      throw MotorRostroNoDisponible(e.message);
    } on MissingPluginException {
      throw const MotorRostroNoDisponible('Sin motor en esta plataforma');
    }
  }

  @override
  Future<AnalisisRostro> analizar(String ruta) async {
    try {
      final m = await _canal.invokeMapMethod<Object?, Object?>('analizar', {
        'ruta': ruta,
      });
      return AnalisisRostro.deMapa(m ?? const {});
    } on MissingPluginException {
      throw const MotorRostroNoDisponible('Sin motor en esta plataforma');
    }
  }
}
