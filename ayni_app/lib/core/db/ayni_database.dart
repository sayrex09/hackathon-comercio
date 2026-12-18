import 'dart:io';

import 'package:drift/drift.dart';

import 'cifrado.dart';

part 'ayni_database.g.dart';

/// Caché local de publicaciones (servidor) + publicaciones propias aún no
/// enviadas (`pendiente = true`, `id == clientId` hasta que el servidor
/// devuelva su id).
@DataClassName('PublicacionLocal')
class Publicaciones extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text().unique()();
  TextColumn get autorId => text()();
  TextColumn get autorNombre => text().withDefault(const Constant('Vecino'))();
  BoolColumn get autorVerificado =>
      boolean().withDefault(const Constant(false))();
  TextColumn get tipo => text()();
  TextColumn get categoria => text().withDefault(const Constant('otro'))();
  TextColumn get titulo => text()();
  TextColumn get descripcion => text().nullable()();
  TextColumn get precioRef => text().nullable()();

  /// Solo llega del servidor si el usuario está autorizado a verlo.
  TextColumn get contacto => text().nullable()();

  /// Para publicaciones ajenas, el servidor ya entrega la ubicación aproximada.
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  IntColumn get radioM => integer().withDefault(const Constant(1000))();
  TextColumn get estado => text().withDefault(const Constant('activa'))();
  IntColumn get urgencia => integer().nullable()();
  TextColumn get emergenciaId => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
  IntColumn get avales => integer().withDefault(const Constant(0))();
  BoolColumn get avaladoPorMi => boolean().withDefault(const Constant(false))();
  BoolColumn get esMia => boolean().withDefault(const Constant(false))();
  BoolColumn get pendiente => boolean().withDefault(const Constant(false))();
  DateTimeColumn get sincronizadoEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Directorio de emergencia (bomberos, SAMU, albergues…) para consultar sin red.
@DataClassName('RecursoLocal')
class RecursosEmergencia extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  TextColumn get tipo => text()();
  TextColumn get telefono => text().nullable()();
  TextColumn get direccion => text().nullable()();
  TextColumn get zona => text().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  IntColumn get orden => integer().withDefault(const Constant(100))();
  DateTimeColumn get actualizadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Reportes SOS propios. Se crean siempre aquí primero (sirven sin red) y se
/// envían como publicación `emergencia_reporte` por la outbox.
@DataClassName('ReporteSosLocal')
class ReportesSos extends Table {
  TextColumn get id => text()(); // = client_id en el servidor
  TextColumn get autorId => text()();
  TextColumn get categoria => text()();
  TextColumn get descripcion => text().nullable()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  IntColumn get urgencia => integer().withDefault(const Constant(3))();
  TextColumn get emergenciaId => text().nullable()();

  /// pendiente | enviado | fallido
  TextColumn get estado => text().withDefault(const Constant('pendiente'))();
  TextColumn get publicacionId => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
  DateTimeColumn get enviadoEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Creaciones pendientes de enviar (publicaciones y SOS).
@DataClassName('OutboxItem')
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();

  /// Clave de idempotencia: el mismo valor viaja como `p_client_id`.
  TextColumn get opId => text().unique()();

  /// publicar | sos
  TextColumn get tipo => text()();
  TextColumn get entidadId => text().unique()();

  /// Solo se envía con la sesión de este usuario (no con la de otro que
  /// inicie sesión después en el mismo teléfono).
  TextColumn get autorId => text()();
  TextColumn get payload => text()(); // JSON
  /// pendiente | enviando | fallida
  TextColumn get estado => text().withDefault(const Constant('pendiente'))();
  IntColumn get intentos => integer().withDefault(const Constant(0))();
  DateTimeColumn get proximoIntentoEn => dateTime().nullable()();
  TextColumn get ultimoError => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
}

/// Acciones sobre publicaciones existentes: aval, respuesta, cambio de estado.
@DataClassName('AccionPendiente')
class AccionesPendientes extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get opId => text().unique()();

  /// aval | respuesta | estado
  TextColumn get tipo => text()();
  TextColumn get publicacionId => text()();
  TextColumn get autorId => text()();
  TextColumn get payload => text()(); // JSON
  TextColumn get estado => text().withDefault(const Constant('pendiente'))();
  IntColumn get intentos => integer().withDefault(const Constant(0))();
  DateTimeColumn get proximoIntentoEn => dateTime().nullable()();
  TextColumn get ultimoError => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
}

