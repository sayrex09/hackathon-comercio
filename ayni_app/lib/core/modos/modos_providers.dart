import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/db_providers.dart';
import '../sync/sync_providers.dart';
import 'modo_app.dart';
import 'planificador_sync.dart';

/// Normal / sin internet / emergencia declarada. Ver [ModoApp].
final modoAppProvider = Provider<ModoApp>(
  (ref) => modoAppDe(ref.watch(modoProvider).value),
);

/// La app está visible. Lo actualiza `AyniApp` con un AppLifecycleListener.
final primerPlanoProvider = NotifierProvider<PrimerPlano, bool>(
  PrimerPlano.new,
);

class PrimerPlano extends Notifier<bool> {
  @override
  bool build() => true;

  void cambiar(bool visible) {
    if (visible == state) return;
    state = visible;
  }
}

final sosPendientesProvider = StreamProvider<int>(
  (ref) => ref.watch(ayniDatabaseProvider).vigilarSosPendientes(),
);

final politicaEnergiaProvider = Provider<PoliticaEnergia>(
  (ref) => politicaPara(
    modo: ref.watch(modoAppProvider),
    enPrimerPlano: ref.watch(primerPlanoProvider),
    // Mientras se lee la base se asume que puede haber un SOS: mejor
    // sincronizar de más un instante que retrasar un SOS.
    sosPendientes: ref.watch(sosPendientesProvider).value ?? 1,
  ),
);

/// Sync periódica según [politicaEnergiaProvider]. Reemplaza al
/// `Timer.periodic` fijo de 1 minuto. Hay que mantenerlo vivo (lo observa
/// `AyniApp`).
final planificadorSyncProvider = Provider<PlanificadorSync>((ref) {
  final motor = ref.watch(syncEngineProvider);
  final p = PlanificadorSync(() => motor.sincronizar());
  p.actualizar(ref.read(politicaEnergiaProvider).intervaloSync);
  ref.listen(
    politicaEnergiaProvider,
    (_, nueva) => p.actualizar(nueva.intervaloSync),
  );
  // Al volver al frente se sincroniza en el acto (no se espera al timer).
  ref.listen(primerPlanoProvider, (antes, ahora) {
    if (antes == false && ahora) p.ahora();
  });
  ref.onDispose(p.cerrar);
  return p;
});
