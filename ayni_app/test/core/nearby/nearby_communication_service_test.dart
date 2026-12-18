import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/nearby/almacen_nearby.dart';
import 'package:ayni_app/core/nearby/nearby_communication_service.dart';
import 'package:ayni_app/core/nearby/protocolo_nearby.dart';
import 'package:ayni_app/core/nearby/transporte_nearby.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uuid/uuid.dart';

import '../../helpers/nearby_falso.dart';

const devB = 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb';
const devC = 'cccccccccccccccccccccccccccccccc';

class Reloj {
  DateTime t = DateTime.utc(2026, 11, 8, 12);
  DateTime call() => t;
  void avanzar(Duration d) => t = t.add(d);
}

class Telefono {
  Telefono(this.transporte, {Reloj? reloj, AyniDatabase? db})
    : reloj = reloj ?? Reloj(),
      db = db ?? AyniDatabase(NativeDatabase.memory()) {
    almacen = AlmacenNearby(this.db);
    servicio = NearbyCommunicationService(
      transporte: transporte,
      almacen: almacen,
      reloj: this.reloj.call,
    );
  }

  final TransporteNearby transporte;
  final Reloj reloj;
  final AyniDatabase db;
  late final AlmacenNearby almacen;
  late final NearbyCommunicationService servicio;

  Future<ReporteSosLocal> crearSos({
    String categoria = 'herido',
    String autor = 'usuario-supabase-123',
  }) async {
    final s = ReportesSosCompanion.insert(
      id: const Uuid().v4(),
      autorId: autor,
      categoria: categoria,
      lat: -12.046374,
      lng: -77.042793,
      urgencia: const Value(4),
      creadoEn: reloj(),
      descripcion: const Value('Mi teléfono 987654321, foto adjunta'),
    );
    await db.into(db.reportesSos).insert(s);
    return (db.select(
      db.reportesSos,
    )..where((t) => t.id.equals(s.id.value))).getSingle();
  }

  Future<List<EntregaNearbyFila>> entregas() =>
      db.select(db.entregasNearby).get();

  Future<List<MensajeNearbyFila>> entrantes() => (db.select(
    db.mensajesNearby,
  )..where((t) => t.direccion.equals('entrante'))).get();

  Future<void> cerrar() async {
    await servicio.cerrar();
    await db.close();
  }
}

/// Mensaje "desde" el teléfono B, codificado como lo haría su app.
Uint8List desdeB(
  TipoMensaje tipo,
  Map<String, Object?> datos, {
  String? id,
  String origen = devB,
  required DateTime ahora,
  Duration ttl = const Duration(hours: 1),
}) => MensajeNearby(
  tipo: tipo,
  id: id ?? const Uuid().v4(),
  origen: origen,
  creadoEn: ahora,
  expiraEn: ahora.add(ttl),
  datos: datos,
).codificar();

Map<String, Object?> sosDatos() => DatosSos(
  categoria: 'atrapado',
  urgencia: 5,
  lat: -12.05,
  lng: -77.04,
).aJson();

/// Lleva al teléfono [a] (con transporte falso) a estar «listo» con el
/// endpoint `B`, que se presenta como [devB].
Future<void> conectarConB(Telefono a, TransporteFalso t) async {
  await a.servicio.iniciar();
  t.emitir(const EndpointEncontrado('B', 'Ayni-BBBB'));
  t.emitir(
    const ConexionIniciada(
      'B',
      alias: 'Ayni-BBBB',
      codigo: 'X7',
      entrante: true,
    ),
  );
  await a.servicio.aceptar('B');
  t.emitir(const ConexionResultado('B', conectado: true));
  await pumpEventQueue();
  t.emitir(
    BytesRecibidos('B', desdeB(TipoMensaje.hola, const {}, ahora: a.reloj())),
  );
  await pumpEventQueue();
}

List<Map<String, Object?>> decodificados(TransporteFalso t) => [
  for (final (_, b) in t.enviados)
    (jsonDecode(utf8.decode(b)) as Map).cast<String, Object?>(),
];

