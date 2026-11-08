import '../../../core/sync/cola_offline.dart';
import '../../community/domain/catalogo.dart';
import '../../familia/data/familia_database.dart';
import '../../familia/data/familia_repository.dart';
import '../domain/aviso_busqueda.dart';

/// Puente entre «Mi familia» (base cifrada propia, sin red) y la cola
/// offline de la base principal. Es el ÚNICO punto por el que datos de un
/// integrante pueden salir del teléfono, y solo la ficha autorizada.
///
/// Las dos bases son independientes (no hay transacción común). El orden
/// está elegido para que un fallo a mitad deje un estado recuperable:
/// - publicar: aviso en borrador → SOS en la cola → vincular. Si el SOS no
///   se pudo encolar, el borrador se cancela (y se revoca su autorización).
/// - cerrar: primero la cola (retirar o resolver) y después el aviso. Si la
///   cola falla, el aviso sigue abierto y se puede reintentar.
class BusquedaService {
  BusquedaService({required this.familia, required this.cola});
  final FamiliaRepository familia;
  final ColaOffline cola;

  Future<SolicitudBusqueda> publicarAviso({
    required String miembroId,
    required Set<CampoCompartible> campos,
    required String autorId,
    required double lat,
    required double lng,
    String? emergenciaId,
    int radioM = radioMinimoAvisoM,
  }) async {
    final s = await familia.crearSolicitud(
      miembroId: miembroId,
      campos: campos,
    );
    final aviso = componerAviso(FamiliaRepository.fichaDe(s));
    final String pubId;
    try {
      pubId = await cola.crearSos(
        autorId: autorId,
        categoria: categoriaDesaparecido,
        titulo: aviso.titulo,
        descripcion: aviso.descripcion,
        lat: lat,
        lng: lng,
        urgencia: 3,
        emergenciaId: emergenciaId,
        radioM: radioM < radioMinimoAvisoM ? radioMinimoAvisoM : radioM,
      );
    } catch (_) {
      await familia.cerrarSolicitud(s.id, encontrada: false);
      rethrow;
    }
    await familia.vincularPublicacion(s.id, pubId);
    return (await familia.solicitudAbierta(miembroId))!;
  }

  /// «Ya apareció» ([encontrada]) o «Cancelar aviso». Si el SOS todavía no
  /// salió del teléfono se retira de la cola y no llega a publicarse; si ya
  /// salió, se encola el cambio de estado a `resuelta`.
  /// Devuelve true si se retiró sin haber salido.
  Future<bool> cerrarAviso(
    SolicitudBusqueda s, {
    required String autorId,
    required bool encontrada,
  }) async {
    var retirado = false;
    final pub = s.publicacionId;
    if (pub != null) {
      retirado = await cola.retirarSosNoEnviado(autorId: autorId, id: pub);
      if (!retirado) {
        await cola.cambiarEstado(
          autorId: autorId,
          publicacionId: pub,
          estado: 'resuelta',
        );
      }
    }
    await familia.cerrarSolicitud(s.id, encontrada: encontrada);
    return retirado;
  }
}
