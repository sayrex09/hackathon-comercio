import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import '../db/ayni_database.dart';
import '../db/db_providers.dart';
import '../supabase/supabase_providers.dart';
import 'api_remota.dart';
import 'api_supabase.dart';
import 'cola_offline.dart';
import 'modo.dart';
import 'sync_engine.dart';

/// Ubicación de referencia mientras no haya GPS en la app (misma que
/// `UBICACION_DEMO` de la PWA, src/lib/geo.ts).
const ubicacionDemo = Ubicacion(-12.1196, -77.03);

/// Lo que dice el sistema operativo sobre la red. Es solo una pista: el
/// motor confirma con una petición real a Supabase.
abstract interface class FuenteRed {
  Future<bool> hayRed();
  Stream<bool> get cambios;
}

class FuenteRedSistema implements FuenteRed {
  final _c = Connectivity();

  static bool _algunaRed(List<ConnectivityResult> r) =>
      r.any((x) => x != ConnectivityResult.none);

  @override
  Future<bool> hayRed() async => _algunaRed(await _c.checkConnectivity());

  @override
  Stream<bool> get cambios => _c.onConnectivityChanged.map(_algunaRed);
}

final fuenteRedProvider = Provider<FuenteRed>((_) => FuenteRedSistema());

final apiRemotaProvider = Provider<ApiRemota>(
  (ref) => ApiSupabase(
    cliente: ref.watch(supabaseClientProvider),
    url: AyniEnv.supabaseUrl,
    clavePublicable: AyniEnv.supabaseAnonKey,
  ),
);

final colaOfflineProvider = Provider<ColaOffline>(
  (ref) => ColaOffline(ref.watch(ayniDatabaseProvider)),
);

/// Intervalo de sincronización en primer plano.
final intervaloSyncProvider = Provider<Duration>(
  (_) => const Duration(minutes: 1),
);

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final db = ref.watch(ayniDatabaseProvider);
  // 10 km = radio máximo elegible en la app (igual que la PWA).
  final motor = SyncEngine(
    db: db,
    api: ref.watch(apiRemotaProvider),
    radioDescargaM: 10000,
  );
  final red = ref.watch(fuenteRedProvider);
  StreamSubscription<bool>? sub;
  Timer? timer;
  var vivo = true;

  Future<void> arrancar() async {
    await motor.iniciar();
    if (await db.leerEstado(DatoSync.ubicacionRef) == null) {
      await motor.fijarUbicacion(ubicacionDemo);
    }
    if (!vivo) return;
    motor.notificarRedDelSistema(hayRed: await red.hayRed());
    if (!vivo) return;
    sub = red.cambios.listen((h) => motor.notificarRedDelSistema(hayRed: h));
    timer = Timer.periodic(
      ref.read(intervaloSyncProvider),
      (_) => motor.sincronizar(),
    );
  }

  unawaited(arrancar());
  ref.onDispose(() {
    vivo = false;
    timer?.cancel();
    unawaited(sub?.cancel());
    unawaited(motor.cerrar());
  });
  return motor;
});

final modoProvider = StreamProvider<ModoOperacion>((ref) {
  final motor = ref.watch(syncEngineProvider);
  return Stream.multi((c) {
    c.add(motor.modo);
    final s = motor.cambios.listen(c.add, onError: c.addError);
    c.onCancel = s.cancel;
  });
});

final pendientesProvider = StreamProvider<int>(
  (ref) => ref.watch(ayniDatabaseProvider).vigilarPendientes(),
);

final fallidasProvider = StreamProvider<int>(
  (ref) => ref.watch(ayniDatabaseProvider).vigilarFallidas(),
);

/// Publicaciones propias guardadas en este teléfono (enviadas o pendientes).
final misPublicacionesProvider = StreamProvider<List<PublicacionLocal>>((ref) {
  final db = ref.watch(ayniDatabaseProvider);
  return (db.select(db.publicaciones)
        ..where((p) => p.esMia.equals(true))
        ..orderBy([(p) => OrderingTerm.desc(p.creadoEn)]))
      .watch();
});
