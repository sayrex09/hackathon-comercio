import 'dart:convert';

/// Estado de la conexión con Supabase, medido con una petición real.
enum Conectividad {
  /// Aún no se ha comprobado.
  desconocida,

  /// El sistema operativo no reporta ninguna red.
  sinRed,

  /// Hay red, pero Supabase no responde (portal cautivo, caída, DNS…).
  servidorInalcanzable,

  /// Supabase respondió a la última comprobación.
  enLinea,
}

/// Emergencia declarada por un moderador (tabla `emergencias`). Solo el
/// servidor la declara; perder la red NO es una emergencia.
class Emergencia {
  const Emergencia({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.lat,
    required this.lng,
    required this.radioM,
    this.descripcion,
  });

  factory Emergencia.desdeMapa(Map<String, dynamic> m) => Emergencia(
    id: m['id'] as String,
    titulo: m['titulo'] as String,
    tipo: m['tipo'] as String,
    descripcion: m['descripcion'] as String?,
    lat: (m['lat'] as num).toDouble(),
    lng: (m['lng'] as num).toDouble(),
    radioM: (m['radio_m'] as num).toInt(),
  );

  final String id;
  final String titulo;
  final String tipo;
  final String? descripcion;
  final double lat;
  final double lng;
  final int radioM;

  Map<String, dynamic> aMapa() => {
    'id': id,
    'titulo': titulo,
    'tipo': tipo,
    'descripcion': descripcion,
    'lat': lat,
    'lng': lng,
    'radio_m': radioM,
  };

  String aJson() => jsonEncode(aMapa());
  static Emergencia desdeJson(String s) =>
      Emergencia.desdeMapa(jsonDecode(s) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) => other is Emergencia && other.id == id;
  @override
  int get hashCode => id.hashCode;
}

/// Las dos dimensiones son independientes:
///
/// | conectividad | emergencia | Modo                                     |
/// |--------------|------------|------------------------------------------|
/// | enLinea      | null       | A normal                                 |
/// | enLinea      | ≠ null     | A + emergencia (confirmada ahora)        |
/// | offline      | null       | B sin red: cola local, sin alarma        |
/// | offline      | ≠ null     | B + emergencia (última conocida, se      |
/// |              |            | muestra con la hora de confirmación)     |
class ModoOperacion {
  const ModoOperacion({
    this.conectividad = Conectividad.desconocida,
    this.emergencia,
    this.emergenciaConfirmadaEn,
    this.ultimoContacto,
    this.sincronizando = false,
  });

  final Conectividad conectividad;

  /// Emergencia declarada conocida. Si estamos offline es la ÚLTIMA que
  /// confirmó el servidor (no se inventa ni se borra por perder la red).
  final Emergencia? emergencia;
  final DateTime? emergenciaConfirmadaEn;
  final DateTime? ultimoContacto;
  final bool sincronizando;

  bool get enLinea => conectividad == Conectividad.enLinea;
  bool get offline =>
      conectividad == Conectividad.sinRed ||
      conectividad == Conectividad.servidorInalcanzable;
  bool get emergenciaDeclarada => emergencia != null;

  /// La emergencia mostrada viene de caché (no confirmada en esta conexión).
  bool get emergenciaSinConfirmar => emergenciaDeclarada && !enLinea;

  ModoOperacion copiar({
    Conectividad? conectividad,
    Emergencia? Function()? emergencia,
    DateTime? Function()? emergenciaConfirmadaEn,
    DateTime? ultimoContacto,
    bool? sincronizando,
  }) => ModoOperacion(
    conectividad: conectividad ?? this.conectividad,
    emergencia: emergencia != null ? emergencia() : this.emergencia,
    emergenciaConfirmadaEn: emergenciaConfirmadaEn != null
        ? emergenciaConfirmadaEn()
        : this.emergenciaConfirmadaEn,
    ultimoContacto: ultimoContacto ?? this.ultimoContacto,
    sincronizando: sincronizando ?? this.sincronizando,
  );

  @override
  String toString() =>
      'ModoOperacion(${conectividad.name}, emergencia: ${emergencia?.id}, '
      'sincronizando: $sincronizando)';
}

/// Punto de referencia para descargar la zona y consultar emergencias.
class Ubicacion {
  const Ubicacion(this.lat, this.lng);
  final double lat;
  final double lng;

  String aJson() => jsonEncode({'lat': lat, 'lng': lng});
  static Ubicacion desdeJson(String s) {
    final m = jsonDecode(s) as Map<String, dynamic>;
    return Ubicacion(
      (m['lat'] as num).toDouble(),
      (m['lng'] as num).toDouble(),
    );
  }
}
