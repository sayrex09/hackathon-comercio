import 'dart:convert';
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

  Future<void> actualizarMiembro(Miembro m) {
    final limpio = m.nombre.trim();
    if (limpio.isEmpty) throw ArgumentError('El nombre es obligatorio');
    return _db
        .update(_db.familiaMiembros)
        .replace(m.copyWith(nombre: limpio, actualizadoEn: _reloj()));
  }

  Future<Miembro?> miembro(String id) => (_db.select(
    _db.familiaMiembros,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Miembro?> vigilarMiembro(String id) => (_db.select(
    _db.familiaMiembros,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Borra al integrante con sus contactos y su perfil de búsqueda. Se
  /// borran explícitamente (además de la cascada de la FK) para no depender
  /// de `pragma foreign_keys`. `secure_delete` sobrescribe las páginas.
  Future<void> eliminarMiembro(String id) => _db.transaction(() async {
    await (_db.delete(
      _db.contactosEmergencia,
    )..where((t) => t.miembroId.equals(id))).go();
    await (_db.delete(
      _db.perfilesBusqueda,
    )..where((t) => t.miembroId.equals(id))).go();
    await (_db.delete(
      _db.solicitudesBusqueda,
    )..where((t) => t.miembroId.equals(id))).go();
    await (_db.delete(
      _db.autorizacionesCompartir,
    )..where((t) => t.miembroId.equals(id))).go();
    await (_db.delete(_db.familiaMiembros)..where((t) => t.id.equals(id))).go();
  });

  // ---- contactos ---------------------------------------------------------

  Future<List<ContactoEmergencia>> contactos({String? miembroId}) {
    final q = _db.select(_db.contactosEmergencia)
      ..orderBy([(t) => OrderingTerm.asc(t.prioridad)]);
    if (miembroId != null) q.where((t) => t.miembroId.equals(miembroId));
    return q.get();
  }

  /// [miembroId] nulo = contactos de todo el hogar.
  Stream<List<ContactoEmergencia>> vigilarContactos({String? miembroId}) {
    final q = _db.select(_db.contactosEmergencia)
      ..where(
        (t) => miembroId == null
            ? t.miembroId.isNull()
            : t.miembroId.equals(miembroId),
      )
      ..orderBy([
        (t) => OrderingTerm.asc(t.prioridad),
        (t) => OrderingTerm.asc(t.creadoEn),
      ]);
    return q.watch();
  }

  Future<void> actualizarContacto(ContactoEmergencia c) async {
    final tel = _telefono(c.telefono);
    if (c.nombre.trim().isEmpty) {
      throw ArgumentError('El nombre es obligatorio');
    }
    await _db
        .update(_db.contactosEmergencia)
        .replace(c.copyWith(nombre: c.nombre.trim(), telefono: tel));
  }

  static String _telefono(String telefono) {
    final tel = telefono.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\+?\d{3,15}$').hasMatch(tel)) {
      throw ArgumentError('Teléfono inválido');
    }
    return tel;
  }

  Future<String> agregarContacto({
    String? miembroId,
    required String nombre,
    required String telefono,
    String? relacion,
    int prioridad = 1,
  }) async {
    final tel = _telefono(telefono);
    if (nombre.trim().isEmpty) throw ArgumentError('El nombre es obligatorio');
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

  Stream<PerfilBusqueda?> vigilarPerfilBusqueda(String miembroId) =>
      (_db.select(
        _db.perfilesBusqueda,
      )..where((t) => t.miembroId.equals(miembroId))).watchSingleOrNull();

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
    final p = await perfilBusqueda(miembroId);
    return _ficha(miembroId, camposDe(p?.camposAutorizados ?? 'nombre'));
  }

  /// Todo lo que PODRÍA ir en un aviso, para mostrarlo antes de publicar.
  /// Nunca incluye datos médicos ni el nombre de un menor de edad.
  Future<Map<String, Object>> fichaPublicable(String miembroId) async {
    final m = await miembro(miembroId);
    final edad = m == null ? null : edadDe(m);
    return _ficha(miembroId, {
      ...CampoCompartible.values.where(
        (c) =>
            c != CampoCompartible.condicionesMedicas &&
            !(c == CampoCompartible.nombre && edad != null && edad < 18),
      ),
    });
  }

  static Set<CampoCompartible> camposDe(String csv) => csv
      .split(',')
      .map((n) => CampoCompartible.values.where((c) => c.name == n))
      .expand((e) => e)
      .toSet();

  /// Edad aproximada (por año de nacimiento) o null si no se registró.
  int? edadDe(Miembro m) =>
      m.anioNacimiento == null ? null : _reloj().year - m.anioNacimiento!;

  Future<Map<String, Object>> _ficha(
    String miembroId,
    Set<CampoCompartible> permitidos,
  ) async {
    final m = await (_db.select(
      _db.familiaMiembros,
    )..where((t) => t.id.equals(miembroId))).getSingle();
    final p = await perfilBusqueda(miembroId);
    final ficha = <String, Object>{};
    void poner(CampoCompartible c, Object? v) {
      if (permitidos.contains(c) && v != null) ficha[c.name] = v;
    }

    poner(CampoCompartible.nombre, m.nombre);
    poner(CampoCompartible.edad, edadDe(m));
    poner(CampoCompartible.condicionesMedicas, m.condicionesMedicas);
    poner(CampoCompartible.descripcionFisica, p?.descripcionFisica);
    poner(CampoCompartible.estatura, p?.estaturaCm);
    poner(CampoCompartible.senasParticulares, p?.senasParticulares);
    poner(CampoCompartible.ropaHabitual, p?.ropaHabitual);
    poner(CampoCompartible.lugaresFrecuentes, p?.lugaresFrecuentes);
    return ficha;
  }

  // ---- avisos de búsqueda (persona desaparecida) -------------------------

  /// Prepara un aviso de búsqueda: registra el consentimiento (qué campos,
  /// para qué y cuándo) y guarda la ficha EXACTA que se podrá publicar.
  /// Queda en `borrador` hasta que la capa de búsqueda la publique y llame
  /// a [vincularPublicacion]. Reglas que no dependen de la UI:
  /// - los datos médicos nunca entran en un aviso público;
  /// - el nombre de un menor de edad no se publica (que lo difunda la
  ///   Policía, 105);
  /// - solo un aviso abierto (borrador/activa) por integrante.
  Future<SolicitudBusqueda> crearSolicitud({
    required String miembroId,
    required Set<CampoCompartible> campos,
  }) async {
    if (campos.contains(CampoCompartible.condicionesMedicas)) {
      throw ArgumentError('Los datos médicos no se publican en un aviso.');
    }
    final m = await miembro(miembroId);
    if (m == null) throw ArgumentError('Integrante inexistente');
    final edad = edadDe(m);
    if (campos.contains(CampoCompartible.nombre) && edad != null && edad < 18) {
      throw ArgumentError(
        'El nombre de un menor no se publica. Avisa a la Policía (105).',
      );
    }
    if (await solicitudAbierta(miembroId) != null) {
      throw StateError('Ya hay un aviso abierto para este integrante.');
    }
    final ficha = await _ficha(miembroId, campos);
    if (ficha.isEmpty) {
      throw ArgumentError('Elige al menos un dato con contenido.');
    }
    final ahora = _reloj();
    final autorizacionId = _uuid.v4();
    final solicitud = SolicitudBusqueda(
      id: _uuid.v4(),
      miembroId: miembroId,
      estado: 'borrador',
      fichaJson: jsonEncode(ficha),
      autorizacionId: autorizacionId,
      creadaEn: ahora,
    );
    await _db.transaction(() async {
      await _db
          .into(_db.autorizacionesCompartir)
          .insert(
            AutorizacionesCompartirCompanion.insert(
              id: autorizacionId,
              miembroId: miembroId,
              finalidad: 'aviso_busqueda',
              campos: (campos.map((c) => c.name).toList()..sort()).join(','),
              otorgadaEn: ahora,
            ),
          );
      await _db.into(_db.solicitudesBusqueda).insert(solicitud);
    });
    return solicitud;
  }

  /// La ficha guardada al crear el aviso (lo único que puede salir).
  static Map<String, Object> fichaDe(SolicitudBusqueda s) =>
      (jsonDecode(s.fichaJson) as Map<String, dynamic>).cast<String, Object>();

  Future<void> vincularPublicacion(String solicitudId, String publicacionId) =>
      (_db.update(_db.solicitudesBusqueda)..where(
            (t) => t.id.equals(solicitudId) & t.estado.equals('borrador'),
          ))
          .write(
            SolicitudesBusquedaCompanion(
              estado: const Value('activa'),
              publicacionId: Value(publicacionId),
            ),
          );

  /// Cierra el aviso (`encontrada` o `cancelada`) y revoca su autorización.
  Future<void> cerrarSolicitud(String solicitudId, {required bool encontrada}) {
    final ahora = _reloj();
    return _db.transaction(() async {
      final s = await (_db.select(
        _db.solicitudesBusqueda,
      )..where((t) => t.id.equals(solicitudId))).getSingleOrNull();
      if (s == null || !_abierta(s.estado)) return;
      await (_db.update(
        _db.solicitudesBusqueda,
      )..where((t) => t.id.equals(solicitudId))).write(
        SolicitudesBusquedaCompanion(
          estado: Value(encontrada ? 'encontrada' : 'cancelada'),
          cerradaEn: Value(ahora),
        ),
      );
      await (_db.update(_db.autorizacionesCompartir)..where(
            (t) => t.id.equals(s.autorizacionId) & t.revocadaEn.isNull(),
          ))
          .write(AutorizacionesCompartirCompanion(revocadaEn: Value(ahora)));
    });
  }

  static bool _abierta(String estado) =>
      estado == 'borrador' || estado == 'activa';

  Future<SolicitudBusqueda?> solicitudAbierta(String miembroId) =>
      (_db.select(_db.solicitudesBusqueda)
            ..where(
              (t) =>
                  t.miembroId.equals(miembroId) &
                  t.estado.isIn(const ['borrador', 'activa']),
            )
            ..limit(1))
          .getSingleOrNull();

  Stream<SolicitudBusqueda?> vigilarSolicitudAbierta(String miembroId) =>
      (_db.select(_db.solicitudesBusqueda)
            ..where(
              (t) =>
                  t.miembroId.equals(miembroId) &
                  t.estado.isIn(const ['borrador', 'activa']),
            )
            ..limit(1))
          .watchSingleOrNull();

  Future<List<AutorizacionCompartir>> autorizaciones(String miembroId) =>
      (_db.select(_db.autorizacionesCompartir)
            ..where((t) => t.miembroId.equals(miembroId))
            ..orderBy([(t) => OrderingTerm.asc(t.otorgadaEn)]))
          .get();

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
