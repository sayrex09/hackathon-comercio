import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Lectura en voz alta (botón «Oír»). Interfaz para poder usar un doble en
/// pruebas: el motor TTS real solo existe en el dispositivo.
abstract interface class Lector {
  Future<void> leer(String texto);
  Future<void> detener();
}

/// Motor de voz del sistema (Android TextToSpeech). Español, más lento que
/// lo normal: pensado para adultos mayores.
class LectorTts implements Lector {
  LectorTts([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configurado = false;

  Future<void> _configurar() async {
    if (_configurado) return;
    _configurado = true;
    for (final idioma in const ['es-PE', 'es-US', 'es-ES', 'es']) {
      final ok = await _tts.isLanguageAvailable(idioma);
      if (ok == true) {
        await _tts.setLanguage(idioma);
        break;
      }
    }
    await _tts.setSpeechRate(0.42);
    await _tts.setVolume(1);
  }

  @override
  Future<void> leer(String texto) async {
    await _configurar();
    await _tts.stop();
    await _tts.speak(texto);
  }

  @override
  Future<void> detener() => _tts.stop();
}

final lectorProvider = Provider<Lector>((ref) {
  final l = LectorTts();
  ref.onDispose(l.detener);
  return l;
});

/// Abre un enlace externo (tel:, sms:, https:). Nunca llama ni envía nada
/// por sí mismo: el marcador y la app de mensajes muestran el contenido y
/// la persona decide.
typedef AbrirEnlace = Future<bool> Function(Uri uri);

typedef CompartirTexto = Future<void> Function(String texto);

final compartirTextoProvider = Provider<CompartirTexto>(
  (ref) =>
      (texto) => SharePlus.instance.share(ShareParams(text: texto)),
);

final abrirEnlaceProvider = Provider<AbrirEnlace>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
