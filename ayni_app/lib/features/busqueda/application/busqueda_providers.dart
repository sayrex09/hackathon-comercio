import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../community/application/comunidad_providers.dart';
import '../../familia/application/familia_providers.dart';
import '../../familia/data/familia_database.dart';
import 'busqueda_service.dart';

final busquedaServiceProvider = FutureProvider<BusquedaService>(
  (ref) async => BusquedaService(
    familia: await ref.watch(familiaRepositorioProvider.future),
    cola: ref.watch(colaOfflineProvider),
  ),
);

/// Aviso abierto (borrador/activa) de un integrante, o null.
final avisoAbiertoProvider = StreamProvider.family<SolicitudBusqueda?, String>((
  ref,
  miembroId,
) async* {
  final repo = await ref.watch(familiaRepositorioProvider.future);
  yield* repo.vigilarSolicitudAbierta(miembroId);
});

final accionesBusquedaProvider = Provider(AccionesBusqueda.new);

class AccionesBusqueda {
  AccionesBusqueda(this._ref);
  final Ref _ref;

  String _uid() {
    final uid = _ref.read(sesionProvider).value?.usuarioId;
    if (uid == null) throw const AccionError(mensajeSinSesion);
    return uid;
  }

  void _sincronizar() => unawaited(_ref.read(syncEngineProvider).sincronizar());

  Future<SolicitudBusqueda> publicar({
    required String miembroId,
    required Set<CampoCompartible> campos,
  }) async {
    final uid = _uid();
    final u = await _ref.read(ubicacionProvider.notifier).paraEnviar();
    final modo = _ref.read(modoProvider).value;
    final servicio = await _ref.read(busquedaServiceProvider.future);
    final s = await servicio.publicarAviso(
      miembroId: miembroId,
      campos: campos,
      autorId: uid,
      lat: u.lat,
      lng: u.lng,
      emergenciaId: modo?.emergencia?.id,
    );
    _sincronizar();
    return s;
  }

  Future<bool> cerrar(SolicitudBusqueda s, {required bool encontrada}) async {
    final uid = _uid();
    final servicio = await _ref.read(busquedaServiceProvider.future);
    final retirado = await servicio.cerrarAviso(
      s,
      autorId: uid,
      encontrada: encontrada,
    );
    _sincronizar();
    return retirado;
  }
}
