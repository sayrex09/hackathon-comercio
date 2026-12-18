import 'dart:typed_data';

import 'vector_facial.dart';

/// Lo que devuelve el motor por cada foto: cuántas caras vio y, de la más
/// grande, su ancho respecto a la foto, su giro y su vector.
class AnalisisRostro {
  const AnalisisRostro({
    required this.caras,
    this.ancho,
    this.giro,
    this.vector,
    this.puntos,
  });

  factory AnalisisRostro.deMapa(Map<Object?, Object?> m) {
    final v = m['vector'];
    return AnalisisRostro(
      caras: (m['caras'] as num?)?.toInt() ?? 0,
      ancho: (m['ancho'] as num?)?.toDouble(),
      giro: (m['giro'] as num?)?.toDouble(),
      vector: switch (v) {
        Float32List() => v,
        List() => Float32List.fromList([
          for (final x in v) (x as num).toDouble(),
        ]),
        _ => null,
      },
      puntos: (m['puntos'] as List?)
          ?.map((x) => (x as num).toDouble())
          .toList(),
    );
  }

  final int caras;

  /// Ancho de la cara / ancho de la foto (0..1).
  final double? ancho;

  /// Giro de la cabeza en grados (0 = de frente).
  final double? giro;
  final Float32List? vector;

  /// Ojo, ojo y boca (x, y en píxeles de la foto) que usó el recorte. Solo
  /// para comparar con face-api (tool/rostro/).
  final List<double>? puntos;
}

/// Por qué una foto no sirve.
enum ProblemaRostro {
  sinCara(
    'No vemos un rostro',
    'Acércate, busca más luz y deja una sola cara en la cámara.',
  ),
  variasCaras(
    'Hay más de una cara',
    'Deja una sola cara en la cámara para no guardar a otra persona.',
  ),
  lejos('La cara se ve muy pequeña', 'Acércate un poco al celular.'),
  deLado('La cara está de lado', 'Mira de frente a la cámara.'),
  otraPersona(
    'Parece otra persona',
    'Las fotos no se parecen entre sí. Empecemos de nuevo con una sola cara.',
  ),
  sinVector(
    'No se pudo leer el rostro',
    'Acércate, busca más luz y deja una sola cara en la cámara.',
  );

  const ProblemaRostro(this.titulo, this.consejo);
  final String titulo;
  final String consejo;
}

/// La cara debe ocupar al menos esto del ancho de la foto.
const anchoMinimoCara = 0.15;

/// Más giro que esto (grados) y el vector pierde calidad.
const giroMaximoCara = 30.0;

/// Para registrar se exige una sola cara: así no se guarda a otra persona.
/// Para comparar se usa la más grande.
ProblemaRostro? problemaDe(AnalisisRostro a, {required bool unaSola}) {
  if (a.caras == 0) return ProblemaRostro.sinCara;
  if (unaSola && a.caras > 1) return ProblemaRostro.variasCaras;
  if ((a.ancho ?? 1) < anchoMinimoCara) return ProblemaRostro.lejos;
  if ((a.giro ?? 0).abs() > giroMaximoCara) return ProblemaRostro.deLado;
  if (!vectorValido(a.vector)) return ProblemaRostro.sinVector;
  return null;
}

/// Al registrar, cada muestra nueva debe parecerse a las anteriores: si no,
/// entró otra persona a la cámara a mitad del registro.
bool muestraCoherente(List<double> nueva, List<List<double>> anteriores) =>
    anteriores.every((a) => distancia(nueva, a) < umbralRostro);
