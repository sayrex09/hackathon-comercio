import 'dart:io';

import 'package:ayni_app/features/familia/data/familia_database.dart';
import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/almacen_claves_memoria.dart';
import '../helpers/familia_v2.dart';

/// Formulario «Agregar / Editar familiar» a nivel de repositorio: validación,
/// nacimiento exacto o aproximado, contacto del hogar, foto y migración v3.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late FamiliaDatabase db;
  late FamiliaRepository repo;
  final hoy = DateTime(2026, 11, 8, 10);

  setUp(() {
    db = FamiliaDatabase(NativeDatabase.memory());
    repo = FamiliaRepository(db, reloj: () => hoy);
  });
  tearDown(() => db.close());

  Uint8List bytesFoto(int n, [int relleno = 7]) =>
      Uint8List.fromList(List.filled(n, relleno));

  test(
    'crea con fecha exacta: nombre sin espacios de más, año y edad',
    () async {
      final id = await repo.guardarFamiliar(
        DatosFamiliar(
          nombre: '  Ana    María  ',
          parentesco: 'Hijo/a',
          fechaNacimiento: DateTime(2015, 12, 25),
        ),
      );
      final m = (await repo.miembro(id))!;
      expect(m.nombre, 'Ana María');
      expect(m.parentesco, 'Hijo/a');
      expect(m.fechaNacimiento, DateTime(2015, 12, 25));
      expect(m.anioNacimiento, 2015, reason: 'compatibilidad v1/v2');
      expect(m.nacimientoAproximado, isFalse);
      // 25/12 aún no llega en noviembre: 10, no 11.
      expect(FamiliaRepository.edadEn(m, hoy), 10);
    },
  );

  test(
    'edad aproximada: guarda el año calculado y lo marca aproximado',
    () async {
      final id = await repo.guardarFamiliar(
        const DatosFamiliar(
          nombre: 'Abuelo Juan',
          parentesco: 'Abuelo/a',
          edadAproximada: 70,
        ),
      );
      final m = (await repo.miembro(id))!;
      expect(m.fechaNacimiento, isNull);
      expect(m.anioNacimiento, 1956);
      expect(m.nacimientoAproximado, isTrue);
      expect(repo.edadDe(m), 70);
    },
  );

  test('solo el año: lo guarda tal cual y NO lo marca aproximado', () async {
    final id = await repo.guardarFamiliar(
      const DatosFamiliar(
        nombre: 'Tía Rosa',
        parentesco: 'Otro',
        anioNacimiento: 1980,
      ),
    );
    final m = (await repo.miembro(id))!;
    expect(m.fechaNacimiento, isNull);
    expect(m.anioNacimiento, 1980);
    expect(m.nacimientoAproximado, isFalse);
    expect(repo.edadDe(m), 46);
    for (final malo in [1899, 2027]) {
      await expectLater(
        repo.guardarFamiliar(
          DatosFamiliar(
            nombre: 'Tía Rosa',
            parentesco: 'Otro',
            anioNacimiento: malo,
          ),
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => '${e.message}',
            'mensaje',
            contains('año entre'),
          ),
        ),
      );
    }
  });

  test('nacimiento opcional: sin fecha ni edad también se guarda', () async {
    final id = await repo.guardarFamiliar(
      const DatosFamiliar(nombre: 'Luz', parentesco: 'Otro'),
    );
    final m = (await repo.miembro(id))!;
    expect(m.anioNacimiento, isNull);
    expect(m.fechaNacimiento, isNull);
  });

  group('validaciones (no guarda nada si algo falla)', () {
    Future<void> falla(DatosFamiliar d, String parte) async {
      await expectLater(
        repo.guardarFamiliar(d),
        throwsA(
          isA<ArgumentError>().having(
            (e) => '${e.message}',
            'mensaje',
            contains(parte),
          ),
        ),
      );
      expect(await repo.miembros(), isEmpty);
    }

    test('nombre', () async {
      await falla(
        const DatosFamiliar(nombre: '   ', parentesco: 'Padre'),
        'nombre',
      );
      await falla(
        const DatosFamiliar(nombre: 'A', parentesco: 'Padre'),
        'corto',
      );
      await falla(
        DatosFamiliar(nombre: 'x' * 81, parentesco: 'Padre'),
        'Máximo',
      );
    });
    test('parentesco obligatorio', () async {
      await falla(
        const DatosFamiliar(nombre: 'Rosa', parentesco: null),
        'parentesco',
      );
      await falla(
        const DatosFamiliar(nombre: 'Rosa', parentesco: '  '),
        'parentesco',
      );
    });
    test('fechas y edades imposibles', () async {
      await falla(
        DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          fechaNacimiento: DateTime(2026, 11, 9),
        ),
        'futura',
      );
      await falla(
        DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          fechaNacimiento: DateTime(1899, 1, 1),
        ),
        'antiguo',
      );
      await falla(
        const DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          edadAproximada: 121,
        ),
        'entre 0',
      );
      await falla(
        const DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          edadAproximada: -1,
        ),
        'entre 0',
      );
      // Hoy sí vale (recién nacido).
      expect(
        FamiliaRepository.errorNacimiento(
          fecha: DateTime(2026, 11, 8),
          hoy: hoy,
        ),
        isNull,
      );
    });
    test('contacto del hogar', () async {
      await falla(
        const DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          contacto: ContactoHogar.telefono,
          contactoTelefono: '12',
        ),
        'teléfono',
      );
      await falla(
        const DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          contacto: ContactoHogar.familiar,
        ),
        'familiar',
      );
    });
    test('foto demasiado pesada', () async {
      await falla(
        DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          fotoNueva: bytesFoto(maxBytesFoto + 1),
        ),
        'pesada',
      );
    });
  });

  test(
    'editar conserva el id, no duplica y no pisa el perfil de búsqueda',
    () async {
      final id = await repo.guardarFamiliar(
        const DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          edadAproximada: 60,
          descripcionFisica: 'Bajita',
          contacto: ContactoHogar.telefono,
          contactoTelefono: '987 654 321',
        ),
      );
      await repo.guardarPerfilBusquedaExtra(
        miembroId: id,
        estaturaCm: 150,
        ropaHabitual: 'Pollera azul',
        autorizados: {CampoCompartible.nombre, CampoCompartible.estatura},
      );
      // La extra no borra la descripción del formulario principal.
      expect((await repo.perfilBusqueda(id))!.descripcionFisica, 'Bajita');

      final id2 = await repo.guardarFamiliar(
        DatosFamiliar(
          nombre: 'Rosa Quispe',
          parentesco: 'Madre',
          fechaNacimiento: DateTime(1966, 3, 1),
          descripcionFisica: 'Bajita, cabello blanco',
          senasParticulares: 'Lunar en la mejilla',
          contacto: ContactoHogar.telefono,
          contactoTelefono: '987654321',
        ),
        id: id,
      );
      expect(id2, id);
      final todos = await repo.miembros();
      expect(todos, hasLength(1));
      final m = todos.single;
      expect(m.nombre, 'Rosa Quispe');
      expect(m.nacimientoAproximado, isFalse);
      expect(m.anioNacimiento, 1966);
      expect(m.contactoTipo, 'telefono');
      expect(m.contactoTelefono, '987654321');
      final p = (await repo.perfilBusqueda(id))!;
      expect(p.descripcionFisica, 'Bajita, cabello blanco');
      expect(p.senasParticulares, 'Lunar en la mejilla');
      expect(p.estaturaCm, 150);
      expect(p.ropaHabitual, 'Pollera azul');
      expect(p.camposAutorizados, contains('estatura'));
    },
  );

  test('«Sin contacto» descarta un teléfono anterior', () async {
    final id = await repo.guardarFamiliar(
      const DatosFamiliar(
        nombre: 'Rosa',
        parentesco: 'Madre',
        contacto: ContactoHogar.telefono,
        contactoTelefono: '987654321',
      ),
    );
    await repo.guardarFamiliar(
      const DatosFamiliar(
        nombre: 'Rosa',
        parentesco: 'Madre',
        contacto: ContactoHogar.ninguno,
        contactoTelefono: '987654321',
      ),
      id: id,
    );
    final m = (await repo.miembro(id))!;
    expect(m.contactoTipo, 'ninguno');
    expect(m.contactoTelefono, isNull);
  });

  test('editar un integrante que ya no existe falla sin crearlo', () async {
    await expectLater(
      repo.guardarFamiliar(
        const DatosFamiliar(nombre: 'Rosa', parentesco: 'Madre'),
        id: 'no-existe',
      ),
      throwsArgumentError,
    );
    expect(await repo.miembros(), isEmpty);
  });

  test(
    'foto: guardar, reemplazar, quitar y borrar con el integrante',
    () async {
      final id = await repo.guardarFamiliar(
        DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          fotoNueva: bytesFoto(10, 1),
        ),
      );
      expect(await repo.foto(id), bytesFoto(10, 1));
      // Editar sin tocar la foto la conserva.
      await repo.guardarFamiliar(
        const DatosFamiliar(nombre: 'Rosa', parentesco: 'Madre'),
        id: id,
      );
      expect(await repo.foto(id), bytesFoto(10, 1));
      await repo.guardarFamiliar(
        DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          fotoNueva: bytesFoto(5, 2),
        ),
        id: id,
      );
      expect(await repo.foto(id), bytesFoto(5, 2));
      await repo.guardarFamiliar(
        const DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          quitarFoto: true,
        ),
        id: id,
      );
      expect(await repo.foto(id), isNull);

      await repo.guardarFamiliar(
        DatosFamiliar(
          nombre: 'Rosa',
          parentesco: 'Madre',
          fotoNueva: bytesFoto(5, 3),
        ),
        id: id,
      );
      await repo.eliminarMiembro(id);
      expect(await db.select(db.fotosFamiliares).get(), isEmpty);
    },
  );

  test('la foto y el teléfono del hogar nunca entran en una ficha', () async {
    final id = await repo.guardarFamiliar(
      DatosFamiliar(
        nombre: 'Rosa',
        parentesco: 'Madre',
        edadAproximada: 70,
        descripcionFisica: 'Bajita',
        contacto: ContactoHogar.telefono,
        contactoTelefono: '987654321',
        fotoNueva: bytesFoto(10),
      ),
    );
    final ficha = await repo.fichaCon(id, CampoCompartible.values.toSet());
    expect(
      ficha.keys.toSet().difference(
        CampoCompartible.values.map((c) => c.name).toSet(),
      ),
      isEmpty,
    );
    expect(ficha.values.join(' '), isNot(contains('987654321')));
    expect(ficha.containsKey('parentesco'), isFalse);
  });

  group('contacto «Otro familiar»', () {
    test('no puede ser él mismo ni formar un círculo', () async {
      final a = await repo.guardarFamiliar(
        const DatosFamiliar(nombre: 'Ana', parentesco: 'Madre'),
      );
      await expectLater(
        repo.guardarFamiliar(
          DatosFamiliar(
            nombre: 'Ana',
            parentesco: 'Madre',
            contacto: ContactoHogar.familiar,
            contactoMiembroId: a,
          ),
          id: a,
        ),
        throwsArgumentError,
      );
      final b = await repo.guardarFamiliar(
        DatosFamiliar(
          nombre: 'Beto',
          parentesco: 'Hijo/a',
          contacto: ContactoHogar.familiar,
          contactoMiembroId: a,
        ),
      );
      expect((await repo.miembro(b))!.contactoMiembroId, a);
      // A → B cuando B → A: rechazado.
      await expectLater(
        repo.guardarFamiliar(
          DatosFamiliar(
            nombre: 'Ana',
            parentesco: 'Madre',
            contacto: ContactoHogar.familiar,
            contactoMiembroId: b,
          ),
          id: a,
        ),
        throwsA(
          isA<ArgumentError>().having(
            (e) => '${e.message}',
            'm',
            contains('Beto'),
          ),
        ),
      );
      expect((await repo.miembro(a))!.contactoMiembroId, isNull);
    });

    test('al borrar al responsable, el otro queda «sin elegir»', () async {
      final a = await repo.guardarFamiliar(
        const DatosFamiliar(nombre: 'Ana', parentesco: 'Madre'),
      );
      final b = await repo.guardarFamiliar(
        DatosFamiliar(
          nombre: 'Beto',
          parentesco: 'Hijo/a',
          contacto: ContactoHogar.familiar,
          contactoMiembroId: a,
        ),
      );
      await repo.eliminarMiembro(a);
      final mb = (await repo.miembro(b))!;
      expect(mb.contactoMiembroId, isNull);
      expect(mb.contactoTipo, isNull);
    });
  });

  test('posible duplicado sin distinguir mayúsculas ni espacios', () async {
    final id = await repo.guardarFamiliar(
      const DatosFamiliar(nombre: 'Rosa Quispe', parentesco: 'Madre'),
    );
    expect((await repo.posibleDuplicado('  rosa   QUISPE '))?.id, id);
    expect(await repo.posibleDuplicado('Rosa Quispe', excluirId: id), isNull);
    expect(await repo.posibleDuplicado('Rosa'), isNull);
  });

  group('archivo cifrado (sqlite3mc)', () {
    late Directory dir;
    late File archivo;
    late AlmacenClavesMemoria almacen;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('ayni_fam_form');
      archivo = File('${dir.path}/familia.db');
      almacen = AlmacenClavesMemoria();
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test(
      'foto y datos nuevos no están en claro y se recuperan al reabrir',
      () async {
        // Marca reconocible dentro de la «foto».
        final marca = 'FOTOSECRETAXYZ'.codeUnits;
        final foto = Uint8List.fromList([
          for (var i = 0; i < 200; i++) ...marca,
        ]);
        final r1 = await abrirFamiliaDatabase(
          archivo: archivo,
          almacen: almacen,
        );
        final id = await FamiliaRepository(r1.db).guardarFamiliar(
          DatosFamiliar(
            nombre: 'NombreSecretoXYZ',
            parentesco: 'Hijo/a',
            fechaNacimiento: DateTime(2015, 12, 25),
            senasParticulares: 'SenaSecretaXYZ',
            contacto: ContactoHogar.telefono,
            contactoTelefono: '987654321',
            fotoNueva: foto,
          ),
        );
        await r1.db.close();

        final crudo = String.fromCharCodes(archivo.readAsBytesSync());
        expect(crudo.startsWith('SQLite format 3'), isFalse);
        for (final s in [
          'FOTOSECRETAXYZ',
          'NombreSecretoXYZ',
          'SenaSecretaXYZ',
          '987654321',
        ]) {
          expect(crudo.contains(s), isFalse, reason: s);
        }

        // «Reiniciar la app»: abrir de nuevo con la misma clave guardada.
        final r2 = await abrirFamiliaDatabase(
          archivo: archivo,
          almacen: almacen,
        );
        addTearDown(r2.db.close);
        final repo2 = FamiliaRepository(r2.db);
        final m = (await repo2.miembro(id))!;
        expect(m.nombre, 'NombreSecretoXYZ');
        expect(m.fechaNacimiento, DateTime(2015, 12, 25));
        expect(m.contactoTelefono, '987654321');
        expect(await repo2.foto(id), foto);
        expect(
          (await repo2.perfilBusqueda(id))!.senasParticulares,
          'SenaSecretaXYZ',
        );
      },
    );

    test(
      'migración v2 → v3 conserva los datos y el archivo sigue cifrado',
      () async {
        final r1 = await abrirFamiliaDatabase(
          archivo: archivo,
          almacen: almacen,
        );
        final repo1 = FamiliaRepository(r1.db);
        final id = await repo1.agregarMiembro(
          nombre: 'Rosa',
          parentesco: 'Abuela',
          anioNacimiento: 1950,
          condicionesMedicas: 'diabetes',
        );
        await repo1.agregarContacto(
          miembroId: id,
          nombre: 'Juan',
          telefono: '987654321',
        );
        await repo1.guardarPerfilBusqueda(
          miembroId: id,
          descripcionFisica: 'Bajita',
        );
        await quitarV3(r1.db);
        await r1.db.customStatement('PRAGMA user_version = 2');
        await r1.db.close();

        final r2 = await abrirFamiliaDatabase(
          archivo: archivo,
          almacen: almacen,
        );
        addTearDown(r2.db.close);
        final v = await r2.db.customSelect('PRAGMA user_version').getSingle();
        expect(v.read<int>('user_version'), 3);
        final repo2 = FamiliaRepository(r2.db, reloj: () => hoy);
        final m = (await repo2.miembro(id))!;
        expect(m.nombre, 'Rosa');
        expect(
          m.parentesco,
          'Abuela',
          reason: 'el texto libre anterior se conserva',
        );
        expect(m.anioNacimiento, 1950);
        expect(m.condicionesMedicas, 'diabetes');
        expect(m.fechaNacimiento, isNull);
        expect(m.nacimientoAproximado, isFalse);
        expect(m.contactoTipo, isNull);
        expect(await repo2.contactos(miembroId: id), hasLength(1));
        expect((await repo2.perfilBusqueda(id))!.descripcionFisica, 'Bajita');
        expect(repo2.edadDe(m), 76);
        // Las columnas y la tabla nuevas funcionan tras migrar.
        await repo2.guardarFamiliar(
          DatosFamiliar(
            nombre: 'Rosa',
            parentesco: 'Abuela',
            edadAproximada: 76,
            fotoNueva: bytesFoto(4),
          ),
          id: id,
        );
        expect(await repo2.foto(id), bytesFoto(4));
        expect(
          String.fromCharCodes(archivo.readAsBytesSync().take(15)),
          isNot('SQLite format 3'),
        );
      },
    );
  });
}
