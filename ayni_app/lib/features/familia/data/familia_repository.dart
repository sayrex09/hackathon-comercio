import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../core/db/cifrado.dart';
import 'familia_database.dart';

/// Parentescos del formulario. Un valor guardado que no esté en la lista
/// (registros anteriores con texto libre) se conserva tal cual.
const opcionesParentesco = [
  'Hijo/a',
  'Padre',
  'Madre',
  'Hermano/a',
  'Abuelo/a',
  'Nieto/a',
  'Pareja',
  'Tutor/a',
  'Otro',
];

/// Cómo contactar a un responsable del integrante.
enum ContactoHogar { telefono, familiar, ninguno }

const largoMinimoNombre = 2;
const largoMaximoNombre = 80;
const edadMaxima = 120;

/// Foto de referencia: tope tras la compresión del selector (≈ 1280 px).
const maxBytesFoto = 3 * 1024 * 1024;

/// Todo lo que edita el formulario «Agregar / Editar familiar». Los datos de
/// búsqueda extra (estatura, ropa, lugares, campos autorizados) se siguen
/// editando aparte y aquí no se tocan.
class DatosFamiliar {
  const DatosFamiliar({
    required this.nombre,
    required this.parentesco,
    this.fechaNacimiento,
    this.edadAproximada,
    this.anioNacimiento,
    this.grupoSanguineo,
    this.condicionesMedicas,
    this.medicacion,
    this.notas,
    this.descripcionFisica,
    this.senasParticulares,
    this.contacto,
    this.contactoTelefono,
    this.contactoMiembroId,
    this.fotoNueva,
    this.quitarFoto = false,
  });

  final String nombre;
  final String? parentesco;

  /// Se usa la fecha si hay; si no, la edad aproximada; si no, el año
  /// (registros de solo año, como los del formulario del Rediseño v4).
  final DateTime? fechaNacimiento;
  final int? edadAproximada;
  final int? anioNacimiento;
  final String? grupoSanguineo;
  final String? condicionesMedicas;
  final String? medicacion;
  final String? notas;
  final String? descripcionFisica;
  final String? senasParticulares;
  final ContactoHogar? contacto;
  final String? contactoTelefono;
  final String? contactoMiembroId;

