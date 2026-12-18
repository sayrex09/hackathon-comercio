import 'package:ayni_app/core/db/ayni_database.dart';
import 'package:ayni_app/core/nearby/almacen_nearby.dart';
import 'package:ayni_app/core/nearby/nearby_communication_service.dart';
import 'package:ayni_app/features/mensajes/application/motor_mensajes.dart';
import 'package:ayni_app/features/mensajes/data/almacen_mensajes.dart';
import 'package:ayni_app/features/mensajes/domain/cripto_mensajes.dart';
import 'package:ayni_app/features/mensajes/domain/sobres.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mensajes_falsos.dart';
import '../helpers/nearby_falso.dart';

class Reloj {
  DateTime t = DateTime.utc(2026, 11, 10, 10);
  DateTime call() => t;
}

/// Un celular SIMULADO: base en memoria, Nearby con radio falsa y el motor.
class Celular {
  Celular(RadioFalsa radio, this.id, this.relevo, this.reloj)
    : db = AyniDatabase(NativeDatabase.memory()) {
    final transporte = radio.crear(id);
    final almacenNearby = AlmacenNearby(db);
    servicio = NearbyCommunicationService(
      transporte: transporte,
      almacen: almacenNearby,
      reloj: reloj.call,
    );
    almacen = AlmacenMensajes(db);
    motor = MotorMensajes(
      almacen: almacen,
      servicio: servicio,
      relevo: relevo,
      nativo: nativo,
      miDispositivo: () => almacenNearby.idDispositivo(reloj()),
      reloj: reloj.call,
    );
    servicio.conectarExtension(motor);
  }

  final String id;
  final RelevoFalso relevo;
  final Reloj reloj;
  final AyniDatabase db;
  final nativo = NativoFalso();
  late final NearbyCommunicationService servicio;
  late final AlmacenMensajes almacen;
  late final MotorMensajes motor;

  Future<LlavePublica> llave() async => (await motor.identidad()).publica;

  Future<List<MensajeChatFila>> mensajes() => db.select(db.mensajesChat).get();

  Future<MensajeChatFila> mensaje(String id) async =>
      (await almacen.mensaje(id))!;

  Future<List<SobreTransitoFila>> sobres() =>
      db.select(db.sobresTransito).get();

  Future<void> cerrar() async {
    await motor.cerrar();
    await servicio.detener();
    await servicio.cerrar();
    await db.close();
  }
}

Future<void> calma() => pumpEventQueue(times: 400);

/// Emparejan como lo harían dos personas (código comparado y aceptado).
Future<void> enlazar(Celular a, Celular b) async {
  await a.servicio.conectar(b.id);
  await calma();
  await a.servicio.aceptar(b.id);
  await b.servicio.aceptar(a.id);
  await calma();
  expect(a.servicio.estado.pares[b.id]?.fase, FasePar.listo);
  expect(b.servicio.estado.pares[a.id]?.fase, FasePar.listo);
}

Future<void> separar(Celular a, Celular b) async {
  await a.servicio.desconectar(b.id);
  await calma();
}

/// Se agregan mutuamente como contactos de confianza.
Future<void> confian(
  Celular a,
  String nombreA,
  Celular b,
  String nombreB,
) async {
  await a.motor.agregarContacto(
    llave: await b.llave(),
    nombre: nombreB,
    verificadoCon: 'qr',
  );
  await b.motor.agregarContacto(
    llave: await a.llave(),
    nombre: nombreA,
    verificadoCon: 'numeros',
  );
}

