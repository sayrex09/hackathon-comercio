import '../db/cifrado.dart' show ErrorBaseCifrada;
import '../nearby/transporte_nearby_connections.dart'
    show EstadoNearbyException;
import '../sync/api_remota.dart';

/// Texto genérico cuando no sabemos explicar el fallo.
const textoErrorGenerico = 'Algo salió mal. Vuelve a intentarlo.';

/// Texto para cuando no hay conexión con el servidor.
const textoSinConexion =
    'Sin conexión. Queda guardado en este teléfono y se enviará solo '
    'cuando vuelva la señal.';

/// Convierte cualquier error en un texto que una persona entienda.
///
/// Nunca devuelve `toString()` de una excepción desconocida: puede venir en
/// inglés, con trazas técnicas o con datos personales (Mi familia).
String textoDeError(Object e, {String generico = textoErrorGenerico}) {
  switch (e) {
    // Validaciones propias: ya están en español y explican qué corregir.
    case ArgumentError(:final String message) when message.trim().isNotEmpty:
      return message;
    case EstadoNearbyException():
      return e.toString();
    // Su `mensaje` está pensado para mostrarse; la causa técnica no.
    case ErrorBaseCifrada(:final mensaje):
      return mensaje;
    case ErrorRemoto(:final clase) when clase == ClaseError.red:
      return textoSinConexion;
    case ErrorRemoto(:final codigo, :final mensaje):
      return _textoRemoto(codigo, mensaje, generico);
  }
  if (clasificarErrorDeRed(e) != null) return textoSinConexion;
  return generico;
}

/// Los mensajes que escribe nuestro servidor (AY0xx, `raise exception`
/// sin código = P0001, y los 42501 propios) ya están en español. Los que
/// genera Postgres/PostgREST por sí mismo (RLS, tipos, claves) no.
String _textoRemoto(String? codigo, String mensaje, String generico) {
  final propio = codigo == null || codigo == 'P0001' || codigo.startsWith('AY');
  if (propio && mensaje.trim().isNotEmpty) return mensaje;
  if (codigo == '42501') {
    return _esTecnico(mensaje) ? 'No tienes permiso para hacer esto.' : mensaje;
  }
  return generico;
}

bool _esTecnico(String m) => RegExp(
  r'row-level security|permission denied|violates|relation|column',
  caseSensitive: false,
).hasMatch(m);