  /// null = la foto no cambia (salvo que [quitarFoto]).
  final Uint8List? fotoNueva;
  final bool quitarFoto;
}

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

  // ---- formulario «Agregar / Editar familiar» ----------------------------

  /// Quita espacios de más (al inicio, al final y repetidos).
  static String limpiarNombre(String s) =>
      s.trim().replaceAll(RegExp(r'\s+'), ' ');

  /// Mensaje de error del nombre o null si es válido.
  static String? errorNombre(String nombre) {
    final n = limpiarNombre(nombre);
    if (n.isEmpty) return 'Escribe su nombre.';
    if (n.length < largoMinimoNombre) return 'El nombre es muy corto.';
    if (n.length > largoMaximoNombre) {
      return 'Máximo $largoMaximoNombre letras.';
    }
    return null;
  }

  /// Fecha o edad imposibles (futuro, antes de 1900, más de 120 años).
  static String? errorNacimiento({
    DateTime? fecha,
    int? edad,
    int? anio,
    required DateTime hoy,
  }) {
    if (anio != null) {
      final minimo = hoy.year - edadMaxima;
      if (anio < minimo || anio > hoy.year) {
        return 'Escribe un año entre $minimo y ${hoy.year}.';
      }
    }
    if (fecha != null) {
      final dia = DateTime(fecha.year, fecha.month, fecha.day);
      if (dia.isAfter(DateTime(hoy.year, hoy.month, hoy.day))) {
        return 'La fecha no puede ser futura.';
      }
      if (fecha.year < 1900) return 'Revisa el año: es muy antiguo.';
    }
    if (edad != null && (edad < 0 || edad > edadMaxima)) {
      return 'Escribe una edad entre 0 y $edadMaxima.';
    }
    return null;
  }

  /// Teléfono del contacto del hogar sin espacios ni guiones, o error.
  static String telefonoHogar(String telefono) {
    final tel = telefono.replaceAll(RegExp(r'[\s-]'), '');
    if (!RegExp(r'^\+?\d{6,15}$').hasMatch(tel)) {
      throw ArgumentError('Escribe un teléfono de 6 a 15 números.');
    }
    return tel;
  }

  static String _clave(String nombre) => limpiarNombre(nombre).toLowerCase();

  /// Otro integrante con el mismo nombre (sin distinguir mayúsculas ni
  /// espacios), para avisar antes de crear un duplicado.
  Future<Miembro?> posibleDuplicado(String nombre, {String? excluirId}) async {
    final clave = _clave(nombre);
    for (final m in await miembros()) {
      if (m.id != excluirId && _clave(m.nombre) == clave) return m;
    }
    return null;
  }

  /// Crea ([id] nulo) o actualiza un integrante con sus señas, su contacto
  /// del hogar y su foto, todo en UNA transacción: o se guarda todo o nada.
  /// Devuelve el id. Lanza [ArgumentError] con un mensaje para la persona.
  Future<String> guardarFamiliar(DatosFamiliar d, {String? id}) async {
    final ahora = _reloj();
    if (errorNombre(d.nombre) case final e?) throw ArgumentError(e);
    final parentesco = _nulo(d.parentesco);
    if (parentesco == null) throw ArgumentError('Elige el parentesco.');
    final fecha = d.fechaNacimiento;
    final edad = fecha == null ? d.edadAproximada : null;
    final anio = fecha == null && edad == null ? d.anioNacimiento : null;
    if (errorNacimiento(fecha: fecha, edad: edad, anio: anio, hoy: ahora)
        case final e?) {
      throw ArgumentError(e);
    }
    final foto = d.fotoNueva;
    if (foto != null && (foto.isEmpty || foto.length > maxBytesFoto)) {
      throw ArgumentError('La foto es muy pesada. Prueba con otra.');
    }
    String? telefono;
    String? otro;
    switch (d.contacto) {
      case ContactoHogar.telefono:
        telefono = telefonoHogar(d.contactoTelefono ?? '');
      case ContactoHogar.familiar:
        otro = d.contactoMiembroId;
        if (otro == null) throw ArgumentError('Elige al familiar de contacto.');
      case ContactoHogar.ninguno || null:
        break;
    }
    final nuevoId = id ?? _uuid.v4();
    final fila = FamiliaMiembrosCompanion(
      nombre: Value(limpiarNombre(d.nombre)),
      parentesco: Value(parentesco),
      fechaNacimiento: Value(fecha),
      nacimientoAproximado: Value(edad != null),
      anioNacimiento: Value(
        fecha?.year ?? (edad == null ? anio : ahora.year - edad),
      ),
      grupoSanguineo: Value(_nulo(d.grupoSanguineo)),
      condicionesMedicas: Value(_nulo(d.condicionesMedicas)),
      medicacion: Value(_nulo(d.medicacion)),
      notas: Value(_nulo(d.notas)),
      contactoTipo: Value(d.contacto?.name),
      contactoTelefono: Value(telefono),
      contactoMiembroId: Value(otro),
      actualizadoEn: Value(ahora),
    );
    await _db.transaction(() async {
      if (otro != null) {
        if (otro == nuevoId) {
          throw ArgumentError('No puede ser su propio contacto.');
        }
        final o = await miembro(otro);
        if (o == null) throw ArgumentError('Ese familiar ya no existe.');
        if (o.contactoMiembroId == nuevoId) {
          throw ArgumentError(
            '${o.nombre} ya tiene a esta persona como contacto. Elige a '
            'otra persona o un teléfono.',
          );
        }
      }
      if (id == null) {
        await _db
            .into(_db.familiaMiembros)
            .insert(fila.copyWith(id: Value(nuevoId), creadoEn: Value(ahora)));
      } else {
        final n = await (_db.update(
          _db.familiaMiembros,
        )..where((t) => t.id.equals(id))).write(fila);
        if (n == 0) throw ArgumentError('Ese familiar ya no existe.');
      }
      final desc = _nulo(d.descripcionFisica);
      final senas = _nulo(d.senasParticulares);
      if (desc != null ||
          senas != null ||
          await perfilBusqueda(nuevoId) != null) {
        await _upsertPerfil(
          nuevoId,
          PerfilesBusquedaCompanion(
            descripcionFisica: Value(desc),
            senasParticulares: Value(senas),
          ),
        );
      }
      if (foto != null) {
        await _db
            .into(_db.fotosFamiliares)
            .insertOnConflictUpdate(
              FotosFamiliaresCompanion.insert(
                miembroId: nuevoId,
                bytes: foto,
                actualizadoEn: ahora,
              ),
            );
      } else if (d.quitarFoto) {
        await (_db.delete(
          _db.fotosFamiliares,
        )..where((t) => t.miembroId.equals(nuevoId))).go();
      }
    });
    return nuevoId;
  }

  // ---- foto de referencia (solo local, nunca entra en una ficha) ----------

  Future<Uint8List?> foto(String miembroId) async => (await (_db.select(
    _db.fotosFamiliares,
  )..where((t) => t.miembroId.equals(miembroId))).getSingleOrNull())?.bytes;

  Stream<Uint8List?> vigilarFoto(String miembroId) =>
      (_db.select(_db.fotosFamiliares)
            ..where((t) => t.miembroId.equals(miembroId)))
          .watchSingleOrNull()
          .map((f) => f?.bytes);

  Future<Miembro?> miembro(String id) => (_db.select(
    _db.familiaMiembros,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Miembro?> vigilarMiembro(String id) => (_db.select(
    _db.familiaMiembros,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();

  /// Borra al integrante con sus contactos, su perfil de búsqueda, su foto y
  /// las muestras de su rostro. Se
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
    await (_db.delete(
      _db.fotosFamiliares,
    )..where((t) => t.miembroId.equals(id))).go();
    await (_db.delete(
      _db.muestrasRostro,
    )..where((t) => t.miembroId.equals(id))).go();
    // Quien lo tenía como contacto del hogar queda «sin elegir».
    await (_db.update(
      _db.familiaMiembros,
    )..where((t) => t.contactoMiembroId.equals(id))).write(
      const FamiliaMiembrosCompanion(
        contactoTipo: Value(null),
        contactoMiembroId: Value(null),
      ),
    );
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

  /// Guarda solo las columnas presentes en [cambios]; el resto del perfil
  /// (si ya existía) no se toca.
  Future<void> _upsertPerfil(
    String miembroId,
    PerfilesBusquedaCompanion cambios,
  ) {
    final c = cambios.copyWith(
      miembroId: Value(miembroId),
      actualizadoEn: Value(_reloj()),
    );
    return _db
        .into(_db.perfilesBusqueda)
        .insert(
          c,
          onConflict: DoUpdate(
            (_) => c.copyWith(miembroId: const Value.absent()),
          ),
        );
  }

  /// Datos extra de búsqueda (los que NO están en el formulario principal):
  /// conserva la descripción física y las señas.
  Future<void> guardarPerfilBusquedaExtra({
    required String miembroId,
    int? estaturaCm,
    String? ropaHabitual,
    String? lugaresFrecuentes,
    Set<CampoCompartible> autorizados = const {CampoCompartible.nombre},
  }) => _upsertPerfil(
    miembroId,
    PerfilesBusquedaCompanion(
      estaturaCm: Value(estaturaCm),
      ropaHabitual: Value(_nulo(ropaHabitual)),
      lugaresFrecuentes: Value(_nulo(lugaresFrecuentes)),
      camposAutorizados: Value(autorizados.map((c) => c.name).join(',')),
    ),
  );

  /// Vista previa de lo que llevaría un reporte con [campos] (no guarda).
  Future<Map<String, Object>> fichaCon(
    String miembroId,
    Set<CampoCompartible> campos,
  ) => _ficha(miembroId, campos);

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

  /// Edad en [hoy]: exacta si hay fecha de nacimiento; si no, por el año
  /// (registros anteriores o edad aproximada). null si no se registró.
  static int? edadEn(Miembro m, DateTime hoy) {
    final f = m.fechaNacimiento;
    if (f != null) {
      final cumplio =
          hoy.month > f.month || (hoy.month == f.month && hoy.day >= f.day);
      return hoy.year - f.year - (cumplio ? 0 : 1);
    }
    return m.anioNacimiento == null ? null : hoy.year - m.anioNacimiento!;
  }

  int? edadDe(Miembro m) => edadEn(m, _reloj());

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

  /// Reporte más reciente (abierto o cerrado) para mostrar su estado real.
  Stream<SolicitudBusqueda?> vigilarUltimaSolicitud(String miembroId) =>
      (_db.select(_db.solicitudesBusqueda)
            ..where((t) => t.miembroId.equals(miembroId))
            ..orderBy([(t) => OrderingTerm.desc(t.creadaEn)])
            ..limit(1))
          .watchSingleOrNull();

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
