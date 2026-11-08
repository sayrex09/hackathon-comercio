import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:ayni_app/core/sync/modo.dart';
import 'package:ayni_app/core/sync/sync_engine.dart';
import 'package:ayni_app/features/community/data/comunidad_repository.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/api_comunidad_falsa.dart';
import '../helpers/servidor_falso.dart';

const _centro = Ubicacion(-12.1196, -77.03);

PublicacionLocal _pub(
  String id, {
  String tipo = 'servicio',
  String titulo = 'Algo',
  String? descripcion,
  String categoria = 'otro',
  double dLat = 0,
  String estado = 'activa',
  int avales = 0,
  int? urgencia,
  bool esMia = false,
  String? contacto,
}) => PublicacionLocal(
  id: id,
  clientId: id,
  autorId: esMia ? 'u1' : 'otro',
  autorNombre: 'Vecino',
  autorVerificado: false,
  tipo: tipo,
  categoria: categoria,
  titulo: titulo,
  descripcion: descripcion,
  contacto: contacto,
  lat: _centro.lat + dLat,
  lng: _centro.lng,
  radioM: 1000,
  estado: estado,
  urgencia: urgencia,
  creadoEn: DateTime(2026, 11, 7),
  avales: avales,
  avaladoPorMi: false,
  esMia: esMia,
  pendiente: false,
);

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  group('filtrarYOrdenar (lista sobre la caché, sin red)', () {
    final filas = [
      _pub('s1', titulo: 'Gasfitería María', categoria: 'gasfiteria'),
      _pub('s2', tipo: 'recomendacion', titulo: 'Menú', dLat: 0.02),
      _pub('f1', tipo: 'favor_pide', titulo: 'Escalera', avales: 2),
      _pub('f2', tipo: 'favor_ofrece', titulo: 'Taladro', avales: 5),
      _pub('r1', tipo: 'emergencia_reporte', urgencia: 1),
      _pub('r3', tipo: 'emergencia_reporte', urgencia: 3, dLat: 0.005),
      _pub('x', estado: 'resuelta'),
      _pub('lejos-mia', esMia: true, dLat: 0.5),
    ];

    List<String> ids(
      String grupo, {
      String texto = '',
      String? cat,
      int r = 1000,
    }) => filtrarYOrdenar(
      filas,
      centro: _centro,
      radioM: r,
      filtro: (grupo: grupo, texto: texto, categoria: cat),
    ).map((v) => v.p.id).toList();

    test('por grupo de tipos y solo activas', () {
      expect(ids('servicios'), ['s1', 'lejos-mia']);
      expect(ids('favores'), ['f2', 'f1'], reason: 'más avales primero');
      expect(ids('reportes'), ['r3', 'r1'], reason: 'urgencia primero');
    });

    test('radio: lo lejano ajeno no aparece; lo propio sí', () {
      expect(ids('servicios', r: 3000), ['s1', 's2', 'lejos-mia']);
    });

    test('búsqueda sin tildes y por categoría', () {
      expect(ids('todo', texto: 'gasfiteria'), ['s1']);
      expect(ids('todo', texto: 'MENU', r: 3000), ['s2']);
      expect(ids('servicios', cat: 'gasfiteria'), ['s1']);
    });

    test('ubicación aproximada: tipos no públicos ajenos sin contacto', () {
      final v = filtrarYOrdenar(
        [
          _pub('a', tipo: 'favor_pide'),
          _pub('b', tipo: 'favor_pide', contacto: '999'),
          _pub('c', tipo: 'servicio'),
          _pub('d', tipo: 'emergencia_reporte', esMia: true),
        ],
        centro: _centro,
        radioM: 1000,
        filtro: (grupo: 'todo', texto: '', categoria: null),
      );
      final m = {for (final x in v) x.p.id: x.ubicacionAproximada};
      expect(m, {'a': true, 'b': false, 'c': true, 'd': false});
    });

    test('RNF-10: servicio ajeno aproximado aunque traiga contacto; '
        'recurso de emergencia exacto', () {
      final v = filtrarYOrdenar(
        [
          _pub('s', tipo: 'servicio', contacto: '999'),
          _pub('r', tipo: 'emergencia_recurso'),
          _pub('m', tipo: 'servicio', esMia: true),
        ],
        centro: _centro,
        radioM: 1000,
        filtro: (grupo: 'todo', texto: '', categoria: null),
      );
      final m = {for (final x in v) x.p.id: x.ubicacionAproximada};
      expect(m, {'s': true, 'r': false, 'm': false});
    });

    test('RF-05: el más cercano primero aunque el lejano tenga más avales; '
        'en la misma franja de 100 m gana el más avalado', () {
      List<String> orden(List<PublicacionLocal> f) => filtrarYOrdenar(
        f,
        centro: _centro,
        radioM: 2000,
        filtro: (grupo: 'servicios', texto: '', categoria: null),
      ).map((v) => v.p.id).toList();
      expect(
        orden([
          _pub('lejos-avalado', dLat: 0.0072, avales: 9),
          _pub('cerca', dLat: 0.0027),
        ]),
        ['cerca', 'lejos-avalado'],
      );
      expect(
        orden([
          _pub('a-310m', dLat: 0.00279),
          _pub('b-330m-avalado', dLat: 0.00297, avales: 3),
        ]),
        ['b-330m-avalado', 'a-310m'],
      );
    });
  });

  group('repositorio sobre la base cifrada (en memoria en tests)', () {
    late AyniDatabase db;
    late ServidorFalso srv;
    late ApiComunidadFalsa api;
    late ColaOffline cola;
    late SyncEngine motor;
    late ComunidadRepositorio repo;

    setUp(() async {
      db = AyniDatabase(NativeDatabase.memory());
      srv = ServidorFalso();
      api = ApiComunidadFalsa();
      cola = ColaOffline(db);
      motor = SyncEngine(
        db: db,
        api: srv,
        politica: const PoliticaReintentos(maxIntentosTransitorios: 1),
      );
      repo = ComunidadRepositorio(db, api);
      await motor.fijarUbicacion(_centro);
    });
    tearDown(() async {
      await motor.cerrar();
      await db.close();
    });

    test('SOS sin red: queda "pendiente" en el teléfono; con red pasa a '
        '"enviado" con el id del servidor, una sola vez', () async {
      srv.arriba = false;
      final id = await cola.crearSos(
        autorId: 'u1',
        categoria: 'atrapado',
        lat: _centro.lat,
        lng: _centro.lng,
      );
      await motor.sincronizar();
      var s = (await repo.vigilarMisSos('u1').first).single;
      expect(s.estado, 'pendiente');
      expect(s.publicacionId, isNull);
      expect(srv.filas, isEmpty);

      srv.arriba = true;
      await motor.sincronizar();
      await motor.sincronizar();
      s = (await repo.vigilarMisSos('u1').first).single;
      expect(s.estado, 'enviado');
      expect(s.publicacionId, startsWith('srv-'));
      expect(srv.filas.keys, [id]);
    });

    test('SOS rechazado por el servidor: "fallido", visible en la cola y '
        'reintentable de forma individual; no se puede descartar', () async {
      srv.erroresProximos.add(
        ErrorRemoto(ClaseError.permanente, 'rechazado', codigo: '23514'),
      );
      await cola.crearSos(
        autorId: 'u1',
        categoria: 'herido',
        lat: _centro.lat,
        lng: _centro.lng,
      );
      await motor.sincronizar();
      expect((await repo.vigilarMisSos('u1').first).single.estado, 'fallido');
      final op = (await repo.vigilarCola().first).single;
      expect(op.fallida, isTrue);
      expect(op.tipo, 'sos');
      expect(op.descripcion, 'SOS: Herido');
      // 23514 es un texto técnico de Postgres: no se muestra tal cual.
      expect(op.ultimoError, 'El servidor no aceptó este envío.');
      expect(() => repo.descartar(op), throwsStateError);

      await repo.reintentar(op);
      expect((await repo.vigilarMisSos('u1').first).single.estado, 'pendiente');
      await motor.sincronizar(forzar: true);
      expect((await repo.vigilarMisSos('u1').first).single.estado, 'enviado');
      expect(await repo.vigilarCola().first, isEmpty);
      expect(srv.filas, hasLength(1));
    });

    test(
      'descartar una publicación fallida borra también su copia local',
      () async {
        srv.erroresProximos.add(ErrorRemoto(ClaseError.permanente, 'no'));
        await cola.crearPublicacion(
          autorId: 'u1',
          tipo: 'servicio',
          titulo: 'Clases de piano',
          lat: _centro.lat,
          lng: _centro.lng,
        );
        await motor.sincronizar();
        final op = (await repo.vigilarCola().first).single;
        expect(op.descripcion, 'Publicación: Clases de piano');
        await repo.descartar(op);
        expect(await repo.vigilarCola().first, isEmpty);
        expect(await repo.vigilarTodas().first, isEmpty);
      },
    );

    test('la caché de la zona se reemplaza, pero el historial propio se '
        'conserva', () async {
      await cola.crearPublicacion(
        autorId: 'u1',
        tipo: 'favor_pide',
        titulo: 'Necesito escalera',
        lat: _centro.lat,
        lng: _centro.lng,
      );
      await motor.sincronizar();
      expect(await repo.vigilarTodas().first, hasLength(1));
      // El servidor ya no la devuelve en la zona (p. ej. resuelta).
      srv.filas.clear();
      await motor.sincronizar();
      final quedan = await repo.vigilarTodas().first;
      expect(quedan.single.titulo, 'Necesito escalera');
    });

    test('refrescar guarda en caché lo que el servidor autoriza (contacto '
        'tras ofrecer ayuda) para consultarlo sin red', () async {
      final f = {
        'id': 'p9',
        'client_id': 'c9',
        'autor_id': 'otro',
        'autor_nombre': 'Rosa',
        'tipo': 'favor_pide',
        'categoria': 'herramientas',
        'titulo': 'Escalera',
        'lat': -12.12,
        'lng': -77.03,
        'contacto': null,
        'estado': 'activa',
        'creado_en': '2026-11-07T12:00:00Z',
      };
      api.detalles['p9'] = f;
      expect(await repo.refrescar('p9', _centro), isTrue);
      var p = await repo.vigilarPublicacion('p9').first;
      expect(p!.contacto, isNull);
      expect(PublicacionVista(p, 0).ubicacionAproximada, isTrue);

      api.detalles['p9'] = {
        ...f,
        'contacto': '999888777',
        'estado': 'en_atencion',
      };
      await repo.refrescar('p9', _centro);
      p = await repo.vigilarPublicacion('p9').first;
      expect(p!.contacto, '999888777');
      expect(p.estado, 'en_atencion');
      expect(PublicacionVista(p, 0).ubicacionAproximada, isFalse);
      expect(
        await repo.vigilarTodas().first,
        hasLength(1),
        reason: 'sin duplicar',
      );

      api.arriba = false;
      await expectLater(
        repo.refrescar('p9', _centro),
        throwsA(isA<ErrorRemoto>()),
      );
      expect(
        (await repo.vigilarPublicacion('p9').first)!.contacto,
        '999888777',
      );
    });

    test('la cola describe cada operación', () async {
      srv.arriba = false;
      await cola.responder(
        autorId: 'u1',
        publicacionId: 'p1',
        tipo: 'ofrezco_ayuda',
      );
      await cola.cambiarEstado(
        autorId: 'u1',
        publicacionId: 'p2',
        estado: 'resuelta',
      );
      final ops = await repo.vigilarCola().first;
      expect(ops.map((o) => o.descripcion), [
        'Ofrecimiento de ayuda',
        'Cambio de estado: Resuelta',
      ]);
      expect(ops.every((o) => !o.fallida), isTrue);
    });
  });
}
