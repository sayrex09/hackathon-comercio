/// Diseño de la FASE FUTURA de retransmisión multisalto (mesh).
///
/// **No está implementada ni conectada.** El protocolo v1
/// (`protocolo_nearby.dart`) rechaza cualquier mensaje con `s`/`ms` ≠ 0 y el
/// servicio solo habla con el teléfono directamente conectado. Este archivo
/// fija los contratos para que la fase mesh se añada sin rehacer v1, y
/// [MeshRelayDeshabilitado] es la única implementación: nunca retransmite.
///
/// No se declarará funcional una red mesh sin pruebas reales con tres o más
/// teléfonos (decisión del paso 7).
library;

import 'protocolo_nearby.dart';

/// Reglas de retransmisión. Valores pensados para el futuro; hoy no se usan.
class PoliticaMesh {
  const PoliticaMesh({
    this.maxSaltos = 3,
    this.ttlMaximo = const Duration(hours: 6),
    this.maxMensajesTemporales = 500,
    this.maxReintentosPorVecino = 3,
    this.esperaEntreReintentos = const Duration(seconds: 30),
    this.bateriaMinimaPorcentaje = 20,
  });

  /// Límite de saltos: un mensaje con `saltos >= maxSaltos` no se reenvía.
  final int maxSaltos;
  final Duration ttlMaximo;

  /// Almacenamiento temporal acotado (se descartan los más antiguos).
  final int maxMensajesTemporales;
  final int maxReintentosPorVecino;
  final Duration esperaEntreReintentos;

  /// Por debajo de esto el teléfono deja de retransmitir (solo recibe).
  final int bateriaMinimaPorcentaje;
}

/// Lo que el motor decide hacer con un mensaje recibido.
sealed class DecisionMesh {
  const DecisionMesh();
}

/// Guardar y no reenviar (ej. v1, batería baja, límite de saltos).
class SoloEntregarLocal extends DecisionMesh {
  const SoloEntregarLocal(this.motivo);
  final MotivoNoRetransmitir motivo;
}

/// Reenviar a [vecinos] con `saltos + 1`.
class Retransmitir extends DecisionMesh {
  const Retransmitir(this.vecinos);
  final List<String> vecinos;
}

/// Descartar sin guardar (duplicado, caducado, revocado, no autorizado).
class Descartar extends DecisionMesh {
  const Descartar(this.motivo);
  final MotivoNoRetransmitir motivo;
}

enum MotivoNoRetransmitir {
  meshDeshabilitado,
  duplicado,
  caducado,
  limiteSaltos,
  revocado,
  noAutorizado,
  bateriaBaja,
}

/// Recuerda ids ya vistos para no procesar ni reenviar dos veces.
abstract interface class RegistroVistos {
  /// `true` si es la primera vez (y lo registra).
  Future<bool> registrar(String idMensaje, DateTime expira);
  Future<void> purgar(DateTime ahora);
}

/// Almacenamiento temporal de mensajes en tránsito, con reintentos por
/// vecino.
abstract interface class AlmacenTransito {
  Future<void> guardar(MensajeNearby m);
  Future<List<MensajeNearby>> pendientesPara(String vecino, DateTime ahora);
  Future<void> marcarIntento(String idMensaje, String vecino, DateTime ahora);
  Future<void> quitar(String idMensaje);
}

/// Revocaciones firmadas por el autor de la alerta. Una alerta revocada no
/// se reenvía y se borra del almacenamiento temporal.
///
/// Requisito previo de la fase mesh: firmas del autor (p. ej. Ed25519) para
/// que un intermedio no pueda revocar ni falsificar alertas ajenas. v1 no lo
/// necesita porque el origen siempre es el teléfono conectado.
abstract interface class RegistroRevocaciones {
  Future<bool> revocado(String idMensaje);
  Future<void> revocar(String idMensaje, {required String firmaAutor});
}

/// Informa si conviene retransmitir según batería/ahorro de energía.
abstract interface class EstadoEnergia {
  Future<int> porcentajeBateria();
  Future<bool> ahorroActivo();
}

/// Confirmación por salto. «Confirmado» en mesh seguirá significando solo
/// que el VECINO lo guardó; nunca que llegó a un destinatario final.
class ConfirmacionSalto {
  const ConfirmacionSalto({
    required this.idMensaje,
    required this.vecino,
    required this.resultado,
  });
  final String idMensaje;
  final String vecino;
  final ResultadoAck resultado;
}

/// Contrato del motor de retransmisión.
abstract interface class MeshRelayEngine {
  PoliticaMesh get politica;

  /// Decide qué hacer con un mensaje validado que llegó de [deVecino].
  Future<DecisionMesh> alRecibir(
    MensajeNearby m, {
    required String deVecino,
    required List<String> vecinosConectados,
    required DateTime ahora,
  });

  Future<void> alConfirmar(ConfirmacionSalto c);
}

/// Única implementación actual: la mesh está APAGADA. Todo mensaje se
/// entrega solo localmente y nunca se reenvía.
class MeshRelayDeshabilitado implements MeshRelayEngine {
  const MeshRelayDeshabilitado({this.politica = const PoliticaMesh()});

  @override
  final PoliticaMesh politica;

  @override
  Future<DecisionMesh> alRecibir(
    MensajeNearby m, {
    required String deVecino,
    required List<String> vecinosConectados,
    required DateTime ahora,
  }) async {
    if (m.caducado(ahora)) {
      return const Descartar(MotivoNoRetransmitir.caducado);
    }
    return const SoloEntregarLocal(MotivoNoRetransmitir.meshDeshabilitado);
  }

  @override
  Future<void> alConfirmar(ConfirmacionSalto c) async {}
}

/// Regla pura de límite de saltos, para la fase futura (probada hoy).
bool superaLimiteSaltos(int saltos, PoliticaMesh p) => saltos >= p.maxSaltos;
