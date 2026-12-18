import 'package:flutter/services.dart';

/// Lo nativo que necesita «Mensajes sin internet» (`MensajesCanal.kt`):
/// nivel de batería y lectura de códigos QR con ML Kit, sin red.
abstract interface class NativoMensajes {
  /// 0–100, o `null` si no se pudo saber.
  Future<int?> bateria();

  /// Texto del primer código QR en la foto, o `null`.
  Future<String?> leerQr(String ruta);
}

class NativoMensajesAndroid implements NativoMensajes {
  const NativoMensajesAndroid();

  static const _canal = MethodChannel('pe.ayni.app/mensajes');

  @override
  Future<int?> bateria() async {
    try {
      final n = await _canal.invokeMethod<int>('bateria');
      return n == null || n < 0 ? null : n;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<String?> leerQr(String ruta) async {
    try {
      return await _canal.invokeMethod<String>('leerQr', {'ruta': ruta});
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
