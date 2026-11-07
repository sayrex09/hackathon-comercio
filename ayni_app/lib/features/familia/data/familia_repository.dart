import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/cifrado.dart';
import 'familia_database.dart';

/// Registro familiar privado. A propósito NO importa Supabase ni el motor de
/// sincronización: no hay ningún camino de código que envíe estos datos a la
/// red (lo comprueba test/familia/familia_aislamiento_test.dart).
class FamiliaRepository {
  FamiliaRepository(this._db, {DateTime Function()? reloj, Uuid? uuid})
    : _reloj = reloj ?? DateTime.now,
      _uuid = uuid ?? const Uuid();

  final FamiliaDatabase _db;
  final DateTime Function() _reloj;
  final Uuid _uuid;

  // ---- miembros ----------------------------------------------------------

  Stream<List<Miembro>> vigilarMiembros() => (_db.select(
    _db.familiaMiembros,
  )..orderBy([(t) => OrderingTerm.asc(t.creadoEn)])).watch();

  Future<List<Miembro>> miembros() => (_db.select(
    _db.familiaMiembros,
  )..orderBy([(t) => OrderingTerm.asc(t.creadoEn)])).get();

  Future<String> agregarMiembro({
    required String nombre,
    String? parentesco,
    int? anioNacimiento,
    String? grupoSanguineo,
    String? condicionesMedicas,
    String? medicacion,
    String? notas,
  }) async {
    final limpio = nombre.trim();
    if (limpio.isEmpty) throw ArgumentError('El nombre es obligatorio');
    final ahora = _reloj();
    final id = _uuid.v4();
    await _db
        .into(_db.familiaMiembros)
        .insert(
          FamiliaMiembrosCompanion.insert(
            id: id,
            nombre: limpio,
            parentesco: Value(_nulo(parentesco)),
            anioNacimiento: Value(anioNacimiento),
            grupoSanguineo: Value(_nulo(grupoSanguineo)),
            condicionesMedicas: Value(_nulo(condicionesMedicas)),
            medicacion: Value(_nulo(medicacion)),
            notas: Value(_nulo(notas)),
            creadoEn: ahora,
            actualizadoEn: ahora,
          ),
        );
    return id;
  }

  Future<void> actualizarMiembro(Miembro m) => _db
      .update(_db.familiaMiembros)
      .replace(m.copyWith(actualizadoEn: _reloj()));

  /// Borra al integrante con sus contactos y su perfil de búsqueda (cascada).
  /// `secure_delete` sobrescribe las páginas liberadas.
  Future<void> eliminarMiembro(String id) =>
      (_db.delete(_db.familiaMiembros)..where((t) => t.id.equals(id))).go();

  // ---- contactos ---------------------------------------------------------

  Future<List<ContactoEmergencia>> contactos({String? miembroId}) {
    final q = _db.select(_db.contactosEmergencia)
      ..orderBy([(t) => OrderingTerm.asc(t.prioridad)]);
    if (miembroId != null) q.where((t) => t.miembroId.equals(miembroId));
    return q.get();
  }

  Future<String> agregarContacto({
    String? miembroId,
    required String nombre,
    required String telefono,
    String? relacion,
    int prioridad = 1,
  }) async {
    final tel = telefono.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\+?\d{3,15}$').hasMatch(tel)) {
      throw ArgumentError('Teléfono inválido');
    }
    final id = _uuid.v4();
    await _db
        .into(_db.contactosEmergencia)
        .insert(
          ContactosEmergenciaCompanion.insert(
            id: id,
            miembroId: Value(miembroId),
            nombre: nombre.trim(),
            telefono: tel,
            relacion: Value(_nulo(relacion)),
            prioridad: Value(prioridad),
            creadoEn: _reloj(),
          ),
        );
    return id;
  }

  Future<void> eliminarContacto(String id) =>
      (_db.delete(_db.contactosEmergencia)..where((t) => t.id.equals(id))).go();

  // ---- perfiles de búsqueda ---------------------------------------------

  Future<PerfilBusqueda?> perfilBusqueda(String miembroId) => (_db.select(
    _db.perfilesBusqueda,
  )..where((t) => t.miembroId.equals(miembroId))).getSingleOrNull();

  Future<void> guardarPerfilBusqueda({
    required String miembroId,
    String? descripcionFisica,
    int? estaturaCm,
    String? senasParticulares,
    String? ropaHabitual,
    String? lugaresFrecuentes,
    Set<CampoCompartible> autorizados = const {CampoCompartible.nombre},
  }) => _db
      .into(_db.perfilesBusqueda)
      .insertOnConflictUpdate(
        PerfilesBusquedaCompanion.insert(
          miembroId: miembroId,
          descripcionFisica: Value(_nulo(descripcionFisica)),
          estaturaCm: Value(estaturaCm),
          senasParticulares: Value(_nulo(senasParticulares)),
          ropaHabitual: Value(_nulo(ropaHabitual)),
          lugaresFrecuentes: Value(_nulo(lugaresFrecuentes)),
          camposAutorizados: Value(autorizados.map((c) => c.name).join(',')),
          actualizadoEn: _reloj(),
        ),
      );

  /// Ficha para una alerta de búsqueda con SOLO los campos autorizados.
  /// No envía nada: la usará la búsqueda colaborativa (paso posterior), que
  /// deberá pedir confirmación explícita antes de compartirla.
  Future<Map<String, Object>> fichaCompartible(String miembroId) async {
    final m = await (_db.select(
      _db.familiaMiembros,
    )..where((t) => t.id.equals(miembroId))).getSingle();
    final p = await perfilBusqueda(miembroId);
    final permitidos = (p?.camposAutorizados ?? 'nombre')
        .split(',')
        .map((n) => CampoCompartible.values.where((c) => c.name == n))
        .expand((e) => e)
        .toSet();
    final ficha = <String, Object>{};
    void poner(CampoCompartible c, Object? v) {
      if (permitidos.contains(c) && v != null) ficha[c.name] = v;
    }

    poner(CampoCompartible.nombre, m.nombre);
    poner(
      CampoCompartible.edad,
      m.anioNacimiento == null ? null : _reloj().year - m.anioNacimiento!,
    );
    poner(CampoCompartible.condicionesMedicas, m.condicionesMedicas);
    poner(CampoCompartible.descripcionFisica, p?.descripcionFisica);
    poner(CampoCompartible.estatura, p?.estaturaCm);
    poner(CampoCompartible.senasParticulares, p?.senasParticulares);
    poner(CampoCompartible.ropaHabitual, p?.ropaHabitual);
    poner(CampoCompartible.lugaresFrecuentes, p?.lugaresFrecuentes);
    return ficha;
  }

  // ---- borrado total -----------------------------------------------------

  /// Elimina TODO "Mi familia": cierra la base, borra el archivo (y WAL/SHM)
  /// y destruye la clave. Sin clave, cualquier copia residual es ilegible.
  static Future<void> borrarTodo({
    required FamiliaDatabase db,
    required File archivo,
    required AlmacenClaves almacen,
  }) async {
    await db.close();
    await borrarArchivosBase(archivo);
    await almacen.borrar(nombreClaveFamilia);
  }

  static String? _nulo(String? s) {
    final t = s?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}
