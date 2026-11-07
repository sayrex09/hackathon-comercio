import '../db/ayni_database.dart';
import 'nearby_communication_service.dart';
import 'permisos_nearby.dart';

enum ResultadoActivacion {
  /// Nearby quedó encendido.
  activado,

  /// Ya estaba encendido: no se hizo nada.
  yaActivo,

  /// Primera vez: hay que explicar qué hace Nearby antes de pedir permisos.
  faltaConsentimiento,

  /// La persona no dio los permisos.
  sinPermisos,

  /// Marcó «no volver a preguntar»: solo se arregla en Ajustes.
  permisosBloqueados,

  /// Android/plugin falló (Bluetooth apagado, etc.). El texto está en
  /// `EstadoNearby.error`.
  error,
}

/// Activación segura de Nearby, compartida por el aviso de «sin internet»,
/// el de emergencia y la pantalla «Teléfonos cercanos».
///
/// Seguridad: Nearby anuncia este teléfono (con un alias aleatorio) a
/// cualquiera que esté cerca, así que NUNCA se enciende solo: siempre hay un
/// toque explícito. La primera vez, además, se explica qué hace
/// ([ResultadoActivacion.faltaConsentimiento]).
///
/// Eficiencia: si la persona ya lo autorizó antes y Android mantiene los
/// permisos, reconectar es UN toque: no se muestra ningún diálogo ni se
/// navega a otra pantalla.
class ActivacionNearby {
  ActivacionNearby({
    required this.servicio,
    required this.permisos,
    required this.db,
  });

  final NearbyCommunicationService servicio;
  final PermisosNearby permisos;
  final AyniDatabase db;

  /// La persona ya aceptó la explicación y activó Nearby alguna vez.
  Future<bool> consentido() async =>
      await db.leerEstado(DatoSync.nearbyConsentido) != null;

  /// Se puede reconectar con un solo toque y sin diálogos.
  Future<bool> reconexionDirecta() async =>
      await consentido() && await permisos.yaConcedidos();

  /// [conConsentimiento]: la persona acaba de aceptar la explicación.
  Future<ResultadoActivacion> activar({bool conConsentimiento = false}) async {
    if (servicio.estado.activo) return ResultadoActivacion.yaActivo;
    if (!conConsentimiento && !await consentido()) {
      return ResultadoActivacion.faltaConsentimiento;
    }
    // Solo se muestra el diálogo de Android si falta algo.
    if (!await permisos.yaConcedidos()) {
      final r = await permisos.solicitar();
      if (!r.concedidos) {
        return r.bloqueados
            ? ResultadoActivacion.permisosBloqueados
            : ResultadoActivacion.sinPermisos;
      }
    }
    if (conConsentimiento) {
      await db.guardarEstado(
        DatoSync.nearbyConsentido,
        DateTime.now().toUtc().toIso8601String(),
        DateTime.now(),
      );
    }
    try {
      await servicio.iniciar();
    } catch (_) {
      // El servicio deja el texto en `estado.error`.
      return ResultadoActivacion.error;
    }
    return ResultadoActivacion.activado;
  }

  Future<void> desactivar() => servicio.detener();
}