/// Mensajes Nearby (comunicación directa entre teléfonos, sin internet).
///
/// - `saliente`: SOS propio que su autor AUTORIZÓ compartir con cercanos. La
///   fila es esa autorización; `datos` ya está minimizado (zona aproximada,
///   sin teléfono ni fotos).
/// - `entrante`: SOS recibido de un teléfono conectado, ya validado. Nunca se
///   retransmite (v1 es solo directa).
///
/// Se borran al caducar (`expira_en`).
@DataClassName('MensajeNearbyFila')
class MensajesNearby extends Table {
  TextColumn get id => text()(); // uuid del mensaje
  TextColumn get direccion => text()(); // saliente | entrante
  TextColumn get tipo => text()(); // sos
  /// Id aleatorio del teléfono de origen (no es el usuario de Supabase).
  TextColumn get dispositivoOrigen => text()();
  TextColumn get datos => text()(); // JSON `d` validado
  TextColumn get reporteSosId => text().nullable()(); // solo saliente
  DateTimeColumn get creadoEn => dateTime()();
  DateTimeColumn get expiraEn => dateTime()();
  DateTimeColumn get recibidoEn => dateTime().nullable()(); // solo entrante

  @override
  Set<Column> get primaryKey => {id};
}

/// Estado de entrega de un mensaje saliente a CADA teléfono con el que se
/// conectó. Solo describe ese salto directo: «confirmado» significa que la
/// app Ayni del otro teléfono lo validó y guardó, no que haya llegado a
/// ayuda ni a nadie más.
@DataClassName('EntregaNearbyFila')
class EntregasNearby extends Table {
  TextColumn get mensajeId => text()();
  TextColumn get dispositivo => text()(); // id aleatorio del receptor
  /// pendiente | enviado | confirmado | rechazado
  TextColumn get estado => text()();
  IntColumn get intentos => integer().withDefault(const Constant(0))();
  DateTimeColumn get actualizadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {mensajeId, dispositivo};
}

/// «Mensajes sin internet» (flujo 11): las llaves privadas de este
/// teléfono. Una sola fila (`id = 1`). Nunca salen de esta base cifrada.
@DataClassName('IdentidadMensajeriaFila')
class IdentidadMensajeria extends Table {
  IntColumn get id => integer()();
  BlobColumn get privadaAcuerdo => blob()();
  BlobColumn get privadaFirma => blob()();
  DateTimeColumn get creadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Contactos de confianza: personas cuya llave pública se recibió en
/// persona (código QR o números comparados). Nada pasa por el servidor.
@DataClassName('ContactoConfianzaFila')
class ContactosConfianza extends Table {
  /// SHA-256 de la llave (64 hex).
  TextColumn get huella => text()();
  TextColumn get nombre => text()();

  /// Llave pública (base64url, 66 bytes).
  TextColumn get llave => text()();

  /// A qué «para» van sus sobres (16 hex).
  TextColumn get etiqueta => text()();

  /// qr | numeros
  TextColumn get verificadoCon => text()();
  DateTimeColumn get creadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {huella};
}

/// Mensajes que la persona ve: privados (con un contacto) y del barrio.
@DataClassName('MensajeChatFila')
class MensajesChat extends Table {
  TextColumn get id => text()(); // uuid
  /// privado | barrio
  TextColumn get canal => text()();

  /// Huella del contacto (solo privado).
  TextColumn get contacto => text().nullable()();

  /// saliente | entrante
  TextColumn get direccion => text()();

  /// Nombre que puso el autor (solo barrio entrante; sin verificar).
  TextColumn get autor => text().nullable()();
  TextColumn get texto => text()();
  DateTimeColumn get creadoEn => dateTime()();
  DateTimeColumn get expiraEn => dateTime()();

  /// Solo saliente: guardado | en_camino | entregado | caducado.
  TextColumn get estado => text().withDefault(const Constant('guardado'))();
  DateTimeColumn get entregadoEn => dateTime().nullable()();

  /// cercana | internet
  TextColumn get entregadoPor => text().nullable()();
  BoolColumn get leido => boolean().withDefault(const Constant(false))();
  DateTimeColumn get recibidoEn => dateTime().nullable()();