void main() {
  group('identidad y ciclo de vida', () {
    test('alias anónimo y id de dispositivo estable entre reinicios', () async {
      final dir = await Directory.systemTemp.createTemp('nearby');
      final archivo = File('${dir.path}/a.db');
      final t1 = TransporteFalso();
      final a1 = Telefono(t1, db: AyniDatabase(NativeDatabase(archivo)));
      await a1.servicio.iniciar();
      final id1 = await a1.almacen.idDispositivo(a1.reloj());
      expect(t1.alias, matches(RegExp(r'^Ayni-[0-9A-F]{4}$')));
      expect(t1.alias, 'Ayni-${id1.substring(0, 4).toUpperCase()}');
      expect(a1.servicio.estado.activo, isTrue);
      await a1.cerrar();

      final a2 = Telefono(
        TransporteFalso(),
        db: AyniDatabase(NativeDatabase(archivo)),
      );
      expect(await a2.almacen.idDispositivo(a2.reloj()), id1);
      await a2.cerrar();
      await dir.delete(recursive: true);
    });

    test('un error del plugin queda visible y no marca activo', () async {
      final t = TransporteFalso()..errorAlIniciar = StateError('sin BT');
      final a = Telefono(t);
      await expectLater(a.servicio.iniciar(), throwsStateError);
      expect(a.servicio.estado.activo, isFalse);
      expect(a.servicio.estado.error, contains('sin BT'));
      await a.cerrar();
    });

    test('detener corta todo y limpia los pares', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      expect(a.servicio.estado.pares, isNotEmpty);
      await a.servicio.detener();
      expect(t.detenido, isTrue);
      expect(a.servicio.estado.activo, isFalse);
      expect(a.servicio.estado.pares, isEmpty);
      await a.cerrar();
    });
  });

  group('conexión autorizada', () {
    test('muestra el código y no intercambia nada antes de aceptar', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await a.servicio.iniciar();
      t.emitir(const EndpointEncontrado('B', 'Ayni-BBBB'));
      await a.servicio.conectar('B');
      expect(t.solicitados, ['B']);
      expect(a.servicio.estado.pares['B']!.fase, FasePar.solicitando);
      t.emitir(
        const ConexionIniciada(
          'B',
          alias: 'Ayni-BBBB',
          codigo: 'Q9ZT',
          entrante: false,
        ),
      );
      await pumpEventQueue();
      final par = a.servicio.estado.pares['B']!;
      expect(par.fase, FasePar.porConfirmar);
      expect(par.codigo, 'Q9ZT');

      // Bytes antes de aceptar: se ignoran (sin guardar, sin ACK), incluso
      // un «hola» que intente marcar el par como listo.
      t.emitir(
        BytesRecibidos(
          'B',
          desdeB(TipoMensaje.hola, const {}, ahora: a.reloj()),
        ),
      );
      t.emitir(
        BytesRecibidos(
          'B',
          desdeB(TipoMensaje.sos, sosDatos(), ahora: a.reloj()),
        ),
      );
      await pumpEventQueue();
      expect(await a.entrantes(), isEmpty);
      expect(t.enviados, isEmpty);
      expect(t.aceptados, isEmpty);
      expect(a.servicio.estado.pares['B']!.fase, FasePar.porConfirmar);
      expect(a.servicio.estado.pares['B']!.dispositivo, isNull);

      // Un «conectado» sin aceptación local no abre el canal.
      t.emitir(const ConexionResultado('B', conectado: true));
      await pumpEventQueue();
      expect(a.servicio.estado.pares['B']!.fase, FasePar.porConfirmar);
      expect(t.enviados, isEmpty);
      await a.cerrar();
    });

    test('rechazar el código no conecta', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await a.servicio.iniciar();
      t.emitir(
        const ConexionIniciada('B', alias: 'X', codigo: 'AAAA', entrante: true),
      );
      await pumpEventQueue();
      await a.servicio.rechazar('B');
      expect(t.rechazados, ['B']);
      expect(t.aceptados, isEmpty);
      expect(a.servicio.estado.pares['B']!.fase, FasePar.encontrado);
      await a.cerrar();
    });

    test('tras aceptar y conectar se presenta con hola', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      final hola = decodificados(t).single;
      expect(hola['t'], 'hola');
      expect(hola['d'], isEmpty);
      expect(a.servicio.estado.pares['B']!.fase, FasePar.listo);
      expect(a.servicio.estado.pares['B']!.dispositivo, devB);
      await a.cerrar();
    });

    // Orden de callbacks posible en hardware: el plugin entrega el `hola` del
    // otro teléfono ANTES de nuestro ConexionResultado(conectado). Antes se
    // descartaba y el par quedaba para siempre en «conectado» sin poder
    // enviar SOS.
    test('un hola que llega antes de ConexionResultado no se pierde', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await a.servicio.iniciar();
      t.emitir(
        const ConexionIniciada(
          'B',
          alias: 'Ayni-BBBB',
          codigo: 'X7',
          entrante: true,
        ),
      );
      await a.servicio.aceptar('B');
      t.emitir(
        BytesRecibidos(
          'B',
          desdeB(TipoMensaje.hola, const {}, ahora: a.reloj()),
        ),
      );
      await pumpEventQueue();
      t.emitir(const ConexionResultado('B', conectado: true));
      await pumpEventQueue();
      expect(a.servicio.estado.pares['B']!.fase, FasePar.listo);
      expect(a.servicio.estado.pares['B']!.dispositivo, devB);
      await a.cerrar();
    });

    test('bytes antes de aceptar se siguen ignorando', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await a.servicio.iniciar();
      t.emitir(
        const ConexionIniciada(
          'B',
          alias: 'Ayni-BBBB',
          codigo: 'X7',
          entrante: true,
        ),
      );
      t.emitir(
        BytesRecibidos(
          'B',
          desdeB(TipoMensaje.hola, const {}, ahora: a.reloj()),
        ),
      );
      await pumpEventQueue();
      await a.servicio.aceptar('B');
      t.emitir(const ConexionResultado('B', conectado: true));
      await pumpEventQueue();
      // Sin código aceptado no hay búfer: el hola previo no cuenta.
      expect(a.servicio.estado.pares['B']!.fase, FasePar.conectado);
      await a.cerrar();
    });

    test('si el hola no se transfiere, se reintenta (máx. 3)', () async {
      final t = TransporteFalso()..resultadoEnvio = ResultadoEnvio.fallido;
      final a = Telefono(t);
      await conectarConB(a, t);
      expect(decodificados(t).where((m) => m['t'] == 'hola'), hasLength(3));
      await a.cerrar();
    });

    test('si aceptar falla en el plugin, se puede volver a intentar', () async {
      final t = TransporteFalso()..errorAlAceptar = Exception('8007');
      final a = Telefono(t);
      await a.servicio.iniciar();
      t.emitir(
        const ConexionIniciada(
          'B',
          alias: 'Ayni-BBBB',
          codigo: 'X7',
          entrante: true,
        ),
      );
      await a.servicio.aceptar('B');
      expect(a.servicio.estado.pares['B']!.fase, FasePar.porConfirmar);
      expect(a.servicio.estado.error, isNotNull);
      await a.cerrar();
    });

    test('desconexión elimina el par', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      t.emitir(const Desconectado('B'));
      await pumpEventQueue();
      expect(a.servicio.estado.pares, isEmpty);
      await a.cerrar();
    });
  });

  group('compartir SOS autorizado', () {
    test(
      'solo viaja lo mínimo: sin teléfono, autor ni coordenada exacta',
      () async {
        final t = TransporteFalso();
        final a = Telefono(t);
        await conectarConB(a, t);
        final sos = await a.crearSos();
        await a.servicio.compartirSos(
          sos,
          descripcion: 'Llamen al 987654321, estoy en el 2do piso',
        );
        await pumpEventQueue();
        final enviado = decodificados(t).last;
        expect(enviado['t'], 'sos');
        final crudo = utf8.decode(t.enviados.last.$2);
        expect(crudo, isNot(contains('987654321')));
        expect(crudo, isNot(contains('usuario-supabase-123')));
        expect(crudo, isNot(contains('046374')));
        expect(crudo, isNot(contains('foto')));
        expect((enviado['d']! as Map)['lat'], -12.05);
        expect((enviado['d']! as Map)['txt'], contains('[número oculto]'));
        // La descripción original del SOS (con su teléfono) NO se reutiliza.
        expect(crudo, isNot(contains('Mi teléfono')));
        await a.cerrar();
      },
    );

    test('sin autorización no se envía ningún SOS', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await a.crearSos(); // existe en la app pero no se compartió
      await conectarConB(a, t);
      expect(decodificados(t).map((m) => m['t']), ['hola']);
      await a.cerrar();
    });

    test(
      'estados: pendiente → enviado → confirmado (solo ese salto)',
      () async {
        final t = TransporteFalso()..resultadoEnvio = ResultadoEnvio.sinInforme;
        final a = Telefono(t);
        // Autorizado sin nadie cerca: queda en la cola Nearby.
        final sos = await a.crearSos();
        await a.servicio.iniciar();
        final id = await a.servicio.compartirSos(sos);
        expect(await a.entregas(), isEmpty);

        await conectarConB(a, t);
        // El transporte no informó: sigue pendiente, no «enviado».
        var e = (await a.entregas()).single;
        expect(e.estado, EstadoEntrega.pendiente);
        expect(e.dispositivo, devB);
        expect(e.intentos, 1);

        // Reconexión con informe de transferencia: enviado.
        t.resultadoEnvio = ResultadoEnvio.transferido;
        t.emitir(const Desconectado('B'));
        await pumpEventQueue();
        await conectarConB(a, t);
        e = (await a.entregas()).single;
        expect(e.estado, EstadoEntrega.enviado);
        expect(e.intentos, 2);

        // ACK de la app de B: confirmado.
        t.emitir(
          BytesRecibidos(
            'B',

            desdeB(TipoMensaje.ack, {
              'ref': id,
              'r': 'guardado',
            }, ahora: a.reloj()),
          ),
        );
        await pumpEventQueue();
        e = (await a.entregas()).single;
        expect(e.estado, EstadoEntrega.confirmado);

        // Confirmado no se reenvía al volver a conectar.
        t.enviados.clear();
        t.emitir(const Desconectado('B'));
        await pumpEventQueue();
        await conectarConB(a, t);
        expect(decodificados(t).map((m) => m['t']), ['hola']);
        await a.cerrar();
      },
    );

    test('ACK de rechazo (caducado) queda como rechazado', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      final id = await a.servicio.compartirSos(await a.crearSos());
      await pumpEventQueue();
      t.emitir(
        BytesRecibidos(
          'B',

          desdeB(TipoMensaje.ack, {
            'ref': id,
            'r': 'caducado',
          }, ahora: a.reloj()),
        ),
      );
      await pumpEventQueue();
      expect((await a.entregas()).single.estado, EstadoEntrega.rechazado);
      await a.cerrar();
    });

    test('ACKs de mensajes ajenos o de otro origen se ignoran', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      final id = await a.servicio.compartirSos(await a.crearSos());
      await pumpEventQueue();
      final antes = (await a.entregas()).single.estado;
      for (final m in [
        desdeB(TipoMensaje.ack, {
          'ref': const Uuid().v4(),
          'r': 'guardado',
        }, ahora: a.reloj()),
        desdeB(
          TipoMensaje.ack,
          {'ref': id, 'r': 'guardado'},
          origen: devC,
          ahora: a.reloj(),
        ),
      ]) {
        t.emitir(BytesRecibidos('B', m));
      }
      await pumpEventQueue();
      expect((await a.entregas()).single.estado, antes);
      expect(antes, EstadoEntrega.enviado);
      await a.cerrar();
    });

    test('dejar de compartir retira el SOS de la cola', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await a.servicio.iniciar();
      final id = await a.servicio.compartirSos(await a.crearSos());
      await a.servicio.dejarDeCompartir(id);
      await conectarConB(a, t);
      expect(decodificados(t).map((m) => m['t']), ['hola']);
      await a.cerrar();
    });

    test('compartir dos veces el mismo SOS reutiliza el mensaje', () async {
      final a = Telefono(TransporteFalso());
      final sos = await a.crearSos();
      final id1 = await a.servicio.compartirSos(sos);
      final id2 = await a.servicio.compartirSos(sos);
      expect(id2, id1);
      await a.cerrar();
    });
  });

  group('recepción', () {
    test('guarda en SQLite, responde ACK y controla duplicados', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      final id = const Uuid().v4();
      final bytes = desdeB(
        TipoMensaje.sos,
        sosDatos(),
        id: id,
        ahora: a.reloj(),
      );
      t.emitir(BytesRecibidos('B', bytes));
      await pumpEventQueue();
      t.emitir(BytesRecibidos('B', bytes));
      await pumpEventQueue();

      final guardados = await a.entrantes();
      expect(guardados, hasLength(1));
      expect(guardados.single.id, id);
      expect(guardados.single.dispositivoOrigen, devB);
      final acks = decodificados(t).where((m) => m['t'] == 'ack').toList();
      expect(acks.map((m) => (m['d']! as Map)['r']), ['guardado', 'duplicado']);
      expect(acks.every((m) => (m['d']! as Map)['ref'] == id), isTrue);
      await a.cerrar();
    });

    test('caducado: no se guarda y se responde caducado', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      final viejo = a.reloj().subtract(const Duration(hours: 3));
      t.emitir(
        BytesRecibidos('B', desdeB(TipoMensaje.sos, sosDatos(), ahora: viejo)),
      );
      await pumpEventQueue();
      expect(await a.entrantes(), isEmpty);
      expect((decodificados(t).last['d']! as Map)['r'], 'caducado');
      await a.cerrar();
    });

    test('un SOS de un tercero (retransmitido) se rechaza', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      t.emitir(
        BytesRecibidos(
          'B',

          desdeB(TipoMensaje.sos, sosDatos(), origen: devC, ahora: a.reloj()),
        ),
      );
      await pumpEventQueue();
      expect(await a.entrantes(), isEmpty);
      expect((decodificados(t).last['d']! as Map)['r'], 'rechazado');
      await a.cerrar();
    });

    test('inundación: tras muchos rechazos se corta la conexión', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await conectarConB(a, t);
      for (
        var i = 0;
        i < maxMensajesPorMinuto + maxRechazosAntesDeCortar;
        i++
      ) {
        t.emitir(
          BytesRecibidos(
            'B',
            desdeB(TipoMensaje.sos, sosDatos(), ahora: a.reloj()),
          ),
        );
        await pumpEventQueue();
      }
      expect(t.desconectados, ['B']);
      // Solo los que entraron dentro del límite se guardaron.
      expect(await a.entrantes(), hasLength(maxMensajesPorMinuto - 1));
      await a.cerrar();
    });

    test('la base de entrantes está acotada', () async {
      final a = Telefono(TransporteFalso());
      final ahora = a.reloj();
      for (var i = 0; i < maxEntrantesGuardados + 5; i++) {
        final m = decodificarMensaje(
          desdeB(TipoMensaje.sos, sosDatos(), ahora: ahora),
          ahora: ahora,
        );
        await a.almacen.guardarEntrante(m, ahora.add(Duration(seconds: i)));
      }
      expect(await a.entrantes(), hasLength(maxEntrantesGuardados));
      await a.cerrar();
    });
  });

  group('caducidad', () {
    test('un SOS caducado deja de ofrecerse y se purga', () async {
      final t = TransporteFalso();
      final a = Telefono(t);
      await a.servicio.iniciar();
      await a.servicio.compartirSos(await a.crearSos());
      a.reloj.avanzar(ttlSos + const Duration(minutes: 1));
      expect(await a.almacen.pendientesPara(devB, a.reloj()), isEmpty);
      expect(await a.almacen.purgarCaducados(a.reloj()), 1);
      await a.cerrar();
    });
  });

  group('dos teléfonos SIMULADOS (radio en memoria, no hardware)', () {
    test('descubrir, emparejar, intercambiar con ACK y desconectar', () async {
      final radio = RadioFalsa();
      final a = Telefono(radio.crear('EA'));
      final b = Telefono(radio.crear('EB'));
      await a.servicio.iniciar();
      await b.servicio.iniciar();
      await pumpEventQueue();
      expect(a.servicio.estado.pares['EB']!.fase, FasePar.encontrado);

      await a.servicio.conectar('EB');
      await pumpEventQueue();
      final codA = a.servicio.estado.pares['EB']!.codigo;
      final codB = b.servicio.estado.pares['EA']!.codigo;
      expect(codA, isNotNull);
      expect(codA, codB, reason: 'ambos usuarios comparan el mismo código');

      await a.servicio.aceptar('EB');
      await pumpEventQueue();
      expect(a.servicio.estado.pares['EB']!.fase, FasePar.aceptado);
      await b.servicio.aceptar('EA');
      await pumpEventQueue();
      expect(a.servicio.estado.pares['EB']!.fase, FasePar.listo);
      expect(b.servicio.estado.pares['EA']!.fase, FasePar.listo);

      final id = await a.servicio.compartirSos(await a.crearSos());
      await pumpEventQueue();
      final recibido = (await b.entrantes()).single;
      expect(recibido.id, id);
      final e = (await a.entregas()).single;
      expect(e.estado, EstadoEntrega.confirmado);

      await a.servicio.desconectar('EB');
      await pumpEventQueue();
      // Sin nadie conectado ambos vuelven a buscar y se ven de nuevo, pero
      // solo como «encontrado»: para enviar hay que volver a emparejar.
      expect(a.servicio.estado.conectados, 0);
      expect(b.servicio.estado.conectados, 0);
      expect(a.servicio.estado.pares['EB']?.fase, FasePar.encontrado);
      expect(b.servicio.estado.pares['EA']?.fase, FasePar.encontrado);
      await a.cerrar();
      await b.cerrar();
    });
  });

  group('fases y ahorro de batería', () {
    test(
      'busca solo mientras no hay nadie conectado; «buscar más» la reanuda',
      () async {
        final radio = RadioFalsa();
        final ta = radio.crear('EA');
        final a = Telefono(ta);
        final b = Telefono(radio.crear('EB'));
        expect(a.servicio.estado.fase, FaseNearby.desactivado);
        await a.servicio.iniciar();
        await b.servicio.iniciar();
        await pumpEventQueue();
        expect(a.servicio.estado.fase, FaseNearby.buscando);
        expect(ta.buscando, isTrue);

        await a.servicio.conectar('EB');
        await pumpEventQueue();
        await a.servicio.aceptar('EB');
        await b.servicio.aceptar('EA');
        await pumpEventQueue();
        expect(a.servicio.estado.fase, FaseNearby.conectado);
        expect(ta.buscando, isFalse, reason: 'con uno listo se deja de buscar');
        expect(a.servicio.estado.buscando, isFalse);

        a.servicio.buscarMas();
        await pumpEventQueue();
        expect(ta.buscando, isTrue);
        expect(a.servicio.estado.fase, FaseNearby.conectado);

        await a.servicio.detener();
        expect(a.servicio.estado.fase, FaseNearby.desactivado);
        await a.cerrar();
        await b.cerrar();
      },
    );

    test('mientras envía un SOS la fase es «transmitiendo»', () async {
      final radio = RadioFalsa();
      final a = Telefono(radio.crear('EA'));
      final b = Telefono(radio.crear('EB'));
      await a.servicio.iniciar();
      await b.servicio.iniciar();
      await pumpEventQueue();
      await a.servicio.conectar('EB');
      await pumpEventQueue();
      await a.servicio.aceptar('EB');
      await b.servicio.aceptar('EA');
      await pumpEventQueue();

      final fases = <FaseNearby>[];
      final sub = a.servicio.estados.listen((e) => fases.add(e.fase));
      await a.servicio.compartirSos(await a.crearSos());
      await pumpEventQueue();
      await sub.cancel();
      expect(fases, contains(FaseNearby.transmitiendo));
      expect(a.servicio.estado.fase, FaseNearby.conectado);
      expect(a.servicio.estado.transmitiendo, 0);
      await a.cerrar();
      await b.cerrar();
    });
  });
}
