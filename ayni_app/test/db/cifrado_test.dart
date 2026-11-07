import 'dart:io';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/db/cifrado.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as s3;

import '../helpers/almacen_claves_memoria.dart';

const marcador = 'MARCADOR-EN-CLARO-7f3a';

Future<void> insertarMarcador(AyniDatabase db) => db
    .into(db.publicaciones)
    .insert(
      PublicacionesCompanion.insert(
        id: 'c1',
        clientId: 'c1',
        autorId: 'yo',
        tipo: 'servicio',
        titulo: marcador,
        lat: -12.1,
        lng: -77.0,
        creadoEn: DateTime.utc(2026, 11, 7),
      ),
    );

void main() {
  late Directory dir;
  late File archivo;
  late AlmacenClavesMemoria almacen;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('ayni_db');
    archivo = File('${dir.path}/ayni.db');
    almacen = AlmacenClavesMemoria();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('el motor es SQLite3MultipleCiphers (no SQLite sin cifrado)', () {
    final db = s3.sqlite3.openInMemory();
    addTearDown(db.close);
    final v = db.select('select sqlite3mc_version() v').first['v'] as String;
    expect(v, startsWith('SQLite3 Multiple Ciphers'));
  });

  test(
    'genera clave de 256 bits en el almacén seguro; el archivo va cifrado',
    () async {
      final r = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
      await insertarMarcador(r.db);
      await r.db.close();

      final clave = almacen.valores['ayni.bd.principal.v1'];
      expect(clave, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(r.reiniciada, isFalse);

      final texto = String.fromCharCodes(archivo.readAsBytesSync());
      expect(
        texto.startsWith('SQLite format 3'),
        isFalse,
        reason: 'la cabecera estándar delataría una base sin cifrar',
      );
      expect(texto.contains(marcador), isFalse);
      expect(texto.contains(clave!), isFalse);
    },
  );

  test(
    'los datos sobreviven al cierre y reapertura (reinicio de la app)',
    () async {
      final r1 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
      await insertarMarcador(r1.db);
      await r1.db.guardarEstado(DatoSync.ultimaSync, 'x', DateTime.utc(2026));
      await r1.db.close();

      final r2 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
      addTearDown(r2.db.close);
      expect(r2.reiniciada, isFalse);
      final filas = await r2.db.select(r2.db.publicaciones).get();
      expect(filas.single.titulo, marcador);
      expect(await r2.db.leerEstado(DatoSync.ultimaSync), 'x');
    },
  );

  test('con otra clave la base no se puede leer', () async {
    final r1 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    await insertarMarcador(r1.db);
    await r1.db.close();

    final otra = AyniDatabase(abrirEjecutorCifrado(archivo, generarClaveHex()));
    addTearDown(otra.close);
    await expectLater(otra.customSelect('select 1').get(), throwsA(anything));
  });

  test('sqlite sin la clave no puede leerla', () async {
    final r1 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    await insertarMarcador(r1.db);
    await r1.db.close();
    final crudo = s3.sqlite3.open(archivo.path);
    addTearDown(crudo.close);
    expect(
      () => crudo.select('select * from publicaciones'),
      throwsA(isA<s3.SqliteException>()),
    );
  });

  test(
    'si la clave se pierde, la base ilegible se recrea y se informa',
    () async {
      final r1 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
      await insertarMarcador(r1.db);
      await r1.db.close();
      almacen.valores.clear(); // p. ej. Keystore reiniciado

      final r2 = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
      addTearDown(r2.db.close);
      expect(r2.reiniciada, isTrue);
      expect(await r2.db.select(r2.db.publicaciones).get(), isEmpty);
    },
  );

  test('rechaza claves con formato inválido (evita inyección en PRAGMA)', () {
    final db = s3.sqlite3.openInMemory();
    addTearDown(db.close);
    expect(
      () => configurarConexionCifrada(db, "abc'; drop table x; --"),
      throwsA(isA<ErrorBaseCifrada>()),
    );
  });

  test('una clave guardada corrupta no se sobrescribe en silencio', () async {
    almacen.valores['ayni.bd.principal.v1'] = 'no-hex';
    await expectLater(
      abrirAyniDatabase(archivo: archivo, almacen: almacen),
      throwsA(isA<ErrorBaseCifrada>()),
    );
    expect(almacen.valores['ayni.bd.principal.v1'], 'no-hex');
  });

  test('ninguna columna local guarda contraseñas, tokens ni claves', () async {
    final r = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    addTearDown(r.db.close);
    final prohibido = RegExp(
      r'pass|token|secret|apikey|api_key|jwt|clave',
      caseSensitive: false,
    );
    for (final t in r.db.allTables) {
      for (final c in t.$columns) {
        expect(
          prohibido.hasMatch(c.name),
          isFalse,
          reason: '${t.actualTableName}.${c.name}',
        );
      }
    }
  });
}
