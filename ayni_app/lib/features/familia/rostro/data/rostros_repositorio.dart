import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../data/familia_database.dart';
import '../domain/vector_facial.dart';

/// Versión vigente del texto de «Activar reconocimiento facial».
const versionConsentimientoRostro = 1;

/// Muestras del rostro y el interruptor, dentro de la base cifrada de Mi
/// familia. `miembroId` nulo = «Mi rostro».
class RostrosRepositorio {
  RostrosRepositorio(this._db, {DateTime Function()? reloj})
    : _reloj = reloj ?? DateTime.now;

  final FamiliaDatabase _db;
  final DateTime Function() _reloj;
  static const _uuid = Uuid();

  // ---- interruptor ---------------------------------------------------------

  Stream<bool> vigilarActivo() =>
      _db.select(_db.ajustesRostro).watch().map((filas) => filas.isNotEmpty);

  Future<bool> activo() async =>
      (await _db.select(_db.ajustesRostro).get()).isNotEmpty;

  Future<void> activar({
    int versionConsentimiento = versionConsentimientoRostro,
  }) => _db
      .into(_db.ajustesRostro)
      .insertOnConflictUpdate(
        AjustesRostroCompanion.insert(
          id: const Value(1),
          versionConsentimiento: versionConsentimiento,
          activadoEn: _reloj(),
        ),
      );

  /// Apaga el reconocimiento y borra TODAS las muestras (familia y propias).
  Future<void> desactivar() => _db.transaction(() async {
    await _db.delete(_db.muestrasRostro).go();
    await _db.delete(_db.ajustesRostro).go();
  });

  // ---- muestras ------------------------------------------------------------

  Expression<bool> _de(MuestrasRostro t, String? miembroId) =>
      miembroId == null ? t.miembroId.isNull() : t.miembroId.equals(miembroId);

  /// Reemplaza las muestras de [miembroId] (o las propias, con `null`).
  /// Exige el interruptor encendido y vectores válidos.
  Future<void> guardarMuestras(
    String? miembroId,
    List<List<double>> vectores,
  ) => _db.transaction(() async {
    if (!await activo()) {
      throw StateError('El reconocimiento facial está apagado');
    }
    if (vectores.isEmpty || !vectores.every(vectorValido)) {
      throw ArgumentError('Muestras de rostro inválidas');
    }
    if (miembroId != null) {
      final m = await (_db.select(
        _db.familiaMiembros,
      )..where((t) => t.id.equals(miembroId))).getSingleOrNull();
      if (m == null) throw ArgumentError('Familiar no encontrado');
    }
    await (_db.delete(
      _db.muestrasRostro,
    )..where((t) => _de(t, miembroId))).go();
    final ahora = _reloj();
    for (final v in vectores) {
      await _db
          .into(_db.muestrasRostro)
          .insert(
            MuestrasRostroCompanion.insert(
              id: _uuid.v4(),
              miembroId: Value(miembroId),
              modelo: modeloRostro,
              vector: vectorABytes(v),
              creadaEn: ahora,
            ),
          );
    }
  });

  Future<void> borrarMuestras(String? miembroId) =>
      (_db.delete(_db.muestrasRostro)..where((t) => _de(t, miembroId))).go();

  /// Muestras del modelo actual de [miembroId] (o las propias).
  Future<List<Float32List>> muestras(String? miembroId) async {
    final filas = await (_db.select(
      _db.muestrasRostro,
    )..where((t) => _de(t, miembroId) & t.modelo.equals(modeloRostro))).get();
    return [for (final f in filas) vectorDeBytes(f.vector)];
  }

  Stream<int> vigilarCantidad(String? miembroId) =>
      (_db.select(_db.muestrasRostro)
            ..where((t) => _de(t, miembroId) & t.modelo.equals(modeloRostro)))
          .watch()
          .map((f) => f.length);

  /// Familiar → cuántas muestras tiene (solo los que tienen alguna).
  Stream<Map<String, int>> vigilarCantidadesFamilia() =>
      (_db.select(_db.muestrasRostro)..where(
            (t) => t.miembroId.isNotNull() & t.modelo.equals(modeloRostro),
          ))
          .watch()
          .map((filas) {
            final n = <String, int>{};
            for (final f in filas) {
              n[f.miembroId!] = (n[f.miembroId!] ?? 0) + 1;
            }
            return n;
          });

  /// Muestras de cada familiar que tenga alguna, para «¿Es de mi familia?».
  Future<Map<Miembro, List<List<double>>>> muestrasFamilia() async {
    final filas =
        await (_db.select(_db.muestrasRostro)..where(
              (t) => t.miembroId.isNotNull() & t.modelo.equals(modeloRostro),
            ))
            .get();
    if (filas.isEmpty) return {};
    final ids = {for (final f in filas) f.miembroId!};
    final miembros = await (_db.select(
      _db.familiaMiembros,
    )..where((t) => t.id.isIn(ids))).get();
    final porId = {for (final m in miembros) m.id: m};
    final r = <Miembro, List<List<double>>>{};
    for (final f in filas) {
      final m = porId[f.miembroId];
      if (m == null) continue;
      (r[m] ??= []).add(vectorDeBytes(f.vector));
    }
    return r;
  }
}
