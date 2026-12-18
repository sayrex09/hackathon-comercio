import '../sync/modo.dart';

/// Los dos modos de Ayni, vistos desde la persona que usa la app.
///
/// - [normal]: Supabase responde. Servicios, favores, comunidad y sync.
/// - [sinInternet]: el teléfono no llega a Supabase. Todo se guarda en la
///   base cifrada y Nearby está a UN toque. NO es una emergencia.
/// - [emergencia]: un moderador la declaró en el servidor (tabla
///   `emergencias`). Se prioriza SOS y la comunicación cercana, haya o no
///   internet ahora mismo.
///
/// La única fuente de [emergencia] es `ModoOperacion.emergencia`, que solo
/// llena el servidor (o su copia en caché). Perder la red nunca la crea.
enum ModoApp { normal, sinInternet, emergencia }

ModoApp modoAppDe(ModoOperacion? m) {
  if (m == null) return ModoApp.normal;
  if (m.emergenciaDeclarada) return ModoApp.emergencia;
  if (m.offline) return ModoApp.sinInternet;
  // `desconocida` (arrancando) se trata como normal: no se alarma a nadie
  // antes de comprobar la red.
  return ModoApp.normal;
}

/// Cuánto trabajo de fondo hace la app en cada situación.
class PoliticaEnergia {
  const PoliticaEnergia({
    required this.intervaloSync,
    required this.gpsReutilizable,
  });

  /// Cada cuánto se intenta sincronizar. `null` = no hay sync periódica
  /// (se sigue sincronizando al volver la red, al volver a la app y al
  /// crear algo).
  final Duration? intervaloSync;

  /// Antigüedad máxima de una lectura GPS para reutilizarla al publicar
  /// algo que NO es un SOS (el SOS tiene su propia regla de 2 minutos).
  final Duration gpsReutilizable;

  @override
  bool operator ==(Object other) =>
      other is PoliticaEnergia &&
      other.intervaloSync == intervaloSync &&
      other.gpsReutilizable == gpsReutilizable;

  @override
  int get hashCode => Object.hash(intervaloSync, gpsReutilizable);

  @override
  String toString() =>
      'PoliticaEnergia(sync: $intervaloSync, gps: $gpsReutilizable)';
}

const intervaloSyncNormal = Duration(minutes: 1);
const intervaloSyncSinInternet = Duration(minutes: 5);
const gpsReutilizableNormal = Duration(minutes: 10);

/// Regla única y comprobable del ahorro de batería.
///
/// 1. Un SOS pendiente de enviar manda: sync cada minuto aunque no haya
///    internet o la app esté en segundo plano (mientras Android la deje
///    viva: no hay WorkManager, ver docs/ayni-2.0/modos.md).
/// 2. En segundo plano y sin SOS pendiente: sin sync periódica.
/// 3. Sin internet: cada 5 min como red de seguridad. Lo normal es que
///    despierte antes: el aviso del sistema de «volvió la red» sincroniza al
///    instante.
/// 4. Con internet (normal o emergencia): cada minuto, como hasta ahora.
PoliticaEnergia politicaPara({
  required ModoApp modo,
  required bool enPrimerPlano,
  required int sosPendientes,
}) {
  final Duration? sync;
  if (sosPendientes > 0) {
    sync = intervaloSyncNormal;
  } else if (!enPrimerPlano) {
    sync = null;
  } else if (modo == ModoApp.sinInternet) {
    sync = intervaloSyncSinInternet;
  } else {
    sync = intervaloSyncNormal;
  }
  return PoliticaEnergia(
    intervaloSync: sync,
    gpsReutilizable: gpsReutilizableNormal,
  );
}
