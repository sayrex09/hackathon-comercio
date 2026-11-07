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

  @override
  Set<Column> get primaryKey => {id};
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

@DriftDatabase(tables: [FamiliaMiembros, ContactosEmergencia, PerfilesBusqueda])
class FamiliaDatabase extends _$FamiliaDatabase {
  FamiliaDatabase(super.e);

  @override
  int get schemaVersion => 1;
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
