import 'package:ayni_app/core/sync/api_remota.dart';

/// Servidor falso con la MISMA idempotencia que las RPC reales:
/// `publicar` on conflict (client_id), `avalar` on conflict (pub, usuario),
/// `respuestas` con PK `id` (23505 si se repite).
class ServidorFalso implements ApiRemota {
  ServidorFalso({this.usuario = 'u1'});

  String? usuario;
  bool arriba = true;

  /// Filas de `publicaciones` por client_id.
  final Map<String, Map<String, dynamic>> filas = {};

  /// client_id de cada llamada a publicar, en orden.
  final List<String> ordenPublicar = [];
  final Set<(String, String)> avales = {};
  final Map<String, Map<String, dynamic>> respuestas = {};
  final Map<String, String> estados = {};
  Map<String, dynamic>? emergencia;
  List<Map<String, dynamic>> recursos = [];

  int llamadasPublicar = 0;
  int llamadasPing = 0;

  /// Errores a lanzar en las próximas llamadas a operaciones de escritura.
  final List<ErrorRemoto> erroresProximos = [];

  /// Aplica la operación y LUEGO simula que la respuesta se pierde.
  bool perderRespuesta = false;

  /// Retardo artificial de `publicar` (para probar concurrencia).
  Duration retardo = Duration.zero;

  int _sec = 0;

  @override
  Future<bool> disponible() async {
    llamadasPing++;
    return arriba;
  }

  @override
  String? get usuarioActual => usuario;

  void _antes() {
    if (!arriba) throw ErrorRemoto(ClaseError.red, 'sin red');
    if (erroresProximos.isNotEmpty) throw erroresProximos.removeAt(0);
  }

  void _despues() {
    if (perderRespuesta) {
      perderRespuesta = false;
      throw ErrorRemoto(ClaseError.red, 'respuesta perdida');
    }
  }

  @override
  Future<Map<String, dynamic>> publicar(Map<String, dynamic> p) async {
    llamadasPublicar++;
    if (retardo > Duration.zero) await Future<void>.delayed(retardo);
    _antes();
    final cid = p['p_client_id'] as String;
    ordenPublicar.add(cid);
    final fila = filas.putIfAbsent(
      cid,
      () => {
        'id': 'srv-${++_sec}',
        'client_id': cid,
        'autor_id': usuario,
        'autor_nombre': 'Vecino',
        'tipo': p['p_tipo'],
        'categoria': p['p_categoria'] ?? 'otro',
        'titulo': p['p_titulo'],
        'descripcion': p['p_descripcion'],
        'lat': p['p_lat'],
        'lng': p['p_lng'],
        'radio_m': p['p_radio_m'] ?? 1000,
        'estado': 'activa',
        'urgencia': p['p_urgencia'],
        'emergencia_id': p['p_emergencia_id'],
        'creado_en': '2026-11-07T12:00:00Z',
        'avales': 0,
        'avalado_por_mi': false,
        'es_mia': true,
      },
    );
    _despues();
    return Map.of(fila);
  }

  @override
  Future<void> avalar(Map<String, dynamic> p) async {
    _antes();
    avales.add((p['p_publicacion_id'] as String, usuario!));
    _despues();
  }

  @override
  Future<void> responder({
    required String id,
    required String publicacionId,
    required String tipo,
    String? texto,
  }) async {
    _antes();
    if (respuestas.containsKey(id)) {
      throw ErrorRemoto(
        ClaseError.yaAplicada,
        'duplicate key',
        codigo: '23505',
      );
    }
    respuestas[id] = {'publicacion_id': publicacionId, 'tipo': tipo};
    _despues();
  }

  @override
  Future<void> cambiarEstado({
    required String publicacionId,
    required String estado,
  }) async {
    _antes();
    estados[publicacionId] = estado;
    _despues();
  }

  @override
  Future<List<Map<String, dynamic>>> publicacionesCercanas({
    required double lat,
    required double lng,
    required int radioM,
  }) async {
    if (!arriba) throw ErrorRemoto(ClaseError.red, 'sin red');
    return [for (final f in filas.values) Map.of(f)];
  }

  @override
  Future<Map<String, dynamic>?> emergenciaActivaEn({
    required double lat,
    required double lng,
  }) async {
    if (!arriba) throw ErrorRemoto(ClaseError.red, 'sin red');
    return emergencia;
  }

  @override
  Future<List<Map<String, dynamic>>> recursosCercanos({
    required double lat,
    required double lng,
  }) async {
    if (!arriba) throw ErrorRemoto(ClaseError.red, 'sin red');
    return recursos;
  }
}
