import 'dart:io';

import 'package:ayni_app/features/familia/data/familia_database.dart';
import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/almacen_claves_memoria.dart';
import '../helpers/familia_v2.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FamiliaDatabase db;
  late FamiliaRepository repo;
  var ahora = DateTime.utc(2026, 11, 8, 10);

  setUp(() {
    ahora = DateTime.utc(2026, 11, 8, 10);
    db = FamiliaDatabase(NativeDatabase.memory());
    repo = FamiliaRepository(db, reloj: () => ahora);
  });
  tearDown(() => db.close());

  Future<String> abuela() async {
    final id = await repo.agregarMiembro(
      nombre: 'Rosa',
      anioNacimiento: 1954,
      condicionesMedicas: 'diabetes',
    );
    await repo.guardarPerfilBusqueda(
      miembroId: id,
      senasParticulares: 'Usa bastón',
      autorizados: CampoCompartible.values.toSet(),
    );
    return id;
  }

  test('crea el aviso en borrador con la ficha exacta y registra el '
      'consentimiento', () async {
    final id = await abuela();
    final s = await repo.crearSolicitud(
      miembroId: id,
      campos: {CampoCompartible.nombre, CampoCompartible.senasParticulares},
    );
    expect(s.estado, 'borrador');
    expect(FamiliaRepository.fichaDe(s), {
      'nombre': 'Rosa',
      'senasParticulares': 'Usa bastón',
    });
    final aut = await repo.autorizaciones(id);
    expect(aut, hasLength(1));
    expect(aut.single.id, s.autorizacionId);
    expect(aut.single.finalidad, 'aviso_busqueda');
    expect(aut.single.campos, 'nombre,senasParticulares');
    expect(aut.single.otorgadaEn.toUtc(), ahora);
    expect(aut.single.revocadaEn, isNull);
  });

  test(
    'la ficha es una foto: cambiar el perfil después no la altera',
    () async {
      final id = await abuela();
      final s = await repo.crearSolicitud(
        miembroId: id,
        campos: {CampoCompartible.senasParticulares},
      );
      await repo.guardarPerfilBusqueda(
        miembroId: id,
        senasParticulares: 'Otra cosa',
      );
      final guardada = await repo.solicitudAbierta(id);
      expect(FamiliaRepository.fichaDe(guardada!), {
        'senasParticulares': 'Usa bastón',
      });
      expect(guardada.id, s.id);
    },
  );

  test('nunca admite datos médicos en un aviso', () async {
    final id = await abuela();
    expect(
      () => repo.crearSolicitud(
        miembroId: id,
        campos: {CampoCompartible.nombre, CampoCompartible.condicionesMedicas},
      ),
      throwsArgumentError,
    );
    expect(await repo.autorizaciones(id), isEmpty);
  });

  test('no publica el nombre de un menor, pero sí sus señas', () async {
    final id = await repo.agregarMiembro(nombre: 'Luis', anioNacimiento: 2018);
    await repo.guardarPerfilBusqueda(miembroId: id, ropaHabitual: 'Polo azul');
    expect(
      () =>
          repo.crearSolicitud(miembroId: id, campos: {CampoCompartible.nombre}),
      throwsArgumentError,
    );
    final s = await repo.crearSolicitud(
      miembroId: id,
      campos: {CampoCompartible.edad, CampoCompartible.ropaHabitual},
    );
    expect(FamiliaRepository.fichaDe(s), {
      'edad': 8,
      'ropaHabitual': 'Polo azul',
    });
  });

  test('ficha vacía o integrante inexistente: error', () async {
    final id = await repo.agregarMiembro(nombre: 'Ana');
    expect(
      () => repo.crearSolicitud(
        miembroId: id,
        campos: {CampoCompartible.ropaHabitual},
      ),
      throwsArgumentError,
    );
    expect(
      () => repo.crearSolicitud(
        miembroId: 'no-existe',
        campos: {CampoCompartible.nombre},
      ),
      throwsArgumentError,
    );
  });

  test('un solo aviso abierto por integrante', () async {
    final id = await abuela();
    await repo.crearSolicitud(miembroId: id, campos: {CampoCompartible.nombre});
    expect(
      () =>
          repo.crearSolicitud(miembroId: id, campos: {CampoCompartible.nombre}),
      throwsStateError,
    );
  });

  test('activar, cerrar (encontrada) y revocar; cerrar dos veces no cambia '
      'nada', () async {
    final id = await abuela();
    final s = await repo.crearSolicitud(
      miembroId: id,
      campos: {CampoCompartible.nombre},
    );
    await repo.vincularPublicacion(s.id, 'pub-1');
    final activa = await repo.solicitudAbierta(id);
    expect(activa!.estado, 'activa');
    expect(activa.publicacionId, 'pub-1');

    ahora = ahora.add(const Duration(hours: 3));
    await repo.cerrarSolicitud(s.id, encontrada: true);
    expect(await repo.solicitudAbierta(id), isNull);
    final cerrada = await (db.select(
      db.solicitudesBusqueda,
    )..where((t) => t.id.equals(s.id))).getSingle();
    expect(cerrada.estado, 'encontrada');
    expect(cerrada.cerradaEn!.toUtc(), ahora);
    expect((await repo.autorizaciones(id)).single.revocadaEn!.toUtc(), ahora);

    final antes = ahora;
    ahora = ahora.add(const Duration(hours: 1));
    await repo.cerrarSolicitud(s.id, encontrada: false);
    final igual = await (db.select(
      db.solicitudesBusqueda,
    )..where((t) => t.id.equals(s.id))).getSingle();
    expect(igual.estado, 'encontrada');
    expect(igual.cerradaEn!.toUtc(), antes);

    // Cerrado el anterior, se puede abrir otro.
    final otro = await repo.crearSolicitud(
      miembroId: id,
      campos: {CampoCompartible.nombre},
    );
    expect(otro.id, isNot(s.id));
  });

  test('cancelar un borrador lo marca cancelada', () async {
    final id = await abuela();
    final s = await repo.crearSolicitud(
      miembroId: id,
      campos: {CampoCompartible.nombre},
    );
    await repo.cerrarSolicitud(s.id, encontrada: false);
    final c = await (db.select(
      db.solicitudesBusqueda,
    )..where((t) => t.id.equals(s.id))).getSingle();
    expect(c.estado, 'cancelada');
  });

  test('eliminar al integrante borra sus avisos y autorizaciones', () async {
    final id = await abuela();
    await repo.crearSolicitud(miembroId: id, campos: {CampoCompartible.nombre});
    await repo.eliminarMiembro(id);
    expect(await db.select(db.solicitudesBusqueda).get(), isEmpty);
    expect(await db.select(db.autorizacionesCompartir).get(), isEmpty);
  });

  group('migración v1 → v3 sobre el archivo CIFRADO', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('ayni_fam_mig'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('conserva los datos de v1 y crea las tablas nuevas', () async {
      final archivo = File('${dir.path}/familia.db');
      final almacen = AlmacenClavesMemoria();
      // 1) Base v2 recién creada → se lleva a la forma exacta de v1
      //    (v2 solo AÑADE dos tablas) y se marca user_version = 1.
      final r1 = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
      final id = await FamiliaRepository(r1.db)
          .agregarMiembro(nombre: 'Rosa', condicionesMedicas: 'diabetes');
      await r1.db.customStatement('DROP TABLE solicitudes_busqueda');
      await r1.db.customStatement('DROP TABLE autorizaciones_compartir');
      await quitarV3(r1.db);
      await r1.db.customStatement('PRAGMA user_version = 1');
      await r1.db.close();

      // 2) Reabrir con la app actual: onUpgrade(1→4).
      final r2 = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
      addTearDown(r2.db.close);
      final repo2 = FamiliaRepository(r2.db);
      final m = await repo2.miembro(id);
      expect(m!.nombre, 'Rosa');
      expect(m.condicionesMedicas, 'diabetes');
      final v = await r2.db.customSelect('PRAGMA user_version').getSingle();
      expect(v.read<int>('user_version'), 4);
      final s = await repo2.crearSolicitud(
        miembroId: id,
        campos: {CampoCompartible.nombre},
      );
      expect(s.estado, 'borrador');
      // Sigue cifrada: la cabecera no es la de SQLite en claro.
      expect(
        String.fromCharCodes(archivo.readAsBytesSync().take(15)),
        isNot('SQLite format 3'),
      );
    });
  });

  test('la base de la familia no comparte tablas con la principal', () {
    final nombres = db.allTables.map((t) => t.actualTableName).toSet();
    expect(nombres, {
      'familia_miembros',
      'contactos_emergencia',
      'perfiles_busqueda',
      'solicitudes_busqueda',
      'autorizaciones_compartir',
      'fotos_familiares',
      'muestras_rostro',
      'ajustes_rostro',
    });
  });
}
