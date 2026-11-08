import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/sync/api_remota.dart';

class Respuesta {
  const Respuesta({
    required this.id,
    required this.tipo,
    required this.usuarioId,
    required this.nombre,
    required this.creadoEn,
    this.texto,
  });

  factory Respuesta.desdeMapa(Map<String, dynamic> m) => Respuesta(
    id: m['id'] as String,
    tipo: m['tipo'] as String,
    texto: m['texto'] as String?,
    usuarioId: m['usuario_id'] as String,
    nombre: (m['perfiles'] as Map?)?['nombre'] as String? ?? 'Vecino',
    creadoEn: DateTime.parse(m['creado_en'] as String),
  );

  final String id;
  final String tipo;
  final String? texto;
  final String usuarioId;
  final String nombre;
  final DateTime creadoEn;

  bool get esAyuda => tipo == 'ofrezco_ayuda' || tipo == 'voy_en_camino';
}

class EmergenciaResumen {
  const EmergenciaResumen({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.radioM,
    required this.activa,
    required this.creadoEn,
  });

  factory EmergenciaResumen.desdeMapa(Map<String, dynamic> m) =>
      EmergenciaResumen(
        id: m['id'] as String,
        titulo: m['titulo'] as String,
        tipo: m['tipo'] as String,
        radioM: (m['radio_m'] as num).toInt(),
        activa: m['activa'] as bool,
        creadoEn: DateTime.parse(m['creado_en'] as String),
      );

  final String id;
  final String titulo;
  final String tipo;
  final int radioM;
  final bool activa;
  final DateTime creadoEn;
}

/// Totales de una emergencia para el panel de moderación.
class ResumenEmergencia {
  const ResumenEmergencia({
    required this.sosActivos,
    required this.sinRespuesta,
    required this.enCamino,
    required this.voluntarios,
  });

  factory ResumenEmergencia.desdeMapa(Map<String, dynamic> m) =>
      ResumenEmergencia(
        sosActivos: (m['sos_activos'] as num).toInt(),
        sinRespuesta: (m['sin_respuesta'] as num).toInt(),
        enCamino: (m['en_camino'] as num).toInt(),
        voluntarios: (m['voluntarios'] as num).toInt(),
      );

  final int sosActivos;
  final int sinRespuesta;
  final int enCamino;
  final int voluntarios;
}

/// Operaciones que SOLO tienen sentido en línea (lecturas de detalle,
/// moderación, edición de perfil). Las creaciones que deben funcionar sin
/// red van por la cola offline ([ColaOffline] + [SyncEngine]).
///
/// Todas usan las RPC/políticas existentes; los permisos los decide el
/// servidor (la app solo oculta botones, nunca es la barrera).
abstract interface class ApiComunidad {
  /// Una publicación por id vía `publicaciones_cercanas(p_id)`: el servidor
  /// decide si devuelve la ubicación exacta y el contacto (autor, moderador,
  /// quien ofreció ayuda o tipo público) o la aproximada sin contacto.
  Future<Map<String, dynamic>?> detalle({
    required String id,
    required double lat,
    required double lng,
  });

  Future<List<Respuesta>> respuestas(String publicacionId);

  /// Emergencias (activas y recientes) para el panel de moderación.
  Future<List<EmergenciaResumen>> emergencias();

  /// RPC `declarar_emergencia`; el servidor exige rol moderador (42501).
  Future<String> declararEmergencia({
    required String titulo,
    required String tipo,
    required double lat,
    required double lng,
    required int radioM,
    String? descripcion,
  });

  /// RPC `cerrar_emergencia`; también cierra su tablero de reportes.
  Future<void> cerrarEmergencia(String id);

  /// RPC `resumen_emergencia`: solo totales; el servidor exige rol moderador
  /// (42501).
  Future<ResumenEmergencia> resumenEmergencia(String id);

  /// Update de `perfiles` limitado por privilegios de columna a
  /// nombre/avatar/teléfono/barrio (rol y verificado NO se pueden tocar).
  Future<void> actualizarPerfil({required String nombre, String? telefono});
}

class ApiComunidadSupabase implements ApiComunidad {
  ApiComunidadSupabase(this._sb, {this.limite = const Duration(seconds: 15)});

  final SupabaseClient _sb;
  final Duration limite;

  @override
  Future<Map<String, dynamic>?> detalle({
    required String id,
    required double lat,
    required double lng,
  }) => _envolver(() async {
    final r = await _sb.rpc<dynamic>(
      'publicaciones_cercanas',
      params: {
        'p_lat': lat,
        'p_lng': lng,
        'p_id': id,
        'p_solo_activas': false,
        'p_limite': 1,
      },
    );
    final l = r as List;
    return l.isEmpty ? null : Map<String, dynamic>.from(l.first as Map);
  });

  @override
  Future<List<Respuesta>> respuestas(String publicacionId) =>
      _envolver(() async {
        final r = await _sb
            .from('respuestas')
            .select('id, tipo, texto, creado_en, usuario_id, perfiles(nombre)')
            .eq('publicacion_id', publicacionId)
            .order('creado_en');
        return [for (final f in r) Respuesta.desdeMapa(f)];
      });

  @override
  Future<List<EmergenciaResumen>> emergencias() => _envolver(() async {
    final r = await _sb
        .from('emergencias')
        .select('id, titulo, tipo, radio_m, activa, creado_en')
        .order('creado_en', ascending: false)
        .limit(20);
    return [for (final f in r) EmergenciaResumen.desdeMapa(f)];
  });

  @override
  Future<ResumenEmergencia> resumenEmergencia(String id) => _envolver(() async {
    final r = await _sb.rpc<dynamic>(
      'resumen_emergencia',
      params: {'p_id': id},
    );
    return ResumenEmergencia.desdeMapa(
      (r as List).single as Map<String, dynamic>,
    );
  });

  @override
  Future<String> declararEmergencia({
    required String titulo,
    required String tipo,
    required double lat,
    required double lng,
    required int radioM,
    String? descripcion,
  }) => _envolver(() async {
    final r = await _sb.rpc<dynamic>(
      'declarar_emergencia',
      params: {
        'p_titulo': titulo,
        'p_tipo': tipo,
        'p_lat': lat,
        'p_lng': lng,
        'p_radio_m': radioM,
        'p_descripcion': descripcion,
      },
    );
    return (r as Map)['id'] as String;
  });

  @override
  Future<void> cerrarEmergencia(String id) => _envolver(
    () => _sb.rpc<dynamic>('cerrar_emergencia', params: {'p_id': id}),
  );

  @override
  Future<void> actualizarPerfil({required String nombre, String? telefono}) =>
      _envolver(() async {
        final uid = _sb.auth.currentUser?.id;
        if (uid == null) {
          throw ErrorRemoto(ClaseError.permanente, 'Sin sesión');
        }
        await _sb
            .from('perfiles')
            .update({'nombre': nombre, 'telefono': telefono})
            .eq('id', uid);
      });

  Future<T> _envolver<T>(Future<T> Function() op) async {
    try {
      return await op().timeout(limite);
    } on ErrorRemoto {
      rethrow;
    } on PostgrestException catch (e) {
      throw ErrorRemoto(
        clasificarCodigo(e.code),
        _mensaje(e.code, e.message),
        codigo: e.code,
      );
    } catch (e) {
      final red = clasificarErrorDeRed(e);
      if (red != null) throw ErrorRemoto(red, 'Sin conexión con el servidor');
      rethrow;
    }
  }

  static String _mensaje(String? codigo, String original) => switch (codigo) {
    '42501' => 'No tienes permiso para esta acción.',
    _ => original,
  };
}
