import 'dart:typed_data';

import 'package:ayni_app/features/familia/data/familia_database.dart';
import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:ayni_app/features/familia/rostro/application/captura_rostro.dart';
import 'package:ayni_app/features/familia/rostro/data/rostros_repositorio.dart';
import 'package:ayni_app/features/familia/rostro/domain/analisis_rostro.dart';
import 'package:ayni_app/features/familia/rostro/domain/vector_facial.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/rostro_falso.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  group('vectores', () {
    test('distancia euclidiana y validación', () {
      expect(distancia([0, 0], [3, 4]), 5);
      expect(() => distancia([1], [1, 2]), throwsArgumentError);
      expect(vectorValido(vectorDe(1)), isTrue);
      expect(vectorValido(Float32List(127)), isFalse);
      expect(vectorValido(Float32List(128)..[3] = double.nan), isFalse);
      expect(vectorValido(null), isFalse);
    });

    test('bytes float32 little-endian ida y vuelta', () {
      final v = vectorDe(7);
      final b = vectorABytes(v);
      expect(b.lengthInBytes, 128 * 4);
      expect(vectorDeBytes(b), v);
      expect(() => vectorDeBytes(Uint8List(5)), throwsArgumentError);
    });

    test('la misma persona queda cerca; otra, lejos del umbral', () {
      final a = vectorDe(1, ruido: 0.02, toma: 1);
      final b = vectorDe(1, ruido: 0.02, toma: 2);
      final otra = vectorDe(2, ruido: 0.02, toma: 1);
      expect(distancia(a, b), lessThan(umbralParecidoAlto));
      expect(distancia(a, otra), greaterThan(umbralRostro));
    });

    test('masParecido elige la menor distancia a cualquier muestra', () {
      final v = vectorDe(2, ruido: 0.02, toma: 9);
      final r = masParecido(v, {
        'uno': [vectorDe(1)],
        'dos': [vectorDe(3), vectorDe(2, ruido: 0.02)],
        'vacio': <List<double>>[],
      })!;
      expect(r.quien, 'dos');
      expect(r.seParece, isTrue);
      expect(masParecido(v, <String, List<List<double>>>{}), isNull);
    });

    test('niveles de parecido según la distancia', () {
      expect(parecidoDe(0.3), Parecido.alto);
      expect(parecidoDe(0.5), Parecido.medio);
      expect(parecidoDe(0.6), isNull, reason: 'en el umbral ya no se parece');
      expect(barraParecido(0.2), closeTo(0.8, 1e-9));
      expect(barraParecido(1.4), 0.05);
    });
  });

  group('análisis de una foto', () {
    test(
      'problemas en orden: sin cara, varias, lejos, de lado, sin vector',
      () {
        AnalisisRostro a({
          int caras = 1,
          double ancho = 0.4,
          double giro = 0,
        }) => AnalisisRostro(
          caras: caras,
          ancho: ancho,
          giro: giro,
          vector: vectorDe(1),
        );
        expect(problemaDe(sinCara, unaSola: true), ProblemaRostro.sinCara);
        expect(
          problemaDe(a(caras: 2), unaSola: true),
          ProblemaRostro.variasCaras,
        );
        expect(problemaDe(a(caras: 2), unaSola: false), isNull);
        expect(problemaDe(a(ancho: 0.1), unaSola: true), ProblemaRostro.lejos);
        expect(problemaDe(a(giro: -40), unaSola: true), ProblemaRostro.deLado);
        expect(
          problemaDe(const AnalisisRostro(caras: 1, ancho: 0.4), unaSola: true),
          ProblemaRostro.sinVector,
        );
        expect(problemaDe(a(), unaSola: true), isNull);
      },
    );

    test('lee el mapa del canal (lista de números o Float32List)', () {
      final a = AnalisisRostro.deMapa({
        'caras': 1,
        'ancho': 0.5,
        'giro': -3.5,
        'vector': [for (var i = 0; i < 128; i++) i / 1000],
      });
      expect(a.caras, 1);
      expect(a.giro, -3.5);
      expect(a.vector, hasLength(128));
      expect(AnalisisRostro.deMapa({'caras': 0}).vector, isNull);
    });

    test('registro: tres muestras parecidas; otra persona reinicia', () {
      final r = RegistroMuestras();
      expect(r.agregar(caraDe(1, toma: 1)), isNull);
      expect(
        r.agregar(caraDe(1, toma: 2, caras: 2)),
        ProblemaRostro.variasCaras,
      );
      expect(r.cantidad, 1, reason: 'una foto mala no borra las buenas');
      expect(r.agregar(caraDe(2, toma: 1)), ProblemaRostro.otraPersona);
      expect(r.cantidad, 0);
      for (var t = 0; t < muestrasPorRostro; t++) {
        expect(r.agregar(caraDe(1, toma: t)), isNull);
      }
      expect(r.completo, isTrue);
    });

    test('reconocer: foto mala, parecido o nadie', () {
      final familia = {
        'mateo': [vectorDe(1, ruido: 0.02)],
        'lucia': [vectorDe(2, ruido: 0.02)],
      };
      expect(reconocer(sinCara, familia), isA<FotoNoSirve<String>>());
      final r = reconocer(caraDe(2, toma: 5), familia);
      expect(r, isA<SeParece<String>>());
      expect((r as SeParece<String>).quien, 'lucia');
      expect(r.parecido, Parecido.alto);
      expect(reconocer(caraDe(3), familia), isA<NoSeParece<String>>());
    });

    test('la foto se borra aunque falle el análisis', () async {
      final camara = CamaraRostroFalsa();
      await camara.abrir();
      final motor = _MotorQueFalla();
      await expectLater(
        fotografiarYAnalizar(camara, motor),
        throwsA(isA<StateError>()),
      );
      expect(camara.descartadas, camara.tomadas.toSet());
      final bien = MotorRostroFalso()..resultados.add(caraDe(1));
      await fotografiarYAnalizar(camara, bien);
      expect(camara.tomadas, hasLength(2));
      expect(camara.descartadas, camara.tomadas.toSet());
    });
  });

  group('repositorio', () {
    late FamiliaDatabase db;
    late RostrosRepositorio rostros;
    late FamiliaRepository familia;

    setUp(() {
      db = FamiliaDatabase(NativeDatabase.memory());
      rostros = RostrosRepositorio(db);
      familia = FamiliaRepository(db);
    });
    tearDown(() => db.close());

    List<List<double>> tres(int persona) => [
      for (var t = 0; t < 3; t++) vectorDe(persona, ruido: 0.02, toma: t),
    ];

    test('viene apagado y no guarda sin consentimiento', () async {
      expect(await rostros.activo(), isFalse);
      final id = await familia.agregarMiembro(nombre: 'Mateo');
      await expectLater(rostros.guardarMuestras(id, tres(1)), throwsStateError);
      await rostros.activar();
      expect(await rostros.activo(), isTrue);
      final ajuste = await db.select(db.ajustesRostro).getSingle();
      expect(ajuste.versionConsentimiento, versionConsentimientoRostro);
    });

    test('guarda, reemplaza y borra por persona; null = mi rostro', () async {
      await rostros.activar();
      final mateo = await familia.agregarMiembro(nombre: 'Mateo');
      final lucia = await familia.agregarMiembro(nombre: 'Lucía');
      await rostros.guardarMuestras(mateo, tres(1));
      await rostros.guardarMuestras(lucia, tres(2));
      await rostros.guardarMuestras(null, tres(3));
      expect(await rostros.muestras(mateo), hasLength(3));
      expect(await rostros.muestras(null), hasLength(3));
      expect(
        (await rostros.muestras(mateo)).first,
        Float32List.fromList(vectorDe(1, ruido: 0.02)),
      );

      // Reemplaza, no acumula.
      await rostros.guardarMuestras(mateo, tres(1).take(2).toList());
      expect(await rostros.muestras(mateo), hasLength(2));

      final fam = await rostros.muestrasFamilia();
      expect(fam.keys.map((m) => m.nombre).toSet(), {'Mateo', 'Lucía'});
      expect(await rostros.vigilarCantidadesFamilia().first, {
        mateo: 2,
        lucia: 3,
      });

      await rostros.borrarMuestras(null);
      expect(await rostros.muestras(null), isEmpty);
      expect(await rostros.muestras(lucia), hasLength(3));
    });

    test('rechaza vectores inválidos y familiares que no existen', () async {
      await rostros.activar();
      await expectLater(
        rostros.guardarMuestras(null, [Float32List(10)]),
        throwsArgumentError,
      );
      await expectLater(
        rostros.guardarMuestras(null, const []),
        throwsArgumentError,
      );
      await expectLater(
        rostros.guardarMuestras('no-existe', tres(1)),
        throwsArgumentError,
      );
    });

    test('al eliminar al familiar se borran sus muestras', () async {
      await rostros.activar();
      final id = await familia.agregarMiembro(nombre: 'Mateo');
      await rostros.guardarMuestras(id, tres(1));
      await familia.eliminarMiembro(id);
      expect(await db.select(db.muestrasRostro).get(), isEmpty);
    });

    test('la clave foránea borra en cascada aunque se borre a mano', () async {
      await db.customStatement('PRAGMA foreign_keys = ON');
      await rostros.activar();
      final id = await familia.agregarMiembro(nombre: 'Mateo');
      await rostros.guardarMuestras(id, tres(1));
      await (db.delete(db.familiaMiembros)..where((t) => t.id.equals(id))).go();
      expect(await db.select(db.muestrasRostro).get(), isEmpty);
    });

    test('desactivar borra todas las muestras y el consentimiento', () async {
      await rostros.activar();
      final id = await familia.agregarMiembro(nombre: 'Mateo');
      await rostros.guardarMuestras(id, tres(1));
      await rostros.guardarMuestras(null, tres(2));
      await rostros.desactivar();
      expect(await rostros.activo(), isFalse);
      expect(await db.select(db.muestrasRostro).get(), isEmpty);
    });

    test('ignora vectores de otro modelo', () async {
      await rostros.activar();
      await db
          .into(db.muestrasRostro)
          .insert(
            MuestrasRostroCompanion.insert(
              id: 'viejo',
              modelo: 'otro-modelo',
              vector: vectorABytes(vectorDe(1)),
              creadaEn: DateTime(2026),
            ),
          );
      expect(await rostros.muestras(null), isEmpty);
      expect(await rostros.vigilarCantidad(null).first, 0);
    });
  });
}

class _MotorQueFalla extends MotorRostroFalso {
  @override
  Future<AnalisisRostro> analizar(String ruta) async {
    analizadas.add(ruta);
    throw StateError('falló');
  }
}
