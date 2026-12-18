import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:ayni_app/core/sync/sync_engine.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/almacen_claves_memoria.dart';
import '../helpers/servidor_falso.dart';

void main() {
  // Este archivo abre a propósito varias bases (memoria + archivo cifrado).
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AyniDatabase db;
  late ServidorFalso srv;
  late DateTime ahora;
  late SyncEngine motor;
  late ColaOffline cola;

  SyncEngine nuevoMotor(AyniDatabase d) => SyncEngine(
    db: d,
    api: srv,
    reloj: () => ahora,
    azar: Random(1),
    politica: const PoliticaReintentos(
      base: Duration(seconds: 10),
      maximo: Duration(minutes: 5),
      maxIntentosTransitorios: 3,
      jitter: 0,
    ),
  );

  setUp(() async {
    db = AyniDatabase(NativeDatabase.memory());
    srv = ServidorFalso();
    ahora = DateTime.utc(2026, 11, 7, 12);
    motor = nuevoMotor(db);
    cola = ColaOffline(db, reloj: () => ahora);
    await motor.iniciar();
    await motor.fijarUbicacion(const Ubicacion(-12.06, -77.04));
  });
  tearDown(() async {
    await motor.cerrar();
    await db.close();
  });

  Future<String> publicar([String titulo = 'Gasfitero a domicilio']) =>
      cola.crearPublicacion(
        autorId: 'u1',
        tipo: 'servicio',
        titulo: titulo,
        lat: -12.06,
        lng: -77.04,
      );

  Future<int> nOutbox() async => (await db.select(db.outbox).get()).length;
  Future<int> nAcciones() async =>
      (await db.select(db.accionesPendientes).get()).length;

  group('sin conexión', () {
    test(
      'sin red del sistema: no llama al servidor y la cola se conserva',
      () async {
        motor.notificarRedDelSistema(hayRed: false);
        final id = await publicar();
        final r = await motor.sincronizar();

        expect(r.conectividad, Conectividad.sinRed);
        expect(srv.llamadasPing, 0);
        expect(srv.llamadasPublicar, 0);
        expect(await nOutbox(), 1);
        final local = await db.select(db.publicaciones).getSingle();
        expect((local.id, local.pendiente, local.esMia), (id, true, true));
        expect(motor.modo.offline, isTrue);
        expect(motor.modo.emergenciaDeclarada, isFalse);
      },
    );

    test('hay wifi pero Supabase no responde: servidorInalcanzable', () async {
      srv.arriba = false;
      await publicar();
      final r = await motor.sincronizar();
      expect(r.conectividad, Conectividad.servidorInalcanzable);
      expect(srv.llamadasPing, 1);
      expect(srv.llamadasPublicar, 0, reason: 'sin ping OK no se envía nada');
      expect(await nOutbox(), 1);
    });

    test('validación local: no se encola lo que el servidor rechazaría', () {
      expect(
        () => cola.crearPublicacion(
          autorId: 'u1',
          tipo: 'servicio',
          titulo: 'ab',
          lat: 0,
          lng: 0,
        ),
        throwsArgumentError,
      );
      expect(
        () => cola.crearPublicacion(
          autorId: 'u1',
          tipo: 'inventado',
          titulo: 'abc',
          lat: 0,
          lng: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('reconexión y duplicados', () {
    test('al reconectar envía y fusiona: 1 fila en servidor, 1 en local', () async {
      motor.notificarRedDelSistema(hayRed: false);
      final cid = await publicar();
      await motor.sincronizar();

      motor.notificarRedDelSistema(hayRed: true); // dispara sync
      final r = await motor.sincronizar();
      // la primera sync la lanzó notificarRedDelSistema; esta comparte o repite
      expect(r.conectividad, Conectividad.enLinea);
      expect(srv.filas.length, 1);
      expect(srv.llamadasPublicar, 1);
      expect(await nOutbox(), 0);

      final locales = await db.select(db.publicaciones).get();
      expect(locales, hasLength(1));
      expect(locales.single.clientId, cid);
      expect(locales.single.id, srv.filas[cid]!['id']);
      expect(locales.single.pendiente, isFalse);
    });

    test('5 sincronizaciones simultáneas = 1 envío', () async {
      srv.retardo = const Duration(milliseconds: 50);
      await publicar();
      await Future.wait([for (var i = 0; i < 5; i++) motor.sincronizar()]);
      expect(srv.llamadasPublicar, 1);
      expect(srv.filas.length, 1);
      expect(await nOutbox(), 0);
    });

    test('respuesta perdida tras aplicar: el reenvío no duplica', () async {
      final cid = await publicar();
      srv.perderRespuesta = true;
      final r1 = await motor.sincronizar();
      expect(r1.conectividad, Conectividad.servidorInalcanzable);
      expect(srv.filas.length, 1, reason: 'el servidor sí la aplicó');
      final item = await db.select(db.outbox).getSingle();
      expect(item.estado, 'pendiente');
      expect(
        item.intentos,
        0,
        reason: 'un corte de red no cuenta como intento',
      );

      await motor.sincronizar();
      expect(srv.llamadasPublicar, 2);
      expect(srv.filas.length, 1);
      final locales = await db.select(db.publicaciones).get();
      expect(locales.map((p) => p.clientId), [cid]);
      expect(locales.single.pendiente, isFalse);
    });

    test(
      'cierre brusco con la operación "enviando": se recupera sin duplicar',
      () async {
        await publicar();
        await (db.update(db.outbox))
            .write(const OutboxCompanion(estado: Value('enviando')));
        // Ya la había aplicado el servidor antes del cierre.
        final p = jsonParams(await db.select(db.outbox).getSingle());
        await srv.publicar(p);

        final motor2 = nuevoMotor(db);
        await motor2.iniciar();
        await motor2.sincronizar();
        await motor2.cerrar();
        expect(srv.filas.length, 1);
        expect(await nOutbox(), 0);
        expect(await db.select(db.publicaciones).get(), hasLength(1));
      },
    );

    test('la descarga no duplica publicaciones propias ya enviadas', () async {
      await publicar('Uno');
      await publicar('Dos');
      await motor.sincronizar();
      await motor.sincronizar(); // segunda descarga completa
      expect(srv.filas.length, 2);
      final locales = await db.select(db.publicaciones).get();
      expect(locales.map((p) => p.titulo).toSet(), {'Uno', 'Dos'});
      expect(locales, hasLength(2));
    });

    test('encolar el mismo aval dos veces deja una sola acción', () async {
      final a = await cola.avalar(
        autorId: 'u1',
        publicacionId: 'srv-x',
        lat: 0,
        lng: 0,
      );
      final b = await cola.avalar(
        autorId: 'u1',
        publicacionId: 'srv-x',
        lat: 0,
        lng: 0,
      );
      expect(a, b);
      expect(await nAcciones(), 1);
      await motor.sincronizar();
      expect(srv.avales, {('srv-x', 'u1')});
    });

    test('respuesta repetida (23505) se da por aplicada', () async {
      final op = await cola.responder(
        autorId: 'u1',
        publicacionId: 'srv-x',
        tipo: 'voy_en_camino',
      );
      srv.respuestas[op] = {}; // ya estaba en el servidor
      final r = await motor.sincronizar();
      expect(r.enviadas, 1);
      expect(await nAcciones(), 0);
      expect(srv.respuestas, hasLength(1));
    });

    test(
      'acción sobre publicación propia aún no enviada usa el id del servidor',
      () async {
        srv.erroresProximos.add(ErrorRemoto(ClaseError.transitorio, '503'));
        final cid = await publicar();
        await cola.cambiarEstado(
          autorId: 'u1',
          publicacionId: cid,
          estado: 'resuelta',
        );
        final r1 = await motor.sincronizar();
        expect(
          r1.aplazadas,
          2,
          reason: 'publicación con espera; acción la sigue',
        );
        expect(srv.estados, isEmpty);

        ahora = ahora.add(const Duration(minutes: 1));
        await motor.sincronizar();
        final idSrv = srv.filas[cid]!['id'] as String;
        expect(srv.estados, {idSrv: 'resuelta'});
        expect(await nAcciones(), 0);
      },
    );

    test('no envía operaciones de otro usuario con la sesión actual', () async {
      await cola.crearPublicacion(
        autorId: 'otro',
        tipo: 'servicio',
        titulo: 'De otra cuenta',
        lat: 0,
        lng: 0,
      );
      await motor.sincronizar();
      expect(srv.llamadasPublicar, 0);
      expect(await nOutbox(), 1);
    });

    test(
      'SOS: queda en reportes_sos y se marca enviado con el id del servidor',
      () async {
        motor.notificarRedDelSistema(hayRed: false);
        final id = await cola.crearSos(
          autorId: 'u1',
          categoria: 'atrapados',
          lat: -12.06,
          lng: -77.04,
        );
        var sos = await db.select(db.reportesSos).getSingle();
        expect(sos.estado, 'pendiente');

        motor.notificarRedDelSistema(hayRed: true);
        await motor.sincronizar();
        sos = await db.select(db.reportesSos).getSingle();
        expect(sos.estado, 'enviado');
        expect(sos.publicacionId, srv.filas[id]!['id']);
        expect(srv.filas[id]!['tipo'], 'emergencia_reporte');
        expect(srv.filas, hasLength(1));
      },
    );
  });

  test('los SOS salen antes que lo publicado antes que ellos', () async {
    motor.notificarRedDelSistema(hayRed: false);
    final p1 = await publicar('Gasfitero 1');
    final p2 = await publicar('Gasfitero 2');
    final sos = await cola.crearSos(
      autorId: 'u1',
      categoria: 'herido',
      lat: -12.06,
      lng: -77.04,
    );
    final p3 = await publicar('Gasfitero 3');
    motor.notificarRedDelSistema(hayRed: true);
    await motor.sincronizar();
    expect(srv.ordenPublicar.where((c) => c != sos).toList(), [p1, p2, p3]);
    expect(srv.ordenPublicar.first, sos);
  });

  group('reintentos controlados', () {
    test(
      'error temporal: espera creciente, luego "fallida" al máximo',
      () async {
        await publicar();
        for (var i = 0; i < 3; i++) {
          srv.erroresProximos.add(
            ErrorRemoto(ClaseError.transitorio, '503', codigo: '503'),
          );
        }
        await motor.sincronizar();
        var item = await db.select(db.outbox).getSingle();
        expect(item.intentos, 1);
        expect(
          item.proximoIntentoEn!.toUtc(),
          ahora.add(const Duration(seconds: 10)),
        );

        // Antes de la espera no se reintenta.
        final r = await motor.sincronizar();
        expect(r.aplazadas, 1);
        expect(srv.llamadasPublicar, 1);

        ahora = ahora.add(const Duration(seconds: 10));
        await motor.sincronizar();
        item = await db.select(db.outbox).getSingle();
        expect(item.intentos, 2);
        expect(
          item.proximoIntentoEn!.toUtc(),
          ahora.add(const Duration(seconds: 20)),
        );

        ahora = ahora.add(const Duration(seconds: 20));
        await motor.sincronizar();
        item = await db.select(db.outbox).getSingle();
        expect(item.estado, 'fallida');
        expect(item.intentos, 3);

        ahora = ahora.add(const Duration(hours: 1));
        await motor.sincronizar();
        expect(
          srv.llamadasPublicar,
          3,
          reason: 'las fallidas no se reintentan',
        );
        expect(await cola.reintentarFallidas(), 1);
        await motor.sincronizar();
        expect(await nOutbox(), 0);
        expect(srv.filas, hasLength(1));
      },
    );

    test(
      'error permanente (AY001): fallida sin reintentos automáticos',
      () async {
        await cola.avalar(autorId: 'u1', publicacionId: 'p', lat: 0, lng: 0);
        srv.erroresProximos.add(
          ErrorRemoto(
            ClaseError.permanente,
            'Verifica tu cuenta',
            codigo: 'AY001',
          ),
        );
        final r = await motor.sincronizar();
        expect(r.fallidas, 1);
        final a = await db.select(db.accionesPendientes).getSingle();
        expect((a.estado, a.ultimoError), ('fallida', 'Verifica tu cuenta'));
        expect(srv.avales, isEmpty);
      },
    );

    test('"forzar" ignora la espera', () async {
      await publicar();
      srv.erroresProximos.add(ErrorRemoto(ClaseError.transitorio, '503'));
      await motor.sincronizar();
      await motor.sincronizar(forzar: true);
      expect(await nOutbox(), 0);
    });

    test('la espera crece exponencialmente y tiene tope', () {
      const p = PoliticaReintentos(jitter: 0);
      final r = Random(0);
      expect(p.esperaTras(1, r), const Duration(seconds: 5));
      expect(p.esperaTras(2, r), const Duration(seconds: 10));
      expect(p.esperaTras(5, r), const Duration(seconds: 80));
      expect(p.esperaTras(30, r), const Duration(minutes: 15));
      const j = PoliticaReintentos();
      final d = j.esperaTras(1, Random(3));
      expect(d.inMilliseconds, inInclusiveRange(4000, 6000));
    });

    test('clasificación de códigos PostgREST/Postgres', () {
      expect(clasificarCodigo('23505'), ClaseError.yaAplicada);
      expect(clasificarCodigo('AY004'), ClaseError.permanente);
      expect(clasificarCodigo('42501'), ClaseError.permanente);
      expect(clasificarCodigo('23514'), ClaseError.permanente);
      expect(clasificarCodigo('503'), ClaseError.transitorio);
      expect(clasificarCodigo('429'), ClaseError.transitorio);
      expect(clasificarCodigo('404'), ClaseError.permanente);
      expect(clasificarCodigo('PGRST301'), ClaseError.transitorio);
      expect(clasificarCodigo('08006'), ClaseError.transitorio);
      expect(clasificarErrorDeRed(const SocketException('x')), ClaseError.red);
    });
  });

  group('offline ≠ emergencia declarada', () {
    final emergencia = {
      'id': 'e1',
      'titulo': 'Sismo 7.0',
      'tipo': 'sismo',
      'descripcion': null,
      'lat': -12.06,
      'lng': -77.04,
      'radio_m': 5000,
    };

    test('en línea sin emergencia: modo normal', () async {
      await motor.sincronizar();
      expect(motor.modo.enLinea, isTrue);
      expect(motor.modo.emergenciaDeclarada, isFalse);
    });

    test('perder la red no declara emergencia', () async {
      await motor.sincronizar();
      motor.notificarRedDelSistema(hayRed: false);
      expect(motor.modo.offline, isTrue);
      expect(motor.modo.emergenciaDeclarada, isFalse);
    });

    test('emergencia declarada se conserva offline y tras reiniciar, '
        'marcada como no confirmada', () async {
      srv.emergencia = emergencia;
      await motor.sincronizar();
      expect(motor.modo.emergenciaDeclarada, isTrue);
      expect(motor.modo.emergenciaSinConfirmar, isFalse);

      srv.arriba = false;
      await motor.sincronizar();
      expect(motor.modo.conectividad, Conectividad.servidorInalcanzable);
      expect(motor.modo.emergencia?.titulo, 'Sismo 7.0');
      expect(motor.modo.emergenciaSinConfirmar, isTrue);

      // "Reinicio": motor nuevo sobre la misma base, sin red.
      final motor2 = nuevoMotor(db);
      await motor2.iniciar();
      motor2.notificarRedDelSistema(hayRed: false);
      expect(motor2.modo.emergencia?.id, 'e1');
      expect(motor2.modo.emergenciaConfirmadaEn, ahora);
      expect(motor2.modo.offline, isTrue);
      await motor2.cerrar();
    });

    test(
      'cuando el servidor cierra la emergencia, se borra al reconectar',
      () async {
        srv.emergencia = emergencia;
        await motor.sincronizar();
        srv.emergencia = null;
        await motor.sincronizar();
        expect(motor.modo.emergenciaDeclarada, isFalse);
        expect(await db.leerEstado(DatoSync.emergencia), isNull);
      },
    );

    test('recursos de emergencia quedan disponibles sin red', () async {
      srv.recursos = [
        {
          'id': 'r1',
          'nombre': 'Bomberos',
          'tipo': 'bomberos',
          'telefono': '116',
          'orden': 1,
        },
      ];
      await motor.sincronizar();
      srv.arriba = false;
      await motor.sincronizar();
      final r = await db.select(db.recursosEmergencia).get();
      expect(r.single.telefono, '116');
    });
  });

  test('persistencia real: cola creada offline sobrevive a cerrar y reabrir '
      'la base cifrada y se envía una sola vez', () async {
    final dir = Directory.systemTemp.createTempSync('ayni_sync');
    addTearDown(() => dir.deleteSync(recursive: true));
    final archivo = File('${dir.path}/ayni.db');
    final almacen = AlmacenClavesMemoria();

    final a = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    final m1 = nuevoMotor(a.db);
    await m1.iniciar();
    m1.notificarRedDelSistema(hayRed: false);
    final cid = await ColaOffline(
      a.db,
      reloj: () => ahora,
    ).crearSos(autorId: 'u1', categoria: 'herido', lat: -12.06, lng: -77.04);
    await m1.cerrar();
    await a.db.close();

    final b = await abrirAyniDatabase(archivo: archivo, almacen: almacen);
    addTearDown(b.db.close);
    expect(b.reiniciada, isFalse);
    final m2 = nuevoMotor(b.db);
    await m2.iniciar();
    expect((await b.db.select(b.db.outbox).getSingle()).opId, cid);
    await m2.sincronizar();
    await m2.sincronizar();
    await m2.cerrar();
    expect(srv.filas.keys, [cid]);
    expect(srv.llamadasPublicar, 1);
    expect(await b.db.select(b.db.outbox).get(), isEmpty);
  });
}

Map<String, dynamic> jsonParams(OutboxItem i) =>
    jsonDecode(i.payload) as Map<String, dynamic>;