  /// Barrio: el mensaje firmado tal cual, para pasarlo a otros.
  TextColumn get firmado => text().nullable()();
  IntColumn get saltos => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Sobres sellados en tránsito: los propios (y recibos) que aún no llegan y
/// los de vecinos que este teléfono lleva. Solo se ve `para` (seudónimo).
@DataClassName('SobreTransitoFila')
class SobresTransito extends Table {
  TextColumn get id => text()();
  TextColumn get para => text()();

  /// JSON de [SobreSellado].
  TextColumn get sobre => text()();
  DateTimeColumn get expiraEn => dateTime()();

  /// Copias que este teléfono aún puede repartir («rocía y espera»).
  IntColumn get copias => integer()();

  /// Lo selló este teléfono (mensaje o recibo propio).
  BoolColumn get propio => boolean()();

  /// Id aleatorio de Nearby del teléfono que lo entregó (ajenos).
  TextColumn get recibidoDe => text().nullable()();

  /// Ya se dejó en Supabase.
  BoolColumn get subido => boolean().withDefault(const Constant(false))();
  DateTimeColumn get guardadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Ids ya vistos (sobres y barrio) para no aceptarlos dos veces.
@DataClassName('MensajeVistoFila')
class MensajesVistos extends Table {
  TextColumn get id => text()();
  DateTimeColumn get expiraEn => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A qué teléfonos cercanos se pasó cada sobre o mensaje del barrio
/// (confirmado con `ack`). Alimenta «Lo llevan 2 vecinos».
@DataClassName('EntregaMensajeFila')
class EntregasMensajes extends Table {
  TextColumn get itemId => text()();
  TextColumn get dispositivo => text()();

  /// portador | destinatario | vecino
  TextColumn get rol => text()();
  DateTimeColumn get en => dateTime()();

  @override
  Set<Column> get primaryKey => {itemId, dispositivo};
}

/// Estado del motor de sincronización (clave/valor): última sincronización,
/// última conectividad comprobada, emergencia conocida, ubicación de referencia.
@DataClassName('SyncEstadoFila')
class SyncEstado extends Table {
  /// Uno de [DatoSync]; nunca credenciales (la sesión la guarda supabase_flutter).
  TextColumn get nombre => text()();
  TextColumn get valor => text()();
  DateTimeColumn get actualizadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {nombre};
}

/// Lo único que se guarda en `sync_estado`. Una lista cerrada impide que
/// alguien guarde aquí tokens o claves "por comodidad".
enum DatoSync {
  /// ISO-8601 de la última sincronización completa.
  ultimaSync,

  /// ISO-8601 de la última vez que Supabase respondió.
  ultimoContacto,

  /// JSON de la emergencia declarada conocida (o ausente).
  emergencia,

  /// ISO-8601 de cuándo se consultó la emergencia por última vez.
  emergenciaConsultadaEn,

  /// JSON {lat,lng,fuente,precision,en} de la zona usada para descargar
  /// publicaciones. Solo en este teléfono (nunca en el perfil remoto).
  ubicacionRef,

  /// Radio de búsqueda elegido (metros).
  radioBusqueda,

  /// Id aleatorio (32 hex) de este teléfono para Nearby. No identifica al
  /// usuario y no se envía a Supabase.
  idDispositivoNearby,

  /// ISO-8601 de cuándo la persona aceptó la explicación de Nearby. Sin
  /// este dato Nearby no se activa con un toque (ver ActivacionNearby).
  nearbyConsentido,

  /// «1» si este teléfono lleva sobres sellados de vecinos (flujo 11).
  mensajesLlevar,

  /// «1» si sube a Supabase los sobres de vecinos que lleva.
  mensajesCompartirInternet,

  /// «0» si sigue llevando mensajes con poca batería (por defecto, no).
  mensajesCuidarBateria,

  /// JSON del último «Volvió el internet» (lo enviado y lo entregado).
  mensajesResumen,

