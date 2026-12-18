// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'familia_database.dart';

// ignore_for_file: type=lint
class $FamiliaMiembrosTable extends FamiliaMiembros
    with TableInfo<$FamiliaMiembrosTable, Miembro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamiliaMiembrosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentescoMeta = const VerificationMeta(
    'parentesco',
  );
  @override
  late final GeneratedColumn<String> parentesco = GeneratedColumn<String>(
    'parentesco',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anioNacimientoMeta = const VerificationMeta(
    'anioNacimiento',
  );
  @override
  late final GeneratedColumn<int> anioNacimiento = GeneratedColumn<int>(
    'anio_nacimiento',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grupoSanguineoMeta = const VerificationMeta(
    'grupoSanguineo',
  );
  @override
  late final GeneratedColumn<String> grupoSanguineo = GeneratedColumn<String>(
    'grupo_sanguineo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _condicionesMedicasMeta =
      const VerificationMeta('condicionesMedicas');
  @override
  late final GeneratedColumn<String> condicionesMedicas =
      GeneratedColumn<String>(
        'condiciones_medicas',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _medicacionMeta = const VerificationMeta(
    'medicacion',
  );
  @override
  late final GeneratedColumn<String> medicacion = GeneratedColumn<String>(
    'medicacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notasMeta = const VerificationMeta('notas');
  @override
  late final GeneratedColumn<String> notas = GeneratedColumn<String>(
    'notas',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _fechaNacimientoMeta = const VerificationMeta(
    'fechaNacimiento',
  );
  @override
  late final GeneratedColumn<DateTime> fechaNacimiento =
      GeneratedColumn<DateTime>(
        'fecha_nacimiento',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _nacimientoAproximadoMeta =
      const VerificationMeta('nacimientoAproximado');
  @override
  late final GeneratedColumn<bool> nacimientoAproximado = GeneratedColumn<bool>(
    'nacimiento_aproximado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("nacimiento_aproximado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _contactoTipoMeta = const VerificationMeta(
    'contactoTipo',
  );
  @override
  late final GeneratedColumn<String> contactoTipo = GeneratedColumn<String>(
    'contacto_tipo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contactoTelefonoMeta = const VerificationMeta(
    'contactoTelefono',
  );
  @override
  late final GeneratedColumn<String> contactoTelefono = GeneratedColumn<String>(
    'contacto_telefono',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contactoMiembroIdMeta = const VerificationMeta(
    'contactoMiembroId',
  );
  @override
  late final GeneratedColumn<String> contactoMiembroId =
      GeneratedColumn<String>(
        'contacto_miembro_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    parentesco,
    anioNacimiento,
    grupoSanguineo,
    condicionesMedicas,
    medicacion,
    notas,
    creadoEn,
    actualizadoEn,
    fechaNacimiento,
    nacimientoAproximado,
    contactoTipo,
    contactoTelefono,
    contactoMiembroId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'familia_miembros';
  @override
  VerificationContext validateIntegrity(
    Insertable<Miembro> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('parentesco')) {
      context.handle(
        _parentescoMeta,
        parentesco.isAcceptableOrUnknown(data['parentesco']!, _parentescoMeta),
      );
    }
    if (data.containsKey('anio_nacimiento')) {
      context.handle(
        _anioNacimientoMeta,
        anioNacimiento.isAcceptableOrUnknown(
          data['anio_nacimiento']!,
          _anioNacimientoMeta,
        ),
      );
    }
    if (data.containsKey('grupo_sanguineo')) {
      context.handle(
        _grupoSanguineoMeta,
        grupoSanguineo.isAcceptableOrUnknown(
          data['grupo_sanguineo']!,
          _grupoSanguineoMeta,
        ),
      );
    }
    if (data.containsKey('condiciones_medicas')) {
      context.handle(
        _condicionesMedicasMeta,
        condicionesMedicas.isAcceptableOrUnknown(
          data['condiciones_medicas']!,
          _condicionesMedicasMeta,
        ),
      );
    }
    if (data.containsKey('medicacion')) {
      context.handle(
        _medicacionMeta,
        medicacion.isAcceptableOrUnknown(data['medicacion']!, _medicacionMeta),
      );
    }
    if (data.containsKey('notas')) {
      context.handle(
        _notasMeta,
        notas.isAcceptableOrUnknown(data['notas']!, _notasMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('fecha_nacimiento')) {
      context.handle(
        _fechaNacimientoMeta,
        fechaNacimiento.isAcceptableOrUnknown(
          data['fecha_nacimiento']!,
          _fechaNacimientoMeta,
        ),
      );
    }
    if (data.containsKey('nacimiento_aproximado')) {
      context.handle(
        _nacimientoAproximadoMeta,
        nacimientoAproximado.isAcceptableOrUnknown(
          data['nacimiento_aproximado']!,
          _nacimientoAproximadoMeta,
        ),
      );
    }
    if (data.containsKey('contacto_tipo')) {
      context.handle(
        _contactoTipoMeta,
        contactoTipo.isAcceptableOrUnknown(
          data['contacto_tipo']!,
          _contactoTipoMeta,
        ),
      );
    }
    if (data.containsKey('contacto_telefono')) {
      context.handle(
        _contactoTelefonoMeta,
        contactoTelefono.isAcceptableOrUnknown(
          data['contacto_telefono']!,
          _contactoTelefonoMeta,
        ),
      );
    }
    if (data.containsKey('contacto_miembro_id')) {
      context.handle(
        _contactoMiembroIdMeta,
        contactoMiembroId.isAcceptableOrUnknown(
          data['contacto_miembro_id']!,
          _contactoMiembroIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Miembro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Miembro(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      parentesco: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parentesco'],
      ),
      anioNacimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}anio_nacimiento'],
      ),
      grupoSanguineo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grupo_sanguineo'],
      ),
      condicionesMedicas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condiciones_medicas'],
      ),
      medicacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicacion'],
      ),
      notas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notas'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      fechaNacimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_nacimiento'],
      ),
      nacimientoAproximado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}nacimiento_aproximado'],
      )!,
      contactoTipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contacto_tipo'],
      ),
      contactoTelefono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contacto_telefono'],
      ),
      contactoMiembroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contacto_miembro_id'],
      ),
    );
  }

  @override
  $FamiliaMiembrosTable createAlias(String alias) {
    return $FamiliaMiembrosTable(attachedDatabase, alias);
  }
}

class Miembro extends DataClass implements Insertable<Miembro> {
  final String id;
  final String nombre;
  final String? parentesco;
  final int? anioNacimiento;
  final String? grupoSanguineo;
  final String? condicionesMedicas;
  final String? medicacion;
  final String? notas;
  final DateTime creadoEn;
  final DateTime actualizadoEn;

  /// Fecha exacta, si se conoce. [anioNacimiento] se sigue llenando (con el
  /// año de esta fecha o el calculado desde la edad aproximada) para que el
  /// código y los datos de v1/v2 sigan funcionando.
  final DateTime? fechaNacimiento;

  /// true = [anioNacimiento] viene de una edad aproximada, no de una fecha.
  final bool nacimientoAproximado;

  /// Contacto del hogar: `telefono` | `familiar` | `ninguno` (null = sin
  /// elegir, registros anteriores a v3).
  final String? contactoTipo;
  final String? contactoTelefono;

  /// Otro integrante responsable (sin FK: al borrar ese integrante se limpia
  /// esta referencia en [FamiliaRepository.eliminarMiembro]).
  final String? contactoMiembroId;
  const Miembro({
    required this.id,
    required this.nombre,
    this.parentesco,
    this.anioNacimiento,
    this.grupoSanguineo,
    this.condicionesMedicas,
    this.medicacion,
    this.notas,
    required this.creadoEn,
    required this.actualizadoEn,
    this.fechaNacimiento,
    required this.nacimientoAproximado,
    this.contactoTipo,
    this.contactoTelefono,
    this.contactoMiembroId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || parentesco != null) {
      map['parentesco'] = Variable<String>(parentesco);
    }
    if (!nullToAbsent || anioNacimiento != null) {
      map['anio_nacimiento'] = Variable<int>(anioNacimiento);
    }
    if (!nullToAbsent || grupoSanguineo != null) {
      map['grupo_sanguineo'] = Variable<String>(grupoSanguineo);
    }
    if (!nullToAbsent || condicionesMedicas != null) {
      map['condiciones_medicas'] = Variable<String>(condicionesMedicas);
    }
    if (!nullToAbsent || medicacion != null) {
      map['medicacion'] = Variable<String>(medicacion);
    }
    if (!nullToAbsent || notas != null) {
      map['notas'] = Variable<String>(notas);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || fechaNacimiento != null) {
      map['fecha_nacimiento'] = Variable<DateTime>(fechaNacimiento);
    }
    map['nacimiento_aproximado'] = Variable<bool>(nacimientoAproximado);
    if (!nullToAbsent || contactoTipo != null) {
      map['contacto_tipo'] = Variable<String>(contactoTipo);
    }
    if (!nullToAbsent || contactoTelefono != null) {
      map['contacto_telefono'] = Variable<String>(contactoTelefono);
    }
    if (!nullToAbsent || contactoMiembroId != null) {
      map['contacto_miembro_id'] = Variable<String>(contactoMiembroId);
    }
    return map;
  }

