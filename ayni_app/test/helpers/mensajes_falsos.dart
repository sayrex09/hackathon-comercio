import 'package:ayni_app/features/mensajes/data/camara_qr.dart';
import 'package:ayni_app/features/mensajes/data/canal_mensajes.dart';
import 'package:ayni_app/features/mensajes/data/relevo_sobres.dart';
import 'package:flutter/widgets.dart';

/// Buzón de Supabase en memoria (lo que harían dejar/recoger/borrar_sobres).
class RelevoFalso implements RelevoSobres {
  final buzon = <String, ({String para, String sobre, DateTime expira})>{};
  bool arriba = true;
  int llamadas = 0;

  void _red() {
    llamadas++;
    if (!arriba) throw StateError('sin red');
  }

  @override
  Future<int> dejar(
    List<({String id, String para, String sobre, DateTime expira})> sobres,
  ) async {
    _red();
    var nuevos = 0;
    for (final s in sobres) {
      if (buzon.containsKey(s.id)) continue;
      buzon[s.id] = (para: s.para, sobre: s.sobre, expira: s.expira);
      nuevos++;
    }
    return nuevos;
  }

  @override
  Future<List<SobreRemoto>> recoger(List<String> etiquetas) async {
    _red();
    return [
      for (final e in buzon.entries)
        if (etiquetas.contains(e.value.para)) (id: e.key, sobre: e.value.sobre),
    ];
  }

  @override
  Future<void> borrar(List<String> ids, List<String> etiquetas) async {
    _red();
    buzon.removeWhere(
      (id, s) => ids.contains(id) && etiquetas.contains(s.para),
    );
  }
}

class NativoFalso implements NativoMensajes {
  int? nivelBateria = 80;

  /// Ruta de foto → texto del QR que «se ve» en ella.
  final qrs = <String, String>{};

  @override
  Future<int?> bateria() async => nivelBateria;

  @override
  Future<String?> leerQr(String ruta) async => qrs[ruta];
}

/// Cámara trasera falsa: cada foto es la siguiente ruta de [fotos].
class CamaraQrFalsa implements CamaraQr {
  AperturaQr apertura = AperturaQr.lista;
  final fotos = <String>[];
  final descartadas = <String>[];
  var n = 0;

  @override
  Future<AperturaQr> abrir() async => apertura;

  @override
  Widget vista() => const SizedBox.expand();

  @override
  Future<String> tomarFoto() async =>
      fotos.isEmpty ? 'vacia-${n++}.jpg' : fotos.removeAt(0);

  @override
  Future<void> descartar(String ruta) async => descartadas.add(ruta);

  @override
  Future<void> cerrar() async {}

  @override
  Future<void> abrirAjustes() async {}
}
