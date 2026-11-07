import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sync/modo.dart' show Ubicacion;
import '../../community/application/comunidad_providers.dart';
import '../../community/domain/catalogo.dart';

/// Segundos para arrepentirse antes de que el SOS se guarde y se envíe.
const segundosParaCancelar = 5;

/// Segundos que hay que mantener presionado el botón SOS.
const segundosPulsacionSos = 3;

enum FaseSos { esperando, guardando, guardado, error }

class SosEnCurso {
  const SosEnCurso({
    required this.categoria,
    required this.fase,
    this.segundos = segundosParaCancelar,
    this.mensaje,
  });

  final String categoria;
  final FaseSos fase;

  /// Segundos restantes para cancelar (solo en [FaseSos.esperando]).
  final int segundos;
  final String? mensaje;

  SosEnCurso con({FaseSos? fase, int? segundos, String? mensaje}) => SosEnCurso(
    categoria: categoria,
    fase: fase ?? this.fase,
    segundos: segundos ?? this.segundos,
    mensaje: mensaje ?? this.mensaje,
  );
}

/// Cuenta atrás de cancelación del SOS. Vive a nivel de app (no de la
/// pantalla) para que cambiar de pestaña no pierda ni duplique el pedido.
class SosEnCursoController extends Notifier<SosEnCurso?> {
  Timer? _timer;

  @override
  SosEnCurso? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  /// Empieza la cuenta atrás. Si ya había una, la reemplaza (no se envían
  /// dos SOS por tocar dos categorías).
  void programar(String categoria) {
    _timer?.cancel();
    state = SosEnCurso(categoria: categoria, fase: FaseSos.esperando);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final s = state;
      if (s == null || s.fase != FaseSos.esperando) {
        _timer?.cancel();
        return;
      }
      if (s.segundos <= 1) {
        unawaited(enviarYa());
      } else {
        state = s.con(segundos: s.segundos - 1);
      }
    });
  }

  /// Cancela sin guardar nada.
  void cancelar() {
    if (state?.fase != FaseSos.esperando) return;
    _timer?.cancel();
    state = null;
  }

  Future<void> enviarYa() async {
    final s = state;
    if (s == null || s.fase != FaseSos.esperando) return;
    _timer?.cancel();
    state = s.con(fase: FaseSos.guardando);
    try {
      await ref.read(accionesProvider).sos(categoria: s.categoria);
      if (!ref.mounted) return;
      state = s.con(fase: FaseSos.guardado);
    } on AccionError catch (e) {
      if (!ref.mounted) return;
      state = s.con(fase: FaseSos.error, mensaje: e.mensaje);
    }
  }

  void cerrar() {
    if (state?.fase == FaseSos.esperando || state?.fase == FaseSos.guardando) {
      return;
    }
    state = null;
  }
}

final sosEnCursoProvider = NotifierProvider<SosEnCursoController, SosEnCurso?>(
  SosEnCursoController.new,
);

// ---- SMS de respaldo -----------------------------------------------------

/// Texto del SMS de respaldo. La ubicación es la PROPIA (la persona la ve
/// en la app de mensajes antes de enviar) y se redondea a ~100 m.
String textoSmsSos({
  String? categoria,
  Ubicacion? ubicacion,
  bool esGps = false,
}) {
  final que = categoria == null
      ? 'Necesito ayuda.'
      : 'Necesito ayuda: ${etiquetaCategoria(categoria)}.';
  final donde = (ubicacion == null || !esGps)
      ? 'No tengo mi ubicación GPS.'
      : 'Estoy cerca de: https://maps.google.com/?q='
            '${ubicacion.lat.toStringAsFixed(3)},'
            '${ubicacion.lng.toStringAsFixed(3)}';
  return 'AYNI SOS. $que $donde Si no respondo, llama al 105 (Policía), '
      '116 (Bomberos) o 106 (SAMU).';
}

/// `sms:` con destinatarios y texto prellenado. Se arma a mano porque
/// `Uri(queryParameters:)` codifica los espacios como `+` y varias apps de
/// mensajes de Android los muestran literalmente.
Uri uriSms(List<String> telefonos, String cuerpo) {
  final vistos = <String>{};
  final destino = [
    for (final t in telefonos)
      if (t.replaceAll(RegExp(r'[^\d+]'), '') case final n
          when n.length >= 3 && vistos.add(n))
        n,
  ].take(5).join(',');
  return Uri.parse('sms:$destino?body=${Uri.encodeComponent(cuerpo)}');
}
