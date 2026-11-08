import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/features/community/data/api_comunidad.dart';

/// [ApiComunidad] en memoria, con las mismas reglas de permisos que el
/// servidor (moderación solo con rol moderador → 42501).
class ApiComunidadFalsa implements ApiComunidad {
  bool arriba = true;
  bool moderador = false;

  /// Filas por id, tal como las devolvería publicaciones_cercanas(p_id).
  final Map<String, Map<String, dynamic>> detalles = {};
  final Map<String, List<Respuesta>> resp = {};
  final List<EmergenciaResumen> lista = [];
  final List<Map<String, dynamic>> declaradas = [];
  final List<String> cerradas = [];
  ResumenEmergencia resumen = const ResumenEmergencia(
    sosActivos: 0,
    sinRespuesta: 0,
    enCamino: 0,
    voluntarios: 0,
  );
  Map<String, String?>? perfilActualizado;

  void _red() {
    if (!arriba) throw ErrorRemoto(ClaseError.red, 'sin red');
  }

  void _soloModerador() {
    if (!moderador) {
      throw ErrorRemoto(
        ClaseError.permanente,
        'No tienes permiso para esta acción.',
        codigo: '42501',
      );
    }
  }

  @override
  Future<Map<String, dynamic>?> detalle({
    required String id,
    required double lat,
    required double lng,
  }) async {
    _red();
    return detalles[id];
  }

  @override
  Future<List<Respuesta>> respuestas(String publicacionId) async {
    _red();
    return resp[publicacionId] ?? const [];
  }

  @override
  Future<List<EmergenciaResumen>> emergencias() async {
    _red();
    return List.of(lista);
  }

  @override
  Future<String> declararEmergencia({
    required String titulo,
    required String tipo,
    required double lat,
    required double lng,
    required int radioM,
    String? descripcion,
  }) async {
    _red();
    _soloModerador();
    final id = 'em-${declaradas.length + 1}';
    declaradas.add({
      'id': id,
      'titulo': titulo,
      'tipo': tipo,
      'lat': lat,
      'lng': lng,
      'radio_m': radioM,
    });
    lista.insert(
      0,
      EmergenciaResumen(
        id: id,
        titulo: titulo,
        tipo: tipo,
        radioM: radioM,
        activa: true,
        creadoEn: DateTime.now(),
      ),
    );
    return id;
  }

  @override
  Future<ResumenEmergencia> resumenEmergencia(String id) async {
    _red();
    _soloModerador();
    return resumen;
  }

  @override
  Future<void> cerrarEmergencia(String id) async {
    _red();
    _soloModerador();
    cerradas.add(id);
    for (var i = 0; i < lista.length; i++) {
      final e = lista[i];
      if (e.id == id) {
        lista[i] = EmergenciaResumen(
          id: e.id,
          titulo: e.titulo,
          tipo: e.tipo,
          radioM: e.radioM,
          activa: false,
          creadoEn: e.creadoEn,
        );
      }
    }
  }

  @override
  Future<void> actualizarPerfil({
    required String nombre,
    String? telefono,
  }) async {
    _red();
    perfilActualizado = {'nombre': nombre, 'telefono': telefono};
  }
}
