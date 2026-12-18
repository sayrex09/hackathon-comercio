import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/db_providers.dart';
import 'activacion_nearby.dart';
import 'almacen_nearby.dart';
import 'nearby_communication_service.dart';
import 'permisos_nearby.dart';
import 'transporte_nearby.dart';
import 'transporte_nearby_connections.dart';

/// Transporte real (plugin). En tests se sobrescribe con uno falso.
final transporteNearbyProvider = Provider<TransporteNearby>(
  (_) => TransporteNearbyConnections(),
);

final permisosNearbyProvider = Provider<PermisosNearby>(
  (_) => const PermisosNearbyAndroid(),
);

final almacenNearbyProvider = Provider<AlmacenNearby>(
  (ref) => AlmacenNearby(ref.watch(ayniDatabaseProvider)),
);

final nearbyServiceProvider = Provider<NearbyCommunicationService>((ref) {
  final s = NearbyCommunicationService(
    transporte: ref.watch(transporteNearbyProvider),
    almacen: ref.watch(almacenNearbyProvider),
  );
  ref.onDispose(() async {
    // Al salir de la app no se queda anunciando en segundo plano.
    if (s.estado.activo) await s.detener();
    await s.cerrar();
  });
  return s;
});

final activacionNearbyProvider = Provider<ActivacionNearby>(
  (ref) => ActivacionNearby(
    servicio: ref.watch(nearbyServiceProvider),
    permisos: ref.watch(permisosNearbyProvider),
    db: ref.watch(ayniDatabaseProvider),
  ),
);

/// ¿Reconectar Nearby es un solo toque? Se recalcula al cambiar el estado de
/// Nearby (p. ej. tras la primera activación).
final reconexionDirectaProvider = FutureProvider<bool>((ref) {
  ref.watch(estadoNearbyProvider.select((e) => e.value?.activo));
  return ref.watch(activacionNearbyProvider).reconexionDirecta();
});

final estadoNearbyProvider = StreamProvider<EstadoNearby>((ref) async* {
  final s = ref.watch(nearbyServiceProvider);
  yield s.estado;
  yield* s.estados;
});

final entrantesNearbyProvider = StreamProvider(
  (ref) => ref.watch(almacenNearbyProvider).vigilarEntrantes(DateTime.now),
);

final salientesNearbyProvider = StreamProvider(
  (ref) => ref.watch(almacenNearbyProvider).vigilarSalientes(),
);
