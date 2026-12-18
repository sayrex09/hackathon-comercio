// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ayni_database.dart';

// ignore_for_file: type=lint
class $PublicacionesTable extends Publicaciones
    with TableInfo<$PublicacionesTable, PublicacionLocal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PublicacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientIdMeta = const VerificationMeta(
    'clientId',
  );
  @override
  late final GeneratedColumn<String> clientId = GeneratedColumn<String>(
    'client_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _autorIdMeta = const VerificationMeta(
    'autorId',
  );
  @override
  late final GeneratedColumn<String> autorId = GeneratedColumn<String>(
    'autor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autorNombreMeta = const VerificationMeta(
    'autorNombre',
  );
  @override
  late final GeneratedColumn<String> autorNombre = GeneratedColumn<String>(
    'autor_nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Vecino'),
  );
  static const VerificationMeta _autorVerificadoMeta = const VerificationMeta(
    'autorVerificado',
  );
  @override
  late final GeneratedColumn<bool> autorVerificado = GeneratedColumn<bool>(
    'autor_verificado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("autor_verificado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaMeta = const VerificationMeta(
    'categoria',
  );
  @override
  late final GeneratedColumn<String> categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('otro'),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _precioRefMeta = const VerificationMeta(
    'precioRef',
  );
  @override
  late final GeneratedColumn<String> precioRef = GeneratedColumn<String>(
    'precio_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _contactoMeta = const VerificationMeta(
    'contacto',
  );
  @override
  late final GeneratedColumn<String> contacto = GeneratedColumn<String>(
    'contacto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _radioMMeta = const VerificationMeta('radioM');
  @override
  late final GeneratedColumn<int> radioM = GeneratedColumn<int>(
    'radio_m',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1000),
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('activa'),
  );
  static const VerificationMeta _urgenciaMeta = const VerificationMeta(
    'urgencia',
  );
  @override
  late final GeneratedColumn<int> urgencia = GeneratedColumn<int>(
    'urgencia',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emergenciaIdMeta = const VerificationMeta(
    'emergenciaId',
  );
  @override
  late final GeneratedColumn<String> emergenciaId = GeneratedColumn<String>(
    'emergencia_id',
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
  static const VerificationMeta _avalesMeta = const VerificationMeta('avales');
  @override
  late final GeneratedColumn<int> avales = GeneratedColumn<int>(
    'avales',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avaladoPorMiMeta = const VerificationMeta(
    'avaladoPorMi',
  );
  @override
  late final GeneratedColumn<bool> avaladoPorMi = GeneratedColumn<bool>(
    'avalado_por_mi',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("avalado_por_mi" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _esMiaMeta = const VerificationMeta('esMia');
  @override
  late final GeneratedColumn<bool> esMia = GeneratedColumn<bool>(
    'es_mia',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("es_mia" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pendienteMeta = const VerificationMeta(
    'pendiente',
  );
  @override
  late final GeneratedColumn<bool> pendiente = GeneratedColumn<bool>(
    'pendiente',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("pendiente" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sincronizadoEnMeta = const VerificationMeta(
    'sincronizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> sincronizadoEn =
      GeneratedColumn<DateTime>(
        'sincronizado_en',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientId,
    autorId,
    autorNombre,
    autorVerificado,
    tipo,
    categoria,
    titulo,
    descripcion,
    precioRef,
    contacto,
    lat,
    lng,
    radioM,
    estado,
    urgencia,
    emergenciaId,
    creadoEn,
    avales,
    avaladoPorMi,
    esMia,
    pendiente,
    sincronizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'publicaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<PublicacionLocal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('client_id')) {
      context.handle(
        _clientIdMeta,
        clientId.isAcceptableOrUnknown(data['client_id']!, _clientIdMeta),
      );
    } else if (isInserting) {
      context.missing(_clientIdMeta);
    }
    if (data.containsKey('autor_id')) {
      context.handle(
        _autorIdMeta,
        autorId.isAcceptableOrUnknown(data['autor_id']!, _autorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_autorIdMeta);
    }
    if (data.containsKey('autor_nombre')) {
      context.handle(
        _autorNombreMeta,
        autorNombre.isAcceptableOrUnknown(
          data['autor_nombre']!,
          _autorNombreMeta,
        ),
      );
    }
    if (data.containsKey('autor_verificado')) {
      context.handle(
        _autorVerificadoMeta,
        autorVerificado.isAcceptableOrUnknown(
          data['autor_verificado']!,
          _autorVerificadoMeta,
        ),
      );
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('categoria')) {
      context.handle(
        _categoriaMeta,
        categoria.isAcceptableOrUnknown(data['categoria']!, _categoriaMeta),
      );
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    }
    if (data.containsKey('precio_ref')) {
      context.handle(
        _precioRefMeta,
        precioRef.isAcceptableOrUnknown(data['precio_ref']!, _precioRefMeta),
      );
    }
    if (data.containsKey('contacto')) {
      context.handle(
        _contactoMeta,
        contacto.isAcceptableOrUnknown(data['contacto']!, _contactoMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('radio_m')) {
      context.handle(
        _radioMMeta,
        radioM.isAcceptableOrUnknown(data['radio_m']!, _radioMMeta),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('urgencia')) {
      context.handle(
        _urgenciaMeta,
        urgencia.isAcceptableOrUnknown(data['urgencia']!, _urgenciaMeta),
      );
    }
    if (data.containsKey('emergencia_id')) {
      context.handle(
        _emergenciaIdMeta,
        emergenciaId.isAcceptableOrUnknown(
          data['emergencia_id']!,
          _emergenciaIdMeta,
        ),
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
    if (data.containsKey('avales')) {
      context.handle(
        _avalesMeta,
        avales.isAcceptableOrUnknown(data['avales']!, _avalesMeta),
      );
    }
    if (data.containsKey('avalado_por_mi')) {
      context.handle(
        _avaladoPorMiMeta,
        avaladoPorMi.isAcceptableOrUnknown(
          data['avalado_por_mi']!,
          _avaladoPorMiMeta,
        ),
      );
    }
    if (data.containsKey('es_mia')) {
      context.handle(
        _esMiaMeta,
        esMia.isAcceptableOrUnknown(data['es_mia']!, _esMiaMeta),
      );
    }
    if (data.containsKey('pendiente')) {
      context.handle(
        _pendienteMeta,
        pendiente.isAcceptableOrUnknown(data['pendiente']!, _pendienteMeta),
      );
    }
    if (data.containsKey('sincronizado_en')) {
      context.handle(
        _sincronizadoEnMeta,
        sincronizadoEn.isAcceptableOrUnknown(
          data['sincronizado_en']!,
          _sincronizadoEnMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PublicacionLocal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PublicacionLocal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      clientId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_id'],
      )!,
      autorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor_id'],
      )!,
      autorNombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor_nombre'],
      )!,
      autorVerificado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}autor_verificado'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      categoria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      ),
      precioRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}precio_ref'],
      ),
      contacto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contacto'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      radioM: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}radio_m'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      urgencia: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urgencia'],
      ),
      emergenciaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergencia_id'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      avales: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}avales'],
      )!,
      avaladoPorMi: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}avalado_por_mi'],
      )!,
      esMia: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}es_mia'],
      )!,
      pendiente: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}pendiente'],
      )!,
      sincronizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sincronizado_en'],
      ),
    );
  }

  @override
  $PublicacionesTable createAlias(String alias) {
    return $PublicacionesTable(attachedDatabase, alias);
  }
}