  FamiliaMiembrosCompanion toCompanion(bool nullToAbsent) {
    return FamiliaMiembrosCompanion(
      id: Value(id),
      nombre: Value(nombre),
      parentesco: parentesco == null && nullToAbsent
          ? const Value.absent()
          : Value(parentesco),
      anioNacimiento: anioNacimiento == null && nullToAbsent
          ? const Value.absent()
          : Value(anioNacimiento),
      grupoSanguineo: grupoSanguineo == null && nullToAbsent
          ? const Value.absent()
          : Value(grupoSanguineo),
      condicionesMedicas: condicionesMedicas == null && nullToAbsent
          ? const Value.absent()
          : Value(condicionesMedicas),
      medicacion: medicacion == null && nullToAbsent
          ? const Value.absent()
          : Value(medicacion),
      notas: notas == null && nullToAbsent
          ? const Value.absent()
          : Value(notas),
      creadoEn: Value(creadoEn),
      actualizadoEn: Value(actualizadoEn),
      fechaNacimiento: fechaNacimiento == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaNacimiento),
      nacimientoAproximado: Value(nacimientoAproximado),
      contactoTipo: contactoTipo == null && nullToAbsent
          ? const Value.absent()
          : Value(contactoTipo),
      contactoTelefono: contactoTelefono == null && nullToAbsent
          ? const Value.absent()
          : Value(contactoTelefono),
      contactoMiembroId: contactoMiembroId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactoMiembroId),
    );
  }

  factory Miembro.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Miembro(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      parentesco: serializer.fromJson<String?>(json['parentesco']),
      anioNacimiento: serializer.fromJson<int?>(json['anioNacimiento']),
      grupoSanguineo: serializer.fromJson<String?>(json['grupoSanguineo']),
      condicionesMedicas: serializer.fromJson<String?>(
        json['condicionesMedicas'],
      ),
      medicacion: serializer.fromJson<String?>(json['medicacion']),
      notas: serializer.fromJson<String?>(json['notas']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      fechaNacimiento: serializer.fromJson<DateTime?>(json['fechaNacimiento']),
      nacimientoAproximado: serializer.fromJson<bool>(
        json['nacimientoAproximado'],
      ),
      contactoTipo: serializer.fromJson<String?>(json['contactoTipo']),
      contactoTelefono: serializer.fromJson<String?>(json['contactoTelefono']),
      contactoMiembroId: serializer.fromJson<String?>(
        json['contactoMiembroId'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'parentesco': serializer.toJson<String?>(parentesco),
      'anioNacimiento': serializer.toJson<int?>(anioNacimiento),
      'grupoSanguineo': serializer.toJson<String?>(grupoSanguineo),
      'condicionesMedicas': serializer.toJson<String?>(condicionesMedicas),
      'medicacion': serializer.toJson<String?>(medicacion),
      'notas': serializer.toJson<String?>(notas),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'fechaNacimiento': serializer.toJson<DateTime?>(fechaNacimiento),
      'nacimientoAproximado': serializer.toJson<bool>(nacimientoAproximado),
      'contactoTipo': serializer.toJson<String?>(contactoTipo),
      'contactoTelefono': serializer.toJson<String?>(contactoTelefono),
      'contactoMiembroId': serializer.toJson<String?>(contactoMiembroId),
    };
  }

  Miembro copyWith({
    String? id,
    String? nombre,
    Value<String?> parentesco = const Value.absent(),
    Value<int?> anioNacimiento = const Value.absent(),
    Value<String?> grupoSanguineo = const Value.absent(),
    Value<String?> condicionesMedicas = const Value.absent(),
    Value<String?> medicacion = const Value.absent(),
    Value<String?> notas = const Value.absent(),
    DateTime? creadoEn,
    DateTime? actualizadoEn,
    Value<DateTime?> fechaNacimiento = const Value.absent(),
    bool? nacimientoAproximado,
    Value<String?> contactoTipo = const Value.absent(),
    Value<String?> contactoTelefono = const Value.absent(),
    Value<String?> contactoMiembroId = const Value.absent(),
  }) => Miembro(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    parentesco: parentesco.present ? parentesco.value : this.parentesco,
    anioNacimiento: anioNacimiento.present
        ? anioNacimiento.value
        : this.anioNacimiento,
    grupoSanguineo: grupoSanguineo.present
        ? grupoSanguineo.value
        : this.grupoSanguineo,
    condicionesMedicas: condicionesMedicas.present
        ? condicionesMedicas.value
        : this.condicionesMedicas,
    medicacion: medicacion.present ? medicacion.value : this.medicacion,
    notas: notas.present ? notas.value : this.notas,
    creadoEn: creadoEn ?? this.creadoEn,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    fechaNacimiento: fechaNacimiento.present
        ? fechaNacimiento.value
        : this.fechaNacimiento,
    nacimientoAproximado: nacimientoAproximado ?? this.nacimientoAproximado,
    contactoTipo: contactoTipo.present ? contactoTipo.value : this.contactoTipo,
    contactoTelefono: contactoTelefono.present
        ? contactoTelefono.value
        : this.contactoTelefono,
    contactoMiembroId: contactoMiembroId.present
        ? contactoMiembroId.value
        : this.contactoMiembroId,
  );
  Miembro copyWithCompanion(FamiliaMiembrosCompanion data) {
    return Miembro(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      parentesco: data.parentesco.present
          ? data.parentesco.value
          : this.parentesco,
      anioNacimiento: data.anioNacimiento.present
          ? data.anioNacimiento.value
          : this.anioNacimiento,
      grupoSanguineo: data.grupoSanguineo.present
          ? data.grupoSanguineo.value
          : this.grupoSanguineo,
      condicionesMedicas: data.condicionesMedicas.present
          ? data.condicionesMedicas.value
          : this.condicionesMedicas,
      medicacion: data.medicacion.present
          ? data.medicacion.value
          : this.medicacion,
      notas: data.notas.present ? data.notas.value : this.notas,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      fechaNacimiento: data.fechaNacimiento.present
          ? data.fechaNacimiento.value
          : this.fechaNacimiento,
      nacimientoAproximado: data.nacimientoAproximado.present
          ? data.nacimientoAproximado.value
          : this.nacimientoAproximado,
      contactoTipo: data.contactoTipo.present
          ? data.contactoTipo.value
          : this.contactoTipo,
      contactoTelefono: data.contactoTelefono.present
          ? data.contactoTelefono.value
          : this.contactoTelefono,
      contactoMiembroId: data.contactoMiembroId.present
          ? data.contactoMiembroId.value
          : this.contactoMiembroId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Miembro(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('parentesco: $parentesco, ')
          ..write('anioNacimiento: $anioNacimiento, ')
          ..write('grupoSanguineo: $grupoSanguineo, ')
          ..write('condicionesMedicas: $condicionesMedicas, ')
          ..write('medicacion: $medicacion, ')
          ..write('notas: $notas, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('nacimientoAproximado: $nacimientoAproximado, ')
          ..write('contactoTipo: $contactoTipo, ')
          ..write('contactoTelefono: $contactoTelefono, ')
          ..write('contactoMiembroId: $contactoMiembroId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    parentesco,
    anioNacimiento,
    grupoSanguineo,
    condicionesMedicas,
    medicacion,
    notas,
    creadoEn,
    actualizadoEn,
    fechaNacimiento,
    nacimientoAproximado,
    contactoTipo,
    contactoTelefono,
    contactoMiembroId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Miembro &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.parentesco == this.parentesco &&
          other.anioNacimiento == this.anioNacimiento &&
          other.grupoSanguineo == this.grupoSanguineo &&
          other.condicionesMedicas == this.condicionesMedicas &&
          other.medicacion == this.medicacion &&
          other.notas == this.notas &&
          other.creadoEn == this.creadoEn &&
          other.actualizadoEn == this.actualizadoEn &&
          other.fechaNacimiento == this.fechaNacimiento &&
          other.nacimientoAproximado == this.nacimientoAproximado &&
          other.contactoTipo == this.contactoTipo &&
          other.contactoTelefono == this.contactoTelefono &&
          other.contactoMiembroId == this.contactoMiembroId);
}

class FamiliaMiembrosCompanion extends UpdateCompanion<Miembro> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String?> parentesco;
  final Value<int?> anioNacimiento;
  final Value<String?> grupoSanguineo;
  final Value<String?> condicionesMedicas;
  final Value<String?> medicacion;
  final Value<String?> notas;
  final Value<DateTime> creadoEn;
  final Value<DateTime> actualizadoEn;
  final Value<DateTime?> fechaNacimiento;
  final Value<bool> nacimientoAproximado;
  final Value<String?> contactoTipo;
  final Value<String?> contactoTelefono;
  final Value<String?> contactoMiembroId;
  final Value<int> rowid;
  const FamiliaMiembrosCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.parentesco = const Value.absent(),
    this.anioNacimiento = const Value.absent(),
    this.grupoSanguineo = const Value.absent(),
    this.condicionesMedicas = const Value.absent(),
    this.medicacion = const Value.absent(),
    this.notas = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.fechaNacimiento = const Value.absent(),
    this.nacimientoAproximado = const Value.absent(),
    this.contactoTipo = const Value.absent(),
    this.contactoTelefono = const Value.absent(),
    this.contactoMiembroId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamiliaMiembrosCompanion.insert({
    required String id,
    required String nombre,
    this.parentesco = const Value.absent(),
    this.anioNacimiento = const Value.absent(),
    this.grupoSanguineo = const Value.absent(),
    this.condicionesMedicas = const Value.absent(),
    this.medicacion = const Value.absent(),
    this.notas = const Value.absent(),
    required DateTime creadoEn,
    required DateTime actualizadoEn,
    this.fechaNacimiento = const Value.absent(),
    this.nacimientoAproximado = const Value.absent(),
    this.contactoTipo = const Value.absent(),
    this.contactoTelefono = const Value.absent(),
    this.contactoMiembroId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       creadoEn = Value(creadoEn),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<Miembro> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? parentesco,
    Expression<int>? anioNacimiento,
    Expression<String>? grupoSanguineo,
    Expression<String>? condicionesMedicas,
    Expression<String>? medicacion,
    Expression<String>? notas,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? actualizadoEn,
    Expression<DateTime>? fechaNacimiento,
    Expression<bool>? nacimientoAproximado,
    Expression<String>? contactoTipo,
    Expression<String>? contactoTelefono,
    Expression<String>? contactoMiembroId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (parentesco != null) 'parentesco': parentesco,
      if (anioNacimiento != null) 'anio_nacimiento': anioNacimiento,
      if (grupoSanguineo != null) 'grupo_sanguineo': grupoSanguineo,
      if (condicionesMedicas != null) 'condiciones_medicas': condicionesMedicas,
      if (medicacion != null) 'medicacion': medicacion,
      if (notas != null) 'notas': notas,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (fechaNacimiento != null) 'fecha_nacimiento': fechaNacimiento,
      if (nacimientoAproximado != null)
        'nacimiento_aproximado': nacimientoAproximado,
      if (contactoTipo != null) 'contacto_tipo': contactoTipo,
      if (contactoTelefono != null) 'contacto_telefono': contactoTelefono,
      if (contactoMiembroId != null) 'contacto_miembro_id': contactoMiembroId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamiliaMiembrosCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<String?>? parentesco,
    Value<int?>? anioNacimiento,
    Value<String?>? grupoSanguineo,
    Value<String?>? condicionesMedicas,
    Value<String?>? medicacion,
    Value<String?>? notas,
    Value<DateTime>? creadoEn,
    Value<DateTime>? actualizadoEn,
    Value<DateTime?>? fechaNacimiento,
    Value<bool>? nacimientoAproximado,
    Value<String?>? contactoTipo,
    Value<String?>? contactoTelefono,
    Value<String?>? contactoMiembroId,
    Value<int>? rowid,
  }) {
    return FamiliaMiembrosCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      parentesco: parentesco ?? this.parentesco,
      anioNacimiento: anioNacimiento ?? this.anioNacimiento,
      grupoSanguineo: grupoSanguineo ?? this.grupoSanguineo,
      condicionesMedicas: condicionesMedicas ?? this.condicionesMedicas,
      medicacion: medicacion ?? this.medicacion,
      notas: notas ?? this.notas,
      creadoEn: creadoEn ?? this.creadoEn,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      nacimientoAproximado: nacimientoAproximado ?? this.nacimientoAproximado,
      contactoTipo: contactoTipo ?? this.contactoTipo,
      contactoTelefono: contactoTelefono ?? this.contactoTelefono,
      contactoMiembroId: contactoMiembroId ?? this.contactoMiembroId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (parentesco.present) {
      map['parentesco'] = Variable<String>(parentesco.value);
    }
    if (anioNacimiento.present) {
      map['anio_nacimiento'] = Variable<int>(anioNacimiento.value);
    }
    if (grupoSanguineo.present) {
      map['grupo_sanguineo'] = Variable<String>(grupoSanguineo.value);
    }
    if (condicionesMedicas.present) {
      map['condiciones_medicas'] = Variable<String>(condicionesMedicas.value);
    }
    if (medicacion.present) {
      map['medicacion'] = Variable<String>(medicacion.value);
    }
    if (notas.present) {
      map['notas'] = Variable<String>(notas.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (fechaNacimiento.present) {
      map['fecha_nacimiento'] = Variable<DateTime>(fechaNacimiento.value);
    }
    if (nacimientoAproximado.present) {
      map['nacimiento_aproximado'] = Variable<bool>(nacimientoAproximado.value);
    }
    if (contactoTipo.present) {
      map['contacto_tipo'] = Variable<String>(contactoTipo.value);
    }
    if (contactoTelefono.present) {
      map['contacto_telefono'] = Variable<String>(contactoTelefono.value);
    }
    if (contactoMiembroId.present) {
      map['contacto_miembro_id'] = Variable<String>(contactoMiembroId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamiliaMiembrosCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('parentesco: $parentesco, ')
          ..write('anioNacimiento: $anioNacimiento, ')
          ..write('grupoSanguineo: $grupoSanguineo, ')
          ..write('condicionesMedicas: $condicionesMedicas, ')
          ..write('medicacion: $medicacion, ')
          ..write('notas: $notas, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('nacimientoAproximado: $nacimientoAproximado, ')
          ..write('contactoTipo: $contactoTipo, ')
          ..write('contactoTelefono: $contactoTelefono, ')
          ..write('contactoMiembroId: $contactoMiembroId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactosEmergenciaTable extends ContactosEmergencia
    with TableInfo<$ContactosEmergenciaTable, ContactoEmergencia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactosEmergenciaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miembroIdMeta = const VerificationMeta(
    'miembroId',
  );
  @override
  late final GeneratedColumn<String> miembroId = GeneratedColumn<String>(
    'miembro_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familia_miembros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _telefonoMeta = const VerificationMeta(
    'telefono',
  );
  @override
  late final GeneratedColumn<String> telefono = GeneratedColumn<String>(
    'telefono',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 30,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relacionMeta = const VerificationMeta(
    'relacion',
  );
  @override
  late final GeneratedColumn<String> relacion = GeneratedColumn<String>(
    'relacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _prioridadMeta = const VerificationMeta(
    'prioridad',
  );
  @override
  late final GeneratedColumn<int> prioridad = GeneratedColumn<int>(
    'prioridad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    miembroId,
    nombre,
    telefono,
    relacion,
    prioridad,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contactos_emergencia';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactoEmergencia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('miembro_id')) {
      context.handle(
        _miembroIdMeta,
        miembroId.isAcceptableOrUnknown(data['miembro_id']!, _miembroIdMeta),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(
        _telefonoMeta,
        telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta),
      );
    } else if (isInserting) {
      context.missing(_telefonoMeta);
    }
    if (data.containsKey('relacion')) {
      context.handle(
        _relacionMeta,
        relacion.isAcceptableOrUnknown(data['relacion']!, _relacionMeta),
      );
    }
    if (data.containsKey('prioridad')) {
      context.handle(
        _prioridadMeta,
        prioridad.isAcceptableOrUnknown(data['prioridad']!, _prioridadMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactoEmergencia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactoEmergencia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      miembroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}miembro_id'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      telefono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefono'],
      )!,
      relacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relacion'],
      ),
      prioridad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prioridad'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $ContactosEmergenciaTable createAlias(String alias) {
    return $ContactosEmergenciaTable(attachedDatabase, alias);
  }
}

class ContactoEmergencia extends DataClass
    implements Insertable<ContactoEmergencia> {
  final String id;
  final String? miembroId;
  final String nombre;
  final String telefono;
  final String? relacion;
  final int prioridad;
  final DateTime creadoEn;
  const ContactoEmergencia({
    required this.id,
    this.miembroId,
    required this.nombre,
    required this.telefono,
    this.relacion,
    required this.prioridad,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || miembroId != null) {
      map['miembro_id'] = Variable<String>(miembroId);
    }
    map['nombre'] = Variable<String>(nombre);
    map['telefono'] = Variable<String>(telefono);
    if (!nullToAbsent || relacion != null) {
      map['relacion'] = Variable<String>(relacion);
    }
    map['prioridad'] = Variable<int>(prioridad);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  ContactosEmergenciaCompanion toCompanion(bool nullToAbsent) {
    return ContactosEmergenciaCompanion(
      id: Value(id),
      miembroId: miembroId == null && nullToAbsent
          ? const Value.absent()
          : Value(miembroId),
      nombre: Value(nombre),
      telefono: Value(telefono),
      relacion: relacion == null && nullToAbsent
          ? const Value.absent()
          : Value(relacion),
      prioridad: Value(prioridad),
      creadoEn: Value(creadoEn),
    );
  }

  factory ContactoEmergencia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactoEmergencia(
      id: serializer.fromJson<String>(json['id']),
      miembroId: serializer.fromJson<String?>(json['miembroId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      telefono: serializer.fromJson<String>(json['telefono']),
      relacion: serializer.fromJson<String?>(json['relacion']),
      prioridad: serializer.fromJson<int>(json['prioridad']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'miembroId': serializer.toJson<String?>(miembroId),
      'nombre': serializer.toJson<String>(nombre),
      'telefono': serializer.toJson<String>(telefono),
      'relacion': serializer.toJson<String?>(relacion),
      'prioridad': serializer.toJson<int>(prioridad),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  ContactoEmergencia copyWith({
    String? id,
    Value<String?> miembroId = const Value.absent(),
    String? nombre,
    String? telefono,
    Value<String?> relacion = const Value.absent(),
    int? prioridad,
    DateTime? creadoEn,
  }) => ContactoEmergencia(
    id: id ?? this.id,
    miembroId: miembroId.present ? miembroId.value : this.miembroId,
    nombre: nombre ?? this.nombre,
    telefono: telefono ?? this.telefono,
    relacion: relacion.present ? relacion.value : this.relacion,
    prioridad: prioridad ?? this.prioridad,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  ContactoEmergencia copyWithCompanion(ContactosEmergenciaCompanion data) {
    return ContactoEmergencia(
      id: data.id.present ? data.id.value : this.id,
      miembroId: data.miembroId.present ? data.miembroId.value : this.miembroId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      telefono: data.telefono.present ? data.telefono.value : this.telefono,
      relacion: data.relacion.present ? data.relacion.value : this.relacion,
      prioridad: data.prioridad.present ? data.prioridad.value : this.prioridad,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactoEmergencia(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('relacion: $relacion, ')
          ..write('prioridad: $prioridad, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    miembroId,
    nombre,
    telefono,
    relacion,
    prioridad,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactoEmergencia &&
          other.id == this.id &&
          other.miembroId == this.miembroId &&
          other.nombre == this.nombre &&
          other.telefono == this.telefono &&
          other.relacion == this.relacion &&
          other.prioridad == this.prioridad &&
          other.creadoEn == this.creadoEn);
}

class ContactosEmergenciaCompanion extends UpdateCompanion<ContactoEmergencia> {
  final Value<String> id;
  final Value<String?> miembroId;
  final Value<String> nombre;
  final Value<String> telefono;
  final Value<String?> relacion;
  final Value<int> prioridad;
  final Value<DateTime> creadoEn;
  final Value<int> rowid;
  const ContactosEmergenciaCompanion({
    this.id = const Value.absent(),
    this.miembroId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.telefono = const Value.absent(),
    this.relacion = const Value.absent(),
    this.prioridad = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactosEmergenciaCompanion.insert({
    required String id,
    this.miembroId = const Value.absent(),
    required String nombre,
    required String telefono,
    this.relacion = const Value.absent(),
    this.prioridad = const Value.absent(),
    required DateTime creadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       telefono = Value(telefono),
       creadoEn = Value(creadoEn);
  static Insertable<ContactoEmergencia> custom({
    Expression<String>? id,
    Expression<String>? miembroId,
    Expression<String>? nombre,
    Expression<String>? telefono,
    Expression<String>? relacion,
    Expression<int>? prioridad,
    Expression<DateTime>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (miembroId != null) 'miembro_id': miembroId,
      if (nombre != null) 'nombre': nombre,
      if (telefono != null) 'telefono': telefono,
      if (relacion != null) 'relacion': relacion,
      if (prioridad != null) 'prioridad': prioridad,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactosEmergenciaCompanion copyWith({
    Value<String>? id,
    Value<String?>? miembroId,
    Value<String>? nombre,
    Value<String>? telefono,
    Value<String?>? relacion,
    Value<int>? prioridad,
    Value<DateTime>? creadoEn,
    Value<int>? rowid,
  }) {
    return ContactosEmergenciaCompanion(
      id: id ?? this.id,
      miembroId: miembroId ?? this.miembroId,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      relacion: relacion ?? this.relacion,
      prioridad: prioridad ?? this.prioridad,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (miembroId.present) {
      map['miembro_id'] = Variable<String>(miembroId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (telefono.present) {
      map['telefono'] = Variable<String>(telefono.value);
    }
    if (relacion.present) {
      map['relacion'] = Variable<String>(relacion.value);
    }
    if (prioridad.present) {
      map['prioridad'] = Variable<int>(prioridad.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactosEmergenciaCompanion(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('nombre: $nombre, ')
          ..write('telefono: $telefono, ')
          ..write('relacion: $relacion, ')
          ..write('prioridad: $prioridad, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerfilesBusquedaTable extends PerfilesBusqueda
    with TableInfo<$PerfilesBusquedaTable, PerfilBusqueda> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfilesBusquedaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _miembroIdMeta = const VerificationMeta(
    'miembroId',
  );
  @override
  late final GeneratedColumn<String> miembroId = GeneratedColumn<String>(
    'miembro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familia_miembros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _descripcionFisicaMeta = const VerificationMeta(
    'descripcionFisica',
  );
  @override
  late final GeneratedColumn<String> descripcionFisica =
      GeneratedColumn<String>(
        'descripcion_fisica',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _estaturaCmMeta = const VerificationMeta(
    'estaturaCm',
  );
  @override
  late final GeneratedColumn<int> estaturaCm = GeneratedColumn<int>(
    'estatura_cm',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _senasParticularesMeta = const VerificationMeta(
    'senasParticulares',
  );
  @override
  late final GeneratedColumn<String> senasParticulares =
      GeneratedColumn<String>(
        'senas_particulares',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ropaHabitualMeta = const VerificationMeta(
    'ropaHabitual',
  );
  @override
  late final GeneratedColumn<String> ropaHabitual = GeneratedColumn<String>(
    'ropa_habitual',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lugaresFrecuentesMeta = const VerificationMeta(
    'lugaresFrecuentes',
  );
  @override
  late final GeneratedColumn<String> lugaresFrecuentes =
      GeneratedColumn<String>(
        'lugares_frecuentes',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _camposAutorizadosMeta = const VerificationMeta(
    'camposAutorizados',
  );
  @override
  late final GeneratedColumn<String> camposAutorizados =
      GeneratedColumn<String>(
        'campos_autorizados',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('nombre'),
      );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    miembroId,
    descripcionFisica,
    estaturaCm,
    senasParticulares,
    ropaHabitual,
    lugaresFrecuentes,
    camposAutorizados,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfiles_busqueda';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfilBusqueda> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('miembro_id')) {
      context.handle(
        _miembroIdMeta,
        miembroId.isAcceptableOrUnknown(data['miembro_id']!, _miembroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_miembroIdMeta);
    }
    if (data.containsKey('descripcion_fisica')) {
      context.handle(
        _descripcionFisicaMeta,
        descripcionFisica.isAcceptableOrUnknown(
          data['descripcion_fisica']!,
          _descripcionFisicaMeta,
        ),
      );
    }
    if (data.containsKey('estatura_cm')) {
      context.handle(
        _estaturaCmMeta,
        estaturaCm.isAcceptableOrUnknown(data['estatura_cm']!, _estaturaCmMeta),
      );
    }
    if (data.containsKey('senas_particulares')) {
      context.handle(
        _senasParticularesMeta,
        senasParticulares.isAcceptableOrUnknown(
          data['senas_particulares']!,
          _senasParticularesMeta,
        ),
      );
    }
    if (data.containsKey('ropa_habitual')) {
      context.handle(
        _ropaHabitualMeta,
        ropaHabitual.isAcceptableOrUnknown(
          data['ropa_habitual']!,
          _ropaHabitualMeta,
        ),
      );
    }
    if (data.containsKey('lugares_frecuentes')) {
      context.handle(
        _lugaresFrecuentesMeta,
        lugaresFrecuentes.isAcceptableOrUnknown(
          data['lugares_frecuentes']!,
          _lugaresFrecuentesMeta,
        ),
      );
    }
    if (data.containsKey('campos_autorizados')) {
      context.handle(
        _camposAutorizadosMeta,
        camposAutorizados.isAcceptableOrUnknown(
          data['campos_autorizados']!,
          _camposAutorizadosMeta,
        ),
      );
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {miembroId};
  @override
  PerfilBusqueda map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfilBusqueda(
      miembroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}miembro_id'],
      )!,
      descripcionFisica: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion_fisica'],
      ),
      estaturaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}estatura_cm'],
      ),
      senasParticulares: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senas_particulares'],
      ),
      ropaHabitual: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ropa_habitual'],
      ),
      lugaresFrecuentes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lugares_frecuentes'],
      ),
      camposAutorizados: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campos_autorizados'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $PerfilesBusquedaTable createAlias(String alias) {
    return $PerfilesBusquedaTable(attachedDatabase, alias);
  }
}

class PerfilBusqueda extends DataClass implements Insertable<PerfilBusqueda> {
  final String miembroId;
  final String? descripcionFisica;
  final int? estaturaCm;
  final String? senasParticulares;
  final String? ropaHabitual;
  final String? lugaresFrecuentes;
  final String camposAutorizados;
  final DateTime actualizadoEn;
  const PerfilBusqueda({
    required this.miembroId,
    this.descripcionFisica,
    this.estaturaCm,
    this.senasParticulares,
    this.ropaHabitual,
    this.lugaresFrecuentes,
    required this.camposAutorizados,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['miembro_id'] = Variable<String>(miembroId);
    if (!nullToAbsent || descripcionFisica != null) {
      map['descripcion_fisica'] = Variable<String>(descripcionFisica);
    }
    if (!nullToAbsent || estaturaCm != null) {
      map['estatura_cm'] = Variable<int>(estaturaCm);
    }
    if (!nullToAbsent || senasParticulares != null) {
      map['senas_particulares'] = Variable<String>(senasParticulares);
    }
    if (!nullToAbsent || ropaHabitual != null) {
      map['ropa_habitual'] = Variable<String>(ropaHabitual);
    }
    if (!nullToAbsent || lugaresFrecuentes != null) {
      map['lugares_frecuentes'] = Variable<String>(lugaresFrecuentes);
    }
    map['campos_autorizados'] = Variable<String>(camposAutorizados);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    return map;
  }

  PerfilesBusquedaCompanion toCompanion(bool nullToAbsent) {
    return PerfilesBusquedaCompanion(
      miembroId: Value(miembroId),
      descripcionFisica: descripcionFisica == null && nullToAbsent
          ? const Value.absent()
          : Value(descripcionFisica),
      estaturaCm: estaturaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(estaturaCm),
      senasParticulares: senasParticulares == null && nullToAbsent
          ? const Value.absent()
          : Value(senasParticulares),
      ropaHabitual: ropaHabitual == null && nullToAbsent
          ? const Value.absent()
          : Value(ropaHabitual),
      lugaresFrecuentes: lugaresFrecuentes == null && nullToAbsent
          ? const Value.absent()
          : Value(lugaresFrecuentes),
      camposAutorizados: Value(camposAutorizados),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory PerfilBusqueda.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfilBusqueda(
      miembroId: serializer.fromJson<String>(json['miembroId']),
      descripcionFisica: serializer.fromJson<String?>(
        json['descripcionFisica'],
      ),
      estaturaCm: serializer.fromJson<int?>(json['estaturaCm']),
      senasParticulares: serializer.fromJson<String?>(
        json['senasParticulares'],
      ),
      ropaHabitual: serializer.fromJson<String?>(json['ropaHabitual']),
      lugaresFrecuentes: serializer.fromJson<String?>(
        json['lugaresFrecuentes'],
      ),
      camposAutorizados: serializer.fromJson<String>(json['camposAutorizados']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'miembroId': serializer.toJson<String>(miembroId),
      'descripcionFisica': serializer.toJson<String?>(descripcionFisica),
      'estaturaCm': serializer.toJson<int?>(estaturaCm),
      'senasParticulares': serializer.toJson<String?>(senasParticulares),
      'ropaHabitual': serializer.toJson<String?>(ropaHabitual),
      'lugaresFrecuentes': serializer.toJson<String?>(lugaresFrecuentes),
      'camposAutorizados': serializer.toJson<String>(camposAutorizados),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  PerfilBusqueda copyWith({
    String? miembroId,
    Value<String?> descripcionFisica = const Value.absent(),
    Value<int?> estaturaCm = const Value.absent(),
    Value<String?> senasParticulares = const Value.absent(),
    Value<String?> ropaHabitual = const Value.absent(),
    Value<String?> lugaresFrecuentes = const Value.absent(),
    String? camposAutorizados,
    DateTime? actualizadoEn,
  }) => PerfilBusqueda(
    miembroId: miembroId ?? this.miembroId,
    descripcionFisica: descripcionFisica.present
        ? descripcionFisica.value
        : this.descripcionFisica,
    estaturaCm: estaturaCm.present ? estaturaCm.value : this.estaturaCm,
    senasParticulares: senasParticulares.present
        ? senasParticulares.value
        : this.senasParticulares,
    ropaHabitual: ropaHabitual.present ? ropaHabitual.value : this.ropaHabitual,
    lugaresFrecuentes: lugaresFrecuentes.present
        ? lugaresFrecuentes.value
        : this.lugaresFrecuentes,
    camposAutorizados: camposAutorizados ?? this.camposAutorizados,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  PerfilBusqueda copyWithCompanion(PerfilesBusquedaCompanion data) {
    return PerfilBusqueda(
      miembroId: data.miembroId.present ? data.miembroId.value : this.miembroId,
      descripcionFisica: data.descripcionFisica.present
          ? data.descripcionFisica.value
          : this.descripcionFisica,
      estaturaCm: data.estaturaCm.present
          ? data.estaturaCm.value
          : this.estaturaCm,
      senasParticulares: data.senasParticulares.present
          ? data.senasParticulares.value
          : this.senasParticulares,
      ropaHabitual: data.ropaHabitual.present
          ? data.ropaHabitual.value
          : this.ropaHabitual,
      lugaresFrecuentes: data.lugaresFrecuentes.present
          ? data.lugaresFrecuentes.value
          : this.lugaresFrecuentes,
      camposAutorizados: data.camposAutorizados.present
          ? data.camposAutorizados.value
          : this.camposAutorizados,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfilBusqueda(')
          ..write('miembroId: $miembroId, ')
          ..write('descripcionFisica: $descripcionFisica, ')
          ..write('estaturaCm: $estaturaCm, ')
          ..write('senasParticulares: $senasParticulares, ')
          ..write('ropaHabitual: $ropaHabitual, ')
          ..write('lugaresFrecuentes: $lugaresFrecuentes, ')
          ..write('camposAutorizados: $camposAutorizados, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    miembroId,
    descripcionFisica,
    estaturaCm,
    senasParticulares,
    ropaHabitual,
    lugaresFrecuentes,
    camposAutorizados,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfilBusqueda &&
          other.miembroId == this.miembroId &&
          other.descripcionFisica == this.descripcionFisica &&
          other.estaturaCm == this.estaturaCm &&
          other.senasParticulares == this.senasParticulares &&
          other.ropaHabitual == this.ropaHabitual &&
          other.lugaresFrecuentes == this.lugaresFrecuentes &&
          other.camposAutorizados == this.camposAutorizados &&
          other.actualizadoEn == this.actualizadoEn);
}

class PerfilesBusquedaCompanion extends UpdateCompanion<PerfilBusqueda> {
  final Value<String> miembroId;
  final Value<String?> descripcionFisica;
  final Value<int?> estaturaCm;
  final Value<String?> senasParticulares;
  final Value<String?> ropaHabitual;
  final Value<String?> lugaresFrecuentes;
  final Value<String> camposAutorizados;
  final Value<DateTime> actualizadoEn;
  final Value<int> rowid;
  const PerfilesBusquedaCompanion({
    this.miembroId = const Value.absent(),
    this.descripcionFisica = const Value.absent(),
    this.estaturaCm = const Value.absent(),
    this.senasParticulares = const Value.absent(),
    this.ropaHabitual = const Value.absent(),
    this.lugaresFrecuentes = const Value.absent(),
    this.camposAutorizados = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerfilesBusquedaCompanion.insert({
    required String miembroId,
    this.descripcionFisica = const Value.absent(),
    this.estaturaCm = const Value.absent(),
    this.senasParticulares = const Value.absent(),
    this.ropaHabitual = const Value.absent(),
    this.lugaresFrecuentes = const Value.absent(),
    this.camposAutorizados = const Value.absent(),
    required DateTime actualizadoEn,
    this.rowid = const Value.absent(),
  }) : miembroId = Value(miembroId),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<PerfilBusqueda> custom({
    Expression<String>? miembroId,
    Expression<String>? descripcionFisica,
    Expression<int>? estaturaCm,
    Expression<String>? senasParticulares,
    Expression<String>? ropaHabitual,
    Expression<String>? lugaresFrecuentes,
    Expression<String>? camposAutorizados,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (miembroId != null) 'miembro_id': miembroId,
      if (descripcionFisica != null) 'descripcion_fisica': descripcionFisica,
      if (estaturaCm != null) 'estatura_cm': estaturaCm,
      if (senasParticulares != null) 'senas_particulares': senasParticulares,
      if (ropaHabitual != null) 'ropa_habitual': ropaHabitual,
      if (lugaresFrecuentes != null) 'lugares_frecuentes': lugaresFrecuentes,
      if (camposAutorizados != null) 'campos_autorizados': camposAutorizados,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerfilesBusquedaCompanion copyWith({
    Value<String>? miembroId,
    Value<String?>? descripcionFisica,
    Value<int?>? estaturaCm,
    Value<String?>? senasParticulares,
    Value<String?>? ropaHabitual,
    Value<String?>? lugaresFrecuentes,
    Value<String>? camposAutorizados,
    Value<DateTime>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return PerfilesBusquedaCompanion(
      miembroId: miembroId ?? this.miembroId,
      descripcionFisica: descripcionFisica ?? this.descripcionFisica,
      estaturaCm: estaturaCm ?? this.estaturaCm,
      senasParticulares: senasParticulares ?? this.senasParticulares,
      ropaHabitual: ropaHabitual ?? this.ropaHabitual,
      lugaresFrecuentes: lugaresFrecuentes ?? this.lugaresFrecuentes,
      camposAutorizados: camposAutorizados ?? this.camposAutorizados,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (miembroId.present) {
      map['miembro_id'] = Variable<String>(miembroId.value);
    }
    if (descripcionFisica.present) {
      map['descripcion_fisica'] = Variable<String>(descripcionFisica.value);
    }
    if (estaturaCm.present) {
      map['estatura_cm'] = Variable<int>(estaturaCm.value);
    }
    if (senasParticulares.present) {
      map['senas_particulares'] = Variable<String>(senasParticulares.value);
    }
    if (ropaHabitual.present) {
      map['ropa_habitual'] = Variable<String>(ropaHabitual.value);
    }
    if (lugaresFrecuentes.present) {
      map['lugares_frecuentes'] = Variable<String>(lugaresFrecuentes.value);
    }
    if (camposAutorizados.present) {
      map['campos_autorizados'] = Variable<String>(camposAutorizados.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfilesBusquedaCompanion(')
          ..write('miembroId: $miembroId, ')
          ..write('descripcionFisica: $descripcionFisica, ')
          ..write('estaturaCm: $estaturaCm, ')
          ..write('senasParticulares: $senasParticulares, ')
          ..write('ropaHabitual: $ropaHabitual, ')
          ..write('lugaresFrecuentes: $lugaresFrecuentes, ')
          ..write('camposAutorizados: $camposAutorizados, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SolicitudesBusquedaTable extends SolicitudesBusqueda
    with TableInfo<$SolicitudesBusquedaTable, SolicitudBusqueda> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SolicitudesBusquedaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miembroIdMeta = const VerificationMeta(
    'miembroId',
  );
  @override
  late final GeneratedColumn<String> miembroId = GeneratedColumn<String>(
    'miembro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familia_miembros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('borrador'),
  );
  static const VerificationMeta _fichaJsonMeta = const VerificationMeta(
    'fichaJson',
  );
  @override
  late final GeneratedColumn<String> fichaJson = GeneratedColumn<String>(
    'ficha_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autorizacionIdMeta = const VerificationMeta(
    'autorizacionId',
  );
  @override
  late final GeneratedColumn<String> autorizacionId = GeneratedColumn<String>(
    'autorizacion_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _publicacionIdMeta = const VerificationMeta(
    'publicacionId',
  );
  @override
  late final GeneratedColumn<String> publicacionId = GeneratedColumn<String>(
    'publicacion_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadaEnMeta = const VerificationMeta(
    'creadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadaEn = GeneratedColumn<DateTime>(
    'creada_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cerradaEnMeta = const VerificationMeta(
    'cerradaEn',
  );
  @override
  late final GeneratedColumn<DateTime> cerradaEn = GeneratedColumn<DateTime>(
    'cerrada_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    miembroId,
    estado,
    fichaJson,
    autorizacionId,
    publicacionId,
    creadaEn,
    cerradaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'solicitudes_busqueda';
  @override
  VerificationContext validateIntegrity(
    Insertable<SolicitudBusqueda> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('miembro_id')) {
      context.handle(
        _miembroIdMeta,
        miembroId.isAcceptableOrUnknown(data['miembro_id']!, _miembroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_miembroIdMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('ficha_json')) {
      context.handle(
        _fichaJsonMeta,
        fichaJson.isAcceptableOrUnknown(data['ficha_json']!, _fichaJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_fichaJsonMeta);
    }
    if (data.containsKey('autorizacion_id')) {
      context.handle(
        _autorizacionIdMeta,
        autorizacionId.isAcceptableOrUnknown(
          data['autorizacion_id']!,
          _autorizacionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_autorizacionIdMeta);
    }
    if (data.containsKey('publicacion_id')) {
      context.handle(
        _publicacionIdMeta,
        publicacionId.isAcceptableOrUnknown(
          data['publicacion_id']!,
          _publicacionIdMeta,
        ),
      );
    }
    if (data.containsKey('creada_en')) {
      context.handle(
        _creadaEnMeta,
        creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaEnMeta);
    }
    if (data.containsKey('cerrada_en')) {
      context.handle(
        _cerradaEnMeta,
        cerradaEn.isAcceptableOrUnknown(data['cerrada_en']!, _cerradaEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SolicitudBusqueda map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SolicitudBusqueda(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      miembroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}miembro_id'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      fichaJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ficha_json'],
      )!,
      autorizacionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autorizacion_id'],
      )!,
      publicacionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publicacion_id'],
      ),
      creadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada_en'],
      )!,
      cerradaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}cerrada_en'],
      ),
    );
  }

  @override
  $SolicitudesBusquedaTable createAlias(String alias) {
    return $SolicitudesBusquedaTable(attachedDatabase, alias);
  }
}

class SolicitudBusqueda extends DataClass
    implements Insertable<SolicitudBusqueda> {
  final String id;
  final String miembroId;
  final String estado;
  final String fichaJson;
  final String autorizacionId;
  final String? publicacionId;
  final DateTime creadaEn;
  final DateTime? cerradaEn;
  const SolicitudBusqueda({
    required this.id,
    required this.miembroId,
    required this.estado,
    required this.fichaJson,
    required this.autorizacionId,
    this.publicacionId,
    required this.creadaEn,
    this.cerradaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['miembro_id'] = Variable<String>(miembroId);
    map['estado'] = Variable<String>(estado);
    map['ficha_json'] = Variable<String>(fichaJson);
    map['autorizacion_id'] = Variable<String>(autorizacionId);
    if (!nullToAbsent || publicacionId != null) {
      map['publicacion_id'] = Variable<String>(publicacionId);
    }
    map['creada_en'] = Variable<DateTime>(creadaEn);
    if (!nullToAbsent || cerradaEn != null) {
      map['cerrada_en'] = Variable<DateTime>(cerradaEn);
    }
    return map;
  }

  SolicitudesBusquedaCompanion toCompanion(bool nullToAbsent) {
    return SolicitudesBusquedaCompanion(
      id: Value(id),
      miembroId: Value(miembroId),
      estado: Value(estado),
      fichaJson: Value(fichaJson),
      autorizacionId: Value(autorizacionId),
      publicacionId: publicacionId == null && nullToAbsent
          ? const Value.absent()
          : Value(publicacionId),
      creadaEn: Value(creadaEn),
      cerradaEn: cerradaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(cerradaEn),
    );
  }

  factory SolicitudBusqueda.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SolicitudBusqueda(
      id: serializer.fromJson<String>(json['id']),
      miembroId: serializer.fromJson<String>(json['miembroId']),
      estado: serializer.fromJson<String>(json['estado']),
      fichaJson: serializer.fromJson<String>(json['fichaJson']),
      autorizacionId: serializer.fromJson<String>(json['autorizacionId']),
      publicacionId: serializer.fromJson<String?>(json['publicacionId']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
      cerradaEn: serializer.fromJson<DateTime?>(json['cerradaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'miembroId': serializer.toJson<String>(miembroId),
      'estado': serializer.toJson<String>(estado),
      'fichaJson': serializer.toJson<String>(fichaJson),
      'autorizacionId': serializer.toJson<String>(autorizacionId),
      'publicacionId': serializer.toJson<String?>(publicacionId),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
      'cerradaEn': serializer.toJson<DateTime?>(cerradaEn),
    };
  }

  SolicitudBusqueda copyWith({
    String? id,
    String? miembroId,
    String? estado,
    String? fichaJson,
    String? autorizacionId,
    Value<String?> publicacionId = const Value.absent(),
    DateTime? creadaEn,
    Value<DateTime?> cerradaEn = const Value.absent(),
  }) => SolicitudBusqueda(
    id: id ?? this.id,
    miembroId: miembroId ?? this.miembroId,
    estado: estado ?? this.estado,
    fichaJson: fichaJson ?? this.fichaJson,
    autorizacionId: autorizacionId ?? this.autorizacionId,
    publicacionId: publicacionId.present
        ? publicacionId.value
        : this.publicacionId,
    creadaEn: creadaEn ?? this.creadaEn,
    cerradaEn: cerradaEn.present ? cerradaEn.value : this.cerradaEn,
  );
  SolicitudBusqueda copyWithCompanion(SolicitudesBusquedaCompanion data) {
    return SolicitudBusqueda(
      id: data.id.present ? data.id.value : this.id,
      miembroId: data.miembroId.present ? data.miembroId.value : this.miembroId,
      estado: data.estado.present ? data.estado.value : this.estado,
      fichaJson: data.fichaJson.present ? data.fichaJson.value : this.fichaJson,
      autorizacionId: data.autorizacionId.present
          ? data.autorizacionId.value
          : this.autorizacionId,
      publicacionId: data.publicacionId.present
          ? data.publicacionId.value
          : this.publicacionId,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
      cerradaEn: data.cerradaEn.present ? data.cerradaEn.value : this.cerradaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SolicitudBusqueda(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('estado: $estado, ')
          ..write('fichaJson: $fichaJson, ')
          ..write('autorizacionId: $autorizacionId, ')
          ..write('publicacionId: $publicacionId, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('cerradaEn: $cerradaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    miembroId,
    estado,
    fichaJson,
    autorizacionId,
    publicacionId,
    creadaEn,
    cerradaEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SolicitudBusqueda &&
          other.id == this.id &&
          other.miembroId == this.miembroId &&
          other.estado == this.estado &&
          other.fichaJson == this.fichaJson &&
          other.autorizacionId == this.autorizacionId &&
          other.publicacionId == this.publicacionId &&
          other.creadaEn == this.creadaEn &&
          other.cerradaEn == this.cerradaEn);
}

class SolicitudesBusquedaCompanion extends UpdateCompanion<SolicitudBusqueda> {
  final Value<String> id;
  final Value<String> miembroId;
  final Value<String> estado;
  final Value<String> fichaJson;
  final Value<String> autorizacionId;
  final Value<String?> publicacionId;
  final Value<DateTime> creadaEn;
  final Value<DateTime?> cerradaEn;
  final Value<int> rowid;
  const SolicitudesBusquedaCompanion({
    this.id = const Value.absent(),
    this.miembroId = const Value.absent(),
    this.estado = const Value.absent(),
    this.fichaJson = const Value.absent(),
    this.autorizacionId = const Value.absent(),
    this.publicacionId = const Value.absent(),
    this.creadaEn = const Value.absent(),
    this.cerradaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SolicitudesBusquedaCompanion.insert({
    required String id,
    required String miembroId,
    this.estado = const Value.absent(),
    required String fichaJson,
    required String autorizacionId,
    this.publicacionId = const Value.absent(),
    required DateTime creadaEn,
    this.cerradaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       miembroId = Value(miembroId),
       fichaJson = Value(fichaJson),
       autorizacionId = Value(autorizacionId),
       creadaEn = Value(creadaEn);
  static Insertable<SolicitudBusqueda> custom({
    Expression<String>? id,
    Expression<String>? miembroId,
    Expression<String>? estado,
    Expression<String>? fichaJson,
    Expression<String>? autorizacionId,
    Expression<String>? publicacionId,
    Expression<DateTime>? creadaEn,
    Expression<DateTime>? cerradaEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (miembroId != null) 'miembro_id': miembroId,
      if (estado != null) 'estado': estado,
      if (fichaJson != null) 'ficha_json': fichaJson,
      if (autorizacionId != null) 'autorizacion_id': autorizacionId,
      if (publicacionId != null) 'publicacion_id': publicacionId,
      if (creadaEn != null) 'creada_en': creadaEn,
      if (cerradaEn != null) 'cerrada_en': cerradaEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SolicitudesBusquedaCompanion copyWith({
    Value<String>? id,
    Value<String>? miembroId,
    Value<String>? estado,
    Value<String>? fichaJson,
    Value<String>? autorizacionId,
    Value<String?>? publicacionId,
    Value<DateTime>? creadaEn,
    Value<DateTime?>? cerradaEn,
    Value<int>? rowid,
  }) {
    return SolicitudesBusquedaCompanion(
      id: id ?? this.id,
      miembroId: miembroId ?? this.miembroId,
      estado: estado ?? this.estado,
      fichaJson: fichaJson ?? this.fichaJson,
      autorizacionId: autorizacionId ?? this.autorizacionId,
      publicacionId: publicacionId ?? this.publicacionId,
      creadaEn: creadaEn ?? this.creadaEn,
      cerradaEn: cerradaEn ?? this.cerradaEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (miembroId.present) {
      map['miembro_id'] = Variable<String>(miembroId.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (fichaJson.present) {
      map['ficha_json'] = Variable<String>(fichaJson.value);
    }
    if (autorizacionId.present) {
      map['autorizacion_id'] = Variable<String>(autorizacionId.value);
    }
    if (publicacionId.present) {
      map['publicacion_id'] = Variable<String>(publicacionId.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<DateTime>(creadaEn.value);
    }
    if (cerradaEn.present) {
      map['cerrada_en'] = Variable<DateTime>(cerradaEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SolicitudesBusquedaCompanion(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('estado: $estado, ')
          ..write('fichaJson: $fichaJson, ')
          ..write('autorizacionId: $autorizacionId, ')
          ..write('publicacionId: $publicacionId, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('cerradaEn: $cerradaEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AutorizacionesCompartirTable extends AutorizacionesCompartir
    with TableInfo<$AutorizacionesCompartirTable, AutorizacionCompartir> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AutorizacionesCompartirTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miembroIdMeta = const VerificationMeta(
    'miembroId',
  );
  @override
  late final GeneratedColumn<String> miembroId = GeneratedColumn<String>(
    'miembro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familia_miembros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _finalidadMeta = const VerificationMeta(
    'finalidad',
  );
  @override
  late final GeneratedColumn<String> finalidad = GeneratedColumn<String>(
    'finalidad',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _camposMeta = const VerificationMeta('campos');
  @override
  late final GeneratedColumn<String> campos = GeneratedColumn<String>(
    'campos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _otorgadaEnMeta = const VerificationMeta(
    'otorgadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> otorgadaEn = GeneratedColumn<DateTime>(
    'otorgada_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _revocadaEnMeta = const VerificationMeta(
    'revocadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> revocadaEn = GeneratedColumn<DateTime>(
    'revocada_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    miembroId,
    finalidad,
    campos,
    otorgadaEn,
    revocadaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'autorizaciones_compartir';
  @override
  VerificationContext validateIntegrity(
    Insertable<AutorizacionCompartir> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('miembro_id')) {
      context.handle(
        _miembroIdMeta,
        miembroId.isAcceptableOrUnknown(data['miembro_id']!, _miembroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_miembroIdMeta);
    }
    if (data.containsKey('finalidad')) {
      context.handle(
        _finalidadMeta,
        finalidad.isAcceptableOrUnknown(data['finalidad']!, _finalidadMeta),
      );
    } else if (isInserting) {
      context.missing(_finalidadMeta);
    }
    if (data.containsKey('campos')) {
      context.handle(
        _camposMeta,
        campos.isAcceptableOrUnknown(data['campos']!, _camposMeta),
      );
    } else if (isInserting) {
      context.missing(_camposMeta);
    }
    if (data.containsKey('otorgada_en')) {
      context.handle(
        _otorgadaEnMeta,
        otorgadaEn.isAcceptableOrUnknown(data['otorgada_en']!, _otorgadaEnMeta),
      );
    } else if (isInserting) {
      context.missing(_otorgadaEnMeta);
    }
    if (data.containsKey('revocada_en')) {
      context.handle(
        _revocadaEnMeta,
        revocadaEn.isAcceptableOrUnknown(data['revocada_en']!, _revocadaEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AutorizacionCompartir map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AutorizacionCompartir(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      miembroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}miembro_id'],
      )!,
      finalidad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finalidad'],
      )!,
      campos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campos'],
      )!,
      otorgadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}otorgada_en'],
      )!,
      revocadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}revocada_en'],
      ),
    );
  }

  @override
  $AutorizacionesCompartirTable createAlias(String alias) {
    return $AutorizacionesCompartirTable(attachedDatabase, alias);
  }
}

class AutorizacionCompartir extends DataClass
    implements Insertable<AutorizacionCompartir> {
  final String id;
  final String miembroId;
  final String finalidad;
  final String campos;
  final DateTime otorgadaEn;
  final DateTime? revocadaEn;
  const AutorizacionCompartir({
    required this.id,
    required this.miembroId,
    required this.finalidad,
    required this.campos,
    required this.otorgadaEn,
    this.revocadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['miembro_id'] = Variable<String>(miembroId);
    map['finalidad'] = Variable<String>(finalidad);
    map['campos'] = Variable<String>(campos);
    map['otorgada_en'] = Variable<DateTime>(otorgadaEn);
    if (!nullToAbsent || revocadaEn != null) {
      map['revocada_en'] = Variable<DateTime>(revocadaEn);
    }
    return map;
  }

  AutorizacionesCompartirCompanion toCompanion(bool nullToAbsent) {
    return AutorizacionesCompartirCompanion(
      id: Value(id),
      miembroId: Value(miembroId),
      finalidad: Value(finalidad),
      campos: Value(campos),
      otorgadaEn: Value(otorgadaEn),
      revocadaEn: revocadaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(revocadaEn),
    );
  }

  factory AutorizacionCompartir.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AutorizacionCompartir(
      id: serializer.fromJson<String>(json['id']),
      miembroId: serializer.fromJson<String>(json['miembroId']),
      finalidad: serializer.fromJson<String>(json['finalidad']),
      campos: serializer.fromJson<String>(json['campos']),
      otorgadaEn: serializer.fromJson<DateTime>(json['otorgadaEn']),
      revocadaEn: serializer.fromJson<DateTime?>(json['revocadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'miembroId': serializer.toJson<String>(miembroId),
      'finalidad': serializer.toJson<String>(finalidad),
      'campos': serializer.toJson<String>(campos),
      'otorgadaEn': serializer.toJson<DateTime>(otorgadaEn),
      'revocadaEn': serializer.toJson<DateTime?>(revocadaEn),
    };
  }

  AutorizacionCompartir copyWith({
    String? id,
    String? miembroId,
    String? finalidad,
    String? campos,
    DateTime? otorgadaEn,
    Value<DateTime?> revocadaEn = const Value.absent(),
  }) => AutorizacionCompartir(
    id: id ?? this.id,
    miembroId: miembroId ?? this.miembroId,
    finalidad: finalidad ?? this.finalidad,
    campos: campos ?? this.campos,
    otorgadaEn: otorgadaEn ?? this.otorgadaEn,
    revocadaEn: revocadaEn.present ? revocadaEn.value : this.revocadaEn,
  );
  AutorizacionCompartir copyWithCompanion(
    AutorizacionesCompartirCompanion data,
  ) {
    return AutorizacionCompartir(
      id: data.id.present ? data.id.value : this.id,
      miembroId: data.miembroId.present ? data.miembroId.value : this.miembroId,
      finalidad: data.finalidad.present ? data.finalidad.value : this.finalidad,
      campos: data.campos.present ? data.campos.value : this.campos,
      otorgadaEn: data.otorgadaEn.present
          ? data.otorgadaEn.value
          : this.otorgadaEn,
      revocadaEn: data.revocadaEn.present
          ? data.revocadaEn.value
          : this.revocadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AutorizacionCompartir(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('finalidad: $finalidad, ')
          ..write('campos: $campos, ')
          ..write('otorgadaEn: $otorgadaEn, ')
          ..write('revocadaEn: $revocadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, miembroId, finalidad, campos, otorgadaEn, revocadaEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AutorizacionCompartir &&
          other.id == this.id &&
          other.miembroId == this.miembroId &&
          other.finalidad == this.finalidad &&
          other.campos == this.campos &&
          other.otorgadaEn == this.otorgadaEn &&
          other.revocadaEn == this.revocadaEn);
}

class AutorizacionesCompartirCompanion
    extends UpdateCompanion<AutorizacionCompartir> {
  final Value<String> id;
  final Value<String> miembroId;
  final Value<String> finalidad;
  final Value<String> campos;
  final Value<DateTime> otorgadaEn;
  final Value<DateTime?> revocadaEn;
  final Value<int> rowid;
  const AutorizacionesCompartirCompanion({
    this.id = const Value.absent(),
    this.miembroId = const Value.absent(),
    this.finalidad = const Value.absent(),
    this.campos = const Value.absent(),
    this.otorgadaEn = const Value.absent(),
    this.revocadaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AutorizacionesCompartirCompanion.insert({
    required String id,
    required String miembroId,
    required String finalidad,
    required String campos,
    required DateTime otorgadaEn,
    this.revocadaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       miembroId = Value(miembroId),
       finalidad = Value(finalidad),
       campos = Value(campos),
       otorgadaEn = Value(otorgadaEn);
  static Insertable<AutorizacionCompartir> custom({
    Expression<String>? id,
    Expression<String>? miembroId,
    Expression<String>? finalidad,
    Expression<String>? campos,
    Expression<DateTime>? otorgadaEn,
    Expression<DateTime>? revocadaEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (miembroId != null) 'miembro_id': miembroId,
      if (finalidad != null) 'finalidad': finalidad,
      if (campos != null) 'campos': campos,
      if (otorgadaEn != null) 'otorgada_en': otorgadaEn,
      if (revocadaEn != null) 'revocada_en': revocadaEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AutorizacionesCompartirCompanion copyWith({
    Value<String>? id,
    Value<String>? miembroId,
    Value<String>? finalidad,
    Value<String>? campos,
    Value<DateTime>? otorgadaEn,
    Value<DateTime?>? revocadaEn,
    Value<int>? rowid,
  }) {
    return AutorizacionesCompartirCompanion(
      id: id ?? this.id,
      miembroId: miembroId ?? this.miembroId,
      finalidad: finalidad ?? this.finalidad,
      campos: campos ?? this.campos,
      otorgadaEn: otorgadaEn ?? this.otorgadaEn,
      revocadaEn: revocadaEn ?? this.revocadaEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (miembroId.present) {
      map['miembro_id'] = Variable<String>(miembroId.value);
    }
    if (finalidad.present) {
      map['finalidad'] = Variable<String>(finalidad.value);
    }
    if (campos.present) {
      map['campos'] = Variable<String>(campos.value);
    }
    if (otorgadaEn.present) {
      map['otorgada_en'] = Variable<DateTime>(otorgadaEn.value);
    }
    if (revocadaEn.present) {
      map['revocada_en'] = Variable<DateTime>(revocadaEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AutorizacionesCompartirCompanion(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('finalidad: $finalidad, ')
          ..write('campos: $campos, ')
          ..write('otorgadaEn: $otorgadaEn, ')
          ..write('revocadaEn: $revocadaEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FotosFamiliaresTable extends FotosFamiliares
    with TableInfo<$FotosFamiliaresTable, FotoFamiliar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FotosFamiliaresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _miembroIdMeta = const VerificationMeta(
    'miembroId',
  );
  @override
  late final GeneratedColumn<String> miembroId = GeneratedColumn<String>(
    'miembro_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familia_miembros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [miembroId, bytes, actualizadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fotos_familiares';
  @override
  VerificationContext validateIntegrity(
    Insertable<FotoFamiliar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('miembro_id')) {
      context.handle(
        _miembroIdMeta,
        miembroId.isAcceptableOrUnknown(data['miembro_id']!, _miembroIdMeta),
      );
    } else if (isInserting) {
      context.missing(_miembroIdMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {miembroId};
  @override
  FotoFamiliar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FotoFamiliar(
      miembroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}miembro_id'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $FotosFamiliaresTable createAlias(String alias) {
    return $FotosFamiliaresTable(attachedDatabase, alias);
  }
}

class FotoFamiliar extends DataClass implements Insertable<FotoFamiliar> {
  final String miembroId;
  final Uint8List bytes;
  final DateTime actualizadoEn;
  const FotoFamiliar({
    required this.miembroId,
    required this.bytes,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['miembro_id'] = Variable<String>(miembroId);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    return map;
  }

  FotosFamiliaresCompanion toCompanion(bool nullToAbsent) {
    return FotosFamiliaresCompanion(
      miembroId: Value(miembroId),
      bytes: Value(bytes),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory FotoFamiliar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FotoFamiliar(
      miembroId: serializer.fromJson<String>(json['miembroId']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'miembroId': serializer.toJson<String>(miembroId),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  FotoFamiliar copyWith({
    String? miembroId,
    Uint8List? bytes,
    DateTime? actualizadoEn,
  }) => FotoFamiliar(
    miembroId: miembroId ?? this.miembroId,
    bytes: bytes ?? this.bytes,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  FotoFamiliar copyWithCompanion(FotosFamiliaresCompanion data) {
    return FotoFamiliar(
      miembroId: data.miembroId.present ? data.miembroId.value : this.miembroId,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FotoFamiliar(')
          ..write('miembroId: $miembroId, ')
          ..write('bytes: $bytes, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(miembroId, $driftBlobEquality.hash(bytes), actualizadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FotoFamiliar &&
          other.miembroId == this.miembroId &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.actualizadoEn == this.actualizadoEn);
}

class FotosFamiliaresCompanion extends UpdateCompanion<FotoFamiliar> {
  final Value<String> miembroId;
  final Value<Uint8List> bytes;
  final Value<DateTime> actualizadoEn;
  final Value<int> rowid;
  const FotosFamiliaresCompanion({
    this.miembroId = const Value.absent(),
    this.bytes = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FotosFamiliaresCompanion.insert({
    required String miembroId,
    required Uint8List bytes,
    required DateTime actualizadoEn,
    this.rowid = const Value.absent(),
  }) : miembroId = Value(miembroId),
       bytes = Value(bytes),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<FotoFamiliar> custom({
    Expression<String>? miembroId,
    Expression<Uint8List>? bytes,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (miembroId != null) 'miembro_id': miembroId,
      if (bytes != null) 'bytes': bytes,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FotosFamiliaresCompanion copyWith({
    Value<String>? miembroId,
    Value<Uint8List>? bytes,
    Value<DateTime>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return FotosFamiliaresCompanion(
      miembroId: miembroId ?? this.miembroId,
      bytes: bytes ?? this.bytes,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (miembroId.present) {
      map['miembro_id'] = Variable<String>(miembroId.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FotosFamiliaresCompanion(')
          ..write('miembroId: $miembroId, ')
          ..write('bytes: $bytes, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MuestrasRostroTable extends MuestrasRostro
    with TableInfo<$MuestrasRostroTable, MuestraRostro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MuestrasRostroTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miembroIdMeta = const VerificationMeta(
    'miembroId',
  );
  @override
  late final GeneratedColumn<String> miembroId = GeneratedColumn<String>(
    'miembro_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familia_miembros (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _modeloMeta = const VerificationMeta('modelo');
  @override
  late final GeneratedColumn<String> modelo = GeneratedColumn<String>(
    'modelo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vectorMeta = const VerificationMeta('vector');
  @override
  late final GeneratedColumn<Uint8List> vector = GeneratedColumn<Uint8List>(
    'vector',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadaEnMeta = const VerificationMeta(
    'creadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadaEn = GeneratedColumn<DateTime>(
    'creada_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    miembroId,
    modelo,
    vector,
    creadaEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'muestras_rostro';
  @override
  VerificationContext validateIntegrity(
    Insertable<MuestraRostro> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('miembro_id')) {
      context.handle(
        _miembroIdMeta,
        miembroId.isAcceptableOrUnknown(data['miembro_id']!, _miembroIdMeta),
      );
    }
    if (data.containsKey('modelo')) {
      context.handle(
        _modeloMeta,
        modelo.isAcceptableOrUnknown(data['modelo']!, _modeloMeta),
      );
    } else if (isInserting) {
      context.missing(_modeloMeta);
    }
    if (data.containsKey('vector')) {
      context.handle(
        _vectorMeta,
        vector.isAcceptableOrUnknown(data['vector']!, _vectorMeta),
      );
    } else if (isInserting) {
      context.missing(_vectorMeta);
    }
    if (data.containsKey('creada_en')) {
      context.handle(
        _creadaEnMeta,
        creadaEn.isAcceptableOrUnknown(data['creada_en']!, _creadaEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadaEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MuestraRostro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MuestraRostro(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      miembroId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}miembro_id'],
      ),
      modelo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modelo'],
      )!,
      vector: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}vector'],
      )!,
      creadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creada_en'],
      )!,
    );
  }

  @override
  $MuestrasRostroTable createAlias(String alias) {
    return $MuestrasRostroTable(attachedDatabase, alias);
  }
}

class MuestraRostro extends DataClass implements Insertable<MuestraRostro> {
  final String id;
  final String? miembroId;

  /// Modelo que calculó el vector: los de modelos distintos no se comparan.
  final String modelo;
  final Uint8List vector;
  final DateTime creadaEn;
  const MuestraRostro({
    required this.id,
    this.miembroId,
    required this.modelo,
    required this.vector,
    required this.creadaEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || miembroId != null) {
      map['miembro_id'] = Variable<String>(miembroId);
    }
    map['modelo'] = Variable<String>(modelo);
    map['vector'] = Variable<Uint8List>(vector);
    map['creada_en'] = Variable<DateTime>(creadaEn);
    return map;
  }

  MuestrasRostroCompanion toCompanion(bool nullToAbsent) {
    return MuestrasRostroCompanion(
      id: Value(id),
      miembroId: miembroId == null && nullToAbsent
          ? const Value.absent()
          : Value(miembroId),
      modelo: Value(modelo),
      vector: Value(vector),
      creadaEn: Value(creadaEn),
    );
  }

  factory MuestraRostro.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MuestraRostro(
      id: serializer.fromJson<String>(json['id']),
      miembroId: serializer.fromJson<String?>(json['miembroId']),
      modelo: serializer.fromJson<String>(json['modelo']),
      vector: serializer.fromJson<Uint8List>(json['vector']),
      creadaEn: serializer.fromJson<DateTime>(json['creadaEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'miembroId': serializer.toJson<String?>(miembroId),
      'modelo': serializer.toJson<String>(modelo),
      'vector': serializer.toJson<Uint8List>(vector),
      'creadaEn': serializer.toJson<DateTime>(creadaEn),
    };
  }

  MuestraRostro copyWith({
    String? id,
    Value<String?> miembroId = const Value.absent(),
    String? modelo,
    Uint8List? vector,
    DateTime? creadaEn,
  }) => MuestraRostro(
    id: id ?? this.id,
    miembroId: miembroId.present ? miembroId.value : this.miembroId,
    modelo: modelo ?? this.modelo,
    vector: vector ?? this.vector,
    creadaEn: creadaEn ?? this.creadaEn,
  );
  MuestraRostro copyWithCompanion(MuestrasRostroCompanion data) {
    return MuestraRostro(
      id: data.id.present ? data.id.value : this.id,
      miembroId: data.miembroId.present ? data.miembroId.value : this.miembroId,
      modelo: data.modelo.present ? data.modelo.value : this.modelo,
      vector: data.vector.present ? data.vector.value : this.vector,
      creadaEn: data.creadaEn.present ? data.creadaEn.value : this.creadaEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MuestraRostro(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('modelo: $modelo, ')
          ..write('vector: $vector, ')
          ..write('creadaEn: $creadaEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    miembroId,
    modelo,
    $driftBlobEquality.hash(vector),
    creadaEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MuestraRostro &&
          other.id == this.id &&
          other.miembroId == this.miembroId &&
          other.modelo == this.modelo &&
          $driftBlobEquality.equals(other.vector, this.vector) &&
          other.creadaEn == this.creadaEn);
}

class MuestrasRostroCompanion extends UpdateCompanion<MuestraRostro> {
  final Value<String> id;
  final Value<String?> miembroId;
  final Value<String> modelo;
  final Value<Uint8List> vector;
  final Value<DateTime> creadaEn;
  final Value<int> rowid;
  const MuestrasRostroCompanion({
    this.id = const Value.absent(),
    this.miembroId = const Value.absent(),
    this.modelo = const Value.absent(),
    this.vector = const Value.absent(),
    this.creadaEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MuestrasRostroCompanion.insert({
    required String id,
    this.miembroId = const Value.absent(),
    required String modelo,
    required Uint8List vector,
    required DateTime creadaEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       modelo = Value(modelo),
       vector = Value(vector),
       creadaEn = Value(creadaEn);
  static Insertable<MuestraRostro> custom({
    Expression<String>? id,
    Expression<String>? miembroId,
    Expression<String>? modelo,
    Expression<Uint8List>? vector,
    Expression<DateTime>? creadaEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (miembroId != null) 'miembro_id': miembroId,
      if (modelo != null) 'modelo': modelo,
      if (vector != null) 'vector': vector,
      if (creadaEn != null) 'creada_en': creadaEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MuestrasRostroCompanion copyWith({
    Value<String>? id,
    Value<String?>? miembroId,
    Value<String>? modelo,
    Value<Uint8List>? vector,
    Value<DateTime>? creadaEn,
    Value<int>? rowid,
  }) {
    return MuestrasRostroCompanion(
      id: id ?? this.id,
      miembroId: miembroId ?? this.miembroId,
      modelo: modelo ?? this.modelo,
      vector: vector ?? this.vector,
      creadaEn: creadaEn ?? this.creadaEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (miembroId.present) {
      map['miembro_id'] = Variable<String>(miembroId.value);
    }
    if (modelo.present) {
      map['modelo'] = Variable<String>(modelo.value);
    }
    if (vector.present) {
      map['vector'] = Variable<Uint8List>(vector.value);
    }
    if (creadaEn.present) {
      map['creada_en'] = Variable<DateTime>(creadaEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MuestrasRostroCompanion(')
          ..write('id: $id, ')
          ..write('miembroId: $miembroId, ')
          ..write('modelo: $modelo, ')
          ..write('vector: $vector, ')
          ..write('creadaEn: $creadaEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesRostroTable extends AjustesRostro
    with TableInfo<$AjustesRostroTable, AjusteRostro> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesRostroTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _versionConsentimientoMeta =
      const VerificationMeta('versionConsentimiento');
  @override
  late final GeneratedColumn<int> versionConsentimiento = GeneratedColumn<int>(
    'version_consentimiento',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activadoEnMeta = const VerificationMeta(
    'activadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> activadoEn = GeneratedColumn<DateTime>(
    'activado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, versionConsentimiento, activadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes_rostro';
  @override
  VerificationContext validateIntegrity(
    Insertable<AjusteRostro> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('version_consentimiento')) {
      context.handle(
        _versionConsentimientoMeta,
        versionConsentimiento.isAcceptableOrUnknown(
          data['version_consentimiento']!,
          _versionConsentimientoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionConsentimientoMeta);
    }
    if (data.containsKey('activado_en')) {
      context.handle(
        _activadoEnMeta,
        activadoEn.isAcceptableOrUnknown(data['activado_en']!, _activadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_activadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AjusteRostro map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AjusteRostro(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      versionConsentimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_consentimiento'],
      )!,
      activadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}activado_en'],
      )!,
    );
  }

  @override
  $AjustesRostroTable createAlias(String alias) {
    return $AjustesRostroTable(attachedDatabase, alias);
  }
}

class AjusteRostro extends DataClass implements Insertable<AjusteRostro> {
  final int id;
  final int versionConsentimiento;
  final DateTime activadoEn;
  const AjusteRostro({
    required this.id,
    required this.versionConsentimiento,
    required this.activadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['version_consentimiento'] = Variable<int>(versionConsentimiento);
    map['activado_en'] = Variable<DateTime>(activadoEn);
    return map;
  }

  AjustesRostroCompanion toCompanion(bool nullToAbsent) {
    return AjustesRostroCompanion(
      id: Value(id),
      versionConsentimiento: Value(versionConsentimiento),
      activadoEn: Value(activadoEn),
    );
  }

  factory AjusteRostro.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AjusteRostro(
      id: serializer.fromJson<int>(json['id']),
      versionConsentimiento: serializer.fromJson<int>(
        json['versionConsentimiento'],
      ),
      activadoEn: serializer.fromJson<DateTime>(json['activadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'versionConsentimiento': serializer.toJson<int>(versionConsentimiento),
      'activadoEn': serializer.toJson<DateTime>(activadoEn),
    };
  }

  AjusteRostro copyWith({
    int? id,
    int? versionConsentimiento,
    DateTime? activadoEn,
  }) => AjusteRostro(
    id: id ?? this.id,
    versionConsentimiento: versionConsentimiento ?? this.versionConsentimiento,
    activadoEn: activadoEn ?? this.activadoEn,
  );
  AjusteRostro copyWithCompanion(AjustesRostroCompanion data) {
    return AjusteRostro(
      id: data.id.present ? data.id.value : this.id,
      versionConsentimiento: data.versionConsentimiento.present
          ? data.versionConsentimiento.value
          : this.versionConsentimiento,
      activadoEn: data.activadoEn.present
          ? data.activadoEn.value
          : this.activadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AjusteRostro(')
          ..write('id: $id, ')
          ..write('versionConsentimiento: $versionConsentimiento, ')
          ..write('activadoEn: $activadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, versionConsentimiento, activadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AjusteRostro &&
          other.id == this.id &&
          other.versionConsentimiento == this.versionConsentimiento &&
          other.activadoEn == this.activadoEn);
}

class AjustesRostroCompanion extends UpdateCompanion<AjusteRostro> {
  final Value<int> id;
  final Value<int> versionConsentimiento;
  final Value<DateTime> activadoEn;
  const AjustesRostroCompanion({
    this.id = const Value.absent(),
    this.versionConsentimiento = const Value.absent(),
    this.activadoEn = const Value.absent(),
  });
  AjustesRostroCompanion.insert({
    this.id = const Value.absent(),
    required int versionConsentimiento,
    required DateTime activadoEn,
  }) : versionConsentimiento = Value(versionConsentimiento),
       activadoEn = Value(activadoEn);
  static Insertable<AjusteRostro> custom({
    Expression<int>? id,
    Expression<int>? versionConsentimiento,
    Expression<DateTime>? activadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (versionConsentimiento != null)
        'version_consentimiento': versionConsentimiento,
      if (activadoEn != null) 'activado_en': activadoEn,
    });
  }

  AjustesRostroCompanion copyWith({
    Value<int>? id,
    Value<int>? versionConsentimiento,
    Value<DateTime>? activadoEn,
  }) {
    return AjustesRostroCompanion(
      id: id ?? this.id,
      versionConsentimiento:
          versionConsentimiento ?? this.versionConsentimiento,
      activadoEn: activadoEn ?? this.activadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (versionConsentimiento.present) {
      map['version_consentimiento'] = Variable<int>(
        versionConsentimiento.value,
      );
    }
    if (activadoEn.present) {
      map['activado_en'] = Variable<DateTime>(activadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesRostroCompanion(')
          ..write('id: $id, ')
          ..write('versionConsentimiento: $versionConsentimiento, ')
          ..write('activadoEn: $activadoEn')
          ..write(')'))
        .toString();
  }
}

abstract class _$FamiliaDatabase extends GeneratedDatabase {
  _$FamiliaDatabase(QueryExecutor e) : super(e);
  $FamiliaDatabaseManager get managers => $FamiliaDatabaseManager(this);
  late final $FamiliaMiembrosTable familiaMiembros = $FamiliaMiembrosTable(
    this,
  );
  late final $ContactosEmergenciaTable contactosEmergencia =
      $ContactosEmergenciaTable(this);
  late final $PerfilesBusquedaTable perfilesBusqueda = $PerfilesBusquedaTable(
    this,
  );
  late final $SolicitudesBusquedaTable solicitudesBusqueda =
      $SolicitudesBusquedaTable(this);
  late final $AutorizacionesCompartirTable autorizacionesCompartir =
      $AutorizacionesCompartirTable(this);
  late final $FotosFamiliaresTable fotosFamiliares = $FotosFamiliaresTable(
    this,
  );
  late final $MuestrasRostroTable muestrasRostro = $MuestrasRostroTable(this);
  late final $AjustesRostroTable ajustesRostro = $AjustesRostroTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    familiaMiembros,
    contactosEmergencia,
    perfilesBusqueda,
    solicitudesBusqueda,
    autorizacionesCompartir,
    fotosFamiliares,
    muestrasRostro,
    ajustesRostro,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'familia_miembros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('contactos_emergencia', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'familia_miembros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('perfiles_busqueda', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'familia_miembros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('solicitudes_busqueda', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'familia_miembros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('autorizaciones_compartir', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'familia_miembros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fotos_familiares', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'familia_miembros',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('muestras_rostro', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$FamiliaMiembrosTableCreateCompanionBuilder =
    FamiliaMiembrosCompanion Function({
      required String id,
      required String nombre,
      Value<String?> parentesco,
      Value<int?> anioNacimiento,
      Value<String?> grupoSanguineo,
      Value<String?> condicionesMedicas,
      Value<String?> medicacion,
      Value<String?> notas,
      required DateTime creadoEn,
      required DateTime actualizadoEn,
      Value<DateTime?> fechaNacimiento,
      Value<bool> nacimientoAproximado,
      Value<String?> contactoTipo,
      Value<String?> contactoTelefono,
      Value<String?> contactoMiembroId,
      Value<int> rowid,
    });
typedef $$FamiliaMiembrosTableUpdateCompanionBuilder =
    FamiliaMiembrosCompanion Function({
      Value<String> id,
      Value<String> nombre,
      Value<String?> parentesco,
      Value<int?> anioNacimiento,
      Value<String?> grupoSanguineo,
      Value<String?> condicionesMedicas,
      Value<String?> medicacion,
      Value<String?> notas,
      Value<DateTime> creadoEn,
      Value<DateTime> actualizadoEn,
      Value<DateTime?> fechaNacimiento,
      Value<bool> nacimientoAproximado,
      Value<String?> contactoTipo,
      Value<String?> contactoTelefono,
      Value<String?> contactoMiembroId,
      Value<int> rowid,
    });

final class $$FamiliaMiembrosTableReferences
    extends BaseReferences<_$FamiliaDatabase, $FamiliaMiembrosTable, Miembro> {
  $$FamiliaMiembrosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $ContactosEmergenciaTable,
    List<ContactoEmergencia>
  >
  _contactosEmergenciaRefsTable(_$FamiliaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.contactosEmergencia,
        aliasName: 'familia_miembros__id__contactos_emergencia__miembro_id',
      );

  $$ContactosEmergenciaTableProcessedTableManager get contactosEmergenciaRefs {
    final manager = $$ContactosEmergenciaTableTableManager(
      $_db,
      $_db.contactosEmergencia,
    ).filter((f) => f.miembroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _contactosEmergenciaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PerfilesBusquedaTable, List<PerfilBusqueda>>
  _perfilesBusquedaRefsTable(_$FamiliaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.perfilesBusqueda,
        aliasName: 'familia_miembros__id__perfiles_busqueda__miembro_id',
      );

  $$PerfilesBusquedaTableProcessedTableManager get perfilesBusquedaRefs {
    final manager = $$PerfilesBusquedaTableTableManager(
      $_db,
      $_db.perfilesBusqueda,
    ).filter((f) => f.miembroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _perfilesBusquedaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SolicitudesBusquedaTable, List<SolicitudBusqueda>>
  _solicitudesBusquedaRefsTable(_$FamiliaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.solicitudesBusqueda,
        aliasName: 'familia_miembros__id__solicitudes_busqueda__miembro_id',
      );

  $$SolicitudesBusquedaTableProcessedTableManager get solicitudesBusquedaRefs {
    final manager = $$SolicitudesBusquedaTableTableManager(
      $_db,
      $_db.solicitudesBusqueda,
    ).filter((f) => f.miembroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _solicitudesBusquedaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AutorizacionesCompartirTable,
    List<AutorizacionCompartir>
  >
  _autorizacionesCompartirRefsTable(_$FamiliaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.autorizacionesCompartir,
        aliasName: 'familia_miembros__id__autorizaciones_compartir__miembro_id',
      );

  $$AutorizacionesCompartirTableProcessedTableManager
  get autorizacionesCompartirRefs {
    final manager = $$AutorizacionesCompartirTableTableManager(
      $_db,
      $_db.autorizacionesCompartir,
    ).filter((f) => f.miembroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _autorizacionesCompartirRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FotosFamiliaresTable, List<FotoFamiliar>>
  _fotosFamiliaresRefsTable(_$FamiliaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.fotosFamiliares,
        aliasName: 'familia_miembros__id__fotos_familiares__miembro_id',
      );

  $$FotosFamiliaresTableProcessedTableManager get fotosFamiliaresRefs {
    final manager = $$FotosFamiliaresTableTableManager(
      $_db,
      $_db.fotosFamiliares,
    ).filter((f) => f.miembroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fotosFamiliaresRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MuestrasRostroTable, List<MuestraRostro>>
  _muestrasRostroRefsTable(_$FamiliaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.muestrasRostro,
        aliasName: 'familia_miembros__id__muestras_rostro__miembro_id',
      );

  $$MuestrasRostroTableProcessedTableManager get muestrasRostroRefs {
    final manager = $$MuestrasRostroTableTableManager(
      $_db,
      $_db.muestrasRostro,
    ).filter((f) => f.miembroId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_muestrasRostroRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FamiliaMiembrosTableFilterComposer
    extends Composer<_$FamiliaDatabase, $FamiliaMiembrosTable> {
  $$FamiliaMiembrosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentesco => $composableBuilder(
    column: $table.parentesco,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get anioNacimiento => $composableBuilder(
    column: $table.anioNacimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grupoSanguineo => $composableBuilder(
    column: $table.grupoSanguineo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get condicionesMedicas => $composableBuilder(
    column: $table.condicionesMedicas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicacion => $composableBuilder(
    column: $table.medicacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get nacimientoAproximado => $composableBuilder(
    column: $table.nacimientoAproximado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactoTipo => $composableBuilder(
    column: $table.contactoTipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactoTelefono => $composableBuilder(
    column: $table.contactoTelefono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactoMiembroId => $composableBuilder(
    column: $table.contactoMiembroId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> contactosEmergenciaRefs(
    Expression<bool> Function($$ContactosEmergenciaTableFilterComposer f) f,
  ) {
    final $$ContactosEmergenciaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.contactosEmergencia,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ContactosEmergenciaTableFilterComposer(
            $db: $db,
            $table: $db.contactosEmergencia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> perfilesBusquedaRefs(
    Expression<bool> Function($$PerfilesBusquedaTableFilterComposer f) f,
  ) {
    final $$PerfilesBusquedaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.perfilesBusqueda,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilesBusquedaTableFilterComposer(
            $db: $db,
            $table: $db.perfilesBusqueda,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> solicitudesBusquedaRefs(
    Expression<bool> Function($$SolicitudesBusquedaTableFilterComposer f) f,
  ) {
    final $$SolicitudesBusquedaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.solicitudesBusqueda,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SolicitudesBusquedaTableFilterComposer(
            $db: $db,
            $table: $db.solicitudesBusqueda,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> autorizacionesCompartirRefs(
    Expression<bool> Function($$AutorizacionesCompartirTableFilterComposer f) f,
  ) {
    final $$AutorizacionesCompartirTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.autorizacionesCompartir,
          getReferencedColumn: (t) => t.miembroId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AutorizacionesCompartirTableFilterComposer(
                $db: $db,
                $table: $db.autorizacionesCompartir,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> fotosFamiliaresRefs(
    Expression<bool> Function($$FotosFamiliaresTableFilterComposer f) f,
  ) {
    final $$FotosFamiliaresTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fotosFamiliares,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FotosFamiliaresTableFilterComposer(
            $db: $db,
            $table: $db.fotosFamiliares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> muestrasRostroRefs(
    Expression<bool> Function($$MuestrasRostroTableFilterComposer f) f,
  ) {
    final $$MuestrasRostroTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.muestrasRostro,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MuestrasRostroTableFilterComposer(
            $db: $db,
            $table: $db.muestrasRostro,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FamiliaMiembrosTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $FamiliaMiembrosTable> {
  $$FamiliaMiembrosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentesco => $composableBuilder(
    column: $table.parentesco,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get anioNacimiento => $composableBuilder(
    column: $table.anioNacimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grupoSanguineo => $composableBuilder(
    column: $table.grupoSanguineo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condicionesMedicas => $composableBuilder(
    column: $table.condicionesMedicas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicacion => $composableBuilder(
    column: $table.medicacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notas => $composableBuilder(
    column: $table.notas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get nacimientoAproximado => $composableBuilder(
    column: $table.nacimientoAproximado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactoTipo => $composableBuilder(
    column: $table.contactoTipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactoTelefono => $composableBuilder(
    column: $table.contactoTelefono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactoMiembroId => $composableBuilder(
    column: $table.contactoMiembroId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamiliaMiembrosTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $FamiliaMiembrosTable> {
  $$FamiliaMiembrosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get parentesco => $composableBuilder(
    column: $table.parentesco,
    builder: (column) => column,
  );

  GeneratedColumn<int> get anioNacimiento => $composableBuilder(
    column: $table.anioNacimiento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get grupoSanguineo => $composableBuilder(
    column: $table.grupoSanguineo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get condicionesMedicas => $composableBuilder(
    column: $table.condicionesMedicas,
    builder: (column) => column,
  );

  GeneratedColumn<String> get medicacion => $composableBuilder(
    column: $table.medicacion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notas =>
      $composableBuilder(column: $table.notas, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get nacimientoAproximado => $composableBuilder(
    column: $table.nacimientoAproximado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactoTipo => $composableBuilder(
    column: $table.contactoTipo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactoTelefono => $composableBuilder(
    column: $table.contactoTelefono,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactoMiembroId => $composableBuilder(
    column: $table.contactoMiembroId,
    builder: (column) => column,
  );

  Expression<T> contactosEmergenciaRefs<T extends Object>(
    Expression<T> Function($$ContactosEmergenciaTableAnnotationComposer a) f,
  ) {
    final $$ContactosEmergenciaTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.contactosEmergencia,
          getReferencedColumn: (t) => t.miembroId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ContactosEmergenciaTableAnnotationComposer(
                $db: $db,
                $table: $db.contactosEmergencia,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> perfilesBusquedaRefs<T extends Object>(
    Expression<T> Function($$PerfilesBusquedaTableAnnotationComposer a) f,
  ) {
    final $$PerfilesBusquedaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.perfilesBusqueda,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilesBusquedaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfilesBusqueda,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> solicitudesBusquedaRefs<T extends Object>(
    Expression<T> Function($$SolicitudesBusquedaTableAnnotationComposer a) f,
  ) {
    final $$SolicitudesBusquedaTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.solicitudesBusqueda,
          getReferencedColumn: (t) => t.miembroId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SolicitudesBusquedaTableAnnotationComposer(
                $db: $db,
                $table: $db.solicitudesBusqueda,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> autorizacionesCompartirRefs<T extends Object>(
    Expression<T> Function($$AutorizacionesCompartirTableAnnotationComposer a)
    f,
  ) {
    final $$AutorizacionesCompartirTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.autorizacionesCompartir,
          getReferencedColumn: (t) => t.miembroId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AutorizacionesCompartirTableAnnotationComposer(
                $db: $db,
                $table: $db.autorizacionesCompartir,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> fotosFamiliaresRefs<T extends Object>(
    Expression<T> Function($$FotosFamiliaresTableAnnotationComposer a) f,
  ) {
    final $$FotosFamiliaresTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fotosFamiliares,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FotosFamiliaresTableAnnotationComposer(
            $db: $db,
            $table: $db.fotosFamiliares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> muestrasRostroRefs<T extends Object>(
    Expression<T> Function($$MuestrasRostroTableAnnotationComposer a) f,
  ) {
    final $$MuestrasRostroTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.muestrasRostro,
      getReferencedColumn: (t) => t.miembroId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MuestrasRostroTableAnnotationComposer(
            $db: $db,
            $table: $db.muestrasRostro,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FamiliaMiembrosTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $FamiliaMiembrosTable,
          Miembro,
          $$FamiliaMiembrosTableFilterComposer,
          $$FamiliaMiembrosTableOrderingComposer,
          $$FamiliaMiembrosTableAnnotationComposer,
          $$FamiliaMiembrosTableCreateCompanionBuilder,
          $$FamiliaMiembrosTableUpdateCompanionBuilder,
          (Miembro, $$FamiliaMiembrosTableReferences),
          Miembro,
          PrefetchHooks Function({
            bool contactosEmergenciaRefs,
            bool perfilesBusquedaRefs,
            bool solicitudesBusquedaRefs,
            bool autorizacionesCompartirRefs,
            bool fotosFamiliaresRefs,
            bool muestrasRostroRefs,
          })
        > {
  $$FamiliaMiembrosTableTableManager(
    _$FamiliaDatabase db,
    $FamiliaMiembrosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamiliaMiembrosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamiliaMiembrosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamiliaMiembrosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> parentesco = const Value.absent(),
                Value<int?> anioNacimiento = const Value.absent(),
                Value<String?> grupoSanguineo = const Value.absent(),
                Value<String?> condicionesMedicas = const Value.absent(),
                Value<String?> medicacion = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<DateTime?> fechaNacimiento = const Value.absent(),
                Value<bool> nacimientoAproximado = const Value.absent(),
                Value<String?> contactoTipo = const Value.absent(),
                Value<String?> contactoTelefono = const Value.absent(),
                Value<String?> contactoMiembroId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamiliaMiembrosCompanion(
                id: id,
                nombre: nombre,
                parentesco: parentesco,
                anioNacimiento: anioNacimiento,
                grupoSanguineo: grupoSanguineo,
                condicionesMedicas: condicionesMedicas,
                medicacion: medicacion,
                notas: notas,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                fechaNacimiento: fechaNacimiento,
                nacimientoAproximado: nacimientoAproximado,
                contactoTipo: contactoTipo,
                contactoTelefono: contactoTelefono,
                contactoMiembroId: contactoMiembroId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                Value<String?> parentesco = const Value.absent(),
                Value<int?> anioNacimiento = const Value.absent(),
                Value<String?> grupoSanguineo = const Value.absent(),
                Value<String?> condicionesMedicas = const Value.absent(),
                Value<String?> medicacion = const Value.absent(),
                Value<String?> notas = const Value.absent(),
                required DateTime creadoEn,
                required DateTime actualizadoEn,
                Value<DateTime?> fechaNacimiento = const Value.absent(),
                Value<bool> nacimientoAproximado = const Value.absent(),
                Value<String?> contactoTipo = const Value.absent(),
                Value<String?> contactoTelefono = const Value.absent(),
                Value<String?> contactoMiembroId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamiliaMiembrosCompanion.insert(
                id: id,
                nombre: nombre,
                parentesco: parentesco,
                anioNacimiento: anioNacimiento,
                grupoSanguineo: grupoSanguineo,
                condicionesMedicas: condicionesMedicas,
                medicacion: medicacion,
                notas: notas,
                creadoEn: creadoEn,
                actualizadoEn: actualizadoEn,
                fechaNacimiento: fechaNacimiento,
                nacimientoAproximado: nacimientoAproximado,
                contactoTipo: contactoTipo,
                contactoTelefono: contactoTelefono,
                contactoMiembroId: contactoMiembroId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FamiliaMiembrosTable, Miembro>(table),
                  $$FamiliaMiembrosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                contactosEmergenciaRefs = false,
                perfilesBusquedaRefs = false,
                solicitudesBusquedaRefs = false,
                autorizacionesCompartirRefs = false,
                fotosFamiliaresRefs = false,
                muestrasRostroRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (contactosEmergenciaRefs) db.contactosEmergencia,
                    if (perfilesBusquedaRefs) db.perfilesBusqueda,
                    if (solicitudesBusquedaRefs) db.solicitudesBusqueda,
                    if (autorizacionesCompartirRefs) db.autorizacionesCompartir,
                    if (fotosFamiliaresRefs) db.fotosFamiliares,
                    if (muestrasRostroRefs) db.muestrasRostro,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (contactosEmergenciaRefs)
                        await $_getPrefetchedDataByColumns<
                          Miembro,
                          $FamiliaMiembrosTable,
                          ContactoEmergencia,
                          $ContactosEmergenciaTable
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliaMiembrosTableReferences
                              ._contactosEmergenciaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliaMiembrosTableReferences(
                                db,
                                table,
                                p0,
                              ).contactosEmergenciaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'miembro_id',
                          typedResults: items,
                        ),
                      if (perfilesBusquedaRefs)
                        await $_getPrefetchedDataByColumns<
                          Miembro,
                          $FamiliaMiembrosTable,
                          PerfilBusqueda,
                          $PerfilesBusquedaTable
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliaMiembrosTableReferences
                              ._perfilesBusquedaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliaMiembrosTableReferences(
                                db,
                                table,
                                p0,
                              ).perfilesBusquedaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'miembro_id',
                          typedResults: items,
                        ),
                      if (solicitudesBusquedaRefs)
                        await $_getPrefetchedDataByColumns<
                          Miembro,
                          $FamiliaMiembrosTable,
                          SolicitudBusqueda,
                          $SolicitudesBusquedaTable
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliaMiembrosTableReferences
                              ._solicitudesBusquedaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliaMiembrosTableReferences(
                                db,
                                table,
                                p0,
                              ).solicitudesBusquedaRefs,
                          currentColumn: 'id',
                          referencedColumn: 'miembro_id',
                          typedResults: items,
                        ),
                      if (autorizacionesCompartirRefs)
                        await $_getPrefetchedDataByColumns<
                          Miembro,
                          $FamiliaMiembrosTable,
                          AutorizacionCompartir,
                          $AutorizacionesCompartirTable
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliaMiembrosTableReferences
                              ._autorizacionesCompartirRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliaMiembrosTableReferences(
                                db,
                                table,
                                p0,
                              ).autorizacionesCompartirRefs,
                          currentColumn: 'id',
                          referencedColumn: 'miembro_id',
                          typedResults: items,
                        ),
                      if (fotosFamiliaresRefs)
                        await $_getPrefetchedDataByColumns<
                          Miembro,
                          $FamiliaMiembrosTable,
                          FotoFamiliar,
                          $FotosFamiliaresTable
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliaMiembrosTableReferences
                              ._fotosFamiliaresRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliaMiembrosTableReferences(
                                db,
                                table,
                                p0,
                              ).fotosFamiliaresRefs,
                          currentColumn: 'id',
                          referencedColumn: 'miembro_id',
                          typedResults: items,
                        ),
                      if (muestrasRostroRefs)
                        await $_getPrefetchedDataByColumns<
                          Miembro,
                          $FamiliaMiembrosTable,
                          MuestraRostro,
                          $MuestrasRostroTable
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliaMiembrosTableReferences
                              ._muestrasRostroRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliaMiembrosTableReferences(
                                db,
                                table,
                                p0,
                              ).muestrasRostroRefs,
                          currentColumn: 'id',
                          referencedColumn: 'miembro_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FamiliaMiembrosTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $FamiliaMiembrosTable,
      Miembro,
      $$FamiliaMiembrosTableFilterComposer,
      $$FamiliaMiembrosTableOrderingComposer,
      $$FamiliaMiembrosTableAnnotationComposer,
      $$FamiliaMiembrosTableCreateCompanionBuilder,
      $$FamiliaMiembrosTableUpdateCompanionBuilder,
      (Miembro, $$FamiliaMiembrosTableReferences),
      Miembro,
      PrefetchHooks Function({
        bool contactosEmergenciaRefs,
        bool perfilesBusquedaRefs,
        bool solicitudesBusquedaRefs,
        bool autorizacionesCompartirRefs,
        bool fotosFamiliaresRefs,
        bool muestrasRostroRefs,
      })
    >;
typedef $$ContactosEmergenciaTableCreateCompanionBuilder =
    ContactosEmergenciaCompanion Function({
      required String id,
      Value<String?> miembroId,
      required String nombre,
      required String telefono,
      Value<String?> relacion,
      Value<int> prioridad,
      required DateTime creadoEn,
      Value<int> rowid,
    });
typedef $$ContactosEmergenciaTableUpdateCompanionBuilder =
    ContactosEmergenciaCompanion Function({
      Value<String> id,
      Value<String?> miembroId,
      Value<String> nombre,
      Value<String> telefono,
      Value<String?> relacion,
      Value<int> prioridad,
      Value<DateTime> creadoEn,
      Value<int> rowid,
    });

final class $$ContactosEmergenciaTableReferences
    extends
        BaseReferences<
          _$FamiliaDatabase,
          $ContactosEmergenciaTable,
          ContactoEmergencia
        > {
  $$ContactosEmergenciaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliaMiembrosTable _miembroIdTable(_$FamiliaDatabase db) => db
      .familiaMiembros
      .createAlias('contactos_emergencia__miembro_id__familia_miembros__id');

  $$FamiliaMiembrosTableProcessedTableManager? get miembroId {
    final $_column = $_itemColumn<String>('miembro_id');
    if ($_column == null) return null;
    final manager = $$FamiliaMiembrosTableTableManager(
      $_db,
      $_db.familiaMiembros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_miembroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ContactosEmergenciaTableFilterComposer
    extends Composer<_$FamiliaDatabase, $ContactosEmergenciaTable> {
  $$ContactosEmergenciaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relacion => $composableBuilder(
    column: $table.relacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get prioridad => $composableBuilder(
    column: $table.prioridad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliaMiembrosTableFilterComposer get miembroId {
    final $$FamiliaMiembrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableFilterComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContactosEmergenciaTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $ContactosEmergenciaTable> {
  $$ContactosEmergenciaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relacion => $composableBuilder(
    column: $table.relacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get prioridad => $composableBuilder(
    column: $table.prioridad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliaMiembrosTableOrderingComposer get miembroId {
    final $$FamiliaMiembrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableOrderingComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContactosEmergenciaTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $ContactosEmergenciaTable> {
  $$ContactosEmergenciaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get telefono =>
      $composableBuilder(column: $table.telefono, builder: (column) => column);

  GeneratedColumn<String> get relacion =>
      $composableBuilder(column: $table.relacion, builder: (column) => column);

  GeneratedColumn<int> get prioridad =>
      $composableBuilder(column: $table.prioridad, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  $$FamiliaMiembrosTableAnnotationComposer get miembroId {
    final $$FamiliaMiembrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableAnnotationComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ContactosEmergenciaTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $ContactosEmergenciaTable,
          ContactoEmergencia,
          $$ContactosEmergenciaTableFilterComposer,
          $$ContactosEmergenciaTableOrderingComposer,
          $$ContactosEmergenciaTableAnnotationComposer,
          $$ContactosEmergenciaTableCreateCompanionBuilder,
          $$ContactosEmergenciaTableUpdateCompanionBuilder,
          (ContactoEmergencia, $$ContactosEmergenciaTableReferences),
          ContactoEmergencia,
          PrefetchHooks Function({bool miembroId})
        > {
  $$ContactosEmergenciaTableTableManager(
    _$FamiliaDatabase db,
    $ContactosEmergenciaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactosEmergenciaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactosEmergenciaTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ContactosEmergenciaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> miembroId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> telefono = const Value.absent(),
                Value<String?> relacion = const Value.absent(),
                Value<int> prioridad = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactosEmergenciaCompanion(
                id: id,
                miembroId: miembroId,
                nombre: nombre,
                telefono: telefono,
                relacion: relacion,
                prioridad: prioridad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> miembroId = const Value.absent(),
                required String nombre,
                required String telefono,
                Value<String?> relacion = const Value.absent(),
                Value<int> prioridad = const Value.absent(),
                required DateTime creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => ContactosEmergenciaCompanion.insert(
                id: id,
                miembroId: miembroId,
                nombre: nombre,
                telefono: telefono,
                relacion: relacion,
                prioridad: prioridad,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactosEmergenciaTable, ContactoEmergencia>(
                    table,
                  ),
                  $$ContactosEmergenciaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({miembroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (miembroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.miembroId,
                        referencedTable: $$ContactosEmergenciaTableReferences
                            ._miembroIdTable(db),
                        referencedColumn: $$ContactosEmergenciaTableReferences
                            ._miembroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ContactosEmergenciaTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $ContactosEmergenciaTable,
      ContactoEmergencia,
      $$ContactosEmergenciaTableFilterComposer,
      $$ContactosEmergenciaTableOrderingComposer,
      $$ContactosEmergenciaTableAnnotationComposer,
      $$ContactosEmergenciaTableCreateCompanionBuilder,
      $$ContactosEmergenciaTableUpdateCompanionBuilder,
      (ContactoEmergencia, $$ContactosEmergenciaTableReferences),
      ContactoEmergencia,
      PrefetchHooks Function({bool miembroId})
    >;
typedef $$PerfilesBusquedaTableCreateCompanionBuilder =
    PerfilesBusquedaCompanion Function({
      required String miembroId,
      Value<String?> descripcionFisica,
      Value<int?> estaturaCm,
      Value<String?> senasParticulares,
      Value<String?> ropaHabitual,
      Value<String?> lugaresFrecuentes,
      Value<String> camposAutorizados,
      required DateTime actualizadoEn,
      Value<int> rowid,
    });
typedef $$PerfilesBusquedaTableUpdateCompanionBuilder =
    PerfilesBusquedaCompanion Function({
      Value<String> miembroId,
      Value<String?> descripcionFisica,
      Value<int?> estaturaCm,
      Value<String?> senasParticulares,
      Value<String?> ropaHabitual,
      Value<String?> lugaresFrecuentes,
      Value<String> camposAutorizados,
      Value<DateTime> actualizadoEn,
      Value<int> rowid,
    });

final class $$PerfilesBusquedaTableReferences
    extends
        BaseReferences<
          _$FamiliaDatabase,
          $PerfilesBusquedaTable,
          PerfilBusqueda
        > {
  $$PerfilesBusquedaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliaMiembrosTable _miembroIdTable(_$FamiliaDatabase db) => db
      .familiaMiembros
      .createAlias('perfiles_busqueda__miembro_id__familia_miembros__id');

  $$FamiliaMiembrosTableProcessedTableManager get miembroId {
    final $_column = $_itemColumn<String>('miembro_id')!;

    final manager = $$FamiliaMiembrosTableTableManager(
      $_db,
      $_db.familiaMiembros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_miembroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PerfilesBusquedaTableFilterComposer
    extends Composer<_$FamiliaDatabase, $PerfilesBusquedaTable> {
  $$PerfilesBusquedaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get descripcionFisica => $composableBuilder(
    column: $table.descripcionFisica,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get estaturaCm => $composableBuilder(
    column: $table.estaturaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senasParticulares => $composableBuilder(
    column: $table.senasParticulares,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ropaHabitual => $composableBuilder(
    column: $table.ropaHabitual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lugaresFrecuentes => $composableBuilder(
    column: $table.lugaresFrecuentes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get camposAutorizados => $composableBuilder(
    column: $table.camposAutorizados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliaMiembrosTableFilterComposer get miembroId {
    final $$FamiliaMiembrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableFilterComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilesBusquedaTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $PerfilesBusquedaTable> {
  $$PerfilesBusquedaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get descripcionFisica => $composableBuilder(
    column: $table.descripcionFisica,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estaturaCm => $composableBuilder(
    column: $table.estaturaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senasParticulares => $composableBuilder(
    column: $table.senasParticulares,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ropaHabitual => $composableBuilder(
    column: $table.ropaHabitual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lugaresFrecuentes => $composableBuilder(
    column: $table.lugaresFrecuentes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get camposAutorizados => $composableBuilder(
    column: $table.camposAutorizados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliaMiembrosTableOrderingComposer get miembroId {
    final $$FamiliaMiembrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableOrderingComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilesBusquedaTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $PerfilesBusquedaTable> {
  $$PerfilesBusquedaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get descripcionFisica => $composableBuilder(
    column: $table.descripcionFisica,
    builder: (column) => column,
  );

  GeneratedColumn<int> get estaturaCm => $composableBuilder(
    column: $table.estaturaCm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get senasParticulares => $composableBuilder(
    column: $table.senasParticulares,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ropaHabitual => $composableBuilder(
    column: $table.ropaHabitual,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lugaresFrecuentes => $composableBuilder(
    column: $table.lugaresFrecuentes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get camposAutorizados => $composableBuilder(
    column: $table.camposAutorizados,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  $$FamiliaMiembrosTableAnnotationComposer get miembroId {
    final $$FamiliaMiembrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableAnnotationComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilesBusquedaTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $PerfilesBusquedaTable,
          PerfilBusqueda,
          $$PerfilesBusquedaTableFilterComposer,
          $$PerfilesBusquedaTableOrderingComposer,
          $$PerfilesBusquedaTableAnnotationComposer,
          $$PerfilesBusquedaTableCreateCompanionBuilder,
          $$PerfilesBusquedaTableUpdateCompanionBuilder,
          (PerfilBusqueda, $$PerfilesBusquedaTableReferences),
          PerfilBusqueda,
          PrefetchHooks Function({bool miembroId})
        > {
  $$PerfilesBusquedaTableTableManager(
    _$FamiliaDatabase db,
    $PerfilesBusquedaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfilesBusquedaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfilesBusquedaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfilesBusquedaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> miembroId = const Value.absent(),
                Value<String?> descripcionFisica = const Value.absent(),
                Value<int?> estaturaCm = const Value.absent(),
                Value<String?> senasParticulares = const Value.absent(),
                Value<String?> ropaHabitual = const Value.absent(),
                Value<String?> lugaresFrecuentes = const Value.absent(),
                Value<String> camposAutorizados = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfilesBusquedaCompanion(
                miembroId: miembroId,
                descripcionFisica: descripcionFisica,
                estaturaCm: estaturaCm,
                senasParticulares: senasParticulares,
                ropaHabitual: ropaHabitual,
                lugaresFrecuentes: lugaresFrecuentes,
                camposAutorizados: camposAutorizados,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String miembroId,
                Value<String?> descripcionFisica = const Value.absent(),
                Value<int?> estaturaCm = const Value.absent(),
                Value<String?> senasParticulares = const Value.absent(),
                Value<String?> ropaHabitual = const Value.absent(),
                Value<String?> lugaresFrecuentes = const Value.absent(),
                Value<String> camposAutorizados = const Value.absent(),
                required DateTime actualizadoEn,
                Value<int> rowid = const Value.absent(),
              }) => PerfilesBusquedaCompanion.insert(
                miembroId: miembroId,
                descripcionFisica: descripcionFisica,
                estaturaCm: estaturaCm,
                senasParticulares: senasParticulares,
                ropaHabitual: ropaHabitual,
                lugaresFrecuentes: lugaresFrecuentes,
                camposAutorizados: camposAutorizados,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerfilesBusquedaTable, PerfilBusqueda>(table),
                  $$PerfilesBusquedaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({miembroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (miembroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.miembroId,
                        referencedTable: $$PerfilesBusquedaTableReferences
                            ._miembroIdTable(db),
                        referencedColumn: $$PerfilesBusquedaTableReferences
                            ._miembroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PerfilesBusquedaTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $PerfilesBusquedaTable,
      PerfilBusqueda,
      $$PerfilesBusquedaTableFilterComposer,
      $$PerfilesBusquedaTableOrderingComposer,
      $$PerfilesBusquedaTableAnnotationComposer,
      $$PerfilesBusquedaTableCreateCompanionBuilder,
      $$PerfilesBusquedaTableUpdateCompanionBuilder,
      (PerfilBusqueda, $$PerfilesBusquedaTableReferences),
      PerfilBusqueda,
      PrefetchHooks Function({bool miembroId})
    >;
typedef $$SolicitudesBusquedaTableCreateCompanionBuilder =
    SolicitudesBusquedaCompanion Function({
      required String id,
      required String miembroId,
      Value<String> estado,
      required String fichaJson,
      required String autorizacionId,
      Value<String?> publicacionId,
      required DateTime creadaEn,
      Value<DateTime?> cerradaEn,
      Value<int> rowid,
    });
typedef $$SolicitudesBusquedaTableUpdateCompanionBuilder =
    SolicitudesBusquedaCompanion Function({
      Value<String> id,
      Value<String> miembroId,
      Value<String> estado,
      Value<String> fichaJson,
      Value<String> autorizacionId,
      Value<String?> publicacionId,
      Value<DateTime> creadaEn,
      Value<DateTime?> cerradaEn,
      Value<int> rowid,
    });

final class $$SolicitudesBusquedaTableReferences
    extends
        BaseReferences<
          _$FamiliaDatabase,
          $SolicitudesBusquedaTable,
          SolicitudBusqueda
        > {
  $$SolicitudesBusquedaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliaMiembrosTable _miembroIdTable(_$FamiliaDatabase db) => db
      .familiaMiembros
      .createAlias('solicitudes_busqueda__miembro_id__familia_miembros__id');

  $$FamiliaMiembrosTableProcessedTableManager get miembroId {
    final $_column = $_itemColumn<String>('miembro_id')!;

    final manager = $$FamiliaMiembrosTableTableManager(
      $_db,
      $_db.familiaMiembros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_miembroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SolicitudesBusquedaTableFilterComposer
    extends Composer<_$FamiliaDatabase, $SolicitudesBusquedaTable> {
  $$SolicitudesBusquedaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fichaJson => $composableBuilder(
    column: $table.fichaJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autorizacionId => $composableBuilder(
    column: $table.autorizacionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get cerradaEn => $composableBuilder(
    column: $table.cerradaEn,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliaMiembrosTableFilterComposer get miembroId {
    final $$FamiliaMiembrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableFilterComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SolicitudesBusquedaTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $SolicitudesBusquedaTable> {
  $$SolicitudesBusquedaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fichaJson => $composableBuilder(
    column: $table.fichaJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autorizacionId => $composableBuilder(
    column: $table.autorizacionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get cerradaEn => $composableBuilder(
    column: $table.cerradaEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliaMiembrosTableOrderingComposer get miembroId {
    final $$FamiliaMiembrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableOrderingComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SolicitudesBusquedaTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $SolicitudesBusquedaTable> {
  $$SolicitudesBusquedaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get fichaJson =>
      $composableBuilder(column: $table.fichaJson, builder: (column) => column);

  GeneratedColumn<String> get autorizacionId => $composableBuilder(
    column: $table.autorizacionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  GeneratedColumn<DateTime> get cerradaEn =>
      $composableBuilder(column: $table.cerradaEn, builder: (column) => column);

  $$FamiliaMiembrosTableAnnotationComposer get miembroId {
    final $$FamiliaMiembrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableAnnotationComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SolicitudesBusquedaTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $SolicitudesBusquedaTable,
          SolicitudBusqueda,
          $$SolicitudesBusquedaTableFilterComposer,
          $$SolicitudesBusquedaTableOrderingComposer,
          $$SolicitudesBusquedaTableAnnotationComposer,
          $$SolicitudesBusquedaTableCreateCompanionBuilder,
          $$SolicitudesBusquedaTableUpdateCompanionBuilder,
          (SolicitudBusqueda, $$SolicitudesBusquedaTableReferences),
          SolicitudBusqueda,
          PrefetchHooks Function({bool miembroId})
        > {
  $$SolicitudesBusquedaTableTableManager(
    _$FamiliaDatabase db,
    $SolicitudesBusquedaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SolicitudesBusquedaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SolicitudesBusquedaTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$SolicitudesBusquedaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> miembroId = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String> fichaJson = const Value.absent(),
                Value<String> autorizacionId = const Value.absent(),
                Value<String?> publicacionId = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
                Value<DateTime?> cerradaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SolicitudesBusquedaCompanion(
                id: id,
                miembroId: miembroId,
                estado: estado,
                fichaJson: fichaJson,
                autorizacionId: autorizacionId,
                publicacionId: publicacionId,
                creadaEn: creadaEn,
                cerradaEn: cerradaEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String miembroId,
                Value<String> estado = const Value.absent(),
                required String fichaJson,
                required String autorizacionId,
                Value<String?> publicacionId = const Value.absent(),
                required DateTime creadaEn,
                Value<DateTime?> cerradaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SolicitudesBusquedaCompanion.insert(
                id: id,
                miembroId: miembroId,
                estado: estado,
                fichaJson: fichaJson,
                autorizacionId: autorizacionId,
                publicacionId: publicacionId,
                creadaEn: creadaEn,
                cerradaEn: cerradaEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SolicitudesBusquedaTable, SolicitudBusqueda>(
                    table,
                  ),
                  $$SolicitudesBusquedaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({miembroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (miembroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.miembroId,
                        referencedTable: $$SolicitudesBusquedaTableReferences
                            ._miembroIdTable(db),
                        referencedColumn: $$SolicitudesBusquedaTableReferences
                            ._miembroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SolicitudesBusquedaTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $SolicitudesBusquedaTable,
      SolicitudBusqueda,
      $$SolicitudesBusquedaTableFilterComposer,
      $$SolicitudesBusquedaTableOrderingComposer,
      $$SolicitudesBusquedaTableAnnotationComposer,
      $$SolicitudesBusquedaTableCreateCompanionBuilder,
      $$SolicitudesBusquedaTableUpdateCompanionBuilder,
      (SolicitudBusqueda, $$SolicitudesBusquedaTableReferences),
      SolicitudBusqueda,
      PrefetchHooks Function({bool miembroId})
    >;
typedef $$AutorizacionesCompartirTableCreateCompanionBuilder =
    AutorizacionesCompartirCompanion Function({
      required String id,
      required String miembroId,
      required String finalidad,
      required String campos,
      required DateTime otorgadaEn,
      Value<DateTime?> revocadaEn,
      Value<int> rowid,
    });
typedef $$AutorizacionesCompartirTableUpdateCompanionBuilder =
    AutorizacionesCompartirCompanion Function({
      Value<String> id,
      Value<String> miembroId,
      Value<String> finalidad,
      Value<String> campos,
      Value<DateTime> otorgadaEn,
      Value<DateTime?> revocadaEn,
      Value<int> rowid,
    });

final class $$AutorizacionesCompartirTableReferences
    extends
        BaseReferences<
          _$FamiliaDatabase,
          $AutorizacionesCompartirTable,
          AutorizacionCompartir
        > {
  $$AutorizacionesCompartirTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliaMiembrosTable _miembroIdTable(_$FamiliaDatabase db) =>
      db.familiaMiembros.createAlias(
        'autorizaciones_compartir__miembro_id__familia_miembros__id',
      );

  $$FamiliaMiembrosTableProcessedTableManager get miembroId {
    final $_column = $_itemColumn<String>('miembro_id')!;

    final manager = $$FamiliaMiembrosTableTableManager(
      $_db,
      $_db.familiaMiembros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_miembroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AutorizacionesCompartirTableFilterComposer
    extends Composer<_$FamiliaDatabase, $AutorizacionesCompartirTable> {
  $$AutorizacionesCompartirTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalidad => $composableBuilder(
    column: $table.finalidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campos => $composableBuilder(
    column: $table.campos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get otorgadaEn => $composableBuilder(
    column: $table.otorgadaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get revocadaEn => $composableBuilder(
    column: $table.revocadaEn,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliaMiembrosTableFilterComposer get miembroId {
    final $$FamiliaMiembrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableFilterComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AutorizacionesCompartirTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $AutorizacionesCompartirTable> {
  $$AutorizacionesCompartirTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalidad => $composableBuilder(
    column: $table.finalidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campos => $composableBuilder(
    column: $table.campos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get otorgadaEn => $composableBuilder(
    column: $table.otorgadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get revocadaEn => $composableBuilder(
    column: $table.revocadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliaMiembrosTableOrderingComposer get miembroId {
    final $$FamiliaMiembrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableOrderingComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AutorizacionesCompartirTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $AutorizacionesCompartirTable> {
  $$AutorizacionesCompartirTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get finalidad =>
      $composableBuilder(column: $table.finalidad, builder: (column) => column);

  GeneratedColumn<String> get campos =>
      $composableBuilder(column: $table.campos, builder: (column) => column);

  GeneratedColumn<DateTime> get otorgadaEn => $composableBuilder(
    column: $table.otorgadaEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get revocadaEn => $composableBuilder(
    column: $table.revocadaEn,
    builder: (column) => column,
  );

  $$FamiliaMiembrosTableAnnotationComposer get miembroId {
    final $$FamiliaMiembrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableAnnotationComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AutorizacionesCompartirTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $AutorizacionesCompartirTable,
          AutorizacionCompartir,
          $$AutorizacionesCompartirTableFilterComposer,
          $$AutorizacionesCompartirTableOrderingComposer,
          $$AutorizacionesCompartirTableAnnotationComposer,
          $$AutorizacionesCompartirTableCreateCompanionBuilder,
          $$AutorizacionesCompartirTableUpdateCompanionBuilder,
          (AutorizacionCompartir, $$AutorizacionesCompartirTableReferences),
          AutorizacionCompartir,
          PrefetchHooks Function({bool miembroId})
        > {
  $$AutorizacionesCompartirTableTableManager(
    _$FamiliaDatabase db,
    $AutorizacionesCompartirTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AutorizacionesCompartirTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AutorizacionesCompartirTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AutorizacionesCompartirTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> miembroId = const Value.absent(),
                Value<String> finalidad = const Value.absent(),
                Value<String> campos = const Value.absent(),
                Value<DateTime> otorgadaEn = const Value.absent(),
                Value<DateTime?> revocadaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutorizacionesCompartirCompanion(
                id: id,
                miembroId: miembroId,
                finalidad: finalidad,
                campos: campos,
                otorgadaEn: otorgadaEn,
                revocadaEn: revocadaEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String miembroId,
                required String finalidad,
                required String campos,
                required DateTime otorgadaEn,
                Value<DateTime?> revocadaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AutorizacionesCompartirCompanion.insert(
                id: id,
                miembroId: miembroId,
                finalidad: finalidad,
                campos: campos,
                otorgadaEn: otorgadaEn,
                revocadaEn: revocadaEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AutorizacionesCompartirTable,
                    AutorizacionCompartir
                  >(table),
                  $$AutorizacionesCompartirTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({miembroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (miembroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.miembroId,
                        referencedTable:
                            $$AutorizacionesCompartirTableReferences
                                ._miembroIdTable(db),
                        referencedColumn:
                            $$AutorizacionesCompartirTableReferences
                                ._miembroIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AutorizacionesCompartirTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $AutorizacionesCompartirTable,
      AutorizacionCompartir,
      $$AutorizacionesCompartirTableFilterComposer,
      $$AutorizacionesCompartirTableOrderingComposer,
      $$AutorizacionesCompartirTableAnnotationComposer,
      $$AutorizacionesCompartirTableCreateCompanionBuilder,
      $$AutorizacionesCompartirTableUpdateCompanionBuilder,
      (AutorizacionCompartir, $$AutorizacionesCompartirTableReferences),
      AutorizacionCompartir,
      PrefetchHooks Function({bool miembroId})
    >;
typedef $$FotosFamiliaresTableCreateCompanionBuilder =
    FotosFamiliaresCompanion Function({
      required String miembroId,
      required Uint8List bytes,
      required DateTime actualizadoEn,
      Value<int> rowid,
    });
typedef $$FotosFamiliaresTableUpdateCompanionBuilder =
    FotosFamiliaresCompanion Function({
      Value<String> miembroId,
      Value<Uint8List> bytes,
      Value<DateTime> actualizadoEn,
      Value<int> rowid,
    });

final class $$FotosFamiliaresTableReferences
    extends
        BaseReferences<_$FamiliaDatabase, $FotosFamiliaresTable, FotoFamiliar> {
  $$FotosFamiliaresTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliaMiembrosTable _miembroIdTable(_$FamiliaDatabase db) => db
      .familiaMiembros
      .createAlias('fotos_familiares__miembro_id__familia_miembros__id');

  $$FamiliaMiembrosTableProcessedTableManager get miembroId {
    final $_column = $_itemColumn<String>('miembro_id')!;

    final manager = $$FamiliaMiembrosTableTableManager(
      $_db,
      $_db.familiaMiembros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_miembroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FotosFamiliaresTableFilterComposer
    extends Composer<_$FamiliaDatabase, $FotosFamiliaresTable> {
  $$FotosFamiliaresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliaMiembrosTableFilterComposer get miembroId {
    final $$FamiliaMiembrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableFilterComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FotosFamiliaresTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $FotosFamiliaresTable> {
  $$FotosFamiliaresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliaMiembrosTableOrderingComposer get miembroId {
    final $$FamiliaMiembrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableOrderingComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FotosFamiliaresTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $FotosFamiliaresTable> {
  $$FotosFamiliaresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  $$FamiliaMiembrosTableAnnotationComposer get miembroId {
    final $$FamiliaMiembrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableAnnotationComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FotosFamiliaresTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $FotosFamiliaresTable,
          FotoFamiliar,
          $$FotosFamiliaresTableFilterComposer,
          $$FotosFamiliaresTableOrderingComposer,
          $$FotosFamiliaresTableAnnotationComposer,
          $$FotosFamiliaresTableCreateCompanionBuilder,
          $$FotosFamiliaresTableUpdateCompanionBuilder,
          (FotoFamiliar, $$FotosFamiliaresTableReferences),
          FotoFamiliar,
          PrefetchHooks Function({bool miembroId})
        > {
  $$FotosFamiliaresTableTableManager(
    _$FamiliaDatabase db,
    $FotosFamiliaresTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FotosFamiliaresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FotosFamiliaresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FotosFamiliaresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> miembroId = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FotosFamiliaresCompanion(
                miembroId: miembroId,
                bytes: bytes,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String miembroId,
                required Uint8List bytes,
                required DateTime actualizadoEn,
                Value<int> rowid = const Value.absent(),
              }) => FotosFamiliaresCompanion.insert(
                miembroId: miembroId,
                bytes: bytes,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FotosFamiliaresTable, FotoFamiliar>(table),
                  $$FotosFamiliaresTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({miembroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (miembroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.miembroId,
                        referencedTable: $$FotosFamiliaresTableReferences
                            ._miembroIdTable(db),
                        referencedColumn: $$FotosFamiliaresTableReferences
                            ._miembroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FotosFamiliaresTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $FotosFamiliaresTable,
      FotoFamiliar,
      $$FotosFamiliaresTableFilterComposer,
      $$FotosFamiliaresTableOrderingComposer,
      $$FotosFamiliaresTableAnnotationComposer,
      $$FotosFamiliaresTableCreateCompanionBuilder,
      $$FotosFamiliaresTableUpdateCompanionBuilder,
      (FotoFamiliar, $$FotosFamiliaresTableReferences),
      FotoFamiliar,
      PrefetchHooks Function({bool miembroId})
    >;
typedef $$MuestrasRostroTableCreateCompanionBuilder =
    MuestrasRostroCompanion Function({
      required String id,
      Value<String?> miembroId,
      required String modelo,
      required Uint8List vector,
      required DateTime creadaEn,
      Value<int> rowid,
    });
typedef $$MuestrasRostroTableUpdateCompanionBuilder =
    MuestrasRostroCompanion Function({
      Value<String> id,
      Value<String?> miembroId,
      Value<String> modelo,
      Value<Uint8List> vector,
      Value<DateTime> creadaEn,
      Value<int> rowid,
    });

final class $$MuestrasRostroTableReferences
    extends
        BaseReferences<_$FamiliaDatabase, $MuestrasRostroTable, MuestraRostro> {
  $$MuestrasRostroTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliaMiembrosTable _miembroIdTable(_$FamiliaDatabase db) => db
      .familiaMiembros
      .createAlias('muestras_rostro__miembro_id__familia_miembros__id');

  $$FamiliaMiembrosTableProcessedTableManager? get miembroId {
    final $_column = $_itemColumn<String>('miembro_id');
    if ($_column == null) return null;
    final manager = $$FamiliaMiembrosTableTableManager(
      $_db,
      $_db.familiaMiembros,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_miembroIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MuestrasRostroTableFilterComposer
    extends Composer<_$FamiliaDatabase, $MuestrasRostroTable> {
  $$MuestrasRostroTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelo => $composableBuilder(
    column: $table.modelo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get vector => $composableBuilder(
    column: $table.vector,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliaMiembrosTableFilterComposer get miembroId {
    final $$FamiliaMiembrosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableFilterComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MuestrasRostroTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $MuestrasRostroTable> {
  $$MuestrasRostroTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelo => $composableBuilder(
    column: $table.modelo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get vector => $composableBuilder(
    column: $table.vector,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadaEn => $composableBuilder(
    column: $table.creadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliaMiembrosTableOrderingComposer get miembroId {
    final $$FamiliaMiembrosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableOrderingComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MuestrasRostroTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $MuestrasRostroTable> {
  $$MuestrasRostroTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get modelo =>
      $composableBuilder(column: $table.modelo, builder: (column) => column);

  GeneratedColumn<Uint8List> get vector =>
      $composableBuilder(column: $table.vector, builder: (column) => column);

  GeneratedColumn<DateTime> get creadaEn =>
      $composableBuilder(column: $table.creadaEn, builder: (column) => column);

  $$FamiliaMiembrosTableAnnotationComposer get miembroId {
    final $$FamiliaMiembrosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.miembroId,
      referencedTable: $db.familiaMiembros,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliaMiembrosTableAnnotationComposer(
            $db: $db,
            $table: $db.familiaMiembros,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MuestrasRostroTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $MuestrasRostroTable,
          MuestraRostro,
          $$MuestrasRostroTableFilterComposer,
          $$MuestrasRostroTableOrderingComposer,
          $$MuestrasRostroTableAnnotationComposer,
          $$MuestrasRostroTableCreateCompanionBuilder,
          $$MuestrasRostroTableUpdateCompanionBuilder,
          (MuestraRostro, $$MuestrasRostroTableReferences),
          MuestraRostro,
          PrefetchHooks Function({bool miembroId})
        > {
  $$MuestrasRostroTableTableManager(
    _$FamiliaDatabase db,
    $MuestrasRostroTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MuestrasRostroTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MuestrasRostroTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MuestrasRostroTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> miembroId = const Value.absent(),
                Value<String> modelo = const Value.absent(),
                Value<Uint8List> vector = const Value.absent(),
                Value<DateTime> creadaEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MuestrasRostroCompanion(
                id: id,
                miembroId: miembroId,
                modelo: modelo,
                vector: vector,
                creadaEn: creadaEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> miembroId = const Value.absent(),
                required String modelo,
                required Uint8List vector,
                required DateTime creadaEn,
                Value<int> rowid = const Value.absent(),
              }) => MuestrasRostroCompanion.insert(
                id: id,
                miembroId: miembroId,
                modelo: modelo,
                vector: vector,
                creadaEn: creadaEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MuestrasRostroTable, MuestraRostro>(table),
                  $$MuestrasRostroTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({miembroId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (miembroId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.miembroId,
                        referencedTable: $$MuestrasRostroTableReferences
                            ._miembroIdTable(db),
                        referencedColumn: $$MuestrasRostroTableReferences
                            ._miembroIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MuestrasRostroTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $MuestrasRostroTable,
      MuestraRostro,
      $$MuestrasRostroTableFilterComposer,
      $$MuestrasRostroTableOrderingComposer,
      $$MuestrasRostroTableAnnotationComposer,
      $$MuestrasRostroTableCreateCompanionBuilder,
      $$MuestrasRostroTableUpdateCompanionBuilder,
      (MuestraRostro, $$MuestrasRostroTableReferences),
      MuestraRostro,
      PrefetchHooks Function({bool miembroId})
    >;
typedef $$AjustesRostroTableCreateCompanionBuilder =
    AjustesRostroCompanion Function({
      Value<int> id,
      required int versionConsentimiento,
      required DateTime activadoEn,
    });
typedef $$AjustesRostroTableUpdateCompanionBuilder =
    AjustesRostroCompanion Function({
      Value<int> id,
      Value<int> versionConsentimiento,
      Value<DateTime> activadoEn,
    });

class $$AjustesRostroTableFilterComposer
    extends Composer<_$FamiliaDatabase, $AjustesRostroTable> {
  $$AjustesRostroTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get versionConsentimiento => $composableBuilder(
    column: $table.versionConsentimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activadoEn => $composableBuilder(
    column: $table.activadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesRostroTableOrderingComposer
    extends Composer<_$FamiliaDatabase, $AjustesRostroTable> {
  $$AjustesRostroTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get versionConsentimiento => $composableBuilder(
    column: $table.versionConsentimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activadoEn => $composableBuilder(
    column: $table.activadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesRostroTableAnnotationComposer
    extends Composer<_$FamiliaDatabase, $AjustesRostroTable> {
  $$AjustesRostroTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get versionConsentimiento => $composableBuilder(
    column: $table.versionConsentimiento,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get activadoEn => $composableBuilder(
    column: $table.activadoEn,
    builder: (column) => column,
  );
}

class $$AjustesRostroTableTableManager
    extends
        RootTableManager<
          _$FamiliaDatabase,
          $AjustesRostroTable,
          AjusteRostro,
          $$AjustesRostroTableFilterComposer,
          $$AjustesRostroTableOrderingComposer,
          $$AjustesRostroTableAnnotationComposer,
          $$AjustesRostroTableCreateCompanionBuilder,
          $$AjustesRostroTableUpdateCompanionBuilder,
          (
            AjusteRostro,
            BaseReferences<
              _$FamiliaDatabase,
              $AjustesRostroTable,
              AjusteRostro
            >,
          ),
          AjusteRostro,
          PrefetchHooks Function()
        > {
  $$AjustesRostroTableTableManager(
    _$FamiliaDatabase db,
    $AjustesRostroTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesRostroTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesRostroTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesRostroTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> versionConsentimiento = const Value.absent(),
                Value<DateTime> activadoEn = const Value.absent(),
              }) => AjustesRostroCompanion(
                id: id,
                versionConsentimiento: versionConsentimiento,
                activadoEn: activadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int versionConsentimiento,
                required DateTime activadoEn,
              }) => AjustesRostroCompanion.insert(
                id: id,
                versionConsentimiento: versionConsentimiento,
                activadoEn: activadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesRostroTable, AjusteRostro>(table),
                  BaseReferences<
                    _$FamiliaDatabase,
                    $AjustesRostroTable,
                    AjusteRostro
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesRostroTableProcessedTableManager =
    ProcessedTableManager<
      _$FamiliaDatabase,
      $AjustesRostroTable,
      AjusteRostro,
      $$AjustesRostroTableFilterComposer,
      $$AjustesRostroTableOrderingComposer,
      $$AjustesRostroTableAnnotationComposer,
      $$AjustesRostroTableCreateCompanionBuilder,
      $$AjustesRostroTableUpdateCompanionBuilder,
      (
        AjusteRostro,
        BaseReferences<_$FamiliaDatabase, $AjustesRostroTable, AjusteRostro>,
      ),
      AjusteRostro,
      PrefetchHooks Function()
    >;

class $FamiliaDatabaseManager {
  final _$FamiliaDatabase _db;
  $FamiliaDatabaseManager(this._db);
  $$FamiliaMiembrosTableTableManager get familiaMiembros =>
      $$FamiliaMiembrosTableTableManager(_db, _db.familiaMiembros);
  $$ContactosEmergenciaTableTableManager get contactosEmergencia =>
      $$ContactosEmergenciaTableTableManager(_db, _db.contactosEmergencia);
  $$PerfilesBusquedaTableTableManager get perfilesBusqueda =>
      $$PerfilesBusquedaTableTableManager(_db, _db.perfilesBusqueda);
  $$SolicitudesBusquedaTableTableManager get solicitudesBusqueda =>
      $$SolicitudesBusquedaTableTableManager(_db, _db.solicitudesBusqueda);
  $$AutorizacionesCompartirTableTableManager get autorizacionesCompartir =>
      $$AutorizacionesCompartirTableTableManager(
        _db,
        _db.autorizacionesCompartir,
      );
  $$FotosFamiliaresTableTableManager get fotosFamiliares =>
      $$FotosFamiliaresTableTableManager(_db, _db.fotosFamiliares);
  $$MuestrasRostroTableTableManager get muestrasRostro =>
      $$MuestrasRostroTableTableManager(_db, _db.muestrasRostro);
  $$AjustesRostroTableTableManager get ajustesRostro =>
      $$AjustesRostroTableTableManager(_db, _db.ajustesRostro);
}
