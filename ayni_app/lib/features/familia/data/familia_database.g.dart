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
          ..write('actualizadoEn: $actualizadoEn')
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
          other.actualizadoEn == this.actualizadoEn);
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
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    familiaMiembros,
    contactosEmergencia,
    perfilesBusqueda,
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
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (contactosEmergenciaRefs) db.contactosEmergencia,
                    if (perfilesBusquedaRefs) db.perfilesBusqueda,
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

class $FamiliaDatabaseManager {
  final _$FamiliaDatabase _db;
  $FamiliaDatabaseManager(this._db);
  $$FamiliaMiembrosTableTableManager get familiaMiembros =>
      $$FamiliaMiembrosTableTableManager(_db, _db.familiaMiembros);
  $$ContactosEmergenciaTableTableManager get contactosEmergencia =>
      $$ContactosEmergenciaTableTableManager(_db, _db.contactosEmergencia);
  $$PerfilesBusquedaTableTableManager get perfilesBusqueda =>
      $$PerfilesBusquedaTableTableManager(_db, _db.perfilesBusqueda);
}
