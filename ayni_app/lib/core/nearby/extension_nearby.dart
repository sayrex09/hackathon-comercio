import 'dart:typed_data';

/// Punto de extensión del servicio Nearby para otros protocolos que viajan
/// por la misma conexión (hoy: «Mensajes sin internet», protocolo v2).
///
/// El servicio sigue mandando: solo entrega a la extensión bytes de
/// teléfonos ya «listos» (aceptados por la persona y presentados con
/// `hola`), le aplica su propio límite por minuto y corta a quien insiste
/// con basura. La extensión envía con
/// `NearbyCommunicationService.enviarExtension`, que hace fila DETRÁS de
/// los SOS pendientes: el SOS siempre sale primero.
abstract interface class ExtensionNearby {
  /// ¿Estos bytes son de la extensión? Debe mirar poco (p. ej. el
  /// comienzo): se llama con cada paquete recibido.
  bool reconoce(Uint8List bytes);

  /// Un teléfono quedó listo, después de enviarle los SOS pendientes.
  Future<void> alListo(String endpointId, String dispositivo);

  /// Paquete de la extensión de un teléfono listo. `false` si era inválido
  /// (cuenta como rechazo para ese teléfono).
  Future<bool> alRecibir(
    String endpointId,
    String dispositivo,
    Uint8List bytes,
  );

  /// El teléfono se desconectó o Nearby se apagó.
  void alSalir(String endpointId);
}