void main() {
  late RadioFalsa radio;
  late RelevoFalso relevo;
  late Reloj reloj;
  final celulares = <Celular>[];

  Future<Celular> celular(String id) async {
    final c = Celular(radio, id, relevo, reloj);
    celulares.add(c);
    await c.servicio.iniciar();
    await calma();
    return c;
  }

  setUp(() {
    radio = RadioFalsa();
    relevo = RelevoFalso();
    reloj = Reloj();
  });

  tearDown(() async {
    for (final c in celulares) {
      await c.cerrar();
    }
    celulares.clear();
  });

  test(
    'directo: Ana escribe a Carlos y el recibo firmado marca Entregado',
    () async {
      final ana = await celular('EA');
      final carlos = await celular('EC');
      await confian(ana, 'Ana Torres', carlos, 'Carlos Mendoza');
      await enlazar(ana, carlos);

      final huellaCarlos = (await carlos.llave()).huella;
      final id = await ana.motor.enviarPrivado(huellaCarlos, '¿Están bien?');
      await calma();

      final recibido = (await carlos.mensajes()).single;
      expect(recibido.texto, '¿Están bien?');
      expect(recibido.direccion, 'entrante');
      expect(recibido.contacto, (await ana.llave()).huella);
      final enviado = await ana.mensaje(id);
      expect(enviado.estado, 'entregado');
      expect(enviado.entregadoPor, 'cercana');
      // Ya llegó: Ana no sigue cargando su copia.
      expect(await ana.sobres(), isEmpty);
    },
  );

  test('de quien no es contacto de confianza no se guarda nada', () async {
    final ana = await celular('EA');
    final carlos = await celular('EC');
    await ana.motor.agregarContacto(
      llave: await carlos.llave(),
      nombre: 'Carlos',
      verificadoCon: 'qr',
    );
    await enlazar(ana, carlos);
    final id = await ana.motor.enviarPrivado(
      (await carlos.llave()).huella,
      'Hola',
    );
    await calma();
    expect(await carlos.mensajes(), isEmpty);
    expect((await ana.mensaje(id)).estado, isNot('entregado'));
  });

  test('en línea: Beto lleva el sobre sellado de Ana hasta Carlos y trae el '
      'recibo', () async {
    final ana = await celular('EA');
    final beto = await celular('EB');
    final carlos = await celular('EC');
    await confian(ana, 'Ana', carlos, 'Carlos');
    await beto.motor.fijarLlevar(true);

    final id = await ana.motor.enviarPrivado(
      (await carlos.llave()).huella,
      '¿Tienes agua para mañana?',
    );
    expect((await ana.mensaje(id)).estado, 'guardado');

    await enlazar(ana, beto);
    expect((await ana.mensaje(id)).estado, 'en_camino');
    final enBeto = (await beto.sobres()).single;
    expect(enBeto.copias, copiasIniciales ~/ 2);
    expect(enBeto.propio, isFalse);
    expect((await ana.sobres()).single.copias, copiasIniciales ~/ 2);
    // Beto lleva bytes que no puede leer.
    expect(enBeto.sobre, isNot(contains('agua')));
    expect(await beto.mensajes(), isEmpty);
    await separar(ana, beto);

    await enlazar(beto, carlos);
    expect((await carlos.mensajes()).single.texto, '¿Tienes agua para mañana?');
    // Beto entregó y soltó el sobre de Ana; ahora lleva el recibo de Carlos.
    final llevando = await beto.sobres();
    expect(llevando.map((s) => s.id), isNot(contains(id)));
    expect(llevando, hasLength(1));
    await separar(beto, carlos);

    await enlazar(beto, ana);
    final m = await ana.mensaje(id);
    expect(m.estado, 'entregado');
    expect(m.entregadoPor, 'cercana');
  });

  test('quien no lleva mensajes (o tiene poca batería) no recibe sobres '
      'ajenos', () async {
    final ana = await celular('EA');
    final beto = await celular('EB');
    final carlos = await celular('EC');
    await confian(ana, 'Ana', carlos, 'Carlos');
    final id = await ana.motor.enviarPrivado(
      (await carlos.llave()).huella,
      'Hola',
    );
    await enlazar(ana, beto);
    expect(await beto.sobres(), isEmpty);
    expect((await ana.mensaje(id)).estado, 'guardado');
    await separar(ana, beto);

    await beto.motor.fijarLlevar(true);
    beto.nativo.nivelBateria = 12;
    await enlazar(ana, beto);
    expect(await beto.sobres(), isEmpty);
    expect((await ana.sobres()).single.copias, copiasIniciales);
    await separar(ana, beto);

    await beto.motor.fijarCuidarBateria(false);
    await enlazar(ana, beto);
    expect(await beto.sobres(), hasLength(1));
  });

  test('rocía y espera: cada portador pasa la mitad de sus copias', () async {
    final ana = await celular('EA');
    final beto = await celular('EB');
    final dora = await celular('ED');
    final carlos = await celular('EC');
    await confian(ana, 'Ana', carlos, 'Carlos');
    await beto.motor.fijarLlevar(true);
    await dora.motor.fijarLlevar(true);
    await ana.motor.enviarPrivado((await carlos.llave()).huella, 'Hola');
    await enlazar(ana, beto);
    await separar(ana, beto);
    await enlazar(beto, dora);
    expect((await beto.sobres()).single.copias, 2);
    expect((await dora.sobres()).single.copias, 2);
  });

  test(
    'barrio: salta de celular en celular, firmado, sin duplicarse',
    () async {
      final ana = await celular('EA');
      final beto = await celular('EB');
      final carlos = await celular('EC');
      await ana.motor.recordarNombre('Ana Torres');
      await enlazar(ana, beto);
      await enlazar(beto, carlos);

      final id = await ana.motor.enviarBarrio(
        'En la parroquia reparten agua. Llamen al 987 654 321',
      );
      await calma();

      final enCarlos = (await carlos.mensajes()).single;
      expect(enCarlos.id, id);
      expect(enCarlos.autor, 'Ana T.');
      expect(enCarlos.saltos, 2);
      expect(enCarlos.texto, isNot(contains('987')));
      expect((await beto.mensajes()).single.saltos, 1);
      // Ana no recibe de vuelta su propio mensaje.
      expect(await ana.mensajes(), hasLength(1));
      final recibieron = await ana.almacen.vigilarEntregas(id, 'vecino').first;
      expect(recibieron, 1);
    },
  );

  test('barrio: con 7 saltos ya no se reenvía', () async {
    final beto = await celular('EB');
    final carlos = await celular('EC');
    final otro = IdentidadMensajes.nueva();
    final m = MensajeBarrio.crear(
      yo: otro,
      id: '0b9f3f5e-1c2d-4e5f-8a9b-0c1d2e3f4a5b',
      nombre: 'Lejos',
      texto: 'Muy lejos',
      ahora: reloj(),
    );
    await beto.almacen.guardarMensaje(
      MensajesChatCompanion.insert(
        id: m.id,
        canal: 'barrio',
        direccion: 'entrante',
        texto: m.texto,
        creadoEn: m.creado,
        expiraEn: m.expira,
        firmado: Value(m.textoJson),
        saltos: const Value(maxSaltosBarrio),
      ),
    );
    await enlazar(beto, carlos);
    expect(await carlos.mensajes(), isEmpty);
  });

  test(
    'por internet: el buzón solo ve sobres; el recibo vuelve por ahí',
    () async {
      final ana = await celular('EA');
      final carlos = await celular('EC');
      await confian(ana, 'Ana', carlos, 'Carlos Mendoza');
      final id = await ana.motor.enviarPrivado(
        (await carlos.llave()).huella,
        'Ya volvió la luz',
      );

      final r1 = await ana.motor.sincronizarEnLinea();
      expect(r1!.enviados, 1);
      expect(relevo.buzon, hasLength(1));
      expect(relevo.buzon.values.single.sobre, isNot(contains('luz')));
      expect((await ana.mensaje(id)).estado, 'en_camino');

      await carlos.motor.sincronizarEnLinea();
      expect((await carlos.mensajes()).single.texto, 'Ya volvió la luz');
      // Se borró lo recogido y quedó el recibo para Ana.
      expect(relevo.buzon.values.single.para, (await ana.llave()).etiqueta);

      final r2 = await ana.motor.sincronizarEnLinea();
      final m = await ana.mensaje(id);
      expect(m.estado, 'entregado');
      expect(m.entregadoPor, 'internet');
      expect(r2!.entregados.single.nombre, 'Carlos M.');
      expect(relevo.buzon, isEmpty);
      // Si el mismo sobre vuelve (otro vecino lo sube), no se duplica.
      await carlos.motor.sincronizarEnLinea();
      expect(await carlos.mensajes(), hasLength(1));
    },
  );

  test('compartir mi internet sube los sobres de vecinos que llevo', () async {
    final ana = await celular('EA');
    final beto = await celular('EB');
    final carlos = await celular('EC');
    await confian(ana, 'Ana', carlos, 'Carlos');
    await beto.motor.fijarLlevar(true);
    await ana.motor.enviarPrivado((await carlos.llave()).huella, 'Hola');
    await enlazar(ana, beto);

    var r = await beto.motor.sincronizarEnLinea();
    expect(relevo.buzon, isEmpty);
    expect(r!.vacio, isTrue);
    await beto.motor.fijarCompartirInternet(true);
    r = await beto.motor.sincronizarEnLinea();
    expect(relevo.buzon, hasLength(1));
    expect(r!.ajenos, 1);
  });

  test('presentarse: el otro celular ve el nombre y la llave como '
      'candidato', () async {
    final ana = await celular('EA');
    final beto = await celular('EB');
    await ana.motor.recordarNombre('Ana Torres');
    await enlazar(ana, beto);
    expect(await ana.motor.presentarme(), 1);
    await calma();
    final c = beto.motor.candidatosAhora.single;
    expect(c.nombre, 'Ana T.');
    expect(c.llave, await ana.llave());
    expect(c.llave.codigo, (await ana.llave()).codigo);
  });

  test('sin internet ni nadie cerca, el mensaje queda guardado y caduca a '
      'las 24 h', () async {
    final ana = await celular('EA');
    final carlos = await celular('EC');
    await confian(ana, 'Ana', carlos, 'Carlos');
    final id = await ana.motor.enviarPrivado(
      (await carlos.llave()).huella,
      'Hola',
    );
    reloj.t = reloj.t.add(const Duration(hours: 25));
    await ana.almacen.purgar(reloj());
    expect((await ana.mensaje(id)).estado, 'caducado');
    expect(await ana.sobres(), isEmpty);
  });
}
