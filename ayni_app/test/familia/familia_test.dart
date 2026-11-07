import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/db/cifrado.dart';
import 'package:ayni_app/features/familia/data/familia_database.dart';
import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/almacen_claves_memoria.dart';

void main() {
  late Directory dir;
  late File archivo;
  late AlmacenClavesMemoria almacen;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ayni_fam');
    archivo = File('${dir.path}/familia.db');
    almacen = AlmacenClavesMemoria();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<FamiliaRepository> abrir() async {
    final r = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
    addTearDown(r.db.close);
    return FamiliaRepository(r.db, reloj: () => DateTime.utc(2026, 11, 7));
  }

  test('miembros, contactos y perfil persisten tras reabrir', () async {
    final r1 = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
    final repo1 = FamiliaRepository(r1.db);
    final id = await repo1.agregarMiembro(
      nombre: ' Rosa Quispe ',
      parentesco: 'abuela',
      anioNacimiento: 1950,
      condicionesMedicas: 'diabetes',
    );
    await repo1.agregarContacto(
      miembroId: id,
      nombre: 'Luis',
      telefono: '987 654-321',
    );
    await repo1.guardarPerfilBusqueda(
      miembroId: id,
      ropaHabitual: 'chompa roja',
    );
    await r1.db.close();

    final repo2 = await abrir();
    expect((await repo2.miembros()).single.nombre, 'Rosa Quispe');
    expect((await repo2.contactos(miembroId: id)).single.telefono, '987654321');
    expect((await repo2.perfilBusqueda(id))!.ropaHabitual, 'chompa roja');
  });

  test(
    'archivo cifrado: ni nombres ni datos médicos aparecen en claro',
    () async {
      final r1 = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
      await FamiliaRepository(r1.db).agregarMiembro(
        nombre: 'NombreSecretoXYZ',
        condicionesMedicas: 'EpilepsiaXYZ',
      );
      await r1.db.close();
      final t = String.fromCharCodes(archivo.readAsBytesSync());
      expect(t.contains('NombreSecretoXYZ'), isFalse);
      expect(t.contains('EpilepsiaXYZ'), isFalse);
    },
  );

  test('usa una clave distinta de la base principal', () async {
    final rp = await abrirAyniDatabase(
      archivo: File('${dir.path}/ayni.db'),
      almacen: almacen,
    );
    await rp.db.close();
    final rf = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
    await rf.db.close();
    expect(almacen.valores[nombreClaveFamilia], isNotNull);
    expect(
      almacen.valores[nombreClaveFamilia],
      isNot(almacen.valores['ayni.bd.principal.v1']),
    );
  });

  test('eliminar un miembro borra en cascada contactos y perfil', () async {
    final repo = await abrir();
    final id = await repo.agregarMiembro(nombre: 'Ana');
    await repo.agregarContacto(
      miembroId: id,
      nombre: 'X',
      telefono: '999888777',
    );
    await repo.agregarContacto(nombre: 'Hogar', telefono: '111222333');
    await repo.guardarPerfilBusqueda(miembroId: id, estaturaCm: 120);
    await repo.eliminarMiembro(id);
    expect(await repo.miembros(), isEmpty);
    expect(await repo.perfilBusqueda(id), isNull);
    expect((await repo.contactos()).map((c) => c.nombre), ['Hogar']);
  });

  test('valida nombre y teléfono', () async {
    final repo = await abrir();
    await expectLater(repo.agregarMiembro(nombre: '  '), throwsArgumentError);
    await expectLater(
      repo.agregarContacto(nombre: 'a', telefono: 'abc'),
      throwsArgumentError,
    );
  });

  test('la ficha compartible solo incluye campos autorizados', () async {
    final repo = await abrir();
    final id = await repo.agregarMiembro(
      nombre: 'Rosa',
      anioNacimiento: 1950,
      condicionesMedicas: 'diabetes',
    );
    await repo.guardarPerfilBusqueda(
      miembroId: id,
      ropaHabitual: 'chompa roja',
      estaturaCm: 150,
    );
    expect(await repo.fichaCompartible(id), {'nombre': 'Rosa'});

    await repo.guardarPerfilBusqueda(
      miembroId: id,
      ropaHabitual: 'chompa roja',
      estaturaCm: 150,
      autorizados: {
        CampoCompartible.nombre,
        CampoCompartible.edad,
        CampoCompartible.ropaHabitual,
      },
    );
    final ficha = await repo.fichaCompartible(id);
    expect(ficha, {
      'nombre': 'Rosa',
      'edad': 76,
      'ropaHabitual': 'chompa roja',
    });
    expect(ficha.containsKey('condicionesMedicas'), isFalse);
  });

  test('borrarTodo elimina archivo y clave; al reabrir está vacío', () async {
    final r1 = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
    await FamiliaRepository(r1.db).agregarMiembro(nombre: 'Ana');
    await FamiliaRepository.borrarTodo(
      db: r1.db,
      archivo: archivo,
      almacen: almacen,
    );
    expect(archivo.existsSync(), isFalse);
    expect(almacen.valores.containsKey(nombreClaveFamilia), isFalse);

    final r2 = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
    addTearDown(r2.db.close);
    expect(await FamiliaRepository(r2.db).miembros(), isEmpty);
    expect(r2.reiniciada, isFalse);
  });

  test('una clave equivocada no abre la base familiar', () async {
    final r1 = await abrirFamiliaDatabase(archivo: archivo, almacen: almacen);
    await r1.db.close();
    final mala = FamiliaDatabase(
      abrirEjecutorCifrado(archivo, generarClaveHex()),
    );
    addTearDown(mala.close);
    await expectLater(mala.customSelect('select 1').get(), throwsA(anything));
  });
}
