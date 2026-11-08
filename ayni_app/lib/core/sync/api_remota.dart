import 'dart:async';
import 'dart:io';

/// Máximo de filas que pide `publicaciones_cercanas` (`p_limite`). Si la
/// respuesta llega al tope está TRUNCADA: lo que falta no se puede dar por
/// cerrado.
const limitePublicacionesCercanas = 200;

/// Lo que el motor de sincronización necesita del servidor. La implementación
/// real es [ApiSupabase]; los tests usan un servidor falso con idempotencia
/// equivalente a las RPC reales.
abstract interface class ApiRemota {
  /// Comprobación REAL: una petición al servidor que debe responder. No basta
  /// con que el sistema diga "hay wifi" (portal cautivo, red sin salida…).
  Future<bool> disponible();

  /// Usuario de la sesión actual, o `null` sin sesión.
  String? get usuarioActual;

  /// RPC `publicar`: idempotente por `p_client_id` (on conflict (client_id)).
  /// Devuelve la fila creada (al menos `id` y `client_id`).
  Future<Map<String, dynamic>> publicar(Map<String, dynamic> params);

  /// RPC `avalar`: idempotente por (publicacion_id, usuario_id).
  Future<void> avalar(Map<String, dynamic> params);

  /// Insert en `respuestas` con `id` = op_id: un reintento choca con la PK
  /// (23505) y se trata como "ya aplicado".
  Future<void> responder({
    required String id,
    required String publicacionId,
    required String tipo,
    String? texto,
  });

  /// Update de `publicaciones.estado` (idempotente por naturaleza).
  Future<void> cambiarEstado({
    required String publicacionId,
    required String estado,
  });

  Future<List<Map<String, dynamic>>> publicacionesCercanas({
    required double lat,
    required double lng,
    required int radioM,
  });

  /// `null` si no hay emergencia declarada que cubra el punto.
  Future<Map<String, dynamic>?> emergenciaActivaEn({
    required double lat,
    required double lng,
  });

  Future<List<Map<String, dynamic>>> recursosCercanos({
    required double lat,
    required double lng,
  });
}

/// Cómo reaccionar ante un fallo remoto.
enum ClaseError {
  /// Sin red / timeout / servidor inalcanzable: se reintenta sin límite
  /// (con espera), nunca se descarta un SOS por estar offline.
  red,

  /// El servidor respondió con un error temporal (5xx, 429, JWT caducado):
  /// se reintenta con espera creciente hasta un máximo.
  transitorio,

  /// El servidor rechazó la operación (permisos, validación, regla de
  /// negocio AY00x): reintentar no sirve; queda como fallida y visible.
  permanente,

  /// La operación ya estaba aplicada (p. ej. 23505 en `respuestas`).
  yaAplicada,
}

/// Error remoto ya clasificado, con un mensaje apto para el usuario.
class ErrorRemoto implements Exception {
  ErrorRemoto(this.clase, this.mensaje, {this.codigo});
  final ClaseError clase;
  final String mensaje;
  final String? codigo;
  @override
  String toString() =>
      'ErrorRemoto(${clase.name}${codigo == null ? '' : ', $codigo'}): $mensaje';
}

/// Clasifica una excepción de red/HTTP genérica (las de Postgrest/Auth se
/// clasifican en [ApiSupabase], que conoce sus tipos).
ClaseError? clasificarErrorDeRed(Object e) {
  if (e is SocketException ||
      e is TimeoutException ||
      e is HandshakeException ||
      e is HttpException) {
    return ClaseError.red;
  }
  // http.ClientException y AuthRetryableFetchException no se importan aquí
  // para no acoplar este archivo; se reconocen por nombre de tipo.
  final tipo = e.runtimeType.toString();
  if (tipo == 'ClientException' || tipo == 'AuthRetryableFetchException') {
    return ClaseError.red;
  }
  return null;
}

/// Clasifica un código de error de PostgREST/Postgres.
ClaseError clasificarCodigo(String? codigo) {
  if (codigo == null || codigo.isEmpty) return ClaseError.transitorio;
  if (codigo == '23505') return ClaseError.yaAplicada;
  // JWT caducado/ inválido: supabase_flutter lo refresca; reintentar.
  if (codigo == 'PGRST301' || codigo == 'PGRST303') {
    return ClaseError.transitorio;
  }
  final http = int.tryParse(codigo);
  if (http != null && codigo.length == 3) {
    return (http >= 500 || http == 429 || http == 408)
        ? ClaseError.transitorio
        : ClaseError.permanente;
  }
  // 08xxx conexión, 40001 serialización, 40P01 deadlock, 53xxx recursos,
  // 57014 cancelada por timeout: temporales.
  if (codigo.startsWith('08') ||
      codigo == '40001' ||
      codigo == '40P01' ||
      codigo.startsWith('53') ||
      codigo == '57014') {
    return ClaseError.transitorio;
  }
  return ClaseError.permanente;
}