  /// Nombre corto con que la persona firma en el barrio y se presenta
  /// («Carlos M.»). Se guarda para tenerlo sin internet.
  mensajesNombre,
}

/// Base local principal (comunidad + cola offline). Cifrada con
/// SQLite3MultipleCiphers. Los datos de "Mi familia" NO están aquí: viven en
/// otra base con otra clave (ver features/familia).
@DriftDatabase(
  tables: [
    Publicaciones,
    RecursosEmergencia,
    ReportesSos,
    Outbox,
    AccionesPendientes,
    SyncEstado,
    MensajesNearby,
    EntregasNearby,
    IdentidadMensajeria,
    ContactosConfianza,
    MensajesChat,
    SobresTransito,
    MensajesVistos,
    EntregasMensajes,
  ],
)
class AyniDatabase extends _$AyniDatabase {
  AyniDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'create index outbox_estado_idx on outbox (estado, proximo_intento_en)',
      );
      await customStatement(
        'create index acciones_estado_idx on acciones_pendientes (estado, proximo_intento_en)',
      );
      await _indicesNearby();
      await _indicesMensajes();
    },
    onUpgrade: (m, desde, hasta) async {
      if (desde < 2) {
        await m.createTable(mensajesNearby);
        await m.createTable(entregasNearby);
        await _indicesNearby();
      }
      if (desde < 3) {
        await m.createTable(identidadMensajeria);
        await m.createTable(contactosConfianza);
        await m.createTable(mensajesChat);
        await m.createTable(sobresTransito);
        await m.createTable(mensajesVistos);
        await m.createTable(entregasMensajes);
        await _indicesMensajes();
      }
    },
  );

  Future<void> _indicesNearby() => customStatement(
    'create index mensajes_nearby_expira_idx on mensajes_nearby (expira_en)',
  );

  Future<void> _indicesMensajes() async {
    await customStatement(
      'create index mensajes_chat_canal_idx on mensajes_chat '
      '(canal, contacto, creado_en)',
    );
    await customStatement(
      'create index sobres_transito_para_idx on sobres_transito (para)',
    );
    await customStatement(
      'create index mensajes_vistos_expira_idx on mensajes_vistos (expira_en)',
    );
  }

  // ---- sync_estado -------------------------------------------------------

  Future<String?> leerEstado(DatoSync dato) async {
    final fila = await (select(
      syncEstado,
    )..where((t) => t.nombre.equals(dato.name))).getSingleOrNull();
    return fila?.valor;
  }

  Future<void> guardarEstado(DatoSync dato, String valor, DateTime ahora) =>
      into(syncEstado).insertOnConflictUpdate(
        SyncEstadoCompanion.insert(
          nombre: dato.name,
          valor: valor,
          actualizadoEn: ahora,
        ),
      );

  Future<void> borrarEstado(DatoSync dato) =>
      (delete(syncEstado)..where((t) => t.nombre.equals(dato.name))).go();

  // ---- contadores observables -------------------------------------------

  Stream<int> vigilarPendientes() => customSelect(
    "select (select count(*) from outbox where estado <> 'fallida') + "
    "(select count(*) from acciones_pendientes where estado <> 'fallida') as n",
    readsFrom: {outbox, accionesPendientes},
  ).watchSingle().map((r) => r.read<int>('n'));

  /// SOS creados en este teléfono que aún no llegan al servidor. Mientras
  /// haya alguno la sync no se espacia para ahorrar batería.
  Stream<int> vigilarSosPendientes() => customSelect(
    "select count(*) as n from outbox where tipo = 'sos' and estado <> 'fallida'",
    readsFrom: {outbox},
  ).watchSingle().map((r) => r.read<int>('n'));

  Stream<int> vigilarFallidas() => customSelect(
    "select (select count(*) from outbox where estado = 'fallida') + "
    "(select count(*) from acciones_pendientes where estado = 'fallida') as n",
    readsFrom: {outbox, accionesPendientes},
  ).watchSingle().map((r) => r.read<int>('n'));
}

/// Abre la base principal cifrada en [archivo], con la clave guardada en
/// [almacen]. Si la clave se perdió, la base anterior (ilegible) se recrea.
Future<({AyniDatabase db, bool reiniciada})> abrirAyniDatabase({
  required File archivo,
  required AlmacenClaves almacen,
}) async {
  final r = await obtenerClave(
    almacen: almacen,
    nombreClave: 'ayni.bd.principal.v1',
    archivo: archivo,
  );
  final db = AyniDatabase(abrirEjecutorCifrado(archivo, r.clave));
  // Fuerza la apertura ahora para fallar aquí y no en la primera pantalla.
  await db.customSelect('select 1').get();
  return (db: db, reiniciada: r.reiniciada);
}
