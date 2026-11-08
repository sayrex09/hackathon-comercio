import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'api_remota.dart';

/// [ApiRemota] sobre Supabase. Usa solo la clave publicable y la sesión del
/// usuario (gestionada por supabase_flutter, fuera de SQLite).
class ApiSupabase implements ApiRemota {
  ApiSupabase({
    required SupabaseClient cliente,
    required String url,
    required String clavePublicable,
    http.Client? http_,
    this.tiempoPing = const Duration(seconds: 5),
    this.tiempoOperacion = const Duration(seconds: 20),
  }) : _sb = cliente,
       _url = url.endsWith('/') ? url.substring(0, url.length - 1) : url,
       _clave = clavePublicable,
       _http = http_ ?? http.Client();

  final SupabaseClient _sb;
  final String _url;
  final String _clave;
  final http.Client _http;
  final Duration tiempoPing;
  final Duration tiempoOperacion;

  /// GET /auth/v1/health: responde 200 solo si el gateway de Supabase y el
  /// servicio de auth están vivos. Un portal cautivo o un proxy devuelven
  /// otra cosa (o HTML), por eso también se exige el campo `version`.
  @override
  Future<bool> disponible() async {
    try {
      final r = await _http
          .get(Uri.parse('$_url/auth/v1/health'), headers: {'apikey': _clave})
          .timeout(tiempoPing);
      return r.statusCode == 200 && r.body.contains('"version"');
    } catch (_) {
      return false;
    }
  }

  @override
  String? get usuarioActual => _sb.auth.currentUser?.id;

  @override
  Future<Map<String, dynamic>> publicar(Map<String, dynamic> params) =>
      _envolver(() async {
        final r = await _sb.rpc<dynamic>('publicar', params: params);
        return Map<String, dynamic>.from(r as Map);
      });

  @override
  Future<void> avalar(Map<String, dynamic> params) =>
      _envolver(() => _sb.rpc<dynamic>('avalar', params: params));

  @override
  Future<void> responder({
    required String id,
    required String publicacionId,
    required String tipo,
    String? texto,
  }) => _envolver(() async {
    final uid = usuarioActual;
    if (uid == null) throw ErrorRemoto(ClaseError.transitorio, 'Sin sesión');
    await _sb.from('respuestas').insert({
      'id': id,
      'publicacion_id': publicacionId,
      'usuario_id': uid,
      'tipo': tipo,
      'texto': texto,
    });
  });

  @override
  Future<void> cambiarEstado({
    required String publicacionId,
    required String estado,
  }) => _envolver(
    () => _sb
        .from('publicaciones')
        .update({'estado': estado})
        .eq('id', publicacionId),
  );

  @override
  Future<List<Map<String, dynamic>>> publicacionesCercanas({
    required double lat,
    required double lng,
    required int radioM,
  }) => _lista('publicaciones_cercanas', {
    'p_lat': lat,
    'p_lng': lng,
    'p_radio_m': radioM,
    'p_solo_activas': true,
    'p_limite': limitePublicacionesCercanas,
  });

  @override
  Future<Map<String, dynamic>?> emergenciaActivaEn({
    required double lat,
    required double lng,
  }) async {
    final l = await _lista('emergencia_activa_en', {
      'p_lat': lat,
      'p_lng': lng,
    });
    return l.isEmpty ? null : l.first;
  }

  @override
  Future<List<Map<String, dynamic>>> recursosCercanos({
    required double lat,
    required double lng,
  }) => _lista('recursos_cercanos', {
    'p_lat': lat,
    'p_lng': lng,
    'p_radio_m': 15000,
  });

  Future<List<Map<String, dynamic>>> _lista(
    String rpc,
    Map<String, dynamic> params,
  ) => _envolver(() async {
    final r = await _sb.rpc<dynamic>(rpc, params: params);
    return [for (final f in r as List) Map<String, dynamic>.from(f as Map)];
  });

  /// Convierte cualquier fallo en un [ErrorRemoto] clasificado.
  Future<T> _envolver<T>(Future<T> Function() op) async {
    try {
      return await op().timeout(tiempoOperacion);
    } on ErrorRemoto {
      rethrow;
    } on PostgrestException catch (e) {
      throw ErrorRemoto(clasificarCodigo(e.code), e.message, codigo: e.code);
    } on AuthException catch (e) {
      final red = clasificarErrorDeRed(e);
      throw ErrorRemoto(red ?? ClaseError.transitorio, e.message);
    } catch (e) {
      final red = clasificarErrorDeRed(e);
      if (red != null) throw ErrorRemoto(red, 'Sin conexión con el servidor');
      rethrow;
    }
  }
}
