import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/db/cifrado.dart';
import '../data/familia_almacen.dart';
import '../data/familia_database.dart';
import '../data/familia_repository.dart';
import '../data/selector_foto.dart';

/// Base "Mi familia" abierta. Se abre de forma perezosa (solo al entrar en
/// la sección) y queda abierta mientras viva la app. En pruebas se
/// sobreescribe con una base en memoria.
class FamiliaAbierta {
  const FamiliaAbierta({
    required this.db,
    required this.reiniciada,
    this.archivo,
    this.almacen,
    this.cifrada = false,
  });
  final FamiliaDatabase db;

  /// true solo si la base se abrió con [abrirFamiliaDatabase], que se niega
  /// a abrir si SQLite no cifra (comprueba `sqlite3mc_version()` y la clave).
  /// Las bases en memoria de las pruebas NO están cifradas: false.
  final bool cifrada;

  /// La clave no estaba pero sí el archivo: se recreó vacía.
  final bool reiniciada;

  /// Para el borrado total (null en pruebas en memoria).
  final File? archivo;
  final AlmacenClaves? almacen;
}

final familiaAbiertaProvider = FutureProvider<FamiliaAbierta>((ref) async {
  final r = await abrirFamiliaDeLaApp();
  ref.onDispose(r.db.close);
  return FamiliaAbierta(
    db: r.db,
    reiniciada: r.reiniciada,
    archivo: await archivoFamilia(),
    almacen: almacenFamilia(),
    cifrada: true,
  );
});

final familiaRepositorioProvider = FutureProvider<FamiliaRepository>(
  (ref) async =>
      FamiliaRepository((await ref.watch(familiaAbiertaProvider.future)).db),
);

final miembrosProvider = StreamProvider<List<Miembro>>((ref) async* {
  final repo = await ref.watch(familiaRepositorioProvider.future);
  yield* repo.vigilarMiembros();
});

final miembroProvider = StreamProvider.family<Miembro?, String>((
  ref,
  id,
) async* {
  final repo = await ref.watch(familiaRepositorioProvider.future);
  yield* repo.vigilarMiembro(id);
});

final perfilBusquedaProvider = StreamProvider.family<PerfilBusqueda?, String>((
  ref,
  miembroId,
) async* {
  final repo = await ref.watch(familiaRepositorioProvider.future);
  yield* repo.vigilarPerfilBusqueda(miembroId);
});

/// Aviso abierto (borrador/activa) de un integrante, o null.
final avisoAbiertoProvider = StreamProvider.family<SolicitudBusqueda?, String>((
  ref,
  miembroId,
) async* {
  final repo = await ref.watch(familiaRepositorioProvider.future);
  yield* repo.vigilarSolicitudAbierta(miembroId);
});

/// Contactos de un integrante o, con `null`, de todo el hogar.
final contactosProvider =
    StreamProvider.family<List<ContactoEmergencia>, String?>((
      ref,
      miembroId,
    ) async* {
      final repo = await ref.watch(familiaRepositorioProvider.future);
      yield* repo.vigilarContactos(miembroId: miembroId);
    });

/// Borra TODO "Mi familia" (archivo + clave) y vuelve a abrir una vacía.
Future<void> borrarTodaLaFamilia(WidgetRef ref) async {
  final f = await ref.read(familiaAbiertaProvider.future);
  if (f.archivo == null || f.almacen == null) {
    throw StateError('Borrado total no disponible en esta base');
  }
  await FamiliaRepository.borrarTodo(
    db: f.db,
    archivo: f.archivo!,
    almacen: f.almacen!,
  );
  ref.invalidate(familiaAbiertaProvider);
}

/// Foto de referencia de un integrante (bytes dentro de la base cifrada).
final fotoFamiliarProvider = StreamProvider.family<Uint8List?, String>((
  ref,
  id,
) async* {
  final repo = await ref.watch(familiaRepositorioProvider.future);
  yield* repo.vigilarFoto(id);
});

/// Reporte de búsqueda más reciente de un integrante (abierto o cerrado).
final ultimoReporteProvider = StreamProvider.family<SolicitudBusqueda?, String>(
  (ref, id) async* {
    final repo = await ref.watch(familiaRepositorioProvider.future);
    yield* repo.vigilarUltimaSolicitud(id);
  },
);

/// Cámara/galería. En pruebas se sustituye por uno falso.
final selectorFotoProvider = Provider<SelectorFoto>(
  (_) => elegirFotoDelSistema,
);
