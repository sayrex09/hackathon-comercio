import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/ayni_database.dart';
import '../../../core/sync/modo.dart' show Ubicacion;
import '../../community/application/comunidad_providers.dart';
import '../../community/domain/catalogo.dart';
import '../domain/sos_compacto.dart';

/// Segundos para arrepentirse antes de que el SOS se guarde y se envíe.
const segundosParaCancelar = 5;

/// Segundos que hay que mantener presionado el botón SOS.
const segundosPulsacionSos = 3;

enum FaseSos { esperando, guardando, guardado, error }

class SosEnCurso {
  const SosEnCurso({
    required this.categoria,
    required this.fase,
    this.motivo,
    this.segundos = segundosParaCancelar,
    this.mensaje,
    this.id,
  });

  final String categoria;
  final FaseSos fase;

  /// Lo que eligió la persona, si dice más que la categoría.
  final String? motivo;

  /// Segundos restantes para cancelar (solo en [FaseSos.esperando]).
  final int segundos;
  final String? mensaje;

  /// Id local del SOS, una vez guardado.
  final String? id;

  SosEnCurso con({FaseSos? fase, int? segundos, String? mensaje, String? id}) =>
      SosEnCurso(
        categoria: categoria,
        fase: fase ?? this.fase,
        motivo: motivo,
        segundos: segundos ?? this.segundos,
        mensaje: mensaje ?? this.mensaje,
        id: id ?? this.id,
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
  void programar(String categoria, {String? motivo}) {
    _timer?.cancel();
    state = SosEnCurso(
      categoria: categoria,
      motivo: motivo,
      fase: FaseSos.esperando,
    );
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
      final id = await ref
          .read(accionesProvider)
          .sos(
            categoria: s.categoria,
            titulo: 'SOS: ${s.motivo ?? etiquetaCategoria(s.categoria)}',
            descripcion: s.motivo,
          );
      if (!ref.mounted) return;
      state = s.con(fase: FaseSos.guardado, id: id);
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
  String? motivo,
  Ubicacion? ubicacion,
  bool esGps = false,
}) {
  final detalle =
      motivo ?? (categoria == null ? null : etiquetaCategoria(categoria));
  final que = detalle == null ? 'Necesito ayuda.' : 'Necesito ayuda: $detalle.';
  final donde = (ubicacion == null || !esGps)
      ? 'No tengo mi ubicación GPS.'
      : 'Estoy cerca de: https://maps.google.com/?q='
            '${ubicacion.lat.toStringAsFixed(3)},'
            '${ubicacion.lng.toStringAsFixed(3)}';
  return 'AYNI SOS. $que $donde Si no respondo, llama al 105 (Policía), '
      '116 (Bomberos) o 106 (SAMU).';
}

/// Código `AYNI1` de un SOS guardado. La ubicación va redondeada a ~100 m,
/// igual que en el SMS: quien lo recibe no necesita la exacta.
String codigoDeSos(ReporteSosLocal s) => empaquetarSos(
  SosCompacto(
    id: s.id,
    tipo: 'emergencia_reporte',
    categoria: s.categoria,
    urgencia: s.urgencia,
    lat: double.parse(s.lat.toStringAsFixed(3)),
    lng: double.parse(s.lng.toStringAsFixed(3)),
    creadoEn: s.creadoEn.millisecondsSinceEpoch ~/ 1000,
    titulo: 'SOS: ${s.descripcion ?? etiquetaCategoria(s.categoria)}',
    descripcion: s.descripcion,
  ),
);

/// Mensaje legible seguido del código, para SMS, QR y compartir.
String mensajeDeSos(ReporteSosLocal s, {required bool esGps}) =>
    '${textoSmsSos(categoria: s.categoria, motivo: s.descripcion, ubicacion: Ubicacion(s.lat, s.lng), esGps: esGps)}'
    '\n${codigoDeSos(s)}';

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
