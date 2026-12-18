import 'dart:math' as math;
import 'dart:typed_data';

// Matemática del reconocimiento facial, sin dependencias (portada de
// happyface `src/lib/vectores.ts`). Como todo features/familia: sin red.

/// Modelo que calcula los vectores: la red ResNet de dlib que usa face-api
/// (128 números), convertida a TFLite. Vectores de otro modelo no se
/// comparan con estos.
const modeloRostro = 'dlib-faceapi-128-v1';

/// Números por vector.
const dimensionRostro = 128;

/// Distancia euclidiana bajo la cual dlib y face-api consideran que es la
/// misma persona: la red se entrenó para separar personas a 0,6. Es el mismo
/// umbral de happyface y no está calibrado con datos propios.
const umbralRostro = 0.6;

/// Bajo esta distancia el parecido se muestra como «alto».
const umbralParecidoAlto = 0.45;

/// Muestras que se toman al registrar un rostro.
const muestrasPorRostro = 3;

double distancia(List<double> a, List<double> b) {
  if (a.length != b.length) {
    throw ArgumentError('Vectores de distinto tamaño');
  }
  var s = 0.0;
  for (var i = 0; i < a.length; i++) {
    final d = a[i] - b[i];
    s += d * d;
  }
  return math.sqrt(s);
}

/// Menor distancia entre [v] y cualquiera de las [muestras].
double distanciaMinima(List<double> v, Iterable<List<double>> muestras) =>
    muestras.map((m) => distancia(v, m)).fold(double.infinity, math.min);

/// Un vector utilizable: 128 números finitos.
bool vectorValido(List<double>? v) =>
    v != null && v.length == dimensionRostro && v.every((x) => x.isFinite);

class Coincidencia<T> {
  const Coincidencia(this.quien, this.distancia);
  final T quien;
  final double distancia;

  /// Por debajo del umbral: «se parece».
  bool get seParece => distancia < umbralRostro;
}

/// El más parecido a [v] entre todos (menor distancia a alguna de sus
/// muestras), aunque no pase el umbral. `null` si nadie tiene muestras.
Coincidencia<T>? masParecido<T>(
  List<double> v,
  Map<T, List<List<double>>> muestras,
) {
  Coincidencia<T>? mejor;
  for (final MapEntry(key: quien, value: suyas) in muestras.entries) {
    if (suyas.isEmpty) continue;
    final d = distanciaMinima(v, suyas);
    if (mejor == null || d < mejor.distancia) mejor = Coincidencia(quien, d);
  }
  return mejor;
}

enum Parecido { alto, medio }

/// `null` = no se parece (distancia en el umbral o más).
Parecido? parecidoDe(double distancia) => distancia < umbralParecidoAlto
    ? Parecido.alto
    : distancia < umbralRostro
    ? Parecido.medio
    : null;

/// Relleno de la barra «Parecido» (0..1).
double barraParecido(double distancia) => (1 - distancia).clamp(0.05, 1.0);

/// Vector → bytes (`float32` little-endian) para guardarlo.
Uint8List vectorABytes(List<double> v) {
  final b = ByteData(v.length * 4);
  for (var i = 0; i < v.length; i++) {
    b.setFloat32(i * 4, v[i], Endian.little);
  }
  return b.buffer.asUint8List();
}

Float32List vectorDeBytes(Uint8List bytes) {
  if (bytes.lengthInBytes % 4 != 0) {
    throw ArgumentError('Vector guardado con tamaño inválido');
  }
  final b = ByteData.sublistView(bytes);
  return Float32List.fromList([
    for (var i = 0; i < bytes.lengthInBytes ~/ 4; i++)
      b.getFloat32(i * 4, Endian.little),
  ]);
}
