import 'dart:async';
import 'dart:typed_data';

/// Puerto de transporte para Nearby. El servicio solo conoce esta interfaz;
/// el plugin (Google Nearby Connections) queda en un adaptador y las pruebas
/// usan uno falso. Así el módulo no depende de la UI, de Supabase ni del
/// plugin.
abstract interface class TransporteNearby {
  Stream<EventoTransporte> get eventos;

  /// Se anuncia y busca a la vez con [alias] (nombre visible para el otro
  /// teléfono; nunca el nombre real del usuario).
  Future<void> iniciar(String alias);

  /// Deja de anunciar/buscar y corta todas las conexiones.
  Future<void> detener();

  /// Deja de BUSCAR (la operación que más batería gasta) sin cortar las
  /// conexiones ni dejar de anunciarse: los demás aún encuentran y conectan
  /// con este teléfono, y los mensajes siguen fluyendo (según la doc. de
  /// `ConnectionsClient.stopDiscovery`). Idempotente.
  Future<void> pausarBusqueda();

  /// Vuelve a buscar tras [pausarBusqueda]. Idempotente.
  Future<void> reanudarBusqueda(String alias);

  Future<void> solicitarConexion(String alias, String endpointId);

  /// Acepta la conexión (después de que el usuario comparó el código).
  Future<void> aceptar(String endpointId);
  Future<void> rechazar(String endpointId);
  Future<void> desconectar(String endpointId);

  /// Envía bytes a un endpoint conectado. Ver [ResultadoEnvio].
  Future<ResultadoEnvio> enviar(String endpointId, Uint8List bytes);
}

/// Lo que el transporte sabe de un envío. NUNCA significa que la otra app lo
/// procesó: eso solo lo dice un ACK del protocolo.
enum ResultadoEnvio {
  /// Nearby informó que los bytes llegaron al otro teléfono.
  transferido,

  /// Nearby informó fallo o cancelación.
  fallido,

  /// No hubo informe de transporte a tiempo: el estado queda pendiente.
  sinInforme,
}

sealed class EventoTransporte {
  const EventoTransporte(this.endpointId);
  final String endpointId;
}

class EndpointEncontrado extends EventoTransporte {
  const EndpointEncontrado(super.endpointId, this.alias);
  final String alias;
}

class EndpointPerdido extends EventoTransporte {
  const EndpointPerdido(super.endpointId);
}

/// Ambos teléfonos reciben el mismo [codigo] (token de autenticación de
/// Nearby, derivado del intercambio de claves cifrado). Si los usuarios ven
/// el mismo código en las dos pantallas, no hay intermediario.
class ConexionIniciada extends EventoTransporte {
  const ConexionIniciada(
    super.endpointId, {
    required this.alias,
    required this.codigo,
    required this.entrante,
  });
  final String alias;
  final String codigo;
  final bool entrante;
}

class ConexionResultado extends EventoTransporte {
  const ConexionResultado(super.endpointId, {required this.conectado});
  final bool conectado;
}

class Desconectado extends EventoTransporte {
  const Desconectado(super.endpointId);
}

class BytesRecibidos extends EventoTransporte {
  const BytesRecibidos(super.endpointId, this.bytes);
  final Uint8List bytes;
}

class ErrorTransporte extends EventoTransporte {
  const ErrorTransporte(super.endpointId, this.mensaje);
  final String mensaje;
}
