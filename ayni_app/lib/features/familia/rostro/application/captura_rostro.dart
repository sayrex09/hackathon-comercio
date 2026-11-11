import 'dart:typed_data';

import '../data/camara_rostro.dart';
import '../data/motor_rostro.dart';
import '../domain/analisis_rostro.dart';
import '../domain/vector_facial.dart';

/// Toma una foto, la analiza y la borra siempre, aunque falle el análisis:
/// de la foto solo quedan los números.
Future<AnalisisRostro> fotografiarYAnalizar(
  CamaraRostro camara,
  MotorRostro motor,
) async {
  final ruta = await camara.tomarFoto();
  try {
    return await motor.analizar(ruta);
  } finally {
    await camara.descartar(ruta);
  }
}

/// Junta las muestras de un registro: una sola cara, de frente, cerca y que
/// todas se parezcan entre sí (si no, entró otra persona a la cámara).
class RegistroMuestras {
  final List<Float32List> _muestras = [];

  List<Float32List> get muestras => List.unmodifiable(_muestras);
  int get cantidad => _muestras.length;
  bool get completo => _muestras.length >= muestrasPorRostro;

  /// `null` si la muestra se aceptó. Con [ProblemaRostro.otraPersona] se
  /// descartan también las anteriores: hay que empezar de nuevo.
  ProblemaRostro? agregar(AnalisisRostro a) {
    final p = problemaDe(a, unaSola: true);
    if (p != null) return p;
    final v = a.vector!;
    if (!muestraCoherente(v, _muestras)) {
      _muestras.clear();
      return ProblemaRostro.otraPersona;
    }
    _muestras.add(v);
    return null;
  }

  void reiniciar() => _muestras.clear();
}

/// Resultado de «¿Es de mi familia?».
sealed class ResultadoReconocer<T> {
  const ResultadoReconocer();
}

class FotoNoSirve<T> extends ResultadoReconocer<T> {
  const FotoNoSirve(this.problema);
  final ProblemaRostro problema;
}

class SeParece<T> extends ResultadoReconocer<T> {
  const SeParece(this.quien, this.distancia);
  final T quien;
  final double distancia;
  Parecido get parecido => parecidoDe(distancia)!;
}

class NoSeParece<T> extends ResultadoReconocer<T> {
  const NoSeParece();
}

/// Compara la cara más grande de la foto con las muestras de la familia.
ResultadoReconocer<T> reconocer<T>(
  AnalisisRostro a,
  Map<T, List<List<double>>> familia,
) {
  final p = problemaDe(a, unaSola: false);
  if (p != null) return FotoNoSirve(p);
  final mejor = masParecido(a.vector!, familia);
  if (mejor == null || !mejor.seParece) return const NoSeParece();
  return SeParece(mejor.quien, mejor.distancia);
}
