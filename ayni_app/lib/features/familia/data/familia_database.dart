import 'dart:io';

import 'package:drift/drift.dart';

import '../../../core/db/cifrado.dart';

part 'familia_database.g.dart';

/// Integrantes del hogar. Datos sensibles (salud incluida): viven SOLO en
/// este dispositivo, en una base cifrada propia con una clave propia.
@DataClassName('Miembro')
class FamiliaMiembros extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text().withLength(min: 1, max: 80)();
  TextColumn get parentesco => text().nullable()();
  IntColumn get anioNacimiento => integer().nullable()();
  TextColumn get grupoSanguineo => text().nullable()();
  TextColumn get condicionesMedicas => text().nullable()();
  TextColumn get medicacion => text().nullable()();
  TextColumn get notas => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
  DateTimeColumn get actualizadoEn => dateTime()();

  // ---- v3 -----------------------------------------------------------------
  /// Fecha exacta, si se conoce. [anioNacimiento] se sigue llenando (con el
  /// año de esta fecha o el calculado desde la edad aproximada) para que el
  /// código y los datos de v1/v2 sigan funcionando.
  DateTimeColumn get fechaNacimiento => dateTime().nullable()();

  /// true = [anioNacimiento] viene de una edad aproximada, no de una fecha.
  BoolColumn get nacimientoAproximado =>
      boolean().withDefault(const Constant(false))();

  /// Contacto del hogar: `telefono` | `familiar` | `ninguno` (null = sin
  /// elegir, registros anteriores a v3).
  TextColumn get contactoTipo => text().nullable()();
  TextColumn get contactoTelefono => text().nullable()();

  /// Otro integrante responsable (sin FK: al borrar ese integrante se limpia
  /// esta referencia en [FamiliaRepository.eliminarMiembro]).
  TextColumn get contactoMiembroId => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Foto de referencia de un integrante. Va DENTRO de la base cifrada (no
/// como archivo suelto): queda protegida con la misma clave y se borra con
/// el integrante o con «Borrar todo». Tabla aparte para que las listas no
/// carguen las imágenes.
@DataClassName('FotoFamiliar')
class FotosFamiliares extends Table {
  TextColumn get miembroId =>
      text().references(FamiliaMiembros, #id, onDelete: KeyAction.cascade)();
  BlobColumn get bytes => blob()();
  DateTimeColumn get actualizadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {miembroId};
}

/// Contactos de emergencia; `miembroId` nulo = contacto de todo el hogar.
@DataClassName('ContactoEmergencia')
class ContactosEmergencia extends Table {
  TextColumn get id => text()();
  TextColumn get miembroId => text().nullable().references(
    FamiliaMiembros,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get nombre => text().withLength(min: 1, max: 80)();
  TextColumn get telefono => text().withLength(min: 3, max: 30)();
  TextColumn get relacion => text().nullable()();
  IntColumn get prioridad => integer().withDefault(const Constant(1))();
  DateTimeColumn get creadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Datos que ayudarían a encontrar a un integrante si se pierde.
/// [camposAutorizados] lista (separada por comas) lo que el usuario permitió
/// incluir en una alerta compartida; todo lo demás nunca sale del teléfono.
@DataClassName('PerfilBusqueda')
class PerfilesBusqueda extends Table {
  TextColumn get miembroId =>
      text().references(FamiliaMiembros, #id, onDelete: KeyAction.cascade)();
  TextColumn get descripcionFisica => text().nullable()();
  IntColumn get estaturaCm => integer().nullable()();
  TextColumn get senasParticulares => text().nullable()();
  TextColumn get ropaHabitual => text().nullable()();
  TextColumn get lugaresFrecuentes => text().nullable()();
  TextColumn get camposAutorizados =>
      text().withDefault(const Constant('nombre'))();
  DateTimeColumn get actualizadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {miembroId};
}

/// Aviso de búsqueda de un integrante desaparecido.
/// estado: borrador → activa → encontrada | cancelada.
/// [fichaJson] es la copia EXACTA de lo que se autorizó a publicar en el
/// momento de activar (no se recalcula si luego cambia el perfil).
/// [publicacionId] es el `client_id` de la publicación/SOS en la base
/// principal; aquí no hay ninguna otra referencia a la red.
@DataClassName('SolicitudBusqueda')
class SolicitudesBusqueda extends Table {
  TextColumn get id => text()();
  TextColumn get miembroId =>
      text().references(FamiliaMiembros, #id, onDelete: KeyAction.cascade)();
  TextColumn get estado => text().withDefault(const Constant('borrador'))();
  TextColumn get fichaJson => text()();
  TextColumn get autorizacionId => text()();
  TextColumn get publicacionId => text().nullable()();
  DateTimeColumn get creadaEn => dateTime()();
  DateTimeColumn get cerradaEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Registro de consentimiento: qué campos autorizó compartir el usuario,
/// para qué finalidad y cuándo; [revocadaEn] se fija al cerrar el aviso.
@DataClassName('AutorizacionCompartir')
class AutorizacionesCompartir extends Table {
  TextColumn get id => text()();
  TextColumn get miembroId =>
      text().references(FamiliaMiembros, #id, onDelete: KeyAction.cascade)();
  TextColumn get finalidad => text()();
  TextColumn get campos => text()();
  DateTimeColumn get otorgadaEn => dateTime()();
  DateTimeColumn get revocadaEn => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Muestras del rostro para el reconocimiento facial (128 números cada una,
/// `float32` little-endian). Son datos biométricos: viven solo en esta base
/// cifrada, no se sincronizan, no salen por Red cercana ni se publican, y
/// nunca se guarda la foto. `miembroId` nulo = el rostro de quien usa el
/// teléfono («Mi rostro»).
@DataClassName('MuestraRostro')
class MuestrasRostro extends Table {
  TextColumn get id => text()();
  TextColumn get miembroId => text().nullable().references(
    FamiliaMiembros,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Modelo que calculó el vector: los de modelos distintos no se comparan.
  TextColumn get modelo => text()();
  BlobColumn get vector => blob()();
  DateTimeColumn get creadaEn => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Interruptor del reconocimiento facial: viene apagado y solo se enciende
/// con el consentimiento de la pantalla «Activar». Una sola fila (id 1); sin
/// fila = apagado.
@DataClassName('AjusteRostro')
class AjustesRostro extends Table {
  IntColumn get id => integer()();
  IntColumn get versionConsentimiento => integer()();
  DateTimeColumn get activadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Campos que el usuario puede autorizar para una alerta de búsqueda.
/// Los datos médicos se autorizan explícitamente, nunca por defecto.
enum CampoCompartible {
  nombre,
  edad,
  descripcionFisica,
  estatura,
  senasParticulares,
  ropaHabitual,
  lugaresFrecuentes,
  condicionesMedicas,
}

@DriftDatabase(
  tables: [
    FamiliaMiembros,
    ContactosEmergencia,
    PerfilesBusqueda,
    SolicitudesBusqueda,
    AutorizacionesCompartir,
    FotosFamiliares,
    MuestrasRostro,
    AjustesRostro,
  ],
)
class FamiliaDatabase extends _$FamiliaDatabase {
  FamiliaDatabase(super.e);

  /// v1: miembros, contactos y perfiles de búsqueda.
  /// v2: + solicitudes_busqueda y autorizaciones_compartir (solo tablas
  ///     nuevas; los datos de v1 no se tocan).
  /// v3: + columnas de nacimiento exacto/aproximado y contacto del hogar en
  ///     familia_miembros (todas opcionales) y tabla fotos_familiares.
  /// v4: + muestras_rostro y ajustes_rostro (reconocimiento facial; solo
  ///     tablas nuevas, vacías y con el interruptor apagado).
  /// Bajada de versión NO soportada: un APK con v1 no abre una base v2
  /// (drift lanza al no saber migrar 2→1). Para volver atrás hay que usar
  /// «Borrar todo» en Mi familia, que destruye archivo y clave.
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(solicitudesBusqueda);
        await m.createTable(autorizacionesCompartir);
      }
      if (from < 3) {
        final t = familiaMiembros;
        await m.addColumn(t, t.fechaNacimiento);
        await m.addColumn(t, t.nacimientoAproximado);
        await m.addColumn(t, t.contactoTipo);
        await m.addColumn(t, t.contactoTelefono);
        await m.addColumn(t, t.contactoMiembroId);
        await m.createTable(fotosFamiliares);
      }
      if (from < 4) {
        await m.createTable(muestrasRostro);
        await m.createTable(ajustesRostro);
      }
    },
  );
}

const nombreClaveFamilia = 'ayni.bd.familia.v1';

/// Abre "Mi familia" cifrada con su propia clave (distinta de la principal).
Future<({FamiliaDatabase db, bool reiniciada})> abrirFamiliaDatabase({
  required File archivo,
  required AlmacenClaves almacen,
}) async {
  final r = await obtenerClave(
    almacen: almacen,
    nombreClave: nombreClaveFamilia,
    archivo: archivo,
  );
  final db = FamiliaDatabase(abrirEjecutorCifrado(archivo, r.clave));
  await db.customSelect('select 1').get();
  return (db: db, reiniciada: r.reiniciada);
}