class PublicacionLocal extends DataClass
    implements Insertable<PublicacionLocal> {
  final String id;
  final String clientId;
  final String autorId;
  final String autorNombre;
  final bool autorVerificado;
  final String tipo;
  final String categoria;
  final String titulo;
  final String? descripcion;
  final String? precioRef;

  /// Solo llega del servidor si el usuario está autorizado a verlo.
  final String? contacto;

  /// Para publicaciones ajenas, el servidor ya entrega la ubicación aproximada.
  final double lat;
  final double lng;
  final int radioM;
  final String estado;
  final int? urgencia;
  final String? emergenciaId;
  final DateTime creadoEn;
  final int avales;
  final bool avaladoPorMi;
  final bool esMia;
  final bool pendiente;
  final DateTime? sincronizadoEn;
  const PublicacionLocal({
    required this.id,
    required this.clientId,
    required this.autorId,
    required this.autorNombre,
    required this.autorVerificado,
    required this.tipo,
    required this.categoria,
    required this.titulo,
    this.descripcion,
    this.precioRef,
    this.contacto,
    required this.lat,
    required this.lng,
    required this.radioM,
    required this.estado,
    this.urgencia,
    this.emergenciaId,
    required this.creadoEn,
    required this.avales,
    required this.avaladoPorMi,
    required this.esMia,
    required this.pendiente,
    this.sincronizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['client_id'] = Variable<String>(clientId);
    map['autor_id'] = Variable<String>(autorId);
    map['autor_nombre'] = Variable<String>(autorNombre);
    map['autor_verificado'] = Variable<bool>(autorVerificado);
    map['tipo'] = Variable<String>(tipo);
    map['categoria'] = Variable<String>(categoria);
    map['titulo'] = Variable<String>(titulo);
    if (!nullToAbsent || descripcion != null) {
      map['descripcion'] = Variable<String>(descripcion);
    }
    if (!nullToAbsent || precioRef != null) {
      map['precio_ref'] = Variable<String>(precioRef);
    }
    if (!nullToAbsent || contacto != null) {
      map['contacto'] = Variable<String>(contacto);
    }
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['radio_m'] = Variable<int>(radioM);
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || urgencia != null) {
      map['urgencia'] = Variable<int>(urgencia);
    }
    if (!nullToAbsent || emergenciaId != null) {
      map['emergencia_id'] = Variable<String>(emergenciaId);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['avales'] = Variable<int>(avales);
    map['avalado_por_mi'] = Variable<bool>(avaladoPorMi);
    map['es_mia'] = Variable<bool>(esMia);
    map['pendiente'] = Variable<bool>(pendiente);
    if (!nullToAbsent || sincronizadoEn != null) {
      map['sincronizado_en'] = Variable<DateTime>(sincronizadoEn);
    }
    return map;
  }

  PublicacionesCompanion toCompanion(bool nullToAbsent) {
    return PublicacionesCompanion(
      id: Value(id),
      clientId: Value(clientId),
      autorId: Value(autorId),
      autorNombre: Value(autorNombre),
      autorVerificado: Value(autorVerificado),
      tipo: Value(tipo),
      categoria: Value(categoria),
      titulo: Value(titulo),
      descripcion: descripcion == null && nullToAbsent
          ? const Value.absent()
          : Value(descripcion),
      precioRef: precioRef == null && nullToAbsent
          ? const Value.absent()
          : Value(precioRef),
      contacto: contacto == null && nullToAbsent
          ? const Value.absent()
          : Value(contacto),
      lat: Value(lat),
      lng: Value(lng),
      radioM: Value(radioM),
      estado: Value(estado),
      urgencia: urgencia == null && nullToAbsent
          ? const Value.absent()
          : Value(urgencia),
      emergenciaId: emergenciaId == null && nullToAbsent
          ? const Value.absent()
          : Value(emergenciaId),
      creadoEn: Value(creadoEn),
      avales: Value(avales),
      avaladoPorMi: Value(avaladoPorMi),
      esMia: Value(esMia),
      pendiente: Value(pendiente),
      sincronizadoEn: sincronizadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(sincronizadoEn),
    );
  }

  factory PublicacionLocal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PublicacionLocal(
      id: serializer.fromJson<String>(json['id']),
      clientId: serializer.fromJson<String>(json['clientId']),
      autorId: serializer.fromJson<String>(json['autorId']),
      autorNombre: serializer.fromJson<String>(json['autorNombre']),
      autorVerificado: serializer.fromJson<bool>(json['autorVerificado']),
      tipo: serializer.fromJson<String>(json['tipo']),
      categoria: serializer.fromJson<String>(json['categoria']),
      titulo: serializer.fromJson<String>(json['titulo']),
      descripcion: serializer.fromJson<String?>(json['descripcion']),
      precioRef: serializer.fromJson<String?>(json['precioRef']),
      contacto: serializer.fromJson<String?>(json['contacto']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      radioM: serializer.fromJson<int>(json['radioM']),
      estado: serializer.fromJson<String>(json['estado']),
      urgencia: serializer.fromJson<int?>(json['urgencia']),
      emergenciaId: serializer.fromJson<String?>(json['emergenciaId']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      avales: serializer.fromJson<int>(json['avales']),
      avaladoPorMi: serializer.fromJson<bool>(json['avaladoPorMi']),
      esMia: serializer.fromJson<bool>(json['esMia']),
      pendiente: serializer.fromJson<bool>(json['pendiente']),
      sincronizadoEn: serializer.fromJson<DateTime?>(json['sincronizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'clientId': serializer.toJson<String>(clientId),
      'autorId': serializer.toJson<String>(autorId),
      'autorNombre': serializer.toJson<String>(autorNombre),
      'autorVerificado': serializer.toJson<bool>(autorVerificado),
      'tipo': serializer.toJson<String>(tipo),
      'categoria': serializer.toJson<String>(categoria),
      'titulo': serializer.toJson<String>(titulo),
      'descripcion': serializer.toJson<String?>(descripcion),
      'precioRef': serializer.toJson<String?>(precioRef),
      'contacto': serializer.toJson<String?>(contacto),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'radioM': serializer.toJson<int>(radioM),
      'estado': serializer.toJson<String>(estado),
      'urgencia': serializer.toJson<int?>(urgencia),
      'emergenciaId': serializer.toJson<String?>(emergenciaId),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'avales': serializer.toJson<int>(avales),
      'avaladoPorMi': serializer.toJson<bool>(avaladoPorMi),
      'esMia': serializer.toJson<bool>(esMia),
      'pendiente': serializer.toJson<bool>(pendiente),
      'sincronizadoEn': serializer.toJson<DateTime?>(sincronizadoEn),
    };
  }

  PublicacionLocal copyWith({
    String? id,
    String? clientId,
    String? autorId,
    String? autorNombre,
    bool? autorVerificado,
    String? tipo,
    String? categoria,
    String? titulo,
    Value<String?> descripcion = const Value.absent(),
    Value<String?> precioRef = const Value.absent(),
    Value<String?> contacto = const Value.absent(),
    double? lat,
    double? lng,
    int? radioM,
    String? estado,
    Value<int?> urgencia = const Value.absent(),
    Value<String?> emergenciaId = const Value.absent(),
    DateTime? creadoEn,
    int? avales,
    bool? avaladoPorMi,
    bool? esMia,
    bool? pendiente,
    Value<DateTime?> sincronizadoEn = const Value.absent(),
  }) => PublicacionLocal(
    id: id ?? this.id,
    clientId: clientId ?? this.clientId,
    autorId: autorId ?? this.autorId,
    autorNombre: autorNombre ?? this.autorNombre,
    autorVerificado: autorVerificado ?? this.autorVerificado,
    tipo: tipo ?? this.tipo,
    categoria: categoria ?? this.categoria,
    titulo: titulo ?? this.titulo,
    descripcion: descripcion.present ? descripcion.value : this.descripcion,
    precioRef: precioRef.present ? precioRef.value : this.precioRef,
    contacto: contacto.present ? contacto.value : this.contacto,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    radioM: radioM ?? this.radioM,
    estado: estado ?? this.estado,
    urgencia: urgencia.present ? urgencia.value : this.urgencia,
    emergenciaId: emergenciaId.present ? emergenciaId.value : this.emergenciaId,
    creadoEn: creadoEn ?? this.creadoEn,
    avales: avales ?? this.avales,
    avaladoPorMi: avaladoPorMi ?? this.avaladoPorMi,
    esMia: esMia ?? this.esMia,
    pendiente: pendiente ?? this.pendiente,
    sincronizadoEn: sincronizadoEn.present
        ? sincronizadoEn.value
        : this.sincronizadoEn,
  );
  PublicacionLocal copyWithCompanion(PublicacionesCompanion data) {
    return PublicacionLocal(
      id: data.id.present ? data.id.value : this.id,
      clientId: data.clientId.present ? data.clientId.value : this.clientId,
      autorId: data.autorId.present ? data.autorId.value : this.autorId,
      autorNombre: data.autorNombre.present
          ? data.autorNombre.value
          : this.autorNombre,
      autorVerificado: data.autorVerificado.present
          ? data.autorVerificado.value
          : this.autorVerificado,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      precioRef: data.precioRef.present ? data.precioRef.value : this.precioRef,
      contacto: data.contacto.present ? data.contacto.value : this.contacto,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      radioM: data.radioM.present ? data.radioM.value : this.radioM,
      estado: data.estado.present ? data.estado.value : this.estado,
      urgencia: data.urgencia.present ? data.urgencia.value : this.urgencia,
      emergenciaId: data.emergenciaId.present
          ? data.emergenciaId.value
          : this.emergenciaId,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      avales: data.avales.present ? data.avales.value : this.avales,
      avaladoPorMi: data.avaladoPorMi.present
          ? data.avaladoPorMi.value
          : this.avaladoPorMi,
      esMia: data.esMia.present ? data.esMia.value : this.esMia,
      pendiente: data.pendiente.present ? data.pendiente.value : this.pendiente,
      sincronizadoEn: data.sincronizadoEn.present
          ? data.sincronizadoEn.value
          : this.sincronizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PublicacionLocal(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('autorId: $autorId, ')
          ..write('autorNombre: $autorNombre, ')
          ..write('autorVerificado: $autorVerificado, ')
          ..write('tipo: $tipo, ')
          ..write('categoria: $categoria, ')
          ..write('titulo: $titulo, ')
          ..write('descripcion: $descripcion, ')
          ..write('precioRef: $precioRef, ')
          ..write('contacto: $contacto, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('radioM: $radioM, ')
          ..write('estado: $estado, ')
          ..write('urgencia: $urgencia, ')
          ..write('emergenciaId: $emergenciaId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('avales: $avales, ')
          ..write('avaladoPorMi: $avaladoPorMi, ')
          ..write('esMia: $esMia, ')
          ..write('pendiente: $pendiente, ')
          ..write('sincronizadoEn: $sincronizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    clientId,
    autorId,
    autorNombre,
    autorVerificado,
    tipo,
    categoria,
    titulo,
    descripcion,
    precioRef,
    contacto,
    lat,
    lng,
    radioM,
    estado,
    urgencia,
    emergenciaId,
    creadoEn,
    avales,
    avaladoPorMi,
    esMia,
    pendiente,
    sincronizadoEn,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PublicacionLocal &&
          other.id == this.id &&
          other.clientId == this.clientId &&
          other.autorId == this.autorId &&
          other.autorNombre == this.autorNombre &&
          other.autorVerificado == this.autorVerificado &&
          other.tipo == this.tipo &&
          other.categoria == this.categoria &&
          other.titulo == this.titulo &&
          other.descripcion == this.descripcion &&
          other.precioRef == this.precioRef &&
          other.contacto == this.contacto &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.radioM == this.radioM &&
          other.estado == this.estado &&
          other.urgencia == this.urgencia &&
          other.emergenciaId == this.emergenciaId &&
          other.creadoEn == this.creadoEn &&
          other.avales == this.avales &&
          other.avaladoPorMi == this.avaladoPorMi &&
          other.esMia == this.esMia &&
          other.pendiente == this.pendiente &&
          other.sincronizadoEn == this.sincronizadoEn);
}

class PublicacionesCompanion extends UpdateCompanion<PublicacionLocal> {
  final Value<String> id;
  final Value<String> clientId;
  final Value<String> autorId;
  final Value<String> autorNombre;
  final Value<bool> autorVerificado;
  final Value<String> tipo;
  final Value<String> categoria;
  final Value<String> titulo;
  final Value<String?> descripcion;
  final Value<String?> precioRef;
  final Value<String?> contacto;
  final Value<double> lat;
  final Value<double> lng;
  final Value<int> radioM;
  final Value<String> estado;
  final Value<int?> urgencia;
  final Value<String?> emergenciaId;
  final Value<DateTime> creadoEn;
  final Value<int> avales;
  final Value<bool> avaladoPorMi;
  final Value<bool> esMia;
  final Value<bool> pendiente;
  final Value<DateTime?> sincronizadoEn;
  final Value<int> rowid;
  const PublicacionesCompanion({
    this.id = const Value.absent(),
    this.clientId = const Value.absent(),
    this.autorId = const Value.absent(),
    this.autorNombre = const Value.absent(),
    this.autorVerificado = const Value.absent(),
    this.tipo = const Value.absent(),
    this.categoria = const Value.absent(),
    this.titulo = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.precioRef = const Value.absent(),
    this.contacto = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.radioM = const Value.absent(),
    this.estado = const Value.absent(),
    this.urgencia = const Value.absent(),
    this.emergenciaId = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.avales = const Value.absent(),
    this.avaladoPorMi = const Value.absent(),
    this.esMia = const Value.absent(),
    this.pendiente = const Value.absent(),
    this.sincronizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PublicacionesCompanion.insert({
    required String id,
    required String clientId,
    required String autorId,
    this.autorNombre = const Value.absent(),
    this.autorVerificado = const Value.absent(),
    required String tipo,
    this.categoria = const Value.absent(),
    required String titulo,
    this.descripcion = const Value.absent(),
    this.precioRef = const Value.absent(),
    this.contacto = const Value.absent(),
    required double lat,
    required double lng,
    this.radioM = const Value.absent(),
    this.estado = const Value.absent(),
    this.urgencia = const Value.absent(),
    this.emergenciaId = const Value.absent(),
    required DateTime creadoEn,
    this.avales = const Value.absent(),
    this.avaladoPorMi = const Value.absent(),
    this.esMia = const Value.absent(),
    this.pendiente = const Value.absent(),
    this.sincronizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       clientId = Value(clientId),
       autorId = Value(autorId),
       tipo = Value(tipo),
       titulo = Value(titulo),
       lat = Value(lat),
       lng = Value(lng),
       creadoEn = Value(creadoEn);
  static Insertable<PublicacionLocal> custom({
    Expression<String>? id,
    Expression<String>? clientId,
    Expression<String>? autorId,
    Expression<String>? autorNombre,
    Expression<bool>? autorVerificado,
    Expression<String>? tipo,
    Expression<String>? categoria,
    Expression<String>? titulo,
    Expression<String>? descripcion,
    Expression<String>? precioRef,
    Expression<String>? contacto,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? radioM,
    Expression<String>? estado,
    Expression<int>? urgencia,
    Expression<String>? emergenciaId,
    Expression<DateTime>? creadoEn,
    Expression<int>? avales,
    Expression<bool>? avaladoPorMi,
    Expression<bool>? esMia,
    Expression<bool>? pendiente,
    Expression<DateTime>? sincronizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientId != null) 'client_id': clientId,
      if (autorId != null) 'autor_id': autorId,
      if (autorNombre != null) 'autor_nombre': autorNombre,
      if (autorVerificado != null) 'autor_verificado': autorVerificado,
      if (tipo != null) 'tipo': tipo,
      if (categoria != null) 'categoria': categoria,
      if (titulo != null) 'titulo': titulo,
      if (descripcion != null) 'descripcion': descripcion,
      if (precioRef != null) 'precio_ref': precioRef,
      if (contacto != null) 'contacto': contacto,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (radioM != null) 'radio_m': radioM,
      if (estado != null) 'estado': estado,
      if (urgencia != null) 'urgencia': urgencia,
      if (emergenciaId != null) 'emergencia_id': emergenciaId,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (avales != null) 'avales': avales,
      if (avaladoPorMi != null) 'avalado_por_mi': avaladoPorMi,
      if (esMia != null) 'es_mia': esMia,
      if (pendiente != null) 'pendiente': pendiente,
      if (sincronizadoEn != null) 'sincronizado_en': sincronizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PublicacionesCompanion copyWith({
    Value<String>? id,
    Value<String>? clientId,
    Value<String>? autorId,
    Value<String>? autorNombre,
    Value<bool>? autorVerificado,
    Value<String>? tipo,
    Value<String>? categoria,
    Value<String>? titulo,
    Value<String?>? descripcion,
    Value<String?>? precioRef,
    Value<String?>? contacto,
    Value<double>? lat,
    Value<double>? lng,
    Value<int>? radioM,
    Value<String>? estado,
    Value<int?>? urgencia,
    Value<String?>? emergenciaId,
    Value<DateTime>? creadoEn,
    Value<int>? avales,
    Value<bool>? avaladoPorMi,
    Value<bool>? esMia,
    Value<bool>? pendiente,
    Value<DateTime?>? sincronizadoEn,
    Value<int>? rowid,
  }) {
    return PublicacionesCompanion(
      id: id ?? this.id,
      clientId: clientId ?? this.clientId,
      autorId: autorId ?? this.autorId,
      autorNombre: autorNombre ?? this.autorNombre,
      autorVerificado: autorVerificado ?? this.autorVerificado,
      tipo: tipo ?? this.tipo,
      categoria: categoria ?? this.categoria,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      precioRef: precioRef ?? this.precioRef,
      contacto: contacto ?? this.contacto,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      radioM: radioM ?? this.radioM,
      estado: estado ?? this.estado,
      urgencia: urgencia ?? this.urgencia,
      emergenciaId: emergenciaId ?? this.emergenciaId,
      creadoEn: creadoEn ?? this.creadoEn,
      avales: avales ?? this.avales,
      avaladoPorMi: avaladoPorMi ?? this.avaladoPorMi,
      esMia: esMia ?? this.esMia,
      pendiente: pendiente ?? this.pendiente,
      sincronizadoEn: sincronizadoEn ?? this.sincronizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (clientId.present) {
      map['client_id'] = Variable<String>(clientId.value);
    }
    if (autorId.present) {
      map['autor_id'] = Variable<String>(autorId.value);
    }
    if (autorNombre.present) {
      map['autor_nombre'] = Variable<String>(autorNombre.value);
    }
    if (autorVerificado.present) {
      map['autor_verificado'] = Variable<bool>(autorVerificado.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(categoria.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (precioRef.present) {
      map['precio_ref'] = Variable<String>(precioRef.value);
    }
    if (contacto.present) {
      map['contacto'] = Variable<String>(contacto.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (radioM.present) {
      map['radio_m'] = Variable<int>(radioM.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (urgencia.present) {
      map['urgencia'] = Variable<int>(urgencia.value);
    }
    if (emergenciaId.present) {
      map['emergencia_id'] = Variable<String>(emergenciaId.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (avales.present) {
      map['avales'] = Variable<int>(avales.value);
    }
    if (avaladoPorMi.present) {
      map['avalado_por_mi'] = Variable<bool>(avaladoPorMi.value);
    }
    if (esMia.present) {
      map['es_mia'] = Variable<bool>(esMia.value);
    }
    if (pendiente.present) {
      map['pendiente'] = Variable<bool>(pendiente.value);
    }
    if (sincronizadoEn.present) {
      map['sincronizado_en'] = Variable<DateTime>(sincronizadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PublicacionesCompanion(')
          ..write('id: $id, ')
          ..write('clientId: $clientId, ')
          ..write('autorId: $autorId, ')
          ..write('autorNombre: $autorNombre, ')
          ..write('autorVerificado: $autorVerificado, ')
          ..write('tipo: $tipo, ')
          ..write('categoria: $categoria, ')
          ..write('titulo: $titulo, ')
          ..write('descripcion: $descripcion, ')
          ..write('precioRef: $precioRef, ')
          ..write('contacto: $contacto, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('radioM: $radioM, ')
          ..write('estado: $estado, ')
          ..write('urgencia: $urgencia, ')
          ..write('emergenciaId: $emergenciaId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('avales: $avales, ')
          ..write('avaladoPorMi: $avaladoPorMi, ')
          ..write('esMia: $esMia, ')
          ..write('pendiente: $pendiente, ')
          ..write('sincronizadoEn: $sincronizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecursosEmergenciaTable extends RecursosEmergencia
    with TableInfo<$RecursosEmergenciaTable, RecursoLocal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecursosEmergenciaTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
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
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _direccionMeta = const VerificationMeta(
    'direccion',
  );
  @override
  late final GeneratedColumn<String> direccion = GeneratedColumn<String>(
    'direccion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _zonaMeta = const VerificationMeta('zona');
  @override
  late final GeneratedColumn<String> zona = GeneratedColumn<String>(
    'zona',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ordenMeta = const VerificationMeta('orden');
  @override
  late final GeneratedColumn<int> orden = GeneratedColumn<int>(
    'orden',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(100),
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
    tipo,
    telefono,
    direccion,
    zona,
    lat,
    lng,
    orden,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recursos_emergencia';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecursoLocal> instance, {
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
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('telefono')) {
      context.handle(
        _telefonoMeta,
        telefono.isAcceptableOrUnknown(data['telefono']!, _telefonoMeta),
      );
    }
    if (data.containsKey('direccion')) {
      context.handle(
        _direccionMeta,
        direccion.isAcceptableOrUnknown(data['direccion']!, _direccionMeta),
      );
    }
    if (data.containsKey('zona')) {
      context.handle(
        _zonaMeta,
        zona.isAcceptableOrUnknown(data['zona']!, _zonaMeta),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    }
    if (data.containsKey('orden')) {
      context.handle(
        _ordenMeta,
        orden.isAcceptableOrUnknown(data['orden']!, _ordenMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecursoLocal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecursoLocal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      telefono: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}telefono'],
      ),
      direccion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direccion'],
      ),
      zona: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zona'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      ),
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      ),
      orden: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}orden'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $RecursosEmergenciaTable createAlias(String alias) {
    return $RecursosEmergenciaTable(attachedDatabase, alias);
  }
}

class RecursoLocal extends DataClass implements Insertable<RecursoLocal> {
  final String id;
  final String nombre;
  final String tipo;
  final String? telefono;
  final String? direccion;
  final String? zona;
  final double? lat;
  final double? lng;
  final int orden;
  final DateTime actualizadoEn;
  const RecursoLocal({
    required this.id,
    required this.nombre,
    required this.tipo,
    this.telefono,
    this.direccion,
    this.zona,
    this.lat,
    this.lng,
    required this.orden,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    map['tipo'] = Variable<String>(tipo);
    if (!nullToAbsent || telefono != null) {
      map['telefono'] = Variable<String>(telefono);
    }
    if (!nullToAbsent || direccion != null) {
      map['direccion'] = Variable<String>(direccion);
    }
    if (!nullToAbsent || zona != null) {
      map['zona'] = Variable<String>(zona);
    }
    if (!nullToAbsent || lat != null) {
      map['lat'] = Variable<double>(lat);
    }
    if (!nullToAbsent || lng != null) {
      map['lng'] = Variable<double>(lng);
    }
    map['orden'] = Variable<int>(orden);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    return map;
  }

  RecursosEmergenciaCompanion toCompanion(bool nullToAbsent) {
    return RecursosEmergenciaCompanion(
      id: Value(id),
      nombre: Value(nombre),
      tipo: Value(tipo),
      telefono: telefono == null && nullToAbsent
          ? const Value.absent()
          : Value(telefono),
      direccion: direccion == null && nullToAbsent
          ? const Value.absent()
          : Value(direccion),
      zona: zona == null && nullToAbsent ? const Value.absent() : Value(zona),
      lat: lat == null && nullToAbsent ? const Value.absent() : Value(lat),
      lng: lng == null && nullToAbsent ? const Value.absent() : Value(lng),
      orden: Value(orden),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory RecursoLocal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecursoLocal(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      tipo: serializer.fromJson<String>(json['tipo']),
      telefono: serializer.fromJson<String?>(json['telefono']),
      direccion: serializer.fromJson<String?>(json['direccion']),
      zona: serializer.fromJson<String?>(json['zona']),
      lat: serializer.fromJson<double?>(json['lat']),
      lng: serializer.fromJson<double?>(json['lng']),
      orden: serializer.fromJson<int>(json['orden']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'tipo': serializer.toJson<String>(tipo),
      'telefono': serializer.toJson<String?>(telefono),
      'direccion': serializer.toJson<String?>(direccion),
      'zona': serializer.toJson<String?>(zona),
      'lat': serializer.toJson<double?>(lat),
      'lng': serializer.toJson<double?>(lng),
      'orden': serializer.toJson<int>(orden),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  RecursoLocal copyWith({
    String? id,
    String? nombre,
    String? tipo,
    Value<String?> telefono = const Value.absent(),
    Value<String?> direccion = const Value.absent(),
    Value<String?> zona = const Value.absent(),
    Value<double?> lat = const Value.absent(),
    Value<double?> lng = const Value.absent(),
    int? orden,
    DateTime? actualizadoEn,
  }) => RecursoLocal(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    tipo: tipo ?? this.tipo,
    telefono: telefono.present ? telefono.value : this.telefono,
    direccion: direccion.present ? direccion.value : this.direccion,
    zona: zona.present ? zona.value : this.zona,
    lat: lat.present ? lat.value : this.lat,
    lng: lng.present ? lng.value : this.lng,
    orden: orden ?? this.orden,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  RecursoLocal copyWithCompanion(RecursosEmergenciaCompanion data) {
    return RecursoLocal(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      telefono: data.telefono.present ? data.telefono.value : this.telefono,
      direccion: data.direccion.present ? data.direccion.value : this.direccion,
      zona: data.zona.present ? data.zona.value : this.zona,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      orden: data.orden.present ? data.orden.value : this.orden,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecursoLocal(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('zona: $zona, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('orden: $orden, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    nombre,
    tipo,
    telefono,
    direccion,
    zona,
    lat,
    lng,
    orden,
    actualizadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecursoLocal &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.tipo == this.tipo &&
          other.telefono == this.telefono &&
          other.direccion == this.direccion &&
          other.zona == this.zona &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.orden == this.orden &&
          other.actualizadoEn == this.actualizadoEn);
}

class RecursosEmergenciaCompanion extends UpdateCompanion<RecursoLocal> {
  final Value<String> id;
  final Value<String> nombre;
  final Value<String> tipo;
  final Value<String?> telefono;
  final Value<String?> direccion;
  final Value<String?> zona;
  final Value<double?> lat;
  final Value<double?> lng;
  final Value<int> orden;
  final Value<DateTime> actualizadoEn;
  final Value<int> rowid;
  const RecursosEmergenciaCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.tipo = const Value.absent(),
    this.telefono = const Value.absent(),
    this.direccion = const Value.absent(),
    this.zona = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.orden = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecursosEmergenciaCompanion.insert({
    required String id,
    required String nombre,
    required String tipo,
    this.telefono = const Value.absent(),
    this.direccion = const Value.absent(),
    this.zona = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.orden = const Value.absent(),
    required DateTime actualizadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nombre = Value(nombre),
       tipo = Value(tipo),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<RecursoLocal> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? tipo,
    Expression<String>? telefono,
    Expression<String>? direccion,
    Expression<String>? zona,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? orden,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (tipo != null) 'tipo': tipo,
      if (telefono != null) 'telefono': telefono,
      if (direccion != null) 'direccion': direccion,
      if (zona != null) 'zona': zona,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (orden != null) 'orden': orden,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecursosEmergenciaCompanion copyWith({
    Value<String>? id,
    Value<String>? nombre,
    Value<String>? tipo,
    Value<String?>? telefono,
    Value<String?>? direccion,
    Value<String?>? zona,
    Value<double?>? lat,
    Value<double?>? lng,
    Value<int>? orden,
    Value<DateTime>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return RecursosEmergenciaCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      tipo: tipo ?? this.tipo,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      zona: zona ?? this.zona,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      orden: orden ?? this.orden,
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
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (telefono.present) {
      map['telefono'] = Variable<String>(telefono.value);
    }
    if (direccion.present) {
      map['direccion'] = Variable<String>(direccion.value);
    }
    if (zona.present) {
      map['zona'] = Variable<String>(zona.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (orden.present) {
      map['orden'] = Variable<int>(orden.value);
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
    return (StringBuffer('RecursosEmergenciaCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('tipo: $tipo, ')
          ..write('telefono: $telefono, ')
          ..write('direccion: $direccion, ')
          ..write('zona: $zona, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('orden: $orden, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReportesSosTable extends ReportesSos
    with TableInfo<$ReportesSosTable, ReporteSosLocal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReportesSosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autorIdMeta = const VerificationMeta(
    'autorId',
  );
  @override
  late final GeneratedColumn<String> autorId = GeneratedColumn<String>(
    'autor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoriaMeta = const VerificationMeta(
    'categoria',
  );
  @override
  late final GeneratedColumn<String> categoria = GeneratedColumn<String>(
    'categoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descripcionMeta = const VerificationMeta(
    'descripcion',
  );
  @override
  late final GeneratedColumn<String> descripcion = GeneratedColumn<String>(
    'descripcion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latMeta = const VerificationMeta('lat');
  @override
  late final GeneratedColumn<double> lat = GeneratedColumn<double>(
    'lat',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lngMeta = const VerificationMeta('lng');
  @override
  late final GeneratedColumn<double> lng = GeneratedColumn<double>(
    'lng',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urgenciaMeta = const VerificationMeta(
    'urgencia',
  );
  @override
  late final GeneratedColumn<int> urgencia = GeneratedColumn<int>(
    'urgencia',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _emergenciaIdMeta = const VerificationMeta(
    'emergenciaId',
  );
  @override
  late final GeneratedColumn<String> emergenciaId = GeneratedColumn<String>(
    'emergencia_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pendiente'),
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
  static const VerificationMeta _enviadoEnMeta = const VerificationMeta(
    'enviadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> enviadoEn = GeneratedColumn<DateTime>(
    'enviado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    autorId,
    categoria,
    descripcion,
    lat,
    lng,
    urgencia,
    emergenciaId,
    estado,
    publicacionId,
    creadoEn,
    enviadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reportes_sos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReporteSosLocal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('autor_id')) {
      context.handle(
        _autorIdMeta,
        autorId.isAcceptableOrUnknown(data['autor_id']!, _autorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_autorIdMeta);
    }
    if (data.containsKey('categoria')) {
      context.handle(
        _categoriaMeta,
        categoria.isAcceptableOrUnknown(data['categoria']!, _categoriaMeta),
      );
    } else if (isInserting) {
      context.missing(_categoriaMeta);
    }
    if (data.containsKey('descripcion')) {
      context.handle(
        _descripcionMeta,
        descripcion.isAcceptableOrUnknown(
          data['descripcion']!,
          _descripcionMeta,
        ),
      );
    }
    if (data.containsKey('lat')) {
      context.handle(
        _latMeta,
        lat.isAcceptableOrUnknown(data['lat']!, _latMeta),
      );
    } else if (isInserting) {
      context.missing(_latMeta);
    }
    if (data.containsKey('lng')) {
      context.handle(
        _lngMeta,
        lng.isAcceptableOrUnknown(data['lng']!, _lngMeta),
      );
    } else if (isInserting) {
      context.missing(_lngMeta);
    }
    if (data.containsKey('urgencia')) {
      context.handle(
        _urgenciaMeta,
        urgencia.isAcceptableOrUnknown(data['urgencia']!, _urgenciaMeta),
      );
    }
    if (data.containsKey('emergencia_id')) {
      context.handle(
        _emergenciaIdMeta,
        emergenciaId.isAcceptableOrUnknown(
          data['emergencia_id']!,
          _emergenciaIdMeta,
        ),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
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
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('enviado_en')) {
      context.handle(
        _enviadoEnMeta,
        enviadoEn.isAcceptableOrUnknown(data['enviado_en']!, _enviadoEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReporteSosLocal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReporteSosLocal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      autorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor_id'],
      )!,
      categoria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria'],
      )!,
      descripcion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}descripcion'],
      ),
      lat: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lat'],
      )!,
      lng: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lng'],
      )!,
      urgencia: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urgencia'],
      )!,
      emergenciaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}emergencia_id'],
      ),
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      publicacionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publicacion_id'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      enviadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}enviado_en'],
      ),
    );
  }

  @override
  $ReportesSosTable createAlias(String alias) {
    return $ReportesSosTable(attachedDatabase, alias);
  }
}

class ReporteSosLocal extends DataClass implements Insertable<ReporteSosLocal> {
  final String id;
  final String autorId;
  final String categoria;
  final String? descripcion;
  final double lat;
  final double lng;
  final int urgencia;
  final String? emergenciaId;

  /// pendiente | enviado | fallido
  final String estado;
  final String? publicacionId;
  final DateTime creadoEn;
  final DateTime? enviadoEn;
  const ReporteSosLocal({
    required this.id,
    required this.autorId,
    required this.categoria,
    this.descripcion,
    required this.lat,
    required this.lng,
    required this.urgencia,
    this.emergenciaId,
    required this.estado,
    this.publicacionId,
    required this.creadoEn,
    this.enviadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['autor_id'] = Variable<String>(autorId);
    map['categoria'] = Variable<String>(categoria);
    if (!nullToAbsent || descripcion != null) {
      map['descripcion'] = Variable<String>(descripcion);
    }
    map['lat'] = Variable<double>(lat);
    map['lng'] = Variable<double>(lng);
    map['urgencia'] = Variable<int>(urgencia);
    if (!nullToAbsent || emergenciaId != null) {
      map['emergencia_id'] = Variable<String>(emergenciaId);
    }
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || publicacionId != null) {
      map['publicacion_id'] = Variable<String>(publicacionId);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    if (!nullToAbsent || enviadoEn != null) {
      map['enviado_en'] = Variable<DateTime>(enviadoEn);
    }
    return map;
  }

  ReportesSosCompanion toCompanion(bool nullToAbsent) {
    return ReportesSosCompanion(
      id: Value(id),
      autorId: Value(autorId),
      categoria: Value(categoria),
      descripcion: descripcion == null && nullToAbsent
          ? const Value.absent()
          : Value(descripcion),
      lat: Value(lat),
      lng: Value(lng),
      urgencia: Value(urgencia),
      emergenciaId: emergenciaId == null && nullToAbsent
          ? const Value.absent()
          : Value(emergenciaId),
      estado: Value(estado),
      publicacionId: publicacionId == null && nullToAbsent
          ? const Value.absent()
          : Value(publicacionId),
      creadoEn: Value(creadoEn),
      enviadoEn: enviadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(enviadoEn),
    );
  }

  factory ReporteSosLocal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReporteSosLocal(
      id: serializer.fromJson<String>(json['id']),
      autorId: serializer.fromJson<String>(json['autorId']),
      categoria: serializer.fromJson<String>(json['categoria']),
      descripcion: serializer.fromJson<String?>(json['descripcion']),
      lat: serializer.fromJson<double>(json['lat']),
      lng: serializer.fromJson<double>(json['lng']),
      urgencia: serializer.fromJson<int>(json['urgencia']),
      emergenciaId: serializer.fromJson<String?>(json['emergenciaId']),
      estado: serializer.fromJson<String>(json['estado']),
      publicacionId: serializer.fromJson<String?>(json['publicacionId']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      enviadoEn: serializer.fromJson<DateTime?>(json['enviadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'autorId': serializer.toJson<String>(autorId),
      'categoria': serializer.toJson<String>(categoria),
      'descripcion': serializer.toJson<String?>(descripcion),
      'lat': serializer.toJson<double>(lat),
      'lng': serializer.toJson<double>(lng),
      'urgencia': serializer.toJson<int>(urgencia),
      'emergenciaId': serializer.toJson<String?>(emergenciaId),
      'estado': serializer.toJson<String>(estado),
      'publicacionId': serializer.toJson<String?>(publicacionId),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'enviadoEn': serializer.toJson<DateTime?>(enviadoEn),
    };
  }

  ReporteSosLocal copyWith({
    String? id,
    String? autorId,
    String? categoria,
    Value<String?> descripcion = const Value.absent(),
    double? lat,
    double? lng,
    int? urgencia,
    Value<String?> emergenciaId = const Value.absent(),
    String? estado,
    Value<String?> publicacionId = const Value.absent(),
    DateTime? creadoEn,
    Value<DateTime?> enviadoEn = const Value.absent(),
  }) => ReporteSosLocal(
    id: id ?? this.id,
    autorId: autorId ?? this.autorId,
    categoria: categoria ?? this.categoria,
    descripcion: descripcion.present ? descripcion.value : this.descripcion,
    lat: lat ?? this.lat,
    lng: lng ?? this.lng,
    urgencia: urgencia ?? this.urgencia,
    emergenciaId: emergenciaId.present ? emergenciaId.value : this.emergenciaId,
    estado: estado ?? this.estado,
    publicacionId: publicacionId.present
        ? publicacionId.value
        : this.publicacionId,
    creadoEn: creadoEn ?? this.creadoEn,
    enviadoEn: enviadoEn.present ? enviadoEn.value : this.enviadoEn,
  );
  ReporteSosLocal copyWithCompanion(ReportesSosCompanion data) {
    return ReporteSosLocal(
      id: data.id.present ? data.id.value : this.id,
      autorId: data.autorId.present ? data.autorId.value : this.autorId,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      descripcion: data.descripcion.present
          ? data.descripcion.value
          : this.descripcion,
      lat: data.lat.present ? data.lat.value : this.lat,
      lng: data.lng.present ? data.lng.value : this.lng,
      urgencia: data.urgencia.present ? data.urgencia.value : this.urgencia,
      emergenciaId: data.emergenciaId.present
          ? data.emergenciaId.value
          : this.emergenciaId,
      estado: data.estado.present ? data.estado.value : this.estado,
      publicacionId: data.publicacionId.present
          ? data.publicacionId.value
          : this.publicacionId,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      enviadoEn: data.enviadoEn.present ? data.enviadoEn.value : this.enviadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReporteSosLocal(')
          ..write('id: $id, ')
          ..write('autorId: $autorId, ')
          ..write('categoria: $categoria, ')
          ..write('descripcion: $descripcion, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('urgencia: $urgencia, ')
          ..write('emergenciaId: $emergenciaId, ')
          ..write('estado: $estado, ')
          ..write('publicacionId: $publicacionId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('enviadoEn: $enviadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    autorId,
    categoria,
    descripcion,
    lat,
    lng,
    urgencia,
    emergenciaId,
    estado,
    publicacionId,
    creadoEn,
    enviadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReporteSosLocal &&
          other.id == this.id &&
          other.autorId == this.autorId &&
          other.categoria == this.categoria &&
          other.descripcion == this.descripcion &&
          other.lat == this.lat &&
          other.lng == this.lng &&
          other.urgencia == this.urgencia &&
          other.emergenciaId == this.emergenciaId &&
          other.estado == this.estado &&
          other.publicacionId == this.publicacionId &&
          other.creadoEn == this.creadoEn &&
          other.enviadoEn == this.enviadoEn);
}

class ReportesSosCompanion extends UpdateCompanion<ReporteSosLocal> {
  final Value<String> id;
  final Value<String> autorId;
  final Value<String> categoria;
  final Value<String?> descripcion;
  final Value<double> lat;
  final Value<double> lng;
  final Value<int> urgencia;
  final Value<String?> emergenciaId;
  final Value<String> estado;
  final Value<String?> publicacionId;
  final Value<DateTime> creadoEn;
  final Value<DateTime?> enviadoEn;
  final Value<int> rowid;
  const ReportesSosCompanion({
    this.id = const Value.absent(),
    this.autorId = const Value.absent(),
    this.categoria = const Value.absent(),
    this.descripcion = const Value.absent(),
    this.lat = const Value.absent(),
    this.lng = const Value.absent(),
    this.urgencia = const Value.absent(),
    this.emergenciaId = const Value.absent(),
    this.estado = const Value.absent(),
    this.publicacionId = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.enviadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReportesSosCompanion.insert({
    required String id,
    required String autorId,
    required String categoria,
    this.descripcion = const Value.absent(),
    required double lat,
    required double lng,
    this.urgencia = const Value.absent(),
    this.emergenciaId = const Value.absent(),
    this.estado = const Value.absent(),
    this.publicacionId = const Value.absent(),
    required DateTime creadoEn,
    this.enviadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       autorId = Value(autorId),
       categoria = Value(categoria),
       lat = Value(lat),
       lng = Value(lng),
       creadoEn = Value(creadoEn);
  static Insertable<ReporteSosLocal> custom({
    Expression<String>? id,
    Expression<String>? autorId,
    Expression<String>? categoria,
    Expression<String>? descripcion,
    Expression<double>? lat,
    Expression<double>? lng,
    Expression<int>? urgencia,
    Expression<String>? emergenciaId,
    Expression<String>? estado,
    Expression<String>? publicacionId,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? enviadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (autorId != null) 'autor_id': autorId,
      if (categoria != null) 'categoria': categoria,
      if (descripcion != null) 'descripcion': descripcion,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (urgencia != null) 'urgencia': urgencia,
      if (emergenciaId != null) 'emergencia_id': emergenciaId,
      if (estado != null) 'estado': estado,
      if (publicacionId != null) 'publicacion_id': publicacionId,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (enviadoEn != null) 'enviado_en': enviadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReportesSosCompanion copyWith({
    Value<String>? id,
    Value<String>? autorId,
    Value<String>? categoria,
    Value<String?>? descripcion,
    Value<double>? lat,
    Value<double>? lng,
    Value<int>? urgencia,
    Value<String?>? emergenciaId,
    Value<String>? estado,
    Value<String?>? publicacionId,
    Value<DateTime>? creadoEn,
    Value<DateTime?>? enviadoEn,
    Value<int>? rowid,
  }) {
    return ReportesSosCompanion(
      id: id ?? this.id,
      autorId: autorId ?? this.autorId,
      categoria: categoria ?? this.categoria,
      descripcion: descripcion ?? this.descripcion,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      urgencia: urgencia ?? this.urgencia,
      emergenciaId: emergenciaId ?? this.emergenciaId,
      estado: estado ?? this.estado,
      publicacionId: publicacionId ?? this.publicacionId,
      creadoEn: creadoEn ?? this.creadoEn,
      enviadoEn: enviadoEn ?? this.enviadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (autorId.present) {
      map['autor_id'] = Variable<String>(autorId.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<String>(categoria.value);
    }
    if (descripcion.present) {
      map['descripcion'] = Variable<String>(descripcion.value);
    }
    if (lat.present) {
      map['lat'] = Variable<double>(lat.value);
    }
    if (lng.present) {
      map['lng'] = Variable<double>(lng.value);
    }
    if (urgencia.present) {
      map['urgencia'] = Variable<int>(urgencia.value);
    }
    if (emergenciaId.present) {
      map['emergencia_id'] = Variable<String>(emergenciaId.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (publicacionId.present) {
      map['publicacion_id'] = Variable<String>(publicacionId.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (enviadoEn.present) {
      map['enviado_en'] = Variable<DateTime>(enviadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReportesSosCompanion(')
          ..write('id: $id, ')
          ..write('autorId: $autorId, ')
          ..write('categoria: $categoria, ')
          ..write('descripcion: $descripcion, ')
          ..write('lat: $lat, ')
          ..write('lng: $lng, ')
          ..write('urgencia: $urgencia, ')
          ..write('emergenciaId: $emergenciaId, ')
          ..write('estado: $estado, ')
          ..write('publicacionId: $publicacionId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('enviadoEn: $enviadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _entidadIdMeta = const VerificationMeta(
    'entidadId',
  );
  @override
  late final GeneratedColumn<String> entidadId = GeneratedColumn<String>(
    'entidad_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _autorIdMeta = const VerificationMeta(
    'autorId',
  );
  @override
  late final GeneratedColumn<String> autorId = GeneratedColumn<String>(
    'autor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pendiente'),
  );
  static const VerificationMeta _intentosMeta = const VerificationMeta(
    'intentos',
  );
  @override
  late final GeneratedColumn<int> intentos = GeneratedColumn<int>(
    'intentos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _proximoIntentoEnMeta = const VerificationMeta(
    'proximoIntentoEn',
  );
  @override
  late final GeneratedColumn<DateTime> proximoIntentoEn =
      GeneratedColumn<DateTime>(
        'proximo_intento_en',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ultimoErrorMeta = const VerificationMeta(
    'ultimoError',
  );
  @override
  late final GeneratedColumn<String> ultimoError = GeneratedColumn<String>(
    'ultimo_error',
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
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    opId,
    tipo,
    entidadId,
    autorId,
    payload,
    estado,
    intentos,
    proximoIntentoEn,
    ultimoError,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutboxItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('entidad_id')) {
      context.handle(
        _entidadIdMeta,
        entidadId.isAcceptableOrUnknown(data['entidad_id']!, _entidadIdMeta),
      );
    } else if (isInserting) {
      context.missing(_entidadIdMeta);
    }
    if (data.containsKey('autor_id')) {
      context.handle(
        _autorIdMeta,
        autorId.isAcceptableOrUnknown(data['autor_id']!, _autorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_autorIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('intentos')) {
      context.handle(
        _intentosMeta,
        intentos.isAcceptableOrUnknown(data['intentos']!, _intentosMeta),
      );
    }
    if (data.containsKey('proximo_intento_en')) {
      context.handle(
        _proximoIntentoEnMeta,
        proximoIntentoEn.isAcceptableOrUnknown(
          data['proximo_intento_en']!,
          _proximoIntentoEnMeta,
        ),
      );
    }
    if (data.containsKey('ultimo_error')) {
      context.handle(
        _ultimoErrorMeta,
        ultimoError.isAcceptableOrUnknown(
          data['ultimo_error']!,
          _ultimoErrorMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  OutboxItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxItem(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      entidadId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entidad_id'],
      )!,
      autorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      intentos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intentos'],
      )!,
      proximoIntentoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}proximo_intento_en'],
      ),
      ultimoError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultimo_error'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxItem extends DataClass implements Insertable<OutboxItem> {
  final int seq;

  /// Clave de idempotencia: el mismo valor viaja como `p_client_id`.
  final String opId;

  /// publicar | sos
  final String tipo;
  final String entidadId;

  /// Solo se envía con la sesión de este usuario (no con la de otro que
  /// inicie sesión después en el mismo teléfono).
  final String autorId;
  final String payload;

  /// pendiente | enviando | fallida
  final String estado;
  final int intentos;
  final DateTime? proximoIntentoEn;
  final String? ultimoError;
  final DateTime creadoEn;
  const OutboxItem({
    required this.seq,
    required this.opId,
    required this.tipo,
    required this.entidadId,
    required this.autorId,
    required this.payload,
    required this.estado,
    required this.intentos,
    this.proximoIntentoEn,
    this.ultimoError,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['op_id'] = Variable<String>(opId);
    map['tipo'] = Variable<String>(tipo);
    map['entidad_id'] = Variable<String>(entidadId);
    map['autor_id'] = Variable<String>(autorId);
    map['payload'] = Variable<String>(payload);
    map['estado'] = Variable<String>(estado);
    map['intentos'] = Variable<int>(intentos);
    if (!nullToAbsent || proximoIntentoEn != null) {
      map['proximo_intento_en'] = Variable<DateTime>(proximoIntentoEn);
    }
    if (!nullToAbsent || ultimoError != null) {
      map['ultimo_error'] = Variable<String>(ultimoError);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      seq: Value(seq),
      opId: Value(opId),
      tipo: Value(tipo),
      entidadId: Value(entidadId),
      autorId: Value(autorId),
      payload: Value(payload),
      estado: Value(estado),
      intentos: Value(intentos),
      proximoIntentoEn: proximoIntentoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(proximoIntentoEn),
      ultimoError: ultimoError == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoError),
      creadoEn: Value(creadoEn),
    );
  }

  factory OutboxItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxItem(
      seq: serializer.fromJson<int>(json['seq']),
      opId: serializer.fromJson<String>(json['opId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      entidadId: serializer.fromJson<String>(json['entidadId']),
      autorId: serializer.fromJson<String>(json['autorId']),
      payload: serializer.fromJson<String>(json['payload']),
      estado: serializer.fromJson<String>(json['estado']),
      intentos: serializer.fromJson<int>(json['intentos']),
      proximoIntentoEn: serializer.fromJson<DateTime?>(
        json['proximoIntentoEn'],
      ),
      ultimoError: serializer.fromJson<String?>(json['ultimoError']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'opId': serializer.toJson<String>(opId),
      'tipo': serializer.toJson<String>(tipo),
      'entidadId': serializer.toJson<String>(entidadId),
      'autorId': serializer.toJson<String>(autorId),
      'payload': serializer.toJson<String>(payload),
      'estado': serializer.toJson<String>(estado),
      'intentos': serializer.toJson<int>(intentos),
      'proximoIntentoEn': serializer.toJson<DateTime?>(proximoIntentoEn),
      'ultimoError': serializer.toJson<String?>(ultimoError),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  OutboxItem copyWith({
    int? seq,
    String? opId,
    String? tipo,
    String? entidadId,
    String? autorId,
    String? payload,
    String? estado,
    int? intentos,
    Value<DateTime?> proximoIntentoEn = const Value.absent(),
    Value<String?> ultimoError = const Value.absent(),
    DateTime? creadoEn,
  }) => OutboxItem(
    seq: seq ?? this.seq,
    opId: opId ?? this.opId,
    tipo: tipo ?? this.tipo,
    entidadId: entidadId ?? this.entidadId,
    autorId: autorId ?? this.autorId,
    payload: payload ?? this.payload,
    estado: estado ?? this.estado,
    intentos: intentos ?? this.intentos,
    proximoIntentoEn: proximoIntentoEn.present
        ? proximoIntentoEn.value
        : this.proximoIntentoEn,
    ultimoError: ultimoError.present ? ultimoError.value : this.ultimoError,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  OutboxItem copyWithCompanion(OutboxCompanion data) {
    return OutboxItem(
      seq: data.seq.present ? data.seq.value : this.seq,
      opId: data.opId.present ? data.opId.value : this.opId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      entidadId: data.entidadId.present ? data.entidadId.value : this.entidadId,
      autorId: data.autorId.present ? data.autorId.value : this.autorId,
      payload: data.payload.present ? data.payload.value : this.payload,
      estado: data.estado.present ? data.estado.value : this.estado,
      intentos: data.intentos.present ? data.intentos.value : this.intentos,
      proximoIntentoEn: data.proximoIntentoEn.present
          ? data.proximoIntentoEn.value
          : this.proximoIntentoEn,
      ultimoError: data.ultimoError.present
          ? data.ultimoError.value
          : this.ultimoError,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxItem(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('tipo: $tipo, ')
          ..write('entidadId: $entidadId, ')
          ..write('autorId: $autorId, ')
          ..write('payload: $payload, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('proximoIntentoEn: $proximoIntentoEn, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    opId,
    tipo,
    entidadId,
    autorId,
    payload,
    estado,
    intentos,
    proximoIntentoEn,
    ultimoError,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxItem &&
          other.seq == this.seq &&
          other.opId == this.opId &&
          other.tipo == this.tipo &&
          other.entidadId == this.entidadId &&
          other.autorId == this.autorId &&
          other.payload == this.payload &&
          other.estado == this.estado &&
          other.intentos == this.intentos &&
          other.proximoIntentoEn == this.proximoIntentoEn &&
          other.ultimoError == this.ultimoError &&
          other.creadoEn == this.creadoEn);
}

class OutboxCompanion extends UpdateCompanion<OutboxItem> {
  final Value<int> seq;
  final Value<String> opId;
  final Value<String> tipo;
  final Value<String> entidadId;
  final Value<String> autorId;
  final Value<String> payload;
  final Value<String> estado;
  final Value<int> intentos;
  final Value<DateTime?> proximoIntentoEn;
  final Value<String?> ultimoError;
  final Value<DateTime> creadoEn;
  const OutboxCompanion({
    this.seq = const Value.absent(),
    this.opId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.entidadId = const Value.absent(),
    this.autorId = const Value.absent(),
    this.payload = const Value.absent(),
    this.estado = const Value.absent(),
    this.intentos = const Value.absent(),
    this.proximoIntentoEn = const Value.absent(),
    this.ultimoError = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.seq = const Value.absent(),
    required String opId,
    required String tipo,
    required String entidadId,
    required String autorId,
    required String payload,
    this.estado = const Value.absent(),
    this.intentos = const Value.absent(),
    this.proximoIntentoEn = const Value.absent(),
    this.ultimoError = const Value.absent(),
    required DateTime creadoEn,
  }) : opId = Value(opId),
       tipo = Value(tipo),
       entidadId = Value(entidadId),
       autorId = Value(autorId),
       payload = Value(payload),
       creadoEn = Value(creadoEn);
  static Insertable<OutboxItem> custom({
    Expression<int>? seq,
    Expression<String>? opId,
    Expression<String>? tipo,
    Expression<String>? entidadId,
    Expression<String>? autorId,
    Expression<String>? payload,
    Expression<String>? estado,
    Expression<int>? intentos,
    Expression<DateTime>? proximoIntentoEn,
    Expression<String>? ultimoError,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (opId != null) 'op_id': opId,
      if (tipo != null) 'tipo': tipo,
      if (entidadId != null) 'entidad_id': entidadId,
      if (autorId != null) 'autor_id': autorId,
      if (payload != null) 'payload': payload,
      if (estado != null) 'estado': estado,
      if (intentos != null) 'intentos': intentos,
      if (proximoIntentoEn != null) 'proximo_intento_en': proximoIntentoEn,
      if (ultimoError != null) 'ultimo_error': ultimoError,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? seq,
    Value<String>? opId,
    Value<String>? tipo,
    Value<String>? entidadId,
    Value<String>? autorId,
    Value<String>? payload,
    Value<String>? estado,
    Value<int>? intentos,
    Value<DateTime?>? proximoIntentoEn,
    Value<String?>? ultimoError,
    Value<DateTime>? creadoEn,
  }) {
    return OutboxCompanion(
      seq: seq ?? this.seq,
      opId: opId ?? this.opId,
      tipo: tipo ?? this.tipo,
      entidadId: entidadId ?? this.entidadId,
      autorId: autorId ?? this.autorId,
      payload: payload ?? this.payload,
      estado: estado ?? this.estado,
      intentos: intentos ?? this.intentos,
      proximoIntentoEn: proximoIntentoEn ?? this.proximoIntentoEn,
      ultimoError: ultimoError ?? this.ultimoError,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (entidadId.present) {
      map['entidad_id'] = Variable<String>(entidadId.value);
    }
    if (autorId.present) {
      map['autor_id'] = Variable<String>(autorId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (intentos.present) {
      map['intentos'] = Variable<int>(intentos.value);
    }
    if (proximoIntentoEn.present) {
      map['proximo_intento_en'] = Variable<DateTime>(proximoIntentoEn.value);
    }
    if (ultimoError.present) {
      map['ultimo_error'] = Variable<String>(ultimoError.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('tipo: $tipo, ')
          ..write('entidadId: $entidadId, ')
          ..write('autorId: $autorId, ')
          ..write('payload: $payload, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('proximoIntentoEn: $proximoIntentoEn, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $AccionesPendientesTable extends AccionesPendientes
    with TableInfo<$AccionesPendientesTable, AccionPendiente> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccionesPendientesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _opIdMeta = const VerificationMeta('opId');
  @override
  late final GeneratedColumn<String> opId = GeneratedColumn<String>(
    'op_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autorIdMeta = const VerificationMeta(
    'autorId',
  );
  @override
  late final GeneratedColumn<String> autorId = GeneratedColumn<String>(
    'autor_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pendiente'),
  );
  static const VerificationMeta _intentosMeta = const VerificationMeta(
    'intentos',
  );
  @override
  late final GeneratedColumn<int> intentos = GeneratedColumn<int>(
    'intentos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _proximoIntentoEnMeta = const VerificationMeta(
    'proximoIntentoEn',
  );
  @override
  late final GeneratedColumn<DateTime> proximoIntentoEn =
      GeneratedColumn<DateTime>(
        'proximo_intento_en',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _ultimoErrorMeta = const VerificationMeta(
    'ultimoError',
  );
  @override
  late final GeneratedColumn<String> ultimoError = GeneratedColumn<String>(
    'ultimo_error',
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
  @override
  List<GeneratedColumn> get $columns => [
    seq,
    opId,
    tipo,
    publicacionId,
    autorId,
    payload,
    estado,
    intentos,
    proximoIntentoEn,
    ultimoError,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acciones_pendientes';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccionPendiente> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('op_id')) {
      context.handle(
        _opIdMeta,
        opId.isAcceptableOrUnknown(data['op_id']!, _opIdMeta),
      );
    } else if (isInserting) {
      context.missing(_opIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('publicacion_id')) {
      context.handle(
        _publicacionIdMeta,
        publicacionId.isAcceptableOrUnknown(
          data['publicacion_id']!,
          _publicacionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_publicacionIdMeta);
    }
    if (data.containsKey('autor_id')) {
      context.handle(
        _autorIdMeta,
        autorId.isAcceptableOrUnknown(data['autor_id']!, _autorIdMeta),
      );
    } else if (isInserting) {
      context.missing(_autorIdMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('intentos')) {
      context.handle(
        _intentosMeta,
        intentos.isAcceptableOrUnknown(data['intentos']!, _intentosMeta),
      );
    }
    if (data.containsKey('proximo_intento_en')) {
      context.handle(
        _proximoIntentoEnMeta,
        proximoIntentoEn.isAcceptableOrUnknown(
          data['proximo_intento_en']!,
          _proximoIntentoEnMeta,
        ),
      );
    }
    if (data.containsKey('ultimo_error')) {
      context.handle(
        _ultimoErrorMeta,
        ultimoError.isAcceptableOrUnknown(
          data['ultimo_error']!,
          _ultimoErrorMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {seq};
  @override
  AccionPendiente map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccionPendiente(
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      )!,
      opId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}op_id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      publicacionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}publicacion_id'],
      )!,
      autorId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor_id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      intentos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intentos'],
      )!,
      proximoIntentoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}proximo_intento_en'],
      ),
      ultimoError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultimo_error'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $AccionesPendientesTable createAlias(String alias) {
    return $AccionesPendientesTable(attachedDatabase, alias);
  }
}

class AccionPendiente extends DataClass implements Insertable<AccionPendiente> {
  final int seq;
  final String opId;

  /// aval | respuesta | estado
  final String tipo;
  final String publicacionId;
  final String autorId;
  final String payload;
  final String estado;
  final int intentos;
  final DateTime? proximoIntentoEn;
  final String? ultimoError;
  final DateTime creadoEn;
  const AccionPendiente({
    required this.seq,
    required this.opId,
    required this.tipo,
    required this.publicacionId,
    required this.autorId,
    required this.payload,
    required this.estado,
    required this.intentos,
    this.proximoIntentoEn,
    this.ultimoError,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['seq'] = Variable<int>(seq);
    map['op_id'] = Variable<String>(opId);
    map['tipo'] = Variable<String>(tipo);
    map['publicacion_id'] = Variable<String>(publicacionId);
    map['autor_id'] = Variable<String>(autorId);
    map['payload'] = Variable<String>(payload);
    map['estado'] = Variable<String>(estado);
    map['intentos'] = Variable<int>(intentos);
    if (!nullToAbsent || proximoIntentoEn != null) {
      map['proximo_intento_en'] = Variable<DateTime>(proximoIntentoEn);
    }
    if (!nullToAbsent || ultimoError != null) {
      map['ultimo_error'] = Variable<String>(ultimoError);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  AccionesPendientesCompanion toCompanion(bool nullToAbsent) {
    return AccionesPendientesCompanion(
      seq: Value(seq),
      opId: Value(opId),
      tipo: Value(tipo),
      publicacionId: Value(publicacionId),
      autorId: Value(autorId),
      payload: Value(payload),
      estado: Value(estado),
      intentos: Value(intentos),
      proximoIntentoEn: proximoIntentoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(proximoIntentoEn),
      ultimoError: ultimoError == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoError),
      creadoEn: Value(creadoEn),
    );
  }

  factory AccionPendiente.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccionPendiente(
      seq: serializer.fromJson<int>(json['seq']),
      opId: serializer.fromJson<String>(json['opId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      publicacionId: serializer.fromJson<String>(json['publicacionId']),
      autorId: serializer.fromJson<String>(json['autorId']),
      payload: serializer.fromJson<String>(json['payload']),
      estado: serializer.fromJson<String>(json['estado']),
      intentos: serializer.fromJson<int>(json['intentos']),
      proximoIntentoEn: serializer.fromJson<DateTime?>(
        json['proximoIntentoEn'],
      ),
      ultimoError: serializer.fromJson<String?>(json['ultimoError']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'seq': serializer.toJson<int>(seq),
      'opId': serializer.toJson<String>(opId),
      'tipo': serializer.toJson<String>(tipo),
      'publicacionId': serializer.toJson<String>(publicacionId),
      'autorId': serializer.toJson<String>(autorId),
      'payload': serializer.toJson<String>(payload),
      'estado': serializer.toJson<String>(estado),
      'intentos': serializer.toJson<int>(intentos),
      'proximoIntentoEn': serializer.toJson<DateTime?>(proximoIntentoEn),
      'ultimoError': serializer.toJson<String?>(ultimoError),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  AccionPendiente copyWith({
    int? seq,
    String? opId,
    String? tipo,
    String? publicacionId,
    String? autorId,
    String? payload,
    String? estado,
    int? intentos,
    Value<DateTime?> proximoIntentoEn = const Value.absent(),
    Value<String?> ultimoError = const Value.absent(),
    DateTime? creadoEn,
  }) => AccionPendiente(
    seq: seq ?? this.seq,
    opId: opId ?? this.opId,
    tipo: tipo ?? this.tipo,
    publicacionId: publicacionId ?? this.publicacionId,
    autorId: autorId ?? this.autorId,
    payload: payload ?? this.payload,
    estado: estado ?? this.estado,
    intentos: intentos ?? this.intentos,
    proximoIntentoEn: proximoIntentoEn.present
        ? proximoIntentoEn.value
        : this.proximoIntentoEn,
    ultimoError: ultimoError.present ? ultimoError.value : this.ultimoError,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  AccionPendiente copyWithCompanion(AccionesPendientesCompanion data) {
    return AccionPendiente(
      seq: data.seq.present ? data.seq.value : this.seq,
      opId: data.opId.present ? data.opId.value : this.opId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      publicacionId: data.publicacionId.present
          ? data.publicacionId.value
          : this.publicacionId,
      autorId: data.autorId.present ? data.autorId.value : this.autorId,
      payload: data.payload.present ? data.payload.value : this.payload,
      estado: data.estado.present ? data.estado.value : this.estado,
      intentos: data.intentos.present ? data.intentos.value : this.intentos,
      proximoIntentoEn: data.proximoIntentoEn.present
          ? data.proximoIntentoEn.value
          : this.proximoIntentoEn,
      ultimoError: data.ultimoError.present
          ? data.ultimoError.value
          : this.ultimoError,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccionPendiente(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('tipo: $tipo, ')
          ..write('publicacionId: $publicacionId, ')
          ..write('autorId: $autorId, ')
          ..write('payload: $payload, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('proximoIntentoEn: $proximoIntentoEn, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    seq,
    opId,
    tipo,
    publicacionId,
    autorId,
    payload,
    estado,
    intentos,
    proximoIntentoEn,
    ultimoError,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccionPendiente &&
          other.seq == this.seq &&
          other.opId == this.opId &&
          other.tipo == this.tipo &&
          other.publicacionId == this.publicacionId &&
          other.autorId == this.autorId &&
          other.payload == this.payload &&
          other.estado == this.estado &&
          other.intentos == this.intentos &&
          other.proximoIntentoEn == this.proximoIntentoEn &&
          other.ultimoError == this.ultimoError &&
          other.creadoEn == this.creadoEn);
}

class AccionesPendientesCompanion extends UpdateCompanion<AccionPendiente> {
  final Value<int> seq;
  final Value<String> opId;
  final Value<String> tipo;
  final Value<String> publicacionId;
  final Value<String> autorId;
  final Value<String> payload;
  final Value<String> estado;
  final Value<int> intentos;
  final Value<DateTime?> proximoIntentoEn;
  final Value<String?> ultimoError;
  final Value<DateTime> creadoEn;
  const AccionesPendientesCompanion({
    this.seq = const Value.absent(),
    this.opId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.publicacionId = const Value.absent(),
    this.autorId = const Value.absent(),
    this.payload = const Value.absent(),
    this.estado = const Value.absent(),
    this.intentos = const Value.absent(),
    this.proximoIntentoEn = const Value.absent(),
    this.ultimoError = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  AccionesPendientesCompanion.insert({
    this.seq = const Value.absent(),
    required String opId,
    required String tipo,
    required String publicacionId,
    required String autorId,
    required String payload,
    this.estado = const Value.absent(),
    this.intentos = const Value.absent(),
    this.proximoIntentoEn = const Value.absent(),
    this.ultimoError = const Value.absent(),
    required DateTime creadoEn,
  }) : opId = Value(opId),
       tipo = Value(tipo),
       publicacionId = Value(publicacionId),
       autorId = Value(autorId),
       payload = Value(payload),
       creadoEn = Value(creadoEn);
  static Insertable<AccionPendiente> custom({
    Expression<int>? seq,
    Expression<String>? opId,
    Expression<String>? tipo,
    Expression<String>? publicacionId,
    Expression<String>? autorId,
    Expression<String>? payload,
    Expression<String>? estado,
    Expression<int>? intentos,
    Expression<DateTime>? proximoIntentoEn,
    Expression<String>? ultimoError,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (seq != null) 'seq': seq,
      if (opId != null) 'op_id': opId,
      if (tipo != null) 'tipo': tipo,
      if (publicacionId != null) 'publicacion_id': publicacionId,
      if (autorId != null) 'autor_id': autorId,
      if (payload != null) 'payload': payload,
      if (estado != null) 'estado': estado,
      if (intentos != null) 'intentos': intentos,
      if (proximoIntentoEn != null) 'proximo_intento_en': proximoIntentoEn,
      if (ultimoError != null) 'ultimo_error': ultimoError,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  AccionesPendientesCompanion copyWith({
    Value<int>? seq,
    Value<String>? opId,
    Value<String>? tipo,
    Value<String>? publicacionId,
    Value<String>? autorId,
    Value<String>? payload,
    Value<String>? estado,
    Value<int>? intentos,
    Value<DateTime?>? proximoIntentoEn,
    Value<String?>? ultimoError,
    Value<DateTime>? creadoEn,
  }) {
    return AccionesPendientesCompanion(
      seq: seq ?? this.seq,
      opId: opId ?? this.opId,
      tipo: tipo ?? this.tipo,
      publicacionId: publicacionId ?? this.publicacionId,
      autorId: autorId ?? this.autorId,
      payload: payload ?? this.payload,
      estado: estado ?? this.estado,
      intentos: intentos ?? this.intentos,
      proximoIntentoEn: proximoIntentoEn ?? this.proximoIntentoEn,
      ultimoError: ultimoError ?? this.ultimoError,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (opId.present) {
      map['op_id'] = Variable<String>(opId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (publicacionId.present) {
      map['publicacion_id'] = Variable<String>(publicacionId.value);
    }
    if (autorId.present) {
      map['autor_id'] = Variable<String>(autorId.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (intentos.present) {
      map['intentos'] = Variable<int>(intentos.value);
    }
    if (proximoIntentoEn.present) {
      map['proximo_intento_en'] = Variable<DateTime>(proximoIntentoEn.value);
    }
    if (ultimoError.present) {
      map['ultimo_error'] = Variable<String>(ultimoError.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccionesPendientesCompanion(')
          ..write('seq: $seq, ')
          ..write('opId: $opId, ')
          ..write('tipo: $tipo, ')
          ..write('publicacionId: $publicacionId, ')
          ..write('autorId: $autorId, ')
          ..write('payload: $payload, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('proximoIntentoEn: $proximoIntentoEn, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $SyncEstadoTable extends SyncEstado
    with TableInfo<$SyncEstadoTable, SyncEstadoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEstadoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  List<GeneratedColumn> get $columns => [nombre, valor, actualizadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_estado';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncEstadoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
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
  Set<GeneratedColumn> get $primaryKey => {nombre};
  @override
  SyncEstadoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncEstadoFila(
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $SyncEstadoTable createAlias(String alias) {
    return $SyncEstadoTable(attachedDatabase, alias);
  }
}

class SyncEstadoFila extends DataClass implements Insertable<SyncEstadoFila> {
  /// Uno de [DatoSync]; nunca credenciales (la sesión la guarda supabase_flutter).
  final String nombre;
  final String valor;
  final DateTime actualizadoEn;
  const SyncEstadoFila({
    required this.nombre,
    required this.valor,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['nombre'] = Variable<String>(nombre);
    map['valor'] = Variable<String>(valor);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    return map;
  }

  SyncEstadoCompanion toCompanion(bool nullToAbsent) {
    return SyncEstadoCompanion(
      nombre: Value(nombre),
      valor: Value(valor),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory SyncEstadoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncEstadoFila(
      nombre: serializer.fromJson<String>(json['nombre']),
      valor: serializer.fromJson<String>(json['valor']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'nombre': serializer.toJson<String>(nombre),
      'valor': serializer.toJson<String>(valor),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  SyncEstadoFila copyWith({
    String? nombre,
    String? valor,
    DateTime? actualizadoEn,
  }) => SyncEstadoFila(
    nombre: nombre ?? this.nombre,
    valor: valor ?? this.valor,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  SyncEstadoFila copyWithCompanion(SyncEstadoCompanion data) {
    return SyncEstadoFila(
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      valor: data.valor.present ? data.valor.value : this.valor,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncEstadoFila(')
          ..write('nombre: $nombre, ')
          ..write('valor: $valor, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(nombre, valor, actualizadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncEstadoFila &&
          other.nombre == this.nombre &&
          other.valor == this.valor &&
          other.actualizadoEn == this.actualizadoEn);
}

class SyncEstadoCompanion extends UpdateCompanion<SyncEstadoFila> {
  final Value<String> nombre;
  final Value<String> valor;
  final Value<DateTime> actualizadoEn;
  final Value<int> rowid;
  const SyncEstadoCompanion({
    this.nombre = const Value.absent(),
    this.valor = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEstadoCompanion.insert({
    required String nombre,
    required String valor,
    required DateTime actualizadoEn,
    this.rowid = const Value.absent(),
  }) : nombre = Value(nombre),
       valor = Value(valor),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<SyncEstadoFila> custom({
    Expression<String>? nombre,
    Expression<String>? valor,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (nombre != null) 'nombre': nombre,
      if (valor != null) 'valor': valor,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEstadoCompanion copyWith({
    Value<String>? nombre,
    Value<String>? valor,
    Value<DateTime>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return SyncEstadoCompanion(
      nombre: nombre ?? this.nombre,
      valor: valor ?? this.valor,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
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
    return (StringBuffer('SyncEstadoCompanion(')
          ..write('nombre: $nombre, ')
          ..write('valor: $valor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MensajesNearbyTable extends MensajesNearby
    with TableInfo<$MensajesNearbyTable, MensajeNearbyFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MensajesNearbyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _direccionMeta = const VerificationMeta(
    'direccion',
  );
  @override
  late final GeneratedColumn<String> direccion = GeneratedColumn<String>(
    'direccion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dispositivoOrigenMeta = const VerificationMeta(
    'dispositivoOrigen',
  );
  @override
  late final GeneratedColumn<String> dispositivoOrigen =
      GeneratedColumn<String>(
        'dispositivo_origen',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _datosMeta = const VerificationMeta('datos');
  @override
  late final GeneratedColumn<String> datos = GeneratedColumn<String>(
    'datos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reporteSosIdMeta = const VerificationMeta(
    'reporteSosId',
  );
  @override
  late final GeneratedColumn<String> reporteSosId = GeneratedColumn<String>(
    'reporte_sos_id',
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
  static const VerificationMeta _expiraEnMeta = const VerificationMeta(
    'expiraEn',
  );
  @override
  late final GeneratedColumn<DateTime> expiraEn = GeneratedColumn<DateTime>(
    'expira_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recibidoEnMeta = const VerificationMeta(
    'recibidoEn',
  );
  @override
  late final GeneratedColumn<DateTime> recibidoEn = GeneratedColumn<DateTime>(
    'recibido_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    direccion,
    tipo,
    dispositivoOrigen,
    datos,
    reporteSosId,
    creadoEn,
    expiraEn,
    recibidoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mensajes_nearby';
  @override
  VerificationContext validateIntegrity(
    Insertable<MensajeNearbyFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('direccion')) {
      context.handle(
        _direccionMeta,
        direccion.isAcceptableOrUnknown(data['direccion']!, _direccionMeta),
      );
    } else if (isInserting) {
      context.missing(_direccionMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('dispositivo_origen')) {
      context.handle(
        _dispositivoOrigenMeta,
        dispositivoOrigen.isAcceptableOrUnknown(
          data['dispositivo_origen']!,
          _dispositivoOrigenMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoOrigenMeta);
    }
    if (data.containsKey('datos')) {
      context.handle(
        _datosMeta,
        datos.isAcceptableOrUnknown(data['datos']!, _datosMeta),
      );
    } else if (isInserting) {
      context.missing(_datosMeta);
    }
    if (data.containsKey('reporte_sos_id')) {
      context.handle(
        _reporteSosIdMeta,
        reporteSosId.isAcceptableOrUnknown(
          data['reporte_sos_id']!,
          _reporteSosIdMeta,
        ),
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
    if (data.containsKey('expira_en')) {
      context.handle(
        _expiraEnMeta,
        expiraEn.isAcceptableOrUnknown(data['expira_en']!, _expiraEnMeta),
      );
    } else if (isInserting) {
      context.missing(_expiraEnMeta);
    }
    if (data.containsKey('recibido_en')) {
      context.handle(
        _recibidoEnMeta,
        recibidoEn.isAcceptableOrUnknown(data['recibido_en']!, _recibidoEnMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MensajeNearbyFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MensajeNearbyFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      direccion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direccion'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      dispositivoOrigen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_origen'],
      )!,
      datos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}datos'],
      )!,
      reporteSosId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reporte_sos_id'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      expiraEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expira_en'],
      )!,
      recibidoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recibido_en'],
      ),
    );
  }

  @override
  $MensajesNearbyTable createAlias(String alias) {
    return $MensajesNearbyTable(attachedDatabase, alias);
  }
}

class MensajeNearbyFila extends DataClass
    implements Insertable<MensajeNearbyFila> {
  final String id;
  final String direccion;
  final String tipo;

  /// Id aleatorio del teléfono de origen (no es el usuario de Supabase).
  final String dispositivoOrigen;
  final String datos;
  final String? reporteSosId;
  final DateTime creadoEn;
  final DateTime expiraEn;
  final DateTime? recibidoEn;
  const MensajeNearbyFila({
    required this.id,
    required this.direccion,
    required this.tipo,
    required this.dispositivoOrigen,
    required this.datos,
    this.reporteSosId,
    required this.creadoEn,
    required this.expiraEn,
    this.recibidoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['direccion'] = Variable<String>(direccion);
    map['tipo'] = Variable<String>(tipo);
    map['dispositivo_origen'] = Variable<String>(dispositivoOrigen);
    map['datos'] = Variable<String>(datos);
    if (!nullToAbsent || reporteSosId != null) {
      map['reporte_sos_id'] = Variable<String>(reporteSosId);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['expira_en'] = Variable<DateTime>(expiraEn);
    if (!nullToAbsent || recibidoEn != null) {
      map['recibido_en'] = Variable<DateTime>(recibidoEn);
    }
    return map;
  }

  MensajesNearbyCompanion toCompanion(bool nullToAbsent) {
    return MensajesNearbyCompanion(
      id: Value(id),
      direccion: Value(direccion),
      tipo: Value(tipo),
      dispositivoOrigen: Value(dispositivoOrigen),
      datos: Value(datos),
      reporteSosId: reporteSosId == null && nullToAbsent
          ? const Value.absent()
          : Value(reporteSosId),
      creadoEn: Value(creadoEn),
      expiraEn: Value(expiraEn),
      recibidoEn: recibidoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(recibidoEn),
    );
  }

  factory MensajeNearbyFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MensajeNearbyFila(
      id: serializer.fromJson<String>(json['id']),
      direccion: serializer.fromJson<String>(json['direccion']),
      tipo: serializer.fromJson<String>(json['tipo']),
      dispositivoOrigen: serializer.fromJson<String>(json['dispositivoOrigen']),
      datos: serializer.fromJson<String>(json['datos']),
      reporteSosId: serializer.fromJson<String?>(json['reporteSosId']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      expiraEn: serializer.fromJson<DateTime>(json['expiraEn']),
      recibidoEn: serializer.fromJson<DateTime?>(json['recibidoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'direccion': serializer.toJson<String>(direccion),
      'tipo': serializer.toJson<String>(tipo),
      'dispositivoOrigen': serializer.toJson<String>(dispositivoOrigen),
      'datos': serializer.toJson<String>(datos),
      'reporteSosId': serializer.toJson<String?>(reporteSosId),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'expiraEn': serializer.toJson<DateTime>(expiraEn),
      'recibidoEn': serializer.toJson<DateTime?>(recibidoEn),
    };
  }

  MensajeNearbyFila copyWith({
    String? id,
    String? direccion,
    String? tipo,
    String? dispositivoOrigen,
    String? datos,
    Value<String?> reporteSosId = const Value.absent(),
    DateTime? creadoEn,
    DateTime? expiraEn,
    Value<DateTime?> recibidoEn = const Value.absent(),
  }) => MensajeNearbyFila(
    id: id ?? this.id,
    direccion: direccion ?? this.direccion,
    tipo: tipo ?? this.tipo,
    dispositivoOrigen: dispositivoOrigen ?? this.dispositivoOrigen,
    datos: datos ?? this.datos,
    reporteSosId: reporteSosId.present ? reporteSosId.value : this.reporteSosId,
    creadoEn: creadoEn ?? this.creadoEn,
    expiraEn: expiraEn ?? this.expiraEn,
    recibidoEn: recibidoEn.present ? recibidoEn.value : this.recibidoEn,
  );
  MensajeNearbyFila copyWithCompanion(MensajesNearbyCompanion data) {
    return MensajeNearbyFila(
      id: data.id.present ? data.id.value : this.id,
      direccion: data.direccion.present ? data.direccion.value : this.direccion,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      dispositivoOrigen: data.dispositivoOrigen.present
          ? data.dispositivoOrigen.value
          : this.dispositivoOrigen,
      datos: data.datos.present ? data.datos.value : this.datos,
      reporteSosId: data.reporteSosId.present
          ? data.reporteSosId.value
          : this.reporteSosId,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      expiraEn: data.expiraEn.present ? data.expiraEn.value : this.expiraEn,
      recibidoEn: data.recibidoEn.present
          ? data.recibidoEn.value
          : this.recibidoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MensajeNearbyFila(')
          ..write('id: $id, ')
          ..write('direccion: $direccion, ')
          ..write('tipo: $tipo, ')
          ..write('dispositivoOrigen: $dispositivoOrigen, ')
          ..write('datos: $datos, ')
          ..write('reporteSosId: $reporteSosId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('expiraEn: $expiraEn, ')
          ..write('recibidoEn: $recibidoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    direccion,
    tipo,
    dispositivoOrigen,
    datos,
    reporteSosId,
    creadoEn,
    expiraEn,
    recibidoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MensajeNearbyFila &&
          other.id == this.id &&
          other.direccion == this.direccion &&
          other.tipo == this.tipo &&
          other.dispositivoOrigen == this.dispositivoOrigen &&
          other.datos == this.datos &&
          other.reporteSosId == this.reporteSosId &&
          other.creadoEn == this.creadoEn &&
          other.expiraEn == this.expiraEn &&
          other.recibidoEn == this.recibidoEn);
}

class MensajesNearbyCompanion extends UpdateCompanion<MensajeNearbyFila> {
  final Value<String> id;
  final Value<String> direccion;
  final Value<String> tipo;
  final Value<String> dispositivoOrigen;
  final Value<String> datos;
  final Value<String?> reporteSosId;
  final Value<DateTime> creadoEn;
  final Value<DateTime> expiraEn;
  final Value<DateTime?> recibidoEn;
  final Value<int> rowid;
  const MensajesNearbyCompanion({
    this.id = const Value.absent(),
    this.direccion = const Value.absent(),
    this.tipo = const Value.absent(),
    this.dispositivoOrigen = const Value.absent(),
    this.datos = const Value.absent(),
    this.reporteSosId = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.expiraEn = const Value.absent(),
    this.recibidoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MensajesNearbyCompanion.insert({
    required String id,
    required String direccion,
    required String tipo,
    required String dispositivoOrigen,
    required String datos,
    this.reporteSosId = const Value.absent(),
    required DateTime creadoEn,
    required DateTime expiraEn,
    this.recibidoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       direccion = Value(direccion),
       tipo = Value(tipo),
       dispositivoOrigen = Value(dispositivoOrigen),
       datos = Value(datos),
       creadoEn = Value(creadoEn),
       expiraEn = Value(expiraEn);
  static Insertable<MensajeNearbyFila> custom({
    Expression<String>? id,
    Expression<String>? direccion,
    Expression<String>? tipo,
    Expression<String>? dispositivoOrigen,
    Expression<String>? datos,
    Expression<String>? reporteSosId,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? expiraEn,
    Expression<DateTime>? recibidoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (direccion != null) 'direccion': direccion,
      if (tipo != null) 'tipo': tipo,
      if (dispositivoOrigen != null) 'dispositivo_origen': dispositivoOrigen,
      if (datos != null) 'datos': datos,
      if (reporteSosId != null) 'reporte_sos_id': reporteSosId,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (expiraEn != null) 'expira_en': expiraEn,
      if (recibidoEn != null) 'recibido_en': recibidoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MensajesNearbyCompanion copyWith({
    Value<String>? id,
    Value<String>? direccion,
    Value<String>? tipo,
    Value<String>? dispositivoOrigen,
    Value<String>? datos,
    Value<String?>? reporteSosId,
    Value<DateTime>? creadoEn,
    Value<DateTime>? expiraEn,
    Value<DateTime?>? recibidoEn,
    Value<int>? rowid,
  }) {
    return MensajesNearbyCompanion(
      id: id ?? this.id,
      direccion: direccion ?? this.direccion,
      tipo: tipo ?? this.tipo,
      dispositivoOrigen: dispositivoOrigen ?? this.dispositivoOrigen,
      datos: datos ?? this.datos,
      reporteSosId: reporteSosId ?? this.reporteSosId,
      creadoEn: creadoEn ?? this.creadoEn,
      expiraEn: expiraEn ?? this.expiraEn,
      recibidoEn: recibidoEn ?? this.recibidoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (direccion.present) {
      map['direccion'] = Variable<String>(direccion.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (dispositivoOrigen.present) {
      map['dispositivo_origen'] = Variable<String>(dispositivoOrigen.value);
    }
    if (datos.present) {
      map['datos'] = Variable<String>(datos.value);
    }
    if (reporteSosId.present) {
      map['reporte_sos_id'] = Variable<String>(reporteSosId.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (expiraEn.present) {
      map['expira_en'] = Variable<DateTime>(expiraEn.value);
    }
    if (recibidoEn.present) {
      map['recibido_en'] = Variable<DateTime>(recibidoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MensajesNearbyCompanion(')
          ..write('id: $id, ')
          ..write('direccion: $direccion, ')
          ..write('tipo: $tipo, ')
          ..write('dispositivoOrigen: $dispositivoOrigen, ')
          ..write('datos: $datos, ')
          ..write('reporteSosId: $reporteSosId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('expiraEn: $expiraEn, ')
          ..write('recibidoEn: $recibidoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntregasNearbyTable extends EntregasNearby
    with TableInfo<$EntregasNearbyTable, EntregaNearbyFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntregasNearbyTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _mensajeIdMeta = const VerificationMeta(
    'mensajeId',
  );
  @override
  late final GeneratedColumn<String> mensajeId = GeneratedColumn<String>(
    'mensaje_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dispositivoMeta = const VerificationMeta(
    'dispositivo',
  );
  @override
  late final GeneratedColumn<String> dispositivo = GeneratedColumn<String>(
    'dispositivo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intentosMeta = const VerificationMeta(
    'intentos',
  );
  @override
  late final GeneratedColumn<int> intentos = GeneratedColumn<int>(
    'intentos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    mensajeId,
    dispositivo,
    estado,
    intentos,
    actualizadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entregas_nearby';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntregaNearbyFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('mensaje_id')) {
      context.handle(
        _mensajeIdMeta,
        mensajeId.isAcceptableOrUnknown(data['mensaje_id']!, _mensajeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mensajeIdMeta);
    }
    if (data.containsKey('dispositivo')) {
      context.handle(
        _dispositivoMeta,
        dispositivo.isAcceptableOrUnknown(
          data['dispositivo']!,
          _dispositivoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    } else if (isInserting) {
      context.missing(_estadoMeta);
    }
    if (data.containsKey('intentos')) {
      context.handle(
        _intentosMeta,
        intentos.isAcceptableOrUnknown(data['intentos']!, _intentosMeta),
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
  Set<GeneratedColumn> get $primaryKey => {mensajeId, dispositivo};
  @override
  EntregaNearbyFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntregaNearbyFila(
      mensajeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mensaje_id'],
      )!,
      dispositivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      intentos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intentos'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
    );
  }

  @override
  $EntregasNearbyTable createAlias(String alias) {
    return $EntregasNearbyTable(attachedDatabase, alias);
  }
}

class EntregaNearbyFila extends DataClass
    implements Insertable<EntregaNearbyFila> {
  final String mensajeId;
  final String dispositivo;

  /// pendiente | enviado | confirmado | rechazado
  final String estado;
  final int intentos;
  final DateTime actualizadoEn;
  const EntregaNearbyFila({
    required this.mensajeId,
    required this.dispositivo,
    required this.estado,
    required this.intentos,
    required this.actualizadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['mensaje_id'] = Variable<String>(mensajeId);
    map['dispositivo'] = Variable<String>(dispositivo);
    map['estado'] = Variable<String>(estado);
    map['intentos'] = Variable<int>(intentos);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    return map;
  }

  EntregasNearbyCompanion toCompanion(bool nullToAbsent) {
    return EntregasNearbyCompanion(
      mensajeId: Value(mensajeId),
      dispositivo: Value(dispositivo),
      estado: Value(estado),
      intentos: Value(intentos),
      actualizadoEn: Value(actualizadoEn),
    );
  }

  factory EntregaNearbyFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntregaNearbyFila(
      mensajeId: serializer.fromJson<String>(json['mensajeId']),
      dispositivo: serializer.fromJson<String>(json['dispositivo']),
      estado: serializer.fromJson<String>(json['estado']),
      intentos: serializer.fromJson<int>(json['intentos']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'mensajeId': serializer.toJson<String>(mensajeId),
      'dispositivo': serializer.toJson<String>(dispositivo),
      'estado': serializer.toJson<String>(estado),
      'intentos': serializer.toJson<int>(intentos),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
    };
  }

  EntregaNearbyFila copyWith({
    String? mensajeId,
    String? dispositivo,
    String? estado,
    int? intentos,
    DateTime? actualizadoEn,
  }) => EntregaNearbyFila(
    mensajeId: mensajeId ?? this.mensajeId,
    dispositivo: dispositivo ?? this.dispositivo,
    estado: estado ?? this.estado,
    intentos: intentos ?? this.intentos,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
  );
  EntregaNearbyFila copyWithCompanion(EntregasNearbyCompanion data) {
    return EntregaNearbyFila(
      mensajeId: data.mensajeId.present ? data.mensajeId.value : this.mensajeId,
      dispositivo: data.dispositivo.present
          ? data.dispositivo.value
          : this.dispositivo,
      estado: data.estado.present ? data.estado.value : this.estado,
      intentos: data.intentos.present ? data.intentos.value : this.intentos,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntregaNearbyFila(')
          ..write('mensajeId: $mensajeId, ')
          ..write('dispositivo: $dispositivo, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('actualizadoEn: $actualizadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(mensajeId, dispositivo, estado, intentos, actualizadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntregaNearbyFila &&
          other.mensajeId == this.mensajeId &&
          other.dispositivo == this.dispositivo &&
          other.estado == this.estado &&
          other.intentos == this.intentos &&
          other.actualizadoEn == this.actualizadoEn);
}

class EntregasNearbyCompanion extends UpdateCompanion<EntregaNearbyFila> {
  final Value<String> mensajeId;
  final Value<String> dispositivo;
  final Value<String> estado;
  final Value<int> intentos;
  final Value<DateTime> actualizadoEn;
  final Value<int> rowid;
  const EntregasNearbyCompanion({
    this.mensajeId = const Value.absent(),
    this.dispositivo = const Value.absent(),
    this.estado = const Value.absent(),
    this.intentos = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntregasNearbyCompanion.insert({
    required String mensajeId,
    required String dispositivo,
    required String estado,
    this.intentos = const Value.absent(),
    required DateTime actualizadoEn,
    this.rowid = const Value.absent(),
  }) : mensajeId = Value(mensajeId),
       dispositivo = Value(dispositivo),
       estado = Value(estado),
       actualizadoEn = Value(actualizadoEn);
  static Insertable<EntregaNearbyFila> custom({
    Expression<String>? mensajeId,
    Expression<String>? dispositivo,
    Expression<String>? estado,
    Expression<int>? intentos,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (mensajeId != null) 'mensaje_id': mensajeId,
      if (dispositivo != null) 'dispositivo': dispositivo,
      if (estado != null) 'estado': estado,
      if (intentos != null) 'intentos': intentos,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntregasNearbyCompanion copyWith({
    Value<String>? mensajeId,
    Value<String>? dispositivo,
    Value<String>? estado,
    Value<int>? intentos,
    Value<DateTime>? actualizadoEn,
    Value<int>? rowid,
  }) {
    return EntregasNearbyCompanion(
      mensajeId: mensajeId ?? this.mensajeId,
      dispositivo: dispositivo ?? this.dispositivo,
      estado: estado ?? this.estado,
      intentos: intentos ?? this.intentos,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (mensajeId.present) {
      map['mensaje_id'] = Variable<String>(mensajeId.value);
    }
    if (dispositivo.present) {
      map['dispositivo'] = Variable<String>(dispositivo.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (intentos.present) {
      map['intentos'] = Variable<int>(intentos.value);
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
    return (StringBuffer('EntregasNearbyCompanion(')
          ..write('mensajeId: $mensajeId, ')
          ..write('dispositivo: $dispositivo, ')
          ..write('estado: $estado, ')
          ..write('intentos: $intentos, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IdentidadMensajeriaTable extends IdentidadMensajeria
    with TableInfo<$IdentidadMensajeriaTable, IdentidadMensajeriaFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IdentidadMensajeriaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _privadaAcuerdoMeta = const VerificationMeta(
    'privadaAcuerdo',
  );
  @override
  late final GeneratedColumn<Uint8List> privadaAcuerdo =
      GeneratedColumn<Uint8List>(
        'privada_acuerdo',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _privadaFirmaMeta = const VerificationMeta(
    'privadaFirma',
  );
  @override
  late final GeneratedColumn<Uint8List> privadaFirma =
      GeneratedColumn<Uint8List>(
        'privada_firma',
        aliasedName,
        false,
        type: DriftSqlType.blob,
        requiredDuringInsert: true,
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
    privadaAcuerdo,
    privadaFirma,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'identidad_mensajeria';
  @override
  VerificationContext validateIntegrity(
    Insertable<IdentidadMensajeriaFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('privada_acuerdo')) {
      context.handle(
        _privadaAcuerdoMeta,
        privadaAcuerdo.isAcceptableOrUnknown(
          data['privada_acuerdo']!,
          _privadaAcuerdoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_privadaAcuerdoMeta);
    }
    if (data.containsKey('privada_firma')) {
      context.handle(
        _privadaFirmaMeta,
        privadaFirma.isAcceptableOrUnknown(
          data['privada_firma']!,
          _privadaFirmaMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_privadaFirmaMeta);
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
  IdentidadMensajeriaFila map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IdentidadMensajeriaFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      privadaAcuerdo: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}privada_acuerdo'],
      )!,
      privadaFirma: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}privada_firma'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $IdentidadMensajeriaTable createAlias(String alias) {
    return $IdentidadMensajeriaTable(attachedDatabase, alias);
  }
}

class IdentidadMensajeriaFila extends DataClass
    implements Insertable<IdentidadMensajeriaFila> {
  final int id;
  final Uint8List privadaAcuerdo;
  final Uint8List privadaFirma;
  final DateTime creadoEn;
  const IdentidadMensajeriaFila({
    required this.id,
    required this.privadaAcuerdo,
    required this.privadaFirma,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['privada_acuerdo'] = Variable<Uint8List>(privadaAcuerdo);
    map['privada_firma'] = Variable<Uint8List>(privadaFirma);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  IdentidadMensajeriaCompanion toCompanion(bool nullToAbsent) {
    return IdentidadMensajeriaCompanion(
      id: Value(id),
      privadaAcuerdo: Value(privadaAcuerdo),
      privadaFirma: Value(privadaFirma),
      creadoEn: Value(creadoEn),
    );
  }

  factory IdentidadMensajeriaFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IdentidadMensajeriaFila(
      id: serializer.fromJson<int>(json['id']),
      privadaAcuerdo: serializer.fromJson<Uint8List>(json['privadaAcuerdo']),
      privadaFirma: serializer.fromJson<Uint8List>(json['privadaFirma']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'privadaAcuerdo': serializer.toJson<Uint8List>(privadaAcuerdo),
      'privadaFirma': serializer.toJson<Uint8List>(privadaFirma),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  IdentidadMensajeriaFila copyWith({
    int? id,
    Uint8List? privadaAcuerdo,
    Uint8List? privadaFirma,
    DateTime? creadoEn,
  }) => IdentidadMensajeriaFila(
    id: id ?? this.id,
    privadaAcuerdo: privadaAcuerdo ?? this.privadaAcuerdo,
    privadaFirma: privadaFirma ?? this.privadaFirma,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  IdentidadMensajeriaFila copyWithCompanion(IdentidadMensajeriaCompanion data) {
    return IdentidadMensajeriaFila(
      id: data.id.present ? data.id.value : this.id,
      privadaAcuerdo: data.privadaAcuerdo.present
          ? data.privadaAcuerdo.value
          : this.privadaAcuerdo,
      privadaFirma: data.privadaFirma.present
          ? data.privadaFirma.value
          : this.privadaFirma,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IdentidadMensajeriaFila(')
          ..write('id: $id, ')
          ..write('privadaAcuerdo: $privadaAcuerdo, ')
          ..write('privadaFirma: $privadaFirma, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    $driftBlobEquality.hash(privadaAcuerdo),
    $driftBlobEquality.hash(privadaFirma),
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IdentidadMensajeriaFila &&
          other.id == this.id &&
          $driftBlobEquality.equals(
            other.privadaAcuerdo,
            this.privadaAcuerdo,
          ) &&
          $driftBlobEquality.equals(other.privadaFirma, this.privadaFirma) &&
          other.creadoEn == this.creadoEn);
}

class IdentidadMensajeriaCompanion
    extends UpdateCompanion<IdentidadMensajeriaFila> {
  final Value<int> id;
  final Value<Uint8List> privadaAcuerdo;
  final Value<Uint8List> privadaFirma;
  final Value<DateTime> creadoEn;
  const IdentidadMensajeriaCompanion({
    this.id = const Value.absent(),
    this.privadaAcuerdo = const Value.absent(),
    this.privadaFirma = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  IdentidadMensajeriaCompanion.insert({
    this.id = const Value.absent(),
    required Uint8List privadaAcuerdo,
    required Uint8List privadaFirma,
    required DateTime creadoEn,
  }) : privadaAcuerdo = Value(privadaAcuerdo),
       privadaFirma = Value(privadaFirma),
       creadoEn = Value(creadoEn);
  static Insertable<IdentidadMensajeriaFila> custom({
    Expression<int>? id,
    Expression<Uint8List>? privadaAcuerdo,
    Expression<Uint8List>? privadaFirma,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (privadaAcuerdo != null) 'privada_acuerdo': privadaAcuerdo,
      if (privadaFirma != null) 'privada_firma': privadaFirma,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  IdentidadMensajeriaCompanion copyWith({
    Value<int>? id,
    Value<Uint8List>? privadaAcuerdo,
    Value<Uint8List>? privadaFirma,
    Value<DateTime>? creadoEn,
  }) {
    return IdentidadMensajeriaCompanion(
      id: id ?? this.id,
      privadaAcuerdo: privadaAcuerdo ?? this.privadaAcuerdo,
      privadaFirma: privadaFirma ?? this.privadaFirma,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (privadaAcuerdo.present) {
      map['privada_acuerdo'] = Variable<Uint8List>(privadaAcuerdo.value);
    }
    if (privadaFirma.present) {
      map['privada_firma'] = Variable<Uint8List>(privadaFirma.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IdentidadMensajeriaCompanion(')
          ..write('id: $id, ')
          ..write('privadaAcuerdo: $privadaAcuerdo, ')
          ..write('privadaFirma: $privadaFirma, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $ContactosConfianzaTable extends ContactosConfianza
    with TableInfo<$ContactosConfianzaTable, ContactoConfianzaFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactosConfianzaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _huellaMeta = const VerificationMeta('huella');
  @override
  late final GeneratedColumn<String> huella = GeneratedColumn<String>(
    'huella',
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _llaveMeta = const VerificationMeta('llave');
  @override
  late final GeneratedColumn<String> llave = GeneratedColumn<String>(
    'llave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _etiquetaMeta = const VerificationMeta(
    'etiqueta',
  );
  @override
  late final GeneratedColumn<String> etiqueta = GeneratedColumn<String>(
    'etiqueta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _verificadoConMeta = const VerificationMeta(
    'verificadoCon',
  );
  @override
  late final GeneratedColumn<String> verificadoCon = GeneratedColumn<String>(
    'verificado_con',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    huella,
    nombre,
    llave,
    etiqueta,
    verificadoCon,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contactos_confianza';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContactoConfianzaFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('huella')) {
      context.handle(
        _huellaMeta,
        huella.isAcceptableOrUnknown(data['huella']!, _huellaMeta),
      );
    } else if (isInserting) {
      context.missing(_huellaMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('llave')) {
      context.handle(
        _llaveMeta,
        llave.isAcceptableOrUnknown(data['llave']!, _llaveMeta),
      );
    } else if (isInserting) {
      context.missing(_llaveMeta);
    }
    if (data.containsKey('etiqueta')) {
      context.handle(
        _etiquetaMeta,
        etiqueta.isAcceptableOrUnknown(data['etiqueta']!, _etiquetaMeta),
      );
    } else if (isInserting) {
      context.missing(_etiquetaMeta);
    }
    if (data.containsKey('verificado_con')) {
      context.handle(
        _verificadoConMeta,
        verificadoCon.isAcceptableOrUnknown(
          data['verificado_con']!,
          _verificadoConMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_verificadoConMeta);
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
  Set<GeneratedColumn> get $primaryKey => {huella};
  @override
  ContactoConfianzaFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactoConfianzaFila(
      huella: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}huella'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      llave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}llave'],
      )!,
      etiqueta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}etiqueta'],
      )!,
      verificadoCon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}verificado_con'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $ContactosConfianzaTable createAlias(String alias) {
    return $ContactosConfianzaTable(attachedDatabase, alias);
  }
}

class ContactoConfianzaFila extends DataClass
    implements Insertable<ContactoConfianzaFila> {
  /// SHA-256 de la llave (64 hex).
  final String huella;
  final String nombre;

  /// Llave pública (base64url, 66 bytes).
  final String llave;

  /// A qué «para» van sus sobres (16 hex).
  final String etiqueta;

  /// qr | numeros
  final String verificadoCon;
  final DateTime creadoEn;
  const ContactoConfianzaFila({
    required this.huella,
    required this.nombre,
    required this.llave,
    required this.etiqueta,
    required this.verificadoCon,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['huella'] = Variable<String>(huella);
    map['nombre'] = Variable<String>(nombre);
    map['llave'] = Variable<String>(llave);
    map['etiqueta'] = Variable<String>(etiqueta);
    map['verificado_con'] = Variable<String>(verificadoCon);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  ContactosConfianzaCompanion toCompanion(bool nullToAbsent) {
    return ContactosConfianzaCompanion(
      huella: Value(huella),
      nombre: Value(nombre),
      llave: Value(llave),
      etiqueta: Value(etiqueta),
      verificadoCon: Value(verificadoCon),
      creadoEn: Value(creadoEn),
    );
  }

  factory ContactoConfianzaFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactoConfianzaFila(
      huella: serializer.fromJson<String>(json['huella']),
      nombre: serializer.fromJson<String>(json['nombre']),
      llave: serializer.fromJson<String>(json['llave']),
      etiqueta: serializer.fromJson<String>(json['etiqueta']),
      verificadoCon: serializer.fromJson<String>(json['verificadoCon']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'huella': serializer.toJson<String>(huella),
      'nombre': serializer.toJson<String>(nombre),
      'llave': serializer.toJson<String>(llave),
      'etiqueta': serializer.toJson<String>(etiqueta),
      'verificadoCon': serializer.toJson<String>(verificadoCon),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  ContactoConfianzaFila copyWith({
    String? huella,
    String? nombre,
    String? llave,
    String? etiqueta,
    String? verificadoCon,
    DateTime? creadoEn,
  }) => ContactoConfianzaFila(
    huella: huella ?? this.huella,
    nombre: nombre ?? this.nombre,
    llave: llave ?? this.llave,
    etiqueta: etiqueta ?? this.etiqueta,
    verificadoCon: verificadoCon ?? this.verificadoCon,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  ContactoConfianzaFila copyWithCompanion(ContactosConfianzaCompanion data) {
    return ContactoConfianzaFila(
      huella: data.huella.present ? data.huella.value : this.huella,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      llave: data.llave.present ? data.llave.value : this.llave,
      etiqueta: data.etiqueta.present ? data.etiqueta.value : this.etiqueta,
      verificadoCon: data.verificadoCon.present
          ? data.verificadoCon.value
          : this.verificadoCon,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactoConfianzaFila(')
          ..write('huella: $huella, ')
          ..write('nombre: $nombre, ')
          ..write('llave: $llave, ')
          ..write('etiqueta: $etiqueta, ')
          ..write('verificadoCon: $verificadoCon, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(huella, nombre, llave, etiqueta, verificadoCon, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactoConfianzaFila &&
          other.huella == this.huella &&
          other.nombre == this.nombre &&
          other.llave == this.llave &&
          other.etiqueta == this.etiqueta &&
          other.verificadoCon == this.verificadoCon &&
          other.creadoEn == this.creadoEn);
}

class ContactosConfianzaCompanion
    extends UpdateCompanion<ContactoConfianzaFila> {
  final Value<String> huella;
  final Value<String> nombre;
  final Value<String> llave;
  final Value<String> etiqueta;
  final Value<String> verificadoCon;
  final Value<DateTime> creadoEn;
  final Value<int> rowid;
  const ContactosConfianzaCompanion({
    this.huella = const Value.absent(),
    this.nombre = const Value.absent(),
    this.llave = const Value.absent(),
    this.etiqueta = const Value.absent(),
    this.verificadoCon = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactosConfianzaCompanion.insert({
    required String huella,
    required String nombre,
    required String llave,
    required String etiqueta,
    required String verificadoCon,
    required DateTime creadoEn,
    this.rowid = const Value.absent(),
  }) : huella = Value(huella),
       nombre = Value(nombre),
       llave = Value(llave),
       etiqueta = Value(etiqueta),
       verificadoCon = Value(verificadoCon),
       creadoEn = Value(creadoEn);
  static Insertable<ContactoConfianzaFila> custom({
    Expression<String>? huella,
    Expression<String>? nombre,
    Expression<String>? llave,
    Expression<String>? etiqueta,
    Expression<String>? verificadoCon,
    Expression<DateTime>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (huella != null) 'huella': huella,
      if (nombre != null) 'nombre': nombre,
      if (llave != null) 'llave': llave,
      if (etiqueta != null) 'etiqueta': etiqueta,
      if (verificadoCon != null) 'verificado_con': verificadoCon,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactosConfianzaCompanion copyWith({
    Value<String>? huella,
    Value<String>? nombre,
    Value<String>? llave,
    Value<String>? etiqueta,
    Value<String>? verificadoCon,
    Value<DateTime>? creadoEn,
    Value<int>? rowid,
  }) {
    return ContactosConfianzaCompanion(
      huella: huella ?? this.huella,
      nombre: nombre ?? this.nombre,
      llave: llave ?? this.llave,
      etiqueta: etiqueta ?? this.etiqueta,
      verificadoCon: verificadoCon ?? this.verificadoCon,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (huella.present) {
      map['huella'] = Variable<String>(huella.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (llave.present) {
      map['llave'] = Variable<String>(llave.value);
    }
    if (etiqueta.present) {
      map['etiqueta'] = Variable<String>(etiqueta.value);
    }
    if (verificadoCon.present) {
      map['verificado_con'] = Variable<String>(verificadoCon.value);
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
    return (StringBuffer('ContactosConfianzaCompanion(')
          ..write('huella: $huella, ')
          ..write('nombre: $nombre, ')
          ..write('llave: $llave, ')
          ..write('etiqueta: $etiqueta, ')
          ..write('verificadoCon: $verificadoCon, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MensajesChatTable extends MensajesChat
    with TableInfo<$MensajesChatTable, MensajeChatFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MensajesChatTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _canalMeta = const VerificationMeta('canal');
  @override
  late final GeneratedColumn<String> canal = GeneratedColumn<String>(
    'canal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactoMeta = const VerificationMeta(
    'contacto',
  );
  @override
  late final GeneratedColumn<String> contacto = GeneratedColumn<String>(
    'contacto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _direccionMeta = const VerificationMeta(
    'direccion',
  );
  @override
  late final GeneratedColumn<String> direccion = GeneratedColumn<String>(
    'direccion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autorMeta = const VerificationMeta('autor');
  @override
  late final GeneratedColumn<String> autor = GeneratedColumn<String>(
    'autor',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _textoMeta = const VerificationMeta('texto');
  @override
  late final GeneratedColumn<String> texto = GeneratedColumn<String>(
    'texto',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _expiraEnMeta = const VerificationMeta(
    'expiraEn',
  );
  @override
  late final GeneratedColumn<DateTime> expiraEn = GeneratedColumn<DateTime>(
    'expira_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('guardado'),
  );
  static const VerificationMeta _entregadoEnMeta = const VerificationMeta(
    'entregadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> entregadoEn = GeneratedColumn<DateTime>(
    'entregado_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _entregadoPorMeta = const VerificationMeta(
    'entregadoPor',
  );
  @override
  late final GeneratedColumn<String> entregadoPor = GeneratedColumn<String>(
    'entregado_por',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _leidoMeta = const VerificationMeta('leido');
  @override
  late final GeneratedColumn<bool> leido = GeneratedColumn<bool>(
    'leido',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("leido" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _recibidoEnMeta = const VerificationMeta(
    'recibidoEn',
  );
  @override
  late final GeneratedColumn<DateTime> recibidoEn = GeneratedColumn<DateTime>(
    'recibido_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firmadoMeta = const VerificationMeta(
    'firmado',
  );
  @override
  late final GeneratedColumn<String> firmado = GeneratedColumn<String>(
    'firmado',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saltosMeta = const VerificationMeta('saltos');
  @override
  late final GeneratedColumn<int> saltos = GeneratedColumn<int>(
    'saltos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    canal,
    contacto,
    direccion,
    autor,
    texto,
    creadoEn,
    expiraEn,
    estado,
    entregadoEn,
    entregadoPor,
    leido,
    recibidoEn,
    firmado,
    saltos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mensajes_chat';
  @override
  VerificationContext validateIntegrity(
    Insertable<MensajeChatFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('canal')) {
      context.handle(
        _canalMeta,
        canal.isAcceptableOrUnknown(data['canal']!, _canalMeta),
      );
    } else if (isInserting) {
      context.missing(_canalMeta);
    }
    if (data.containsKey('contacto')) {
      context.handle(
        _contactoMeta,
        contacto.isAcceptableOrUnknown(data['contacto']!, _contactoMeta),
      );
    }
    if (data.containsKey('direccion')) {
      context.handle(
        _direccionMeta,
        direccion.isAcceptableOrUnknown(data['direccion']!, _direccionMeta),
      );
    } else if (isInserting) {
      context.missing(_direccionMeta);
    }
    if (data.containsKey('autor')) {
      context.handle(
        _autorMeta,
        autor.isAcceptableOrUnknown(data['autor']!, _autorMeta),
      );
    }
    if (data.containsKey('texto')) {
      context.handle(
        _textoMeta,
        texto.isAcceptableOrUnknown(data['texto']!, _textoMeta),
      );
    } else if (isInserting) {
      context.missing(_textoMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('expira_en')) {
      context.handle(
        _expiraEnMeta,
        expiraEn.isAcceptableOrUnknown(data['expira_en']!, _expiraEnMeta),
      );
    } else if (isInserting) {
      context.missing(_expiraEnMeta);
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    if (data.containsKey('entregado_en')) {
      context.handle(
        _entregadoEnMeta,
        entregadoEn.isAcceptableOrUnknown(
          data['entregado_en']!,
          _entregadoEnMeta,
        ),
      );
    }
    if (data.containsKey('entregado_por')) {
      context.handle(
        _entregadoPorMeta,
        entregadoPor.isAcceptableOrUnknown(
          data['entregado_por']!,
          _entregadoPorMeta,
        ),
      );
    }
    if (data.containsKey('leido')) {
      context.handle(
        _leidoMeta,
        leido.isAcceptableOrUnknown(data['leido']!, _leidoMeta),
      );
    }
    if (data.containsKey('recibido_en')) {
      context.handle(
        _recibidoEnMeta,
        recibidoEn.isAcceptableOrUnknown(data['recibido_en']!, _recibidoEnMeta),
      );
    }
    if (data.containsKey('firmado')) {
      context.handle(
        _firmadoMeta,
        firmado.isAcceptableOrUnknown(data['firmado']!, _firmadoMeta),
      );
    }
    if (data.containsKey('saltos')) {
      context.handle(
        _saltosMeta,
        saltos.isAcceptableOrUnknown(data['saltos']!, _saltosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MensajeChatFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MensajeChatFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      canal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canal'],
      )!,
      contacto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contacto'],
      ),
      direccion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}direccion'],
      )!,
      autor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}autor'],
      ),
      texto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}texto'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      expiraEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expira_en'],
      )!,
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
      entregadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entregado_en'],
      ),
      entregadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}entregado_por'],
      ),
      leido: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}leido'],
      )!,
      recibidoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}recibido_en'],
      ),
      firmado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}firmado'],
      ),
      saltos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saltos'],
      )!,
    );
  }

  @override
  $MensajesChatTable createAlias(String alias) {
    return $MensajesChatTable(attachedDatabase, alias);
  }
}

class MensajeChatFila extends DataClass implements Insertable<MensajeChatFila> {
  final String id;

  /// privado | barrio
  final String canal;

  /// Huella del contacto (solo privado).
  final String? contacto;

  /// saliente | entrante
  final String direccion;

  /// Nombre que puso el autor (solo barrio entrante; sin verificar).
  final String? autor;
  final String texto;
  final DateTime creadoEn;
  final DateTime expiraEn;

  /// Solo saliente: guardado | en_camino | entregado | caducado.
  final String estado;
  final DateTime? entregadoEn;

  /// cercana | internet
  final String? entregadoPor;
  final bool leido;
  final DateTime? recibidoEn;

  /// Barrio: el mensaje firmado tal cual, para pasarlo a otros.
  final String? firmado;
  final int saltos;
  const MensajeChatFila({
    required this.id,
    required this.canal,
    this.contacto,
    required this.direccion,
    this.autor,
    required this.texto,
    required this.creadoEn,
    required this.expiraEn,
    required this.estado,
    this.entregadoEn,
    this.entregadoPor,
    required this.leido,
    this.recibidoEn,
    this.firmado,
    required this.saltos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['canal'] = Variable<String>(canal);
    if (!nullToAbsent || contacto != null) {
      map['contacto'] = Variable<String>(contacto);
    }
    map['direccion'] = Variable<String>(direccion);
    if (!nullToAbsent || autor != null) {
      map['autor'] = Variable<String>(autor);
    }
    map['texto'] = Variable<String>(texto);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['expira_en'] = Variable<DateTime>(expiraEn);
    map['estado'] = Variable<String>(estado);
    if (!nullToAbsent || entregadoEn != null) {
      map['entregado_en'] = Variable<DateTime>(entregadoEn);
    }
    if (!nullToAbsent || entregadoPor != null) {
      map['entregado_por'] = Variable<String>(entregadoPor);
    }
    map['leido'] = Variable<bool>(leido);
    if (!nullToAbsent || recibidoEn != null) {
      map['recibido_en'] = Variable<DateTime>(recibidoEn);
    }
    if (!nullToAbsent || firmado != null) {
      map['firmado'] = Variable<String>(firmado);
    }
    map['saltos'] = Variable<int>(saltos);
    return map;
  }

  MensajesChatCompanion toCompanion(bool nullToAbsent) {
    return MensajesChatCompanion(
      id: Value(id),
      canal: Value(canal),
      contacto: contacto == null && nullToAbsent
          ? const Value.absent()
          : Value(contacto),
      direccion: Value(direccion),
      autor: autor == null && nullToAbsent
          ? const Value.absent()
          : Value(autor),
      texto: Value(texto),
      creadoEn: Value(creadoEn),
      expiraEn: Value(expiraEn),
      estado: Value(estado),
      entregadoEn: entregadoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(entregadoEn),
      entregadoPor: entregadoPor == null && nullToAbsent
          ? const Value.absent()
          : Value(entregadoPor),
      leido: Value(leido),
      recibidoEn: recibidoEn == null && nullToAbsent
          ? const Value.absent()
          : Value(recibidoEn),
      firmado: firmado == null && nullToAbsent
          ? const Value.absent()
          : Value(firmado),
      saltos: Value(saltos),
    );
  }

  factory MensajeChatFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MensajeChatFila(
      id: serializer.fromJson<String>(json['id']),
      canal: serializer.fromJson<String>(json['canal']),
      contacto: serializer.fromJson<String?>(json['contacto']),
      direccion: serializer.fromJson<String>(json['direccion']),
      autor: serializer.fromJson<String?>(json['autor']),
      texto: serializer.fromJson<String>(json['texto']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      expiraEn: serializer.fromJson<DateTime>(json['expiraEn']),
      estado: serializer.fromJson<String>(json['estado']),
      entregadoEn: serializer.fromJson<DateTime?>(json['entregadoEn']),
      entregadoPor: serializer.fromJson<String?>(json['entregadoPor']),
      leido: serializer.fromJson<bool>(json['leido']),
      recibidoEn: serializer.fromJson<DateTime?>(json['recibidoEn']),
      firmado: serializer.fromJson<String?>(json['firmado']),
      saltos: serializer.fromJson<int>(json['saltos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'canal': serializer.toJson<String>(canal),
      'contacto': serializer.toJson<String?>(contacto),
      'direccion': serializer.toJson<String>(direccion),
      'autor': serializer.toJson<String?>(autor),
      'texto': serializer.toJson<String>(texto),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'expiraEn': serializer.toJson<DateTime>(expiraEn),
      'estado': serializer.toJson<String>(estado),
      'entregadoEn': serializer.toJson<DateTime?>(entregadoEn),
      'entregadoPor': serializer.toJson<String?>(entregadoPor),
      'leido': serializer.toJson<bool>(leido),
      'recibidoEn': serializer.toJson<DateTime?>(recibidoEn),
      'firmado': serializer.toJson<String?>(firmado),
      'saltos': serializer.toJson<int>(saltos),
    };
  }

  MensajeChatFila copyWith({
    String? id,
    String? canal,
    Value<String?> contacto = const Value.absent(),
    String? direccion,
    Value<String?> autor = const Value.absent(),
    String? texto,
    DateTime? creadoEn,
    DateTime? expiraEn,
    String? estado,
    Value<DateTime?> entregadoEn = const Value.absent(),
    Value<String?> entregadoPor = const Value.absent(),
    bool? leido,
    Value<DateTime?> recibidoEn = const Value.absent(),
    Value<String?> firmado = const Value.absent(),
    int? saltos,
  }) => MensajeChatFila(
    id: id ?? this.id,
    canal: canal ?? this.canal,
    contacto: contacto.present ? contacto.value : this.contacto,
    direccion: direccion ?? this.direccion,
    autor: autor.present ? autor.value : this.autor,
    texto: texto ?? this.texto,
    creadoEn: creadoEn ?? this.creadoEn,
    expiraEn: expiraEn ?? this.expiraEn,
    estado: estado ?? this.estado,
    entregadoEn: entregadoEn.present ? entregadoEn.value : this.entregadoEn,
    entregadoPor: entregadoPor.present ? entregadoPor.value : this.entregadoPor,
    leido: leido ?? this.leido,
    recibidoEn: recibidoEn.present ? recibidoEn.value : this.recibidoEn,
    firmado: firmado.present ? firmado.value : this.firmado,
    saltos: saltos ?? this.saltos,
  );
  MensajeChatFila copyWithCompanion(MensajesChatCompanion data) {
    return MensajeChatFila(
      id: data.id.present ? data.id.value : this.id,
      canal: data.canal.present ? data.canal.value : this.canal,
      contacto: data.contacto.present ? data.contacto.value : this.contacto,
      direccion: data.direccion.present ? data.direccion.value : this.direccion,
      autor: data.autor.present ? data.autor.value : this.autor,
      texto: data.texto.present ? data.texto.value : this.texto,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      expiraEn: data.expiraEn.present ? data.expiraEn.value : this.expiraEn,
      estado: data.estado.present ? data.estado.value : this.estado,
      entregadoEn: data.entregadoEn.present
          ? data.entregadoEn.value
          : this.entregadoEn,
      entregadoPor: data.entregadoPor.present
          ? data.entregadoPor.value
          : this.entregadoPor,
      leido: data.leido.present ? data.leido.value : this.leido,
      recibidoEn: data.recibidoEn.present
          ? data.recibidoEn.value
          : this.recibidoEn,
      firmado: data.firmado.present ? data.firmado.value : this.firmado,
      saltos: data.saltos.present ? data.saltos.value : this.saltos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MensajeChatFila(')
          ..write('id: $id, ')
          ..write('canal: $canal, ')
          ..write('contacto: $contacto, ')
          ..write('direccion: $direccion, ')
          ..write('autor: $autor, ')
          ..write('texto: $texto, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('expiraEn: $expiraEn, ')
          ..write('estado: $estado, ')
          ..write('entregadoEn: $entregadoEn, ')
          ..write('entregadoPor: $entregadoPor, ')
          ..write('leido: $leido, ')
          ..write('recibidoEn: $recibidoEn, ')
          ..write('firmado: $firmado, ')
          ..write('saltos: $saltos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    canal,
    contacto,
    direccion,
    autor,
    texto,
    creadoEn,
    expiraEn,
    estado,
    entregadoEn,
    entregadoPor,
    leido,
    recibidoEn,
    firmado,
    saltos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MensajeChatFila &&
          other.id == this.id &&
          other.canal == this.canal &&
          other.contacto == this.contacto &&
          other.direccion == this.direccion &&
          other.autor == this.autor &&
          other.texto == this.texto &&
          other.creadoEn == this.creadoEn &&
          other.expiraEn == this.expiraEn &&
          other.estado == this.estado &&
          other.entregadoEn == this.entregadoEn &&
          other.entregadoPor == this.entregadoPor &&
          other.leido == this.leido &&
          other.recibidoEn == this.recibidoEn &&
          other.firmado == this.firmado &&
          other.saltos == this.saltos);
}

class MensajesChatCompanion extends UpdateCompanion<MensajeChatFila> {
  final Value<String> id;
  final Value<String> canal;
  final Value<String?> contacto;
  final Value<String> direccion;
  final Value<String?> autor;
  final Value<String> texto;
  final Value<DateTime> creadoEn;
  final Value<DateTime> expiraEn;
  final Value<String> estado;
  final Value<DateTime?> entregadoEn;
  final Value<String?> entregadoPor;
  final Value<bool> leido;
  final Value<DateTime?> recibidoEn;
  final Value<String?> firmado;
  final Value<int> saltos;
  final Value<int> rowid;
  const MensajesChatCompanion({
    this.id = const Value.absent(),
    this.canal = const Value.absent(),
    this.contacto = const Value.absent(),
    this.direccion = const Value.absent(),
    this.autor = const Value.absent(),
    this.texto = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.expiraEn = const Value.absent(),
    this.estado = const Value.absent(),
    this.entregadoEn = const Value.absent(),
    this.entregadoPor = const Value.absent(),
    this.leido = const Value.absent(),
    this.recibidoEn = const Value.absent(),
    this.firmado = const Value.absent(),
    this.saltos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MensajesChatCompanion.insert({
    required String id,
    required String canal,
    this.contacto = const Value.absent(),
    required String direccion,
    this.autor = const Value.absent(),
    required String texto,
    required DateTime creadoEn,
    required DateTime expiraEn,
    this.estado = const Value.absent(),
    this.entregadoEn = const Value.absent(),
    this.entregadoPor = const Value.absent(),
    this.leido = const Value.absent(),
    this.recibidoEn = const Value.absent(),
    this.firmado = const Value.absent(),
    this.saltos = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       canal = Value(canal),
       direccion = Value(direccion),
       texto = Value(texto),
       creadoEn = Value(creadoEn),
       expiraEn = Value(expiraEn);
  static Insertable<MensajeChatFila> custom({
    Expression<String>? id,
    Expression<String>? canal,
    Expression<String>? contacto,
    Expression<String>? direccion,
    Expression<String>? autor,
    Expression<String>? texto,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? expiraEn,
    Expression<String>? estado,
    Expression<DateTime>? entregadoEn,
    Expression<String>? entregadoPor,
    Expression<bool>? leido,
    Expression<DateTime>? recibidoEn,
    Expression<String>? firmado,
    Expression<int>? saltos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (canal != null) 'canal': canal,
      if (contacto != null) 'contacto': contacto,
      if (direccion != null) 'direccion': direccion,
      if (autor != null) 'autor': autor,
      if (texto != null) 'texto': texto,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (expiraEn != null) 'expira_en': expiraEn,
      if (estado != null) 'estado': estado,
      if (entregadoEn != null) 'entregado_en': entregadoEn,
      if (entregadoPor != null) 'entregado_por': entregadoPor,
      if (leido != null) 'leido': leido,
      if (recibidoEn != null) 'recibido_en': recibidoEn,
      if (firmado != null) 'firmado': firmado,
      if (saltos != null) 'saltos': saltos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MensajesChatCompanion copyWith({
    Value<String>? id,
    Value<String>? canal,
    Value<String?>? contacto,
    Value<String>? direccion,
    Value<String?>? autor,
    Value<String>? texto,
    Value<DateTime>? creadoEn,
    Value<DateTime>? expiraEn,
    Value<String>? estado,
    Value<DateTime?>? entregadoEn,
    Value<String?>? entregadoPor,
    Value<bool>? leido,
    Value<DateTime?>? recibidoEn,
    Value<String?>? firmado,
    Value<int>? saltos,
    Value<int>? rowid,
  }) {
    return MensajesChatCompanion(
      id: id ?? this.id,
      canal: canal ?? this.canal,
      contacto: contacto ?? this.contacto,
      direccion: direccion ?? this.direccion,
      autor: autor ?? this.autor,
      texto: texto ?? this.texto,
      creadoEn: creadoEn ?? this.creadoEn,
      expiraEn: expiraEn ?? this.expiraEn,
      estado: estado ?? this.estado,
      entregadoEn: entregadoEn ?? this.entregadoEn,
      entregadoPor: entregadoPor ?? this.entregadoPor,
      leido: leido ?? this.leido,
      recibidoEn: recibidoEn ?? this.recibidoEn,
      firmado: firmado ?? this.firmado,
      saltos: saltos ?? this.saltos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (canal.present) {
      map['canal'] = Variable<String>(canal.value);
    }
    if (contacto.present) {
      map['contacto'] = Variable<String>(contacto.value);
    }
    if (direccion.present) {
      map['direccion'] = Variable<String>(direccion.value);
    }
    if (autor.present) {
      map['autor'] = Variable<String>(autor.value);
    }
    if (texto.present) {
      map['texto'] = Variable<String>(texto.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (expiraEn.present) {
      map['expira_en'] = Variable<DateTime>(expiraEn.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    if (entregadoEn.present) {
      map['entregado_en'] = Variable<DateTime>(entregadoEn.value);
    }
    if (entregadoPor.present) {
      map['entregado_por'] = Variable<String>(entregadoPor.value);
    }
    if (leido.present) {
      map['leido'] = Variable<bool>(leido.value);
    }
    if (recibidoEn.present) {
      map['recibido_en'] = Variable<DateTime>(recibidoEn.value);
    }
    if (firmado.present) {
      map['firmado'] = Variable<String>(firmado.value);
    }
    if (saltos.present) {
      map['saltos'] = Variable<int>(saltos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MensajesChatCompanion(')
          ..write('id: $id, ')
          ..write('canal: $canal, ')
          ..write('contacto: $contacto, ')
          ..write('direccion: $direccion, ')
          ..write('autor: $autor, ')
          ..write('texto: $texto, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('expiraEn: $expiraEn, ')
          ..write('estado: $estado, ')
          ..write('entregadoEn: $entregadoEn, ')
          ..write('entregadoPor: $entregadoPor, ')
          ..write('leido: $leido, ')
          ..write('recibidoEn: $recibidoEn, ')
          ..write('firmado: $firmado, ')
          ..write('saltos: $saltos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SobresTransitoTable extends SobresTransito
    with TableInfo<$SobresTransitoTable, SobreTransitoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SobresTransitoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _paraMeta = const VerificationMeta('para');
  @override
  late final GeneratedColumn<String> para = GeneratedColumn<String>(
    'para',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sobreMeta = const VerificationMeta('sobre');
  @override
  late final GeneratedColumn<String> sobre = GeneratedColumn<String>(
    'sobre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiraEnMeta = const VerificationMeta(
    'expiraEn',
  );
  @override
  late final GeneratedColumn<DateTime> expiraEn = GeneratedColumn<DateTime>(
    'expira_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _copiasMeta = const VerificationMeta('copias');
  @override
  late final GeneratedColumn<int> copias = GeneratedColumn<int>(
    'copias',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propioMeta = const VerificationMeta('propio');
  @override
  late final GeneratedColumn<bool> propio = GeneratedColumn<bool>(
    'propio',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("propio" IN (0, 1))',
    ),
  );
  static const VerificationMeta _recibidoDeMeta = const VerificationMeta(
    'recibidoDe',
  );
  @override
  late final GeneratedColumn<String> recibidoDe = GeneratedColumn<String>(
    'recibido_de',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _subidoMeta = const VerificationMeta('subido');
  @override
  late final GeneratedColumn<bool> subido = GeneratedColumn<bool>(
    'subido',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("subido" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _guardadoEnMeta = const VerificationMeta(
    'guardadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> guardadoEn = GeneratedColumn<DateTime>(
    'guardado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    para,
    sobre,
    expiraEn,
    copias,
    propio,
    recibidoDe,
    subido,
    guardadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sobres_transito';
  @override
  VerificationContext validateIntegrity(
    Insertable<SobreTransitoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('para')) {
      context.handle(
        _paraMeta,
        para.isAcceptableOrUnknown(data['para']!, _paraMeta),
      );
    } else if (isInserting) {
      context.missing(_paraMeta);
    }
    if (data.containsKey('sobre')) {
      context.handle(
        _sobreMeta,
        sobre.isAcceptableOrUnknown(data['sobre']!, _sobreMeta),
      );
    } else if (isInserting) {
      context.missing(_sobreMeta);
    }
    if (data.containsKey('expira_en')) {
      context.handle(
        _expiraEnMeta,
        expiraEn.isAcceptableOrUnknown(data['expira_en']!, _expiraEnMeta),
      );
    } else if (isInserting) {
      context.missing(_expiraEnMeta);
    }
    if (data.containsKey('copias')) {
      context.handle(
        _copiasMeta,
        copias.isAcceptableOrUnknown(data['copias']!, _copiasMeta),
      );
    } else if (isInserting) {
      context.missing(_copiasMeta);
    }
    if (data.containsKey('propio')) {
      context.handle(
        _propioMeta,
        propio.isAcceptableOrUnknown(data['propio']!, _propioMeta),
      );
    } else if (isInserting) {
      context.missing(_propioMeta);
    }
    if (data.containsKey('recibido_de')) {
      context.handle(
        _recibidoDeMeta,
        recibidoDe.isAcceptableOrUnknown(data['recibido_de']!, _recibidoDeMeta),
      );
    }
    if (data.containsKey('subido')) {
      context.handle(
        _subidoMeta,
        subido.isAcceptableOrUnknown(data['subido']!, _subidoMeta),
      );
    }
    if (data.containsKey('guardado_en')) {
      context.handle(
        _guardadoEnMeta,
        guardadoEn.isAcceptableOrUnknown(data['guardado_en']!, _guardadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_guardadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SobreTransitoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SobreTransitoFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      para: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}para'],
      )!,
      sobre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sobre'],
      )!,
      expiraEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expira_en'],
      )!,
      copias: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}copias'],
      )!,
      propio: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}propio'],
      )!,
      recibidoDe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recibido_de'],
      ),
      subido: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}subido'],
      )!,
      guardadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}guardado_en'],
      )!,
    );
  }

  @override
  $SobresTransitoTable createAlias(String alias) {
    return $SobresTransitoTable(attachedDatabase, alias);
  }
}

class SobreTransitoFila extends DataClass
    implements Insertable<SobreTransitoFila> {
  final String id;
  final String para;

  /// JSON de [SobreSellado].
  final String sobre;
  final DateTime expiraEn;

  /// Copias que este teléfono aún puede repartir («rocía y espera»).
  final int copias;

  /// Lo selló este teléfono (mensaje o recibo propio).
  final bool propio;

  /// Id aleatorio de Nearby del teléfono que lo entregó (ajenos).
  final String? recibidoDe;

  /// Ya se dejó en Supabase.
  final bool subido;
  final DateTime guardadoEn;
  const SobreTransitoFila({
    required this.id,
    required this.para,
    required this.sobre,
    required this.expiraEn,
    required this.copias,
    required this.propio,
    this.recibidoDe,
    required this.subido,
    required this.guardadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['para'] = Variable<String>(para);
    map['sobre'] = Variable<String>(sobre);
    map['expira_en'] = Variable<DateTime>(expiraEn);
    map['copias'] = Variable<int>(copias);
    map['propio'] = Variable<bool>(propio);
    if (!nullToAbsent || recibidoDe != null) {
      map['recibido_de'] = Variable<String>(recibidoDe);
    }
    map['subido'] = Variable<bool>(subido);
    map['guardado_en'] = Variable<DateTime>(guardadoEn);
    return map;
  }

  SobresTransitoCompanion toCompanion(bool nullToAbsent) {
    return SobresTransitoCompanion(
      id: Value(id),
      para: Value(para),
      sobre: Value(sobre),
      expiraEn: Value(expiraEn),
      copias: Value(copias),
      propio: Value(propio),
      recibidoDe: recibidoDe == null && nullToAbsent
          ? const Value.absent()
          : Value(recibidoDe),
      subido: Value(subido),
      guardadoEn: Value(guardadoEn),
    );
  }

  factory SobreTransitoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SobreTransitoFila(
      id: serializer.fromJson<String>(json['id']),
      para: serializer.fromJson<String>(json['para']),
      sobre: serializer.fromJson<String>(json['sobre']),
      expiraEn: serializer.fromJson<DateTime>(json['expiraEn']),
      copias: serializer.fromJson<int>(json['copias']),
      propio: serializer.fromJson<bool>(json['propio']),
      recibidoDe: serializer.fromJson<String?>(json['recibidoDe']),
      subido: serializer.fromJson<bool>(json['subido']),
      guardadoEn: serializer.fromJson<DateTime>(json['guardadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'para': serializer.toJson<String>(para),
      'sobre': serializer.toJson<String>(sobre),
      'expiraEn': serializer.toJson<DateTime>(expiraEn),
      'copias': serializer.toJson<int>(copias),
      'propio': serializer.toJson<bool>(propio),
      'recibidoDe': serializer.toJson<String?>(recibidoDe),
      'subido': serializer.toJson<bool>(subido),
      'guardadoEn': serializer.toJson<DateTime>(guardadoEn),
    };
  }

  SobreTransitoFila copyWith({
    String? id,
    String? para,
    String? sobre,
    DateTime? expiraEn,
    int? copias,
    bool? propio,
    Value<String?> recibidoDe = const Value.absent(),
    bool? subido,
    DateTime? guardadoEn,
  }) => SobreTransitoFila(
    id: id ?? this.id,
    para: para ?? this.para,
    sobre: sobre ?? this.sobre,
    expiraEn: expiraEn ?? this.expiraEn,
    copias: copias ?? this.copias,
    propio: propio ?? this.propio,
    recibidoDe: recibidoDe.present ? recibidoDe.value : this.recibidoDe,
    subido: subido ?? this.subido,
    guardadoEn: guardadoEn ?? this.guardadoEn,
  );
  SobreTransitoFila copyWithCompanion(SobresTransitoCompanion data) {
    return SobreTransitoFila(
      id: data.id.present ? data.id.value : this.id,
      para: data.para.present ? data.para.value : this.para,
      sobre: data.sobre.present ? data.sobre.value : this.sobre,
      expiraEn: data.expiraEn.present ? data.expiraEn.value : this.expiraEn,
      copias: data.copias.present ? data.copias.value : this.copias,
      propio: data.propio.present ? data.propio.value : this.propio,
      recibidoDe: data.recibidoDe.present
          ? data.recibidoDe.value
          : this.recibidoDe,
      subido: data.subido.present ? data.subido.value : this.subido,
      guardadoEn: data.guardadoEn.present
          ? data.guardadoEn.value
          : this.guardadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SobreTransitoFila(')
          ..write('id: $id, ')
          ..write('para: $para, ')
          ..write('sobre: $sobre, ')
          ..write('expiraEn: $expiraEn, ')
          ..write('copias: $copias, ')
          ..write('propio: $propio, ')
          ..write('recibidoDe: $recibidoDe, ')
          ..write('subido: $subido, ')
          ..write('guardadoEn: $guardadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    para,
    sobre,
    expiraEn,
    copias,
    propio,
    recibidoDe,
    subido,
    guardadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SobreTransitoFila &&
          other.id == this.id &&
          other.para == this.para &&
          other.sobre == this.sobre &&
          other.expiraEn == this.expiraEn &&
          other.copias == this.copias &&
          other.propio == this.propio &&
          other.recibidoDe == this.recibidoDe &&
          other.subido == this.subido &&
          other.guardadoEn == this.guardadoEn);
}

class SobresTransitoCompanion extends UpdateCompanion<SobreTransitoFila> {
  final Value<String> id;
  final Value<String> para;
  final Value<String> sobre;
  final Value<DateTime> expiraEn;
  final Value<int> copias;
  final Value<bool> propio;
  final Value<String?> recibidoDe;
  final Value<bool> subido;
  final Value<DateTime> guardadoEn;
  final Value<int> rowid;
  const SobresTransitoCompanion({
    this.id = const Value.absent(),
    this.para = const Value.absent(),
    this.sobre = const Value.absent(),
    this.expiraEn = const Value.absent(),
    this.copias = const Value.absent(),
    this.propio = const Value.absent(),
    this.recibidoDe = const Value.absent(),
    this.subido = const Value.absent(),
    this.guardadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SobresTransitoCompanion.insert({
    required String id,
    required String para,
    required String sobre,
    required DateTime expiraEn,
    required int copias,
    required bool propio,
    this.recibidoDe = const Value.absent(),
    this.subido = const Value.absent(),
    required DateTime guardadoEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       para = Value(para),
       sobre = Value(sobre),
       expiraEn = Value(expiraEn),
       copias = Value(copias),
       propio = Value(propio),
       guardadoEn = Value(guardadoEn);
  static Insertable<SobreTransitoFila> custom({
    Expression<String>? id,
    Expression<String>? para,
    Expression<String>? sobre,
    Expression<DateTime>? expiraEn,
    Expression<int>? copias,
    Expression<bool>? propio,
    Expression<String>? recibidoDe,
    Expression<bool>? subido,
    Expression<DateTime>? guardadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (para != null) 'para': para,
      if (sobre != null) 'sobre': sobre,
      if (expiraEn != null) 'expira_en': expiraEn,
      if (copias != null) 'copias': copias,
      if (propio != null) 'propio': propio,
      if (recibidoDe != null) 'recibido_de': recibidoDe,
      if (subido != null) 'subido': subido,
      if (guardadoEn != null) 'guardado_en': guardadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SobresTransitoCompanion copyWith({
    Value<String>? id,
    Value<String>? para,
    Value<String>? sobre,
    Value<DateTime>? expiraEn,
    Value<int>? copias,
    Value<bool>? propio,
    Value<String?>? recibidoDe,
    Value<bool>? subido,
    Value<DateTime>? guardadoEn,
    Value<int>? rowid,
  }) {
    return SobresTransitoCompanion(
      id: id ?? this.id,
      para: para ?? this.para,
      sobre: sobre ?? this.sobre,
      expiraEn: expiraEn ?? this.expiraEn,
      copias: copias ?? this.copias,
      propio: propio ?? this.propio,
      recibidoDe: recibidoDe ?? this.recibidoDe,
      subido: subido ?? this.subido,
      guardadoEn: guardadoEn ?? this.guardadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (para.present) {
      map['para'] = Variable<String>(para.value);
    }
    if (sobre.present) {
      map['sobre'] = Variable<String>(sobre.value);
    }
    if (expiraEn.present) {
      map['expira_en'] = Variable<DateTime>(expiraEn.value);
    }
    if (copias.present) {
      map['copias'] = Variable<int>(copias.value);
    }
    if (propio.present) {
      map['propio'] = Variable<bool>(propio.value);
    }
    if (recibidoDe.present) {
      map['recibido_de'] = Variable<String>(recibidoDe.value);
    }
    if (subido.present) {
      map['subido'] = Variable<bool>(subido.value);
    }
    if (guardadoEn.present) {
      map['guardado_en'] = Variable<DateTime>(guardadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SobresTransitoCompanion(')
          ..write('id: $id, ')
          ..write('para: $para, ')
          ..write('sobre: $sobre, ')
          ..write('expiraEn: $expiraEn, ')
          ..write('copias: $copias, ')
          ..write('propio: $propio, ')
          ..write('recibidoDe: $recibidoDe, ')
          ..write('subido: $subido, ')
          ..write('guardadoEn: $guardadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MensajesVistosTable extends MensajesVistos
    with TableInfo<$MensajesVistosTable, MensajeVistoFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MensajesVistosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiraEnMeta = const VerificationMeta(
    'expiraEn',
  );
  @override
  late final GeneratedColumn<DateTime> expiraEn = GeneratedColumn<DateTime>(
    'expira_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, expiraEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'mensajes_vistos';
  @override
  VerificationContext validateIntegrity(
    Insertable<MensajeVistoFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('expira_en')) {
      context.handle(
        _expiraEnMeta,
        expiraEn.isAcceptableOrUnknown(data['expira_en']!, _expiraEnMeta),
      );
    } else if (isInserting) {
      context.missing(_expiraEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MensajeVistoFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MensajeVistoFila(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      expiraEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expira_en'],
      )!,
    );
  }

  @override
  $MensajesVistosTable createAlias(String alias) {
    return $MensajesVistosTable(attachedDatabase, alias);
  }
}

class MensajeVistoFila extends DataClass
    implements Insertable<MensajeVistoFila> {
  final String id;
  final DateTime expiraEn;
  const MensajeVistoFila({required this.id, required this.expiraEn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['expira_en'] = Variable<DateTime>(expiraEn);
    return map;
  }

  MensajesVistosCompanion toCompanion(bool nullToAbsent) {
    return MensajesVistosCompanion(id: Value(id), expiraEn: Value(expiraEn));
  }

  factory MensajeVistoFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MensajeVistoFila(
      id: serializer.fromJson<String>(json['id']),
      expiraEn: serializer.fromJson<DateTime>(json['expiraEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'expiraEn': serializer.toJson<DateTime>(expiraEn),
    };
  }

  MensajeVistoFila copyWith({String? id, DateTime? expiraEn}) =>
      MensajeVistoFila(id: id ?? this.id, expiraEn: expiraEn ?? this.expiraEn);
  MensajeVistoFila copyWithCompanion(MensajesVistosCompanion data) {
    return MensajeVistoFila(
      id: data.id.present ? data.id.value : this.id,
      expiraEn: data.expiraEn.present ? data.expiraEn.value : this.expiraEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MensajeVistoFila(')
          ..write('id: $id, ')
          ..write('expiraEn: $expiraEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, expiraEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MensajeVistoFila &&
          other.id == this.id &&
          other.expiraEn == this.expiraEn);
}

class MensajesVistosCompanion extends UpdateCompanion<MensajeVistoFila> {
  final Value<String> id;
  final Value<DateTime> expiraEn;
  final Value<int> rowid;
  const MensajesVistosCompanion({
    this.id = const Value.absent(),
    this.expiraEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MensajesVistosCompanion.insert({
    required String id,
    required DateTime expiraEn,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       expiraEn = Value(expiraEn);
  static Insertable<MensajeVistoFila> custom({
    Expression<String>? id,
    Expression<DateTime>? expiraEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (expiraEn != null) 'expira_en': expiraEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MensajesVistosCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? expiraEn,
    Value<int>? rowid,
  }) {
    return MensajesVistosCompanion(
      id: id ?? this.id,
      expiraEn: expiraEn ?? this.expiraEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (expiraEn.present) {
      map['expira_en'] = Variable<DateTime>(expiraEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MensajesVistosCompanion(')
          ..write('id: $id, ')
          ..write('expiraEn: $expiraEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EntregasMensajesTable extends EntregasMensajes
    with TableInfo<$EntregasMensajesTable, EntregaMensajeFila> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EntregasMensajesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dispositivoMeta = const VerificationMeta(
    'dispositivo',
  );
  @override
  late final GeneratedColumn<String> dispositivo = GeneratedColumn<String>(
    'dispositivo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rolMeta = const VerificationMeta('rol');
  @override
  late final GeneratedColumn<String> rol = GeneratedColumn<String>(
    'rol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enMeta = const VerificationMeta('en');
  @override
  late final GeneratedColumn<DateTime> en = GeneratedColumn<DateTime>(
    'en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [itemId, dispositivo, rol, en];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'entregas_mensajes';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntregaMensajeFila> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('dispositivo')) {
      context.handle(
        _dispositivoMeta,
        dispositivo.isAcceptableOrUnknown(
          data['dispositivo']!,
          _dispositivoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoMeta);
    }
    if (data.containsKey('rol')) {
      context.handle(
        _rolMeta,
        rol.isAcceptableOrUnknown(data['rol']!, _rolMeta),
      );
    } else if (isInserting) {
      context.missing(_rolMeta);
    }
    if (data.containsKey('en')) {
      context.handle(_enMeta, en.isAcceptableOrUnknown(data['en']!, _enMeta));
    } else if (isInserting) {
      context.missing(_enMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {itemId, dispositivo};
  @override
  EntregaMensajeFila map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntregaMensajeFila(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      dispositivo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo'],
      )!,
      rol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rol'],
      )!,
      en: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}en'],
      )!,
    );
  }

  @override
  $EntregasMensajesTable createAlias(String alias) {
    return $EntregasMensajesTable(attachedDatabase, alias);
  }
}

class EntregaMensajeFila extends DataClass
    implements Insertable<EntregaMensajeFila> {
  final String itemId;
  final String dispositivo;

  /// portador | destinatario | vecino
  final String rol;
  final DateTime en;
  const EntregaMensajeFila({
    required this.itemId,
    required this.dispositivo,
    required this.rol,
    required this.en,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['dispositivo'] = Variable<String>(dispositivo);
    map['rol'] = Variable<String>(rol);
    map['en'] = Variable<DateTime>(en);
    return map;
  }

  EntregasMensajesCompanion toCompanion(bool nullToAbsent) {
    return EntregasMensajesCompanion(
      itemId: Value(itemId),
      dispositivo: Value(dispositivo),
      rol: Value(rol),
      en: Value(en),
    );
  }

  factory EntregaMensajeFila.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntregaMensajeFila(
      itemId: serializer.fromJson<String>(json['itemId']),
      dispositivo: serializer.fromJson<String>(json['dispositivo']),
      rol: serializer.fromJson<String>(json['rol']),
      en: serializer.fromJson<DateTime>(json['en']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'dispositivo': serializer.toJson<String>(dispositivo),
      'rol': serializer.toJson<String>(rol),
      'en': serializer.toJson<DateTime>(en),
    };
  }

  EntregaMensajeFila copyWith({
    String? itemId,
    String? dispositivo,
    String? rol,
    DateTime? en,
  }) => EntregaMensajeFila(
    itemId: itemId ?? this.itemId,
    dispositivo: dispositivo ?? this.dispositivo,
    rol: rol ?? this.rol,
    en: en ?? this.en,
  );
  EntregaMensajeFila copyWithCompanion(EntregasMensajesCompanion data) {
    return EntregaMensajeFila(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      dispositivo: data.dispositivo.present
          ? data.dispositivo.value
          : this.dispositivo,
      rol: data.rol.present ? data.rol.value : this.rol,
      en: data.en.present ? data.en.value : this.en,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntregaMensajeFila(')
          ..write('itemId: $itemId, ')
          ..write('dispositivo: $dispositivo, ')
          ..write('rol: $rol, ')
          ..write('en: $en')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(itemId, dispositivo, rol, en);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntregaMensajeFila &&
          other.itemId == this.itemId &&
          other.dispositivo == this.dispositivo &&
          other.rol == this.rol &&
          other.en == this.en);
}

class EntregasMensajesCompanion extends UpdateCompanion<EntregaMensajeFila> {
  final Value<String> itemId;
  final Value<String> dispositivo;
  final Value<String> rol;
  final Value<DateTime> en;
  final Value<int> rowid;
  const EntregasMensajesCompanion({
    this.itemId = const Value.absent(),
    this.dispositivo = const Value.absent(),
    this.rol = const Value.absent(),
    this.en = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EntregasMensajesCompanion.insert({
    required String itemId,
    required String dispositivo,
    required String rol,
    required DateTime en,
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       dispositivo = Value(dispositivo),
       rol = Value(rol),
       en = Value(en);
  static Insertable<EntregaMensajeFila> custom({
    Expression<String>? itemId,
    Expression<String>? dispositivo,
    Expression<String>? rol,
    Expression<DateTime>? en,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (dispositivo != null) 'dispositivo': dispositivo,
      if (rol != null) 'rol': rol,
      if (en != null) 'en': en,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EntregasMensajesCompanion copyWith({
    Value<String>? itemId,
    Value<String>? dispositivo,
    Value<String>? rol,
    Value<DateTime>? en,
    Value<int>? rowid,
  }) {
    return EntregasMensajesCompanion(
      itemId: itemId ?? this.itemId,
      dispositivo: dispositivo ?? this.dispositivo,
      rol: rol ?? this.rol,
      en: en ?? this.en,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (dispositivo.present) {
      map['dispositivo'] = Variable<String>(dispositivo.value);
    }
    if (rol.present) {
      map['rol'] = Variable<String>(rol.value);
    }
    if (en.present) {
      map['en'] = Variable<DateTime>(en.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EntregasMensajesCompanion(')
          ..write('itemId: $itemId, ')
          ..write('dispositivo: $dispositivo, ')
          ..write('rol: $rol, ')
          ..write('en: $en, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AyniDatabase extends GeneratedDatabase {
  _$AyniDatabase(QueryExecutor e) : super(e);
  $AyniDatabaseManager get managers => $AyniDatabaseManager(this);
  late final $PublicacionesTable publicaciones = $PublicacionesTable(this);
  late final $RecursosEmergenciaTable recursosEmergencia =
      $RecursosEmergenciaTable(this);
  late final $ReportesSosTable reportesSos = $ReportesSosTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $AccionesPendientesTable accionesPendientes =
      $AccionesPendientesTable(this);
  late final $SyncEstadoTable syncEstado = $SyncEstadoTable(this);
  late final $MensajesNearbyTable mensajesNearby = $MensajesNearbyTable(this);
  late final $EntregasNearbyTable entregasNearby = $EntregasNearbyTable(this);
  late final $IdentidadMensajeriaTable identidadMensajeria =
      $IdentidadMensajeriaTable(this);
  late final $ContactosConfianzaTable contactosConfianza =
      $ContactosConfianzaTable(this);
  late final $MensajesChatTable mensajesChat = $MensajesChatTable(this);
  late final $SobresTransitoTable sobresTransito = $SobresTransitoTable(this);
  late final $MensajesVistosTable mensajesVistos = $MensajesVistosTable(this);
  late final $EntregasMensajesTable entregasMensajes = $EntregasMensajesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    publicaciones,
    recursosEmergencia,
    reportesSos,
    outbox,
    accionesPendientes,
    syncEstado,
    mensajesNearby,
    entregasNearby,
    identidadMensajeria,
    contactosConfianza,
    mensajesChat,
    sobresTransito,
    mensajesVistos,
    entregasMensajes,
  ];
}

typedef $$PublicacionesTableCreateCompanionBuilder =
    PublicacionesCompanion Function({
      required String id,
      required String clientId,
      required String autorId,
      Value<String> autorNombre,
      Value<bool> autorVerificado,
      required String tipo,
      Value<String> categoria,
      required String titulo,
      Value<String?> descripcion,
      Value<String?> precioRef,
      Value<String?> contacto,
      required double lat,
      required double lng,
      Value<int> radioM,
      Value<String> estado,
      Value<int?> urgencia,
      Value<String?> emergenciaId,
      required DateTime creadoEn,
      Value<int> avales,
      Value<bool> avaladoPorMi,
      Value<bool> esMia,
      Value<bool> pendiente,
      Value<DateTime?> sincronizadoEn,
      Value<int> rowid,
    });
typedef $$PublicacionesTableUpdateCompanionBuilder =
    PublicacionesCompanion Function({
      Value<String> id,
      Value<String> clientId,
      Value<String> autorId,
      Value<String> autorNombre,
      Value<bool> autorVerificado,
      Value<String> tipo,
      Value<String> categoria,
      Value<String> titulo,
      Value<String?> descripcion,
      Value<String?> precioRef,
      Value<String?> contacto,
      Value<double> lat,
      Value<double> lng,
      Value<int> radioM,
      Value<String> estado,
      Value<int?> urgencia,
      Value<String?> emergenciaId,
      Value<DateTime> creadoEn,
      Value<int> avales,
      Value<bool> avaladoPorMi,
      Value<bool> esMia,
      Value<bool> pendiente,
      Value<DateTime?> sincronizadoEn,
      Value<int> rowid,
    });

class $$PublicacionesTableFilterComposer
    extends Composer<_$AyniDatabase, $PublicacionesTable> {
  $$PublicacionesTableFilterComposer({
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

  ColumnFilters<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autorNombre => $composableBuilder(
    column: $table.autorNombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autorVerificado => $composableBuilder(
    column: $table.autorVerificado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get precioRef => $composableBuilder(
    column: $table.precioRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contacto => $composableBuilder(
    column: $table.contacto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get radioM => $composableBuilder(
    column: $table.radioM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgencia => $composableBuilder(
    column: $table.urgencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergenciaId => $composableBuilder(
    column: $table.emergenciaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get avales => $composableBuilder(
    column: $table.avales,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get avaladoPorMi => $composableBuilder(
    column: $table.avaladoPorMi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esMia => $composableBuilder(
    column: $table.esMia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get pendiente => $composableBuilder(
    column: $table.pendiente,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sincronizadoEn => $composableBuilder(
    column: $table.sincronizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PublicacionesTableOrderingComposer
    extends Composer<_$AyniDatabase, $PublicacionesTable> {
  $$PublicacionesTableOrderingComposer({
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

  ColumnOrderings<String> get clientId => $composableBuilder(
    column: $table.clientId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autorNombre => $composableBuilder(
    column: $table.autorNombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autorVerificado => $composableBuilder(
    column: $table.autorVerificado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get precioRef => $composableBuilder(
    column: $table.precioRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contacto => $composableBuilder(
    column: $table.contacto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get radioM => $composableBuilder(
    column: $table.radioM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgencia => $composableBuilder(
    column: $table.urgencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergenciaId => $composableBuilder(
    column: $table.emergenciaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get avales => $composableBuilder(
    column: $table.avales,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get avaladoPorMi => $composableBuilder(
    column: $table.avaladoPorMi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esMia => $composableBuilder(
    column: $table.esMia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get pendiente => $composableBuilder(
    column: $table.pendiente,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sincronizadoEn => $composableBuilder(
    column: $table.sincronizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PublicacionesTableAnnotationComposer
    extends Composer<_$AyniDatabase, $PublicacionesTable> {
  $$PublicacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientId =>
      $composableBuilder(column: $table.clientId, builder: (column) => column);

  GeneratedColumn<String> get autorId =>
      $composableBuilder(column: $table.autorId, builder: (column) => column);

  GeneratedColumn<String> get autorNombre => $composableBuilder(
    column: $table.autorNombre,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autorVerificado => $composableBuilder(
    column: $table.autorVerificado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get precioRef =>
      $composableBuilder(column: $table.precioRef, builder: (column) => column);

  GeneratedColumn<String> get contacto =>
      $composableBuilder(column: $table.contacto, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get radioM =>
      $composableBuilder(column: $table.radioM, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<int> get urgencia =>
      $composableBuilder(column: $table.urgencia, builder: (column) => column);

  GeneratedColumn<String> get emergenciaId => $composableBuilder(
    column: $table.emergenciaId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get avales =>
      $composableBuilder(column: $table.avales, builder: (column) => column);

  GeneratedColumn<bool> get avaladoPorMi => $composableBuilder(
    column: $table.avaladoPorMi,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get esMia =>
      $composableBuilder(column: $table.esMia, builder: (column) => column);

  GeneratedColumn<bool> get pendiente =>
      $composableBuilder(column: $table.pendiente, builder: (column) => column);

  GeneratedColumn<DateTime> get sincronizadoEn => $composableBuilder(
    column: $table.sincronizadoEn,
    builder: (column) => column,
  );
}

class $$PublicacionesTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $PublicacionesTable,
          PublicacionLocal,
          $$PublicacionesTableFilterComposer,
          $$PublicacionesTableOrderingComposer,
          $$PublicacionesTableAnnotationComposer,
          $$PublicacionesTableCreateCompanionBuilder,
          $$PublicacionesTableUpdateCompanionBuilder,
          (
            PublicacionLocal,
            BaseReferences<
              _$AyniDatabase,
              $PublicacionesTable,
              PublicacionLocal
            >,
          ),
          PublicacionLocal,
          PrefetchHooks Function()
        > {
  $$PublicacionesTableTableManager(_$AyniDatabase db, $PublicacionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PublicacionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PublicacionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PublicacionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> clientId = const Value.absent(),
                Value<String> autorId = const Value.absent(),
                Value<String> autorNombre = const Value.absent(),
                Value<bool> autorVerificado = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> categoria = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String?> descripcion = const Value.absent(),
                Value<String?> precioRef = const Value.absent(),
                Value<String?> contacto = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<int> radioM = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<int?> urgencia = const Value.absent(),
                Value<String?> emergenciaId = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int> avales = const Value.absent(),
                Value<bool> avaladoPorMi = const Value.absent(),
                Value<bool> esMia = const Value.absent(),
                Value<bool> pendiente = const Value.absent(),
                Value<DateTime?> sincronizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PublicacionesCompanion(
                id: id,
                clientId: clientId,
                autorId: autorId,
                autorNombre: autorNombre,
                autorVerificado: autorVerificado,
                tipo: tipo,
                categoria: categoria,
                titulo: titulo,
                descripcion: descripcion,
                precioRef: precioRef,
                contacto: contacto,
                lat: lat,
                lng: lng,
                radioM: radioM,
                estado: estado,
                urgencia: urgencia,
                emergenciaId: emergenciaId,
                creadoEn: creadoEn,
                avales: avales,
                avaladoPorMi: avaladoPorMi,
                esMia: esMia,
                pendiente: pendiente,
                sincronizadoEn: sincronizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String clientId,
                required String autorId,
                Value<String> autorNombre = const Value.absent(),
                Value<bool> autorVerificado = const Value.absent(),
                required String tipo,
                Value<String> categoria = const Value.absent(),
                required String titulo,
                Value<String?> descripcion = const Value.absent(),
                Value<String?> precioRef = const Value.absent(),
                Value<String?> contacto = const Value.absent(),
                required double lat,
                required double lng,
                Value<int> radioM = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<int?> urgencia = const Value.absent(),
                Value<String?> emergenciaId = const Value.absent(),
                required DateTime creadoEn,
                Value<int> avales = const Value.absent(),
                Value<bool> avaladoPorMi = const Value.absent(),
                Value<bool> esMia = const Value.absent(),
                Value<bool> pendiente = const Value.absent(),
                Value<DateTime?> sincronizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PublicacionesCompanion.insert(
                id: id,
                clientId: clientId,
                autorId: autorId,
                autorNombre: autorNombre,
                autorVerificado: autorVerificado,
                tipo: tipo,
                categoria: categoria,
                titulo: titulo,
                descripcion: descripcion,
                precioRef: precioRef,
                contacto: contacto,
                lat: lat,
                lng: lng,
                radioM: radioM,
                estado: estado,
                urgencia: urgencia,
                emergenciaId: emergenciaId,
                creadoEn: creadoEn,
                avales: avales,
                avaladoPorMi: avaladoPorMi,
                esMia: esMia,
                pendiente: pendiente,
                sincronizadoEn: sincronizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PublicacionesTable, PublicacionLocal>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $PublicacionesTable,
                    PublicacionLocal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PublicacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $PublicacionesTable,
      PublicacionLocal,
      $$PublicacionesTableFilterComposer,
      $$PublicacionesTableOrderingComposer,
      $$PublicacionesTableAnnotationComposer,
      $$PublicacionesTableCreateCompanionBuilder,
      $$PublicacionesTableUpdateCompanionBuilder,
      (
        PublicacionLocal,
        BaseReferences<_$AyniDatabase, $PublicacionesTable, PublicacionLocal>,
      ),
      PublicacionLocal,
      PrefetchHooks Function()
    >;
typedef $$RecursosEmergenciaTableCreateCompanionBuilder =
    RecursosEmergenciaCompanion Function({
      required String id,
      required String nombre,
      required String tipo,
      Value<String?> telefono,
      Value<String?> direccion,
      Value<String?> zona,
      Value<double?> lat,
      Value<double?> lng,
      Value<int> orden,
      required DateTime actualizadoEn,
      Value<int> rowid,
    });
typedef $$RecursosEmergenciaTableUpdateCompanionBuilder =
    RecursosEmergenciaCompanion Function({
      Value<String> id,
      Value<String> nombre,
      Value<String> tipo,
      Value<String?> telefono,
      Value<String?> direccion,
      Value<String?> zona,
      Value<double?> lat,
      Value<double?> lng,
      Value<int> orden,
      Value<DateTime> actualizadoEn,
      Value<int> rowid,
    });

class $$RecursosEmergenciaTableFilterComposer
    extends Composer<_$AyniDatabase, $RecursosEmergenciaTable> {
  $$RecursosEmergenciaTableFilterComposer({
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

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zona => $composableBuilder(
    column: $table.zona,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RecursosEmergenciaTableOrderingComposer
    extends Composer<_$AyniDatabase, $RecursosEmergenciaTable> {
  $$RecursosEmergenciaTableOrderingComposer({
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

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get telefono => $composableBuilder(
    column: $table.telefono,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zona => $composableBuilder(
    column: $table.zona,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get orden => $composableBuilder(
    column: $table.orden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RecursosEmergenciaTableAnnotationComposer
    extends Composer<_$AyniDatabase, $RecursosEmergenciaTable> {
  $$RecursosEmergenciaTableAnnotationComposer({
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

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get telefono =>
      $composableBuilder(column: $table.telefono, builder: (column) => column);

  GeneratedColumn<String> get direccion =>
      $composableBuilder(column: $table.direccion, builder: (column) => column);

  GeneratedColumn<String> get zona =>
      $composableBuilder(column: $table.zona, builder: (column) => column);

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get orden =>
      $composableBuilder(column: $table.orden, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$RecursosEmergenciaTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $RecursosEmergenciaTable,
          RecursoLocal,
          $$RecursosEmergenciaTableFilterComposer,
          $$RecursosEmergenciaTableOrderingComposer,
          $$RecursosEmergenciaTableAnnotationComposer,
          $$RecursosEmergenciaTableCreateCompanionBuilder,
          $$RecursosEmergenciaTableUpdateCompanionBuilder,
          (
            RecursoLocal,
            BaseReferences<
              _$AyniDatabase,
              $RecursosEmergenciaTable,
              RecursoLocal
            >,
          ),
          RecursoLocal,
          PrefetchHooks Function()
        > {
  $$RecursosEmergenciaTableTableManager(
    _$AyniDatabase db,
    $RecursosEmergenciaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecursosEmergenciaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecursosEmergenciaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecursosEmergenciaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String?> telefono = const Value.absent(),
                Value<String?> direccion = const Value.absent(),
                Value<String?> zona = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<int> orden = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecursosEmergenciaCompanion(
                id: id,
                nombre: nombre,
                tipo: tipo,
                telefono: telefono,
                direccion: direccion,
                zona: zona,
                lat: lat,
                lng: lng,
                orden: orden,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String nombre,
                required String tipo,
                Value<String?> telefono = const Value.absent(),
                Value<String?> direccion = const Value.absent(),
                Value<String?> zona = const Value.absent(),
                Value<double?> lat = const Value.absent(),
                Value<double?> lng = const Value.absent(),
                Value<int> orden = const Value.absent(),
                required DateTime actualizadoEn,
                Value<int> rowid = const Value.absent(),
              }) => RecursosEmergenciaCompanion.insert(
                id: id,
                nombre: nombre,
                tipo: tipo,
                telefono: telefono,
                direccion: direccion,
                zona: zona,
                lat: lat,
                lng: lng,
                orden: orden,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecursosEmergenciaTable, RecursoLocal>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $RecursosEmergenciaTable,
                    RecursoLocal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RecursosEmergenciaTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $RecursosEmergenciaTable,
      RecursoLocal,
      $$RecursosEmergenciaTableFilterComposer,
      $$RecursosEmergenciaTableOrderingComposer,
      $$RecursosEmergenciaTableAnnotationComposer,
      $$RecursosEmergenciaTableCreateCompanionBuilder,
      $$RecursosEmergenciaTableUpdateCompanionBuilder,
      (
        RecursoLocal,
        BaseReferences<_$AyniDatabase, $RecursosEmergenciaTable, RecursoLocal>,
      ),
      RecursoLocal,
      PrefetchHooks Function()
    >;
typedef $$ReportesSosTableCreateCompanionBuilder =
    ReportesSosCompanion Function({
      required String id,
      required String autorId,
      required String categoria,
      Value<String?> descripcion,
      required double lat,
      required double lng,
      Value<int> urgencia,
      Value<String?> emergenciaId,
      Value<String> estado,
      Value<String?> publicacionId,
      required DateTime creadoEn,
      Value<DateTime?> enviadoEn,
      Value<int> rowid,
    });
typedef $$ReportesSosTableUpdateCompanionBuilder =
    ReportesSosCompanion Function({
      Value<String> id,
      Value<String> autorId,
      Value<String> categoria,
      Value<String?> descripcion,
      Value<double> lat,
      Value<double> lng,
      Value<int> urgencia,
      Value<String?> emergenciaId,
      Value<String> estado,
      Value<String?> publicacionId,
      Value<DateTime> creadoEn,
      Value<DateTime?> enviadoEn,
      Value<int> rowid,
    });

class $$ReportesSosTableFilterComposer
    extends Composer<_$AyniDatabase, $ReportesSosTable> {
  $$ReportesSosTableFilterComposer({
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

  ColumnFilters<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgencia => $composableBuilder(
    column: $table.urgencia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get emergenciaId => $composableBuilder(
    column: $table.emergenciaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get enviadoEn => $composableBuilder(
    column: $table.enviadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReportesSosTableOrderingComposer
    extends Composer<_$AyniDatabase, $ReportesSosTable> {
  $$ReportesSosTableOrderingComposer({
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

  ColumnOrderings<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lat => $composableBuilder(
    column: $table.lat,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lng => $composableBuilder(
    column: $table.lng,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgencia => $composableBuilder(
    column: $table.urgencia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get emergenciaId => $composableBuilder(
    column: $table.emergenciaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enviadoEn => $composableBuilder(
    column: $table.enviadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReportesSosTableAnnotationComposer
    extends Composer<_$AyniDatabase, $ReportesSosTable> {
  $$ReportesSosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get autorId =>
      $composableBuilder(column: $table.autorId, builder: (column) => column);

  GeneratedColumn<String> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<String> get descripcion => $composableBuilder(
    column: $table.descripcion,
    builder: (column) => column,
  );

  GeneratedColumn<double> get lat =>
      $composableBuilder(column: $table.lat, builder: (column) => column);

  GeneratedColumn<double> get lng =>
      $composableBuilder(column: $table.lng, builder: (column) => column);

  GeneratedColumn<int> get urgencia =>
      $composableBuilder(column: $table.urgencia, builder: (column) => column);

  GeneratedColumn<String> get emergenciaId => $composableBuilder(
    column: $table.emergenciaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get enviadoEn =>
      $composableBuilder(column: $table.enviadoEn, builder: (column) => column);
}

class $$ReportesSosTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $ReportesSosTable,
          ReporteSosLocal,
          $$ReportesSosTableFilterComposer,
          $$ReportesSosTableOrderingComposer,
          $$ReportesSosTableAnnotationComposer,
          $$ReportesSosTableCreateCompanionBuilder,
          $$ReportesSosTableUpdateCompanionBuilder,
          (
            ReporteSosLocal,
            BaseReferences<_$AyniDatabase, $ReportesSosTable, ReporteSosLocal>,
          ),
          ReporteSosLocal,
          PrefetchHooks Function()
        > {
  $$ReportesSosTableTableManager(_$AyniDatabase db, $ReportesSosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReportesSosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReportesSosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReportesSosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> autorId = const Value.absent(),
                Value<String> categoria = const Value.absent(),
                Value<String?> descripcion = const Value.absent(),
                Value<double> lat = const Value.absent(),
                Value<double> lng = const Value.absent(),
                Value<int> urgencia = const Value.absent(),
                Value<String?> emergenciaId = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> publicacionId = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime?> enviadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportesSosCompanion(
                id: id,
                autorId: autorId,
                categoria: categoria,
                descripcion: descripcion,
                lat: lat,
                lng: lng,
                urgencia: urgencia,
                emergenciaId: emergenciaId,
                estado: estado,
                publicacionId: publicacionId,
                creadoEn: creadoEn,
                enviadoEn: enviadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String autorId,
                required String categoria,
                Value<String?> descripcion = const Value.absent(),
                required double lat,
                required double lng,
                Value<int> urgencia = const Value.absent(),
                Value<String?> emergenciaId = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<String?> publicacionId = const Value.absent(),
                required DateTime creadoEn,
                Value<DateTime?> enviadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReportesSosCompanion.insert(
                id: id,
                autorId: autorId,
                categoria: categoria,
                descripcion: descripcion,
                lat: lat,
                lng: lng,
                urgencia: urgencia,
                emergenciaId: emergenciaId,
                estado: estado,
                publicacionId: publicacionId,
                creadoEn: creadoEn,
                enviadoEn: enviadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReportesSosTable, ReporteSosLocal>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $ReportesSosTable,
                    ReporteSosLocal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReportesSosTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $ReportesSosTable,
      ReporteSosLocal,
      $$ReportesSosTableFilterComposer,
      $$ReportesSosTableOrderingComposer,
      $$ReportesSosTableAnnotationComposer,
      $$ReportesSosTableCreateCompanionBuilder,
      $$ReportesSosTableUpdateCompanionBuilder,
      (
        ReporteSosLocal,
        BaseReferences<_$AyniDatabase, $ReportesSosTable, ReporteSosLocal>,
      ),
      ReporteSosLocal,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  required String opId,
  required String tipo,
  required String entidadId,
  required String autorId,
  required String payload,
  Value<String> estado,
  Value<int> intentos,
  Value<DateTime?> proximoIntentoEn,
  Value<String?> ultimoError,
  required DateTime creadoEn,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> seq,
  Value<String> opId,
  Value<String> tipo,
  Value<String> entidadId,
  Value<String> autorId,
  Value<String> payload,
  Value<String> estado,
  Value<int> intentos,
  Value<DateTime?> proximoIntentoEn,
  Value<String?> ultimoError,
  Value<DateTime> creadoEn,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AyniDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entidadId => $composableBuilder(
    column: $table.entidadId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get proximoIntentoEn => $composableBuilder(
    column: $table.proximoIntentoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AyniDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entidadId => $composableBuilder(
    column: $table.entidadId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get proximoIntentoEn => $composableBuilder(
    column: $table.proximoIntentoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AyniDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get entidadId =>
      $composableBuilder(column: $table.entidadId, builder: (column) => column);

  GeneratedColumn<String> get autorId =>
      $composableBuilder(column: $table.autorId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<int> get intentos =>
      $composableBuilder(column: $table.intentos, builder: (column) => column);

  GeneratedColumn<DateTime> get proximoIntentoEn => $composableBuilder(
    column: $table.proximoIntentoEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $OutboxTable,
          OutboxItem,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (
            OutboxItem,
            BaseReferences<_$AyniDatabase, $OutboxTable, OutboxItem>,
          ),
          OutboxItem,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$AyniDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> entidadId = const Value.absent(),
                Value<String> autorId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<DateTime?> proximoIntentoEn = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => OutboxCompanion(
                seq: seq,
                opId: opId,
                tipo: tipo,
                entidadId: entidadId,
                autorId: autorId,
                payload: payload,
                estado: estado,
                intentos: intentos,
                proximoIntentoEn: proximoIntentoEn,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String opId,
                required String tipo,
                required String entidadId,
                required String autorId,
                required String payload,
                Value<String> estado = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<DateTime?> proximoIntentoEn = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                required DateTime creadoEn,
              }) => OutboxCompanion.insert(
                seq: seq,
                opId: opId,
                tipo: tipo,
                entidadId: entidadId,
                autorId: autorId,
                payload: payload,
                estado: estado,
                intentos: intentos,
                proximoIntentoEn: proximoIntentoEn,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutboxTable, OutboxItem>(table),
                  BaseReferences<_$AyniDatabase, $OutboxTable, OutboxItem>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $OutboxTable,
      OutboxItem,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxItem, BaseReferences<_$AyniDatabase, $OutboxTable, OutboxItem>),
      OutboxItem,
      PrefetchHooks Function()
    >;
typedef $$AccionesPendientesTableCreateCompanionBuilder =
    AccionesPendientesCompanion Function({
      Value<int> seq,
      required String opId,
      required String tipo,
      required String publicacionId,
      required String autorId,
      required String payload,
      Value<String> estado,
      Value<int> intentos,
      Value<DateTime?> proximoIntentoEn,
      Value<String?> ultimoError,
      required DateTime creadoEn,
    });
typedef $$AccionesPendientesTableUpdateCompanionBuilder =
    AccionesPendientesCompanion Function({
      Value<int> seq,
      Value<String> opId,
      Value<String> tipo,
      Value<String> publicacionId,
      Value<String> autorId,
      Value<String> payload,
      Value<String> estado,
      Value<int> intentos,
      Value<DateTime?> proximoIntentoEn,
      Value<String?> ultimoError,
      Value<DateTime> creadoEn,
    });

class $$AccionesPendientesTableFilterComposer
    extends Composer<_$AyniDatabase, $AccionesPendientesTable> {
  $$AccionesPendientesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get proximoIntentoEn => $composableBuilder(
    column: $table.proximoIntentoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AccionesPendientesTableOrderingComposer
    extends Composer<_$AyniDatabase, $AccionesPendientesTable> {
  $$AccionesPendientesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get opId => $composableBuilder(
    column: $table.opId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autorId => $composableBuilder(
    column: $table.autorId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get proximoIntentoEn => $composableBuilder(
    column: $table.proximoIntentoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccionesPendientesTableAnnotationComposer
    extends Composer<_$AyniDatabase, $AccionesPendientesTable> {
  $$AccionesPendientesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get opId =>
      $composableBuilder(column: $table.opId, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get publicacionId => $composableBuilder(
    column: $table.publicacionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get autorId =>
      $composableBuilder(column: $table.autorId, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<int> get intentos =>
      $composableBuilder(column: $table.intentos, builder: (column) => column);

  GeneratedColumn<DateTime> get proximoIntentoEn => $composableBuilder(
    column: $table.proximoIntentoEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $$AccionesPendientesTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $AccionesPendientesTable,
          AccionPendiente,
          $$AccionesPendientesTableFilterComposer,
          $$AccionesPendientesTableOrderingComposer,
          $$AccionesPendientesTableAnnotationComposer,
          $$AccionesPendientesTableCreateCompanionBuilder,
          $$AccionesPendientesTableUpdateCompanionBuilder,
          (
            AccionPendiente,
            BaseReferences<
              _$AyniDatabase,
              $AccionesPendientesTable,
              AccionPendiente
            >,
          ),
          AccionPendiente,
          PrefetchHooks Function()
        > {
  $$AccionesPendientesTableTableManager(
    _$AyniDatabase db,
    $AccionesPendientesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccionesPendientesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccionesPendientesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccionesPendientesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                Value<String> opId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> publicacionId = const Value.absent(),
                Value<String> autorId = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<DateTime?> proximoIntentoEn = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => AccionesPendientesCompanion(
                seq: seq,
                opId: opId,
                tipo: tipo,
                publicacionId: publicacionId,
                autorId: autorId,
                payload: payload,
                estado: estado,
                intentos: intentos,
                proximoIntentoEn: proximoIntentoEn,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> seq = const Value.absent(),
                required String opId,
                required String tipo,
                required String publicacionId,
                required String autorId,
                required String payload,
                Value<String> estado = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<DateTime?> proximoIntentoEn = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                required DateTime creadoEn,
              }) => AccionesPendientesCompanion.insert(
                seq: seq,
                opId: opId,
                tipo: tipo,
                publicacionId: publicacionId,
                autorId: autorId,
                payload: payload,
                estado: estado,
                intentos: intentos,
                proximoIntentoEn: proximoIntentoEn,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccionesPendientesTable, AccionPendiente>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $AccionesPendientesTable,
                    AccionPendiente
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AccionesPendientesTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $AccionesPendientesTable,
      AccionPendiente,
      $$AccionesPendientesTableFilterComposer,
      $$AccionesPendientesTableOrderingComposer,
      $$AccionesPendientesTableAnnotationComposer,
      $$AccionesPendientesTableCreateCompanionBuilder,
      $$AccionesPendientesTableUpdateCompanionBuilder,
      (
        AccionPendiente,
        BaseReferences<
          _$AyniDatabase,
          $AccionesPendientesTable,
          AccionPendiente
        >,
      ),
      AccionPendiente,
      PrefetchHooks Function()
    >;
typedef $$SyncEstadoTableCreateCompanionBuilder = SyncEstadoCompanion Function({
  required String nombre,
  required String valor,
  required DateTime actualizadoEn,
  Value<int> rowid,
});
typedef $$SyncEstadoTableUpdateCompanionBuilder = SyncEstadoCompanion Function({
  Value<String> nombre,
  Value<String> valor,
  Value<DateTime> actualizadoEn,
  Value<int> rowid,
});

class $$SyncEstadoTableFilterComposer
    extends Composer<_$AyniDatabase, $SyncEstadoTable> {
  $$SyncEstadoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncEstadoTableOrderingComposer
    extends Composer<_$AyniDatabase, $SyncEstadoTable> {
  $$SyncEstadoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncEstadoTableAnnotationComposer
    extends Composer<_$AyniDatabase, $SyncEstadoTable> {
  $$SyncEstadoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$SyncEstadoTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $SyncEstadoTable,
          SyncEstadoFila,
          $$SyncEstadoTableFilterComposer,
          $$SyncEstadoTableOrderingComposer,
          $$SyncEstadoTableAnnotationComposer,
          $$SyncEstadoTableCreateCompanionBuilder,
          $$SyncEstadoTableUpdateCompanionBuilder,
          (
            SyncEstadoFila,
            BaseReferences<_$AyniDatabase, $SyncEstadoTable, SyncEstadoFila>,
          ),
          SyncEstadoFila,
          PrefetchHooks Function()
        > {
  $$SyncEstadoTableTableManager(_$AyniDatabase db, $SyncEstadoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEstadoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEstadoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEstadoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> nombre = const Value.absent(),
                Value<String> valor = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEstadoCompanion(
                nombre: nombre,
                valor: valor,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String nombre,
                required String valor,
                required DateTime actualizadoEn,
                Value<int> rowid = const Value.absent(),
              }) => SyncEstadoCompanion.insert(
                nombre: nombre,
                valor: valor,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncEstadoTable, SyncEstadoFila>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $SyncEstadoTable,
                    SyncEstadoFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncEstadoTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $SyncEstadoTable,
      SyncEstadoFila,
      $$SyncEstadoTableFilterComposer,
      $$SyncEstadoTableOrderingComposer,
      $$SyncEstadoTableAnnotationComposer,
      $$SyncEstadoTableCreateCompanionBuilder,
      $$SyncEstadoTableUpdateCompanionBuilder,
      (
        SyncEstadoFila,
        BaseReferences<_$AyniDatabase, $SyncEstadoTable, SyncEstadoFila>,
      ),
      SyncEstadoFila,
      PrefetchHooks Function()
    >;
typedef $$MensajesNearbyTableCreateCompanionBuilder =
    MensajesNearbyCompanion Function({
      required String id,
      required String direccion,
      required String tipo,
      required String dispositivoOrigen,
      required String datos,
      Value<String?> reporteSosId,
      required DateTime creadoEn,
      required DateTime expiraEn,
      Value<DateTime?> recibidoEn,
      Value<int> rowid,
    });
typedef $$MensajesNearbyTableUpdateCompanionBuilder =
    MensajesNearbyCompanion Function({
      Value<String> id,
      Value<String> direccion,
      Value<String> tipo,
      Value<String> dispositivoOrigen,
      Value<String> datos,
      Value<String?> reporteSosId,
      Value<DateTime> creadoEn,
      Value<DateTime> expiraEn,
      Value<DateTime?> recibidoEn,
      Value<int> rowid,
    });

class $$MensajesNearbyTableFilterComposer
    extends Composer<_$AyniDatabase, $MensajesNearbyTable> {
  $$MensajesNearbyTableFilterComposer({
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

  ColumnFilters<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoOrigen => $composableBuilder(
    column: $table.dispositivoOrigen,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reporteSosId => $composableBuilder(
    column: $table.reporteSosId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recibidoEn => $composableBuilder(
    column: $table.recibidoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MensajesNearbyTableOrderingComposer
    extends Composer<_$AyniDatabase, $MensajesNearbyTable> {
  $$MensajesNearbyTableOrderingComposer({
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

  ColumnOrderings<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoOrigen => $composableBuilder(
    column: $table.dispositivoOrigen,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reporteSosId => $composableBuilder(
    column: $table.reporteSosId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recibidoEn => $composableBuilder(
    column: $table.recibidoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MensajesNearbyTableAnnotationComposer
    extends Composer<_$AyniDatabase, $MensajesNearbyTable> {
  $$MensajesNearbyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get direccion =>
      $composableBuilder(column: $table.direccion, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get dispositivoOrigen => $composableBuilder(
    column: $table.dispositivoOrigen,
    builder: (column) => column,
  );

  GeneratedColumn<String> get datos =>
      $composableBuilder(column: $table.datos, builder: (column) => column);

  GeneratedColumn<String> get reporteSosId => $composableBuilder(
    column: $table.reporteSosId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get expiraEn =>
      $composableBuilder(column: $table.expiraEn, builder: (column) => column);

  GeneratedColumn<DateTime> get recibidoEn => $composableBuilder(
    column: $table.recibidoEn,
    builder: (column) => column,
  );
}

class $$MensajesNearbyTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $MensajesNearbyTable,
          MensajeNearbyFila,
          $$MensajesNearbyTableFilterComposer,
          $$MensajesNearbyTableOrderingComposer,
          $$MensajesNearbyTableAnnotationComposer,
          $$MensajesNearbyTableCreateCompanionBuilder,
          $$MensajesNearbyTableUpdateCompanionBuilder,
          (
            MensajeNearbyFila,
            BaseReferences<
              _$AyniDatabase,
              $MensajesNearbyTable,
              MensajeNearbyFila
            >,
          ),
          MensajeNearbyFila,
          PrefetchHooks Function()
        > {
  $$MensajesNearbyTableTableManager(
    _$AyniDatabase db,
    $MensajesNearbyTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MensajesNearbyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MensajesNearbyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MensajesNearbyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> direccion = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> dispositivoOrigen = const Value.absent(),
                Value<String> datos = const Value.absent(),
                Value<String?> reporteSosId = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> expiraEn = const Value.absent(),
                Value<DateTime?> recibidoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MensajesNearbyCompanion(
                id: id,
                direccion: direccion,
                tipo: tipo,
                dispositivoOrigen: dispositivoOrigen,
                datos: datos,
                reporteSosId: reporteSosId,
                creadoEn: creadoEn,
                expiraEn: expiraEn,
                recibidoEn: recibidoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String direccion,
                required String tipo,
                required String dispositivoOrigen,
                required String datos,
                Value<String?> reporteSosId = const Value.absent(),
                required DateTime creadoEn,
                required DateTime expiraEn,
                Value<DateTime?> recibidoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MensajesNearbyCompanion.insert(
                id: id,
                direccion: direccion,
                tipo: tipo,
                dispositivoOrigen: dispositivoOrigen,
                datos: datos,
                reporteSosId: reporteSosId,
                creadoEn: creadoEn,
                expiraEn: expiraEn,
                recibidoEn: recibidoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MensajesNearbyTable, MensajeNearbyFila>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $MensajesNearbyTable,
                    MensajeNearbyFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MensajesNearbyTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $MensajesNearbyTable,
      MensajeNearbyFila,
      $$MensajesNearbyTableFilterComposer,
      $$MensajesNearbyTableOrderingComposer,
      $$MensajesNearbyTableAnnotationComposer,
      $$MensajesNearbyTableCreateCompanionBuilder,
      $$MensajesNearbyTableUpdateCompanionBuilder,
      (
        MensajeNearbyFila,
        BaseReferences<_$AyniDatabase, $MensajesNearbyTable, MensajeNearbyFila>,
      ),
      MensajeNearbyFila,
      PrefetchHooks Function()
    >;
typedef $$EntregasNearbyTableCreateCompanionBuilder =
    EntregasNearbyCompanion Function({
      required String mensajeId,
      required String dispositivo,
      required String estado,
      Value<int> intentos,
      required DateTime actualizadoEn,
      Value<int> rowid,
    });
typedef $$EntregasNearbyTableUpdateCompanionBuilder =
    EntregasNearbyCompanion Function({
      Value<String> mensajeId,
      Value<String> dispositivo,
      Value<String> estado,
      Value<int> intentos,
      Value<DateTime> actualizadoEn,
      Value<int> rowid,
    });

class $$EntregasNearbyTableFilterComposer
    extends Composer<_$AyniDatabase, $EntregasNearbyTable> {
  $$EntregasNearbyTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mensajeId => $composableBuilder(
    column: $table.mensajeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivo => $composableBuilder(
    column: $table.dispositivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntregasNearbyTableOrderingComposer
    extends Composer<_$AyniDatabase, $EntregasNearbyTable> {
  $$EntregasNearbyTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mensajeId => $composableBuilder(
    column: $table.mensajeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivo => $composableBuilder(
    column: $table.dispositivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntregasNearbyTableAnnotationComposer
    extends Composer<_$AyniDatabase, $EntregasNearbyTable> {
  $$EntregasNearbyTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mensajeId =>
      $composableBuilder(column: $table.mensajeId, builder: (column) => column);

  GeneratedColumn<String> get dispositivo => $composableBuilder(
    column: $table.dispositivo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<int> get intentos =>
      $composableBuilder(column: $table.intentos, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );
}

class $$EntregasNearbyTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $EntregasNearbyTable,
          EntregaNearbyFila,
          $$EntregasNearbyTableFilterComposer,
          $$EntregasNearbyTableOrderingComposer,
          $$EntregasNearbyTableAnnotationComposer,
          $$EntregasNearbyTableCreateCompanionBuilder,
          $$EntregasNearbyTableUpdateCompanionBuilder,
          (
            EntregaNearbyFila,
            BaseReferences<
              _$AyniDatabase,
              $EntregasNearbyTable,
              EntregaNearbyFila
            >,
          ),
          EntregaNearbyFila,
          PrefetchHooks Function()
        > {
  $$EntregasNearbyTableTableManager(
    _$AyniDatabase db,
    $EntregasNearbyTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntregasNearbyTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntregasNearbyTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntregasNearbyTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> mensajeId = const Value.absent(),
                Value<String> dispositivo = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntregasNearbyCompanion(
                mensajeId: mensajeId,
                dispositivo: dispositivo,
                estado: estado,
                intentos: intentos,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String mensajeId,
                required String dispositivo,
                required String estado,
                Value<int> intentos = const Value.absent(),
                required DateTime actualizadoEn,
                Value<int> rowid = const Value.absent(),
              }) => EntregasNearbyCompanion.insert(
                mensajeId: mensajeId,
                dispositivo: dispositivo,
                estado: estado,
                intentos: intentos,
                actualizadoEn: actualizadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntregasNearbyTable, EntregaNearbyFila>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $EntregasNearbyTable,
                    EntregaNearbyFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntregasNearbyTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $EntregasNearbyTable,
      EntregaNearbyFila,
      $$EntregasNearbyTableFilterComposer,
      $$EntregasNearbyTableOrderingComposer,
      $$EntregasNearbyTableAnnotationComposer,
      $$EntregasNearbyTableCreateCompanionBuilder,
      $$EntregasNearbyTableUpdateCompanionBuilder,
      (
        EntregaNearbyFila,
        BaseReferences<_$AyniDatabase, $EntregasNearbyTable, EntregaNearbyFila>,
      ),
      EntregaNearbyFila,
      PrefetchHooks Function()
    >;
typedef $$IdentidadMensajeriaTableCreateCompanionBuilder =
    IdentidadMensajeriaCompanion Function({
      Value<int> id,
      required Uint8List privadaAcuerdo,
      required Uint8List privadaFirma,
      required DateTime creadoEn,
    });
typedef $$IdentidadMensajeriaTableUpdateCompanionBuilder =
    IdentidadMensajeriaCompanion Function({
      Value<int> id,
      Value<Uint8List> privadaAcuerdo,
      Value<Uint8List> privadaFirma,
      Value<DateTime> creadoEn,
    });

class $$IdentidadMensajeriaTableFilterComposer
    extends Composer<_$AyniDatabase, $IdentidadMensajeriaTable> {
  $$IdentidadMensajeriaTableFilterComposer({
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

  ColumnFilters<Uint8List> get privadaAcuerdo => $composableBuilder(
    column: $table.privadaAcuerdo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get privadaFirma => $composableBuilder(
    column: $table.privadaFirma,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$IdentidadMensajeriaTableOrderingComposer
    extends Composer<_$AyniDatabase, $IdentidadMensajeriaTable> {
  $$IdentidadMensajeriaTableOrderingComposer({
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

  ColumnOrderings<Uint8List> get privadaAcuerdo => $composableBuilder(
    column: $table.privadaAcuerdo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get privadaFirma => $composableBuilder(
    column: $table.privadaFirma,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IdentidadMensajeriaTableAnnotationComposer
    extends Composer<_$AyniDatabase, $IdentidadMensajeriaTable> {
  $$IdentidadMensajeriaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get privadaAcuerdo => $composableBuilder(
    column: $table.privadaAcuerdo,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get privadaFirma => $composableBuilder(
    column: $table.privadaFirma,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $$IdentidadMensajeriaTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $IdentidadMensajeriaTable,
          IdentidadMensajeriaFila,
          $$IdentidadMensajeriaTableFilterComposer,
          $$IdentidadMensajeriaTableOrderingComposer,
          $$IdentidadMensajeriaTableAnnotationComposer,
          $$IdentidadMensajeriaTableCreateCompanionBuilder,
          $$IdentidadMensajeriaTableUpdateCompanionBuilder,
          (
            IdentidadMensajeriaFila,
            BaseReferences<
              _$AyniDatabase,
              $IdentidadMensajeriaTable,
              IdentidadMensajeriaFila
            >,
          ),
          IdentidadMensajeriaFila,
          PrefetchHooks Function()
        > {
  $$IdentidadMensajeriaTableTableManager(
    _$AyniDatabase db,
    $IdentidadMensajeriaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IdentidadMensajeriaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IdentidadMensajeriaTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$IdentidadMensajeriaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<Uint8List> privadaAcuerdo = const Value.absent(),
                Value<Uint8List> privadaFirma = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => IdentidadMensajeriaCompanion(
                id: id,
                privadaAcuerdo: privadaAcuerdo,
                privadaFirma: privadaFirma,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required Uint8List privadaAcuerdo,
                required Uint8List privadaFirma,
                required DateTime creadoEn,
              }) => IdentidadMensajeriaCompanion.insert(
                id: id,
                privadaAcuerdo: privadaAcuerdo,
                privadaFirma: privadaFirma,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $IdentidadMensajeriaTable,
                    IdentidadMensajeriaFila
                  >(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $IdentidadMensajeriaTable,
                    IdentidadMensajeriaFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$IdentidadMensajeriaTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $IdentidadMensajeriaTable,
      IdentidadMensajeriaFila,
      $$IdentidadMensajeriaTableFilterComposer,
      $$IdentidadMensajeriaTableOrderingComposer,
      $$IdentidadMensajeriaTableAnnotationComposer,
      $$IdentidadMensajeriaTableCreateCompanionBuilder,
      $$IdentidadMensajeriaTableUpdateCompanionBuilder,
      (
        IdentidadMensajeriaFila,
        BaseReferences<
          _$AyniDatabase,
          $IdentidadMensajeriaTable,
          IdentidadMensajeriaFila
        >,
      ),
      IdentidadMensajeriaFila,
      PrefetchHooks Function()
    >;
typedef $$ContactosConfianzaTableCreateCompanionBuilder =
    ContactosConfianzaCompanion Function({
      required String huella,
      required String nombre,
      required String llave,
      required String etiqueta,
      required String verificadoCon,
      required DateTime creadoEn,
      Value<int> rowid,
    });
typedef $$ContactosConfianzaTableUpdateCompanionBuilder =
    ContactosConfianzaCompanion Function({
      Value<String> huella,
      Value<String> nombre,
      Value<String> llave,
      Value<String> etiqueta,
      Value<String> verificadoCon,
      Value<DateTime> creadoEn,
      Value<int> rowid,
    });

class $$ContactosConfianzaTableFilterComposer
    extends Composer<_$AyniDatabase, $ContactosConfianzaTable> {
  $$ContactosConfianzaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get huella => $composableBuilder(
    column: $table.huella,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get llave => $composableBuilder(
    column: $table.llave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get etiqueta => $composableBuilder(
    column: $table.etiqueta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get verificadoCon => $composableBuilder(
    column: $table.verificadoCon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ContactosConfianzaTableOrderingComposer
    extends Composer<_$AyniDatabase, $ContactosConfianzaTable> {
  $$ContactosConfianzaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get huella => $composableBuilder(
    column: $table.huella,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get llave => $composableBuilder(
    column: $table.llave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get etiqueta => $composableBuilder(
    column: $table.etiqueta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get verificadoCon => $composableBuilder(
    column: $table.verificadoCon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ContactosConfianzaTableAnnotationComposer
    extends Composer<_$AyniDatabase, $ContactosConfianzaTable> {
  $$ContactosConfianzaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get huella =>
      $composableBuilder(column: $table.huella, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get llave =>
      $composableBuilder(column: $table.llave, builder: (column) => column);

  GeneratedColumn<String> get etiqueta =>
      $composableBuilder(column: $table.etiqueta, builder: (column) => column);

  GeneratedColumn<String> get verificadoCon => $composableBuilder(
    column: $table.verificadoCon,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $$ContactosConfianzaTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $ContactosConfianzaTable,
          ContactoConfianzaFila,
          $$ContactosConfianzaTableFilterComposer,
          $$ContactosConfianzaTableOrderingComposer,
          $$ContactosConfianzaTableAnnotationComposer,
          $$ContactosConfianzaTableCreateCompanionBuilder,
          $$ContactosConfianzaTableUpdateCompanionBuilder,
          (
            ContactoConfianzaFila,
            BaseReferences<
              _$AyniDatabase,
              $ContactosConfianzaTable,
              ContactoConfianzaFila
            >,
          ),
          ContactoConfianzaFila,
          PrefetchHooks Function()
        > {
  $$ContactosConfianzaTableTableManager(
    _$AyniDatabase db,
    $ContactosConfianzaTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactosConfianzaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactosConfianzaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactosConfianzaTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> huella = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String> llave = const Value.absent(),
                Value<String> etiqueta = const Value.absent(),
                Value<String> verificadoCon = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ContactosConfianzaCompanion(
                huella: huella,
                nombre: nombre,
                llave: llave,
                etiqueta: etiqueta,
                verificadoCon: verificadoCon,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String huella,
                required String nombre,
                required String llave,
                required String etiqueta,
                required String verificadoCon,
                required DateTime creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => ContactosConfianzaCompanion.insert(
                huella: huella,
                nombre: nombre,
                llave: llave,
                etiqueta: etiqueta,
                verificadoCon: verificadoCon,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ContactosConfianzaTable, ContactoConfianzaFila>(
                    table,
                  ),
                  BaseReferences<
                    _$AyniDatabase,
                    $ContactosConfianzaTable,
                    ContactoConfianzaFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ContactosConfianzaTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $ContactosConfianzaTable,
      ContactoConfianzaFila,
      $$ContactosConfianzaTableFilterComposer,
      $$ContactosConfianzaTableOrderingComposer,
      $$ContactosConfianzaTableAnnotationComposer,
      $$ContactosConfianzaTableCreateCompanionBuilder,
      $$ContactosConfianzaTableUpdateCompanionBuilder,
      (
        ContactoConfianzaFila,
        BaseReferences<
          _$AyniDatabase,
          $ContactosConfianzaTable,
          ContactoConfianzaFila
        >,
      ),
      ContactoConfianzaFila,
      PrefetchHooks Function()
    >;
typedef $$MensajesChatTableCreateCompanionBuilder =
    MensajesChatCompanion Function({
      required String id,
      required String canal,
      Value<String?> contacto,
      required String direccion,
      Value<String?> autor,
      required String texto,
      required DateTime creadoEn,
      required DateTime expiraEn,
      Value<String> estado,
      Value<DateTime?> entregadoEn,
      Value<String?> entregadoPor,
      Value<bool> leido,
      Value<DateTime?> recibidoEn,
      Value<String?> firmado,
      Value<int> saltos,
      Value<int> rowid,
    });
typedef $$MensajesChatTableUpdateCompanionBuilder =
    MensajesChatCompanion Function({
      Value<String> id,
      Value<String> canal,
      Value<String?> contacto,
      Value<String> direccion,
      Value<String?> autor,
      Value<String> texto,
      Value<DateTime> creadoEn,
      Value<DateTime> expiraEn,
      Value<String> estado,
      Value<DateTime?> entregadoEn,
      Value<String?> entregadoPor,
      Value<bool> leido,
      Value<DateTime?> recibidoEn,
      Value<String?> firmado,
      Value<int> saltos,
      Value<int> rowid,
    });

class $$MensajesChatTableFilterComposer
    extends Composer<_$AyniDatabase, $MensajesChatTable> {
  $$MensajesChatTableFilterComposer({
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

  ColumnFilters<String> get canal => $composableBuilder(
    column: $table.canal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contacto => $composableBuilder(
    column: $table.contacto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autor => $composableBuilder(
    column: $table.autor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get entregadoEn => $composableBuilder(
    column: $table.entregadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get entregadoPor => $composableBuilder(
    column: $table.entregadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get leido => $composableBuilder(
    column: $table.leido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get recibidoEn => $composableBuilder(
    column: $table.recibidoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firmado => $composableBuilder(
    column: $table.firmado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saltos => $composableBuilder(
    column: $table.saltos,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MensajesChatTableOrderingComposer
    extends Composer<_$AyniDatabase, $MensajesChatTable> {
  $$MensajesChatTableOrderingComposer({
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

  ColumnOrderings<String> get canal => $composableBuilder(
    column: $table.canal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contacto => $composableBuilder(
    column: $table.contacto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get direccion => $composableBuilder(
    column: $table.direccion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autor => $composableBuilder(
    column: $table.autor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get texto => $composableBuilder(
    column: $table.texto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get entregadoEn => $composableBuilder(
    column: $table.entregadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get entregadoPor => $composableBuilder(
    column: $table.entregadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get leido => $composableBuilder(
    column: $table.leido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get recibidoEn => $composableBuilder(
    column: $table.recibidoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firmado => $composableBuilder(
    column: $table.firmado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saltos => $composableBuilder(
    column: $table.saltos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MensajesChatTableAnnotationComposer
    extends Composer<_$AyniDatabase, $MensajesChatTable> {
  $$MensajesChatTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get canal =>
      $composableBuilder(column: $table.canal, builder: (column) => column);

  GeneratedColumn<String> get contacto =>
      $composableBuilder(column: $table.contacto, builder: (column) => column);

  GeneratedColumn<String> get direccion =>
      $composableBuilder(column: $table.direccion, builder: (column) => column);

  GeneratedColumn<String> get autor =>
      $composableBuilder(column: $table.autor, builder: (column) => column);

  GeneratedColumn<String> get texto =>
      $composableBuilder(column: $table.texto, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get expiraEn =>
      $composableBuilder(column: $table.expiraEn, builder: (column) => column);

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<DateTime> get entregadoEn => $composableBuilder(
    column: $table.entregadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get entregadoPor => $composableBuilder(
    column: $table.entregadoPor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get leido =>
      $composableBuilder(column: $table.leido, builder: (column) => column);

  GeneratedColumn<DateTime> get recibidoEn => $composableBuilder(
    column: $table.recibidoEn,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firmado =>
      $composableBuilder(column: $table.firmado, builder: (column) => column);

  GeneratedColumn<int> get saltos =>
      $composableBuilder(column: $table.saltos, builder: (column) => column);
}

class $$MensajesChatTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $MensajesChatTable,
          MensajeChatFila,
          $$MensajesChatTableFilterComposer,
          $$MensajesChatTableOrderingComposer,
          $$MensajesChatTableAnnotationComposer,
          $$MensajesChatTableCreateCompanionBuilder,
          $$MensajesChatTableUpdateCompanionBuilder,
          (
            MensajeChatFila,
            BaseReferences<_$AyniDatabase, $MensajesChatTable, MensajeChatFila>,
          ),
          MensajeChatFila,
          PrefetchHooks Function()
        > {
  $$MensajesChatTableTableManager(_$AyniDatabase db, $MensajesChatTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MensajesChatTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MensajesChatTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MensajesChatTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> canal = const Value.absent(),
                Value<String?> contacto = const Value.absent(),
                Value<String> direccion = const Value.absent(),
                Value<String?> autor = const Value.absent(),
                Value<String> texto = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime> expiraEn = const Value.absent(),
                Value<String> estado = const Value.absent(),
                Value<DateTime?> entregadoEn = const Value.absent(),
                Value<String?> entregadoPor = const Value.absent(),
                Value<bool> leido = const Value.absent(),
                Value<DateTime?> recibidoEn = const Value.absent(),
                Value<String?> firmado = const Value.absent(),
                Value<int> saltos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MensajesChatCompanion(
                id: id,
                canal: canal,
                contacto: contacto,
                direccion: direccion,
                autor: autor,
                texto: texto,
                creadoEn: creadoEn,
                expiraEn: expiraEn,
                estado: estado,
                entregadoEn: entregadoEn,
                entregadoPor: entregadoPor,
                leido: leido,
                recibidoEn: recibidoEn,
                firmado: firmado,
                saltos: saltos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String canal,
                Value<String?> contacto = const Value.absent(),
                required String direccion,
                Value<String?> autor = const Value.absent(),
                required String texto,
                required DateTime creadoEn,
                required DateTime expiraEn,
                Value<String> estado = const Value.absent(),
                Value<DateTime?> entregadoEn = const Value.absent(),
                Value<String?> entregadoPor = const Value.absent(),
                Value<bool> leido = const Value.absent(),
                Value<DateTime?> recibidoEn = const Value.absent(),
                Value<String?> firmado = const Value.absent(),
                Value<int> saltos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MensajesChatCompanion.insert(
                id: id,
                canal: canal,
                contacto: contacto,
                direccion: direccion,
                autor: autor,
                texto: texto,
                creadoEn: creadoEn,
                expiraEn: expiraEn,
                estado: estado,
                entregadoEn: entregadoEn,
                entregadoPor: entregadoPor,
                leido: leido,
                recibidoEn: recibidoEn,
                firmado: firmado,
                saltos: saltos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MensajesChatTable, MensajeChatFila>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $MensajesChatTable,
                    MensajeChatFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MensajesChatTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $MensajesChatTable,
      MensajeChatFila,
      $$MensajesChatTableFilterComposer,
      $$MensajesChatTableOrderingComposer,
      $$MensajesChatTableAnnotationComposer,
      $$MensajesChatTableCreateCompanionBuilder,
      $$MensajesChatTableUpdateCompanionBuilder,
      (
        MensajeChatFila,
        BaseReferences<_$AyniDatabase, $MensajesChatTable, MensajeChatFila>,
      ),
      MensajeChatFila,
      PrefetchHooks Function()
    >;
typedef $$SobresTransitoTableCreateCompanionBuilder =
    SobresTransitoCompanion Function({
      required String id,
      required String para,
      required String sobre,
      required DateTime expiraEn,
      required int copias,
      required bool propio,
      Value<String?> recibidoDe,
      Value<bool> subido,
      required DateTime guardadoEn,
      Value<int> rowid,
    });
typedef $$SobresTransitoTableUpdateCompanionBuilder =
    SobresTransitoCompanion Function({
      Value<String> id,
      Value<String> para,
      Value<String> sobre,
      Value<DateTime> expiraEn,
      Value<int> copias,
      Value<bool> propio,
      Value<String?> recibidoDe,
      Value<bool> subido,
      Value<DateTime> guardadoEn,
      Value<int> rowid,
    });

class $$SobresTransitoTableFilterComposer
    extends Composer<_$AyniDatabase, $SobresTransitoTable> {
  $$SobresTransitoTableFilterComposer({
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

  ColumnFilters<String> get para => $composableBuilder(
    column: $table.para,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sobre => $composableBuilder(
    column: $table.sobre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get copias => $composableBuilder(
    column: $table.copias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get propio => $composableBuilder(
    column: $table.propio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recibidoDe => $composableBuilder(
    column: $table.recibidoDe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get subido => $composableBuilder(
    column: $table.subido,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get guardadoEn => $composableBuilder(
    column: $table.guardadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SobresTransitoTableOrderingComposer
    extends Composer<_$AyniDatabase, $SobresTransitoTable> {
  $$SobresTransitoTableOrderingComposer({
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

  ColumnOrderings<String> get para => $composableBuilder(
    column: $table.para,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sobre => $composableBuilder(
    column: $table.sobre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get copias => $composableBuilder(
    column: $table.copias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get propio => $composableBuilder(
    column: $table.propio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recibidoDe => $composableBuilder(
    column: $table.recibidoDe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get subido => $composableBuilder(
    column: $table.subido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get guardadoEn => $composableBuilder(
    column: $table.guardadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SobresTransitoTableAnnotationComposer
    extends Composer<_$AyniDatabase, $SobresTransitoTable> {
  $$SobresTransitoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get para =>
      $composableBuilder(column: $table.para, builder: (column) => column);

  GeneratedColumn<String> get sobre =>
      $composableBuilder(column: $table.sobre, builder: (column) => column);

  GeneratedColumn<DateTime> get expiraEn =>
      $composableBuilder(column: $table.expiraEn, builder: (column) => column);

  GeneratedColumn<int> get copias =>
      $composableBuilder(column: $table.copias, builder: (column) => column);

  GeneratedColumn<bool> get propio =>
      $composableBuilder(column: $table.propio, builder: (column) => column);

  GeneratedColumn<String> get recibidoDe => $composableBuilder(
    column: $table.recibidoDe,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get subido =>
      $composableBuilder(column: $table.subido, builder: (column) => column);

  GeneratedColumn<DateTime> get guardadoEn => $composableBuilder(
    column: $table.guardadoEn,
    builder: (column) => column,
  );
}

class $$SobresTransitoTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $SobresTransitoTable,
          SobreTransitoFila,
          $$SobresTransitoTableFilterComposer,
          $$SobresTransitoTableOrderingComposer,
          $$SobresTransitoTableAnnotationComposer,
          $$SobresTransitoTableCreateCompanionBuilder,
          $$SobresTransitoTableUpdateCompanionBuilder,
          (
            SobreTransitoFila,
            BaseReferences<
              _$AyniDatabase,
              $SobresTransitoTable,
              SobreTransitoFila
            >,
          ),
          SobreTransitoFila,
          PrefetchHooks Function()
        > {
  $$SobresTransitoTableTableManager(
    _$AyniDatabase db,
    $SobresTransitoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SobresTransitoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SobresTransitoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SobresTransitoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> para = const Value.absent(),
                Value<String> sobre = const Value.absent(),
                Value<DateTime> expiraEn = const Value.absent(),
                Value<int> copias = const Value.absent(),
                Value<bool> propio = const Value.absent(),
                Value<String?> recibidoDe = const Value.absent(),
                Value<bool> subido = const Value.absent(),
                Value<DateTime> guardadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SobresTransitoCompanion(
                id: id,
                para: para,
                sobre: sobre,
                expiraEn: expiraEn,
                copias: copias,
                propio: propio,
                recibidoDe: recibidoDe,
                subido: subido,
                guardadoEn: guardadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String para,
                required String sobre,
                required DateTime expiraEn,
                required int copias,
                required bool propio,
                Value<String?> recibidoDe = const Value.absent(),
                Value<bool> subido = const Value.absent(),
                required DateTime guardadoEn,
                Value<int> rowid = const Value.absent(),
              }) => SobresTransitoCompanion.insert(
                id: id,
                para: para,
                sobre: sobre,
                expiraEn: expiraEn,
                copias: copias,
                propio: propio,
                recibidoDe: recibidoDe,
                subido: subido,
                guardadoEn: guardadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SobresTransitoTable, SobreTransitoFila>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $SobresTransitoTable,
                    SobreTransitoFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SobresTransitoTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $SobresTransitoTable,
      SobreTransitoFila,
      $$SobresTransitoTableFilterComposer,
      $$SobresTransitoTableOrderingComposer,
      $$SobresTransitoTableAnnotationComposer,
      $$SobresTransitoTableCreateCompanionBuilder,
      $$SobresTransitoTableUpdateCompanionBuilder,
      (
        SobreTransitoFila,
        BaseReferences<_$AyniDatabase, $SobresTransitoTable, SobreTransitoFila>,
      ),
      SobreTransitoFila,
      PrefetchHooks Function()
    >;
typedef $$MensajesVistosTableCreateCompanionBuilder =
    MensajesVistosCompanion Function({
      required String id,
      required DateTime expiraEn,
      Value<int> rowid,
    });
typedef $$MensajesVistosTableUpdateCompanionBuilder =
    MensajesVistosCompanion Function({
      Value<String> id,
      Value<DateTime> expiraEn,
      Value<int> rowid,
    });

class $$MensajesVistosTableFilterComposer
    extends Composer<_$AyniDatabase, $MensajesVistosTable> {
  $$MensajesVistosTableFilterComposer({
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

  ColumnFilters<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MensajesVistosTableOrderingComposer
    extends Composer<_$AyniDatabase, $MensajesVistosTable> {
  $$MensajesVistosTableOrderingComposer({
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

  ColumnOrderings<DateTime> get expiraEn => $composableBuilder(
    column: $table.expiraEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MensajesVistosTableAnnotationComposer
    extends Composer<_$AyniDatabase, $MensajesVistosTable> {
  $$MensajesVistosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get expiraEn =>
      $composableBuilder(column: $table.expiraEn, builder: (column) => column);
}

class $$MensajesVistosTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $MensajesVistosTable,
          MensajeVistoFila,
          $$MensajesVistosTableFilterComposer,
          $$MensajesVistosTableOrderingComposer,
          $$MensajesVistosTableAnnotationComposer,
          $$MensajesVistosTableCreateCompanionBuilder,
          $$MensajesVistosTableUpdateCompanionBuilder,
          (
            MensajeVistoFila,
            BaseReferences<
              _$AyniDatabase,
              $MensajesVistosTable,
              MensajeVistoFila
            >,
          ),
          MensajeVistoFila,
          PrefetchHooks Function()
        > {
  $$MensajesVistosTableTableManager(
    _$AyniDatabase db,
    $MensajesVistosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MensajesVistosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MensajesVistosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MensajesVistosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> expiraEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MensajesVistosCompanion(
                id: id,
                expiraEn: expiraEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime expiraEn,
                Value<int> rowid = const Value.absent(),
              }) => MensajesVistosCompanion.insert(
                id: id,
                expiraEn: expiraEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MensajesVistosTable, MensajeVistoFila>(table),
                  BaseReferences<
                    _$AyniDatabase,
                    $MensajesVistosTable,
                    MensajeVistoFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MensajesVistosTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $MensajesVistosTable,
      MensajeVistoFila,
      $$MensajesVistosTableFilterComposer,
      $$MensajesVistosTableOrderingComposer,
      $$MensajesVistosTableAnnotationComposer,
      $$MensajesVistosTableCreateCompanionBuilder,
      $$MensajesVistosTableUpdateCompanionBuilder,
      (
        MensajeVistoFila,
        BaseReferences<_$AyniDatabase, $MensajesVistosTable, MensajeVistoFila>,
      ),
      MensajeVistoFila,
      PrefetchHooks Function()
    >;
typedef $$EntregasMensajesTableCreateCompanionBuilder =
    EntregasMensajesCompanion Function({
      required String itemId,
      required String dispositivo,
      required String rol,
      required DateTime en,
      Value<int> rowid,
    });
typedef $$EntregasMensajesTableUpdateCompanionBuilder =
    EntregasMensajesCompanion Function({
      Value<String> itemId,
      Value<String> dispositivo,
      Value<String> rol,
      Value<DateTime> en,
      Value<int> rowid,
    });

class $$EntregasMensajesTableFilterComposer
    extends Composer<_$AyniDatabase, $EntregasMensajesTable> {
  $$EntregasMensajesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivo => $composableBuilder(
    column: $table.dispositivo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get en => $composableBuilder(
    column: $table.en,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EntregasMensajesTableOrderingComposer
    extends Composer<_$AyniDatabase, $EntregasMensajesTable> {
  $$EntregasMensajesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivo => $composableBuilder(
    column: $table.dispositivo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get en => $composableBuilder(
    column: $table.en,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EntregasMensajesTableAnnotationComposer
    extends Composer<_$AyniDatabase, $EntregasMensajesTable> {
  $$EntregasMensajesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<String> get dispositivo => $composableBuilder(
    column: $table.dispositivo,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rol =>
      $composableBuilder(column: $table.rol, builder: (column) => column);

  GeneratedColumn<DateTime> get en =>
      $composableBuilder(column: $table.en, builder: (column) => column);
}

class $$EntregasMensajesTableTableManager
    extends
        RootTableManager<
          _$AyniDatabase,
          $EntregasMensajesTable,
          EntregaMensajeFila,
          $$EntregasMensajesTableFilterComposer,
          $$EntregasMensajesTableOrderingComposer,
          $$EntregasMensajesTableAnnotationComposer,
          $$EntregasMensajesTableCreateCompanionBuilder,
          $$EntregasMensajesTableUpdateCompanionBuilder,
          (
            EntregaMensajeFila,
            BaseReferences<
              _$AyniDatabase,
              $EntregasMensajesTable,
              EntregaMensajeFila
            >,
          ),
          EntregaMensajeFila,
          PrefetchHooks Function()
        > {
  $$EntregasMensajesTableTableManager(
    _$AyniDatabase db,
    $EntregasMensajesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EntregasMensajesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EntregasMensajesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EntregasMensajesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<String> dispositivo = const Value.absent(),
                Value<String> rol = const Value.absent(),
                Value<DateTime> en = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EntregasMensajesCompanion(
                itemId: itemId,
                dispositivo: dispositivo,
                rol: rol,
                en: en,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required String dispositivo,
                required String rol,
                required DateTime en,
                Value<int> rowid = const Value.absent(),
              }) => EntregasMensajesCompanion.insert(
                itemId: itemId,
                dispositivo: dispositivo,
                rol: rol,
                en: en,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EntregasMensajesTable, EntregaMensajeFila>(
                    table,
                  ),
                  BaseReferences<
                    _$AyniDatabase,
                    $EntregasMensajesTable,
                    EntregaMensajeFila
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EntregasMensajesTableProcessedTableManager =
    ProcessedTableManager<
      _$AyniDatabase,
      $EntregasMensajesTable,
      EntregaMensajeFila,
      $$EntregasMensajesTableFilterComposer,
      $$EntregasMensajesTableOrderingComposer,
      $$EntregasMensajesTableAnnotationComposer,
      $$EntregasMensajesTableCreateCompanionBuilder,
      $$EntregasMensajesTableUpdateCompanionBuilder,
      (
        EntregaMensajeFila,
        BaseReferences<
          _$AyniDatabase,
          $EntregasMensajesTable,
          EntregaMensajeFila
        >,
      ),
      EntregaMensajeFila,
      PrefetchHooks Function()
    >;

class $AyniDatabaseManager {
  final _$AyniDatabase _db;
  $AyniDatabaseManager(this._db);
  $$PublicacionesTableTableManager get publicaciones =>
      $$PublicacionesTableTableManager(_db, _db.publicaciones);
  $$RecursosEmergenciaTableTableManager get recursosEmergencia =>
      $$RecursosEmergenciaTableTableManager(_db, _db.recursosEmergencia);
  $$ReportesSosTableTableManager get reportesSos =>
      $$ReportesSosTableTableManager(_db, _db.reportesSos);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$AccionesPendientesTableTableManager get accionesPendientes =>
      $$AccionesPendientesTableTableManager(_db, _db.accionesPendientes);
  $$SyncEstadoTableTableManager get syncEstado =>
      $$SyncEstadoTableTableManager(_db, _db.syncEstado);
  $$MensajesNearbyTableTableManager get mensajesNearby =>
      $$MensajesNearbyTableTableManager(_db, _db.mensajesNearby);
  $$EntregasNearbyTableTableManager get entregasNearby =>
      $$EntregasNearbyTableTableManager(_db, _db.entregasNearby);
  $$IdentidadMensajeriaTableTableManager get identidadMensajeria =>
      $$IdentidadMensajeriaTableTableManager(_db, _db.identidadMensajeria);
  $$ContactosConfianzaTableTableManager get contactosConfianza =>
      $$ContactosConfianzaTableTableManager(_db, _db.contactosConfianza);
  $$MensajesChatTableTableManager get mensajesChat =>
      $$MensajesChatTableTableManager(_db, _db.mensajesChat);
  $$SobresTransitoTableTableManager get sobresTransito =>
      $$SobresTransitoTableTableManager(_db, _db.sobresTransito);
  $$MensajesVistosTableTableManager get mensajesVistos =>
      $$MensajesVistosTableTableManager(_db, _db.mensajesVistos);
  $$EntregasMensajesTableTableManager get entregasMensajes =>
      $$EntregasMensajesTableTableManager(_db, _db.entregasMensajes);
}
