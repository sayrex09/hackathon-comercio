import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:ayni_app/features/mensajes/domain/cripto_mensajes.dart';
import 'package:ayni_app/features/mensajes/domain/protocolo_mensajes.dart';
import 'package:ayni_app/features/mensajes/domain/sobres.dart';
import 'package:flutter_test/flutter_test.dart';

const _id = '0b9f3f5e-1c2d-4e5f-8a9b-0c1d2e3f4a5b';
const _id2 = '1b9f3f5e-1c2d-4e5f-8a9b-0c1d2e3f4a5b';
const _disp = '0123456789abcdef0123456789abcdef';

void main() {
  final ahora = DateTime.utc(2026, 11, 10, 12);
  final ana = IdentidadMensajes.nueva(Random(1));
  final beto = IdentidadMensajes.nueva(Random(2));
  final cata = IdentidadMensajes.nueva(Random(3));

  group('cifrado', () {
    test(
      'la llave pública va y vuelve; huella, etiqueta y código estables',
      () {
        final p = ana.publica;
        final otra = LlavePublica.deTexto(p.texto);
        expect(otra, p);
        expect(p.huella, hasLength(64));
        expect(p.etiqueta, hasLength(16));
        expect(p.codigo, matches(RegExp(r'^\d{4} · \d{4} · \d{4}$')));
        expect(p.etiqueta, isNot(beto.publica.etiqueta));
      },
    );

    test('la identidad se guarda y se recupera de sus bytes', () {
      final copia = IdentidadMensajes.deBytes(
        ana.privadaAcuerdo,
        ana.privadaFirma,
      );
      expect(copia.publica, ana.publica);
      expect(
        () => IdentidadMensajes.deBytes(Uint8List(32), ana.privadaFirma),
        throwsFormatException,
      );
    });

    test('firma determinista que solo valida con la llave correcta', () {
      final m = utf8.encode('hola');
      final f = ana.firmar(m);
      expect(f, hasLength(64));
      expect(ana.firmar(m), f);
      expect(ana.publica.verificar(m, f), isTrue);
      expect(beto.publica.verificar(m, f), isFalse);
      expect(ana.publica.verificar(utf8.encode('hola!'), f), isFalse);
    });

    test('sellar y abrir: solo el destinatario, y nada alterado', () {
      final aad = utf8.encode('cabecera');
      final s = sellar(
        para: beto.publica,
        claro: utf8.encode('secreto'),
        aad: aad,
        azar: Random(9),
      );
      expect(utf8.decode(abrir(yo: beto, sellado: s, aad: aad)!), 'secreto');
      expect(abrir(yo: cata, sellado: s, aad: aad), isNull);
      expect(abrir(yo: beto, sellado: s, aad: utf8.encode('otra')), isNull);
      final roto = Uint8List.fromList(s)..[s.length - 1] ^= 1;
      expect(abrir(yo: beto, sellado: roto, aad: aad), isNull);
    });

    test('llaves basura no se aceptan', () {
      expect(() => LlavePublica.deTexto('abc'), throwsFormatException);
      expect(() => LlavePublica.deBytes(Uint8List(66)), throwsFormatException);
    });
  });

  group('sobres', () {
    SobreSellado sobre({String texto = 'Estoy bien, en el albergue'}) =>
        sellarMensaje(
          yo: ana,
          para: beto.publica,
          id: _id,
          tipo: TipoContenido.texto,
          texto: texto,
          ahora: ahora,
          azar: Random(5),
        );

    test('Beto abre el sobre de Ana y sabe que es de ella', () {
      final s = sobre();
      expect(s.para, beto.publica.etiqueta);
      final c = abrirSobre(s, beto)!;
      expect(c.de, ana.publica);
      expect(c.tipo, TipoContenido.texto);
      expect(c.texto, 'Estoy bien, en el albergue');
      expect(abrirSobre(s, cata), isNull);
    });

    test('quien lo lleva solo ve id, etiqueta, fechas y bytes', () {
      final t = sobre().texto;
      expect(t, isNot(contains('albergue')));
      expect(t, isNot(contains(ana.publica.texto)));
      final j = jsonDecode(t) as Map<String, Object?>;
      expect(j.keys, unorderedEquals(['id', 'p', 'c', 'e', 'b']));
      expect(t.length, lessThan(maxLargoSobre));
    });

    test('ida y vuelta por JSON; cambiar destino o caducidad lo rompe', () {
      final s = sobre();
      final otra = SobreSellado.deTexto(s.texto, ahora: ahora)!;
      expect(abrirSobre(otra, beto)!.texto, isNotNull);
      final j = s.aJson()..['e'] = (s.aJson()['e']! as int) - 1000;
      final alterado = SobreSellado.deJson(j, ahora: ahora)!;
      expect(abrirSobre(alterado, beto), isNull);
    });

    test('caducado o con más de 24 h de vida no se acepta', () {
      final s = sobre();
      expect(
        SobreSellado.deJson(s.aJson(), ahora: ahora.add(ttlPrivado)),
        isNull,
      );
      final largo = s.aJson()
        ..['e'] = (s.aJson()['c']! as int) + ttlPrivado.inMilliseconds + 1;
      expect(SobreSellado.deJson(largo, ahora: ahora), isNull);
      expect(SobreSellado.deJson({...s.aJson(), 'x': 1}, ahora: ahora), isNull);
    });

    test('recibo firmado', () {
      final r = sellarMensaje(
        yo: beto,
        para: ana.publica,
        id: _id2,
        tipo: TipoContenido.recibo,
        ref: _id,
        ahora: ahora,
      );
      final c = abrirSobre(r, ana)!;
      expect(c.tipo, TipoContenido.recibo);
      expect(c.ref, _id);
      expect(c.de, beto.publica);
    });

    test('el texto se recorta a 400', () {
      final c = abrirSobre(sobre(texto: 'a' * 900), beto)!;
      expect(c.texto, hasLength(maxTextoPrivado));
    });
  });

  group('barrio', () {
    MensajeBarrio msg({String texto = 'Hay agua en la parroquia'}) =>
        MensajeBarrio.crear(
          yo: ana,
          id: _id,
          nombre: 'Ana Q.',
          texto: texto,
          ahora: ahora,
        );

    test('firmado: viaja y se verifica', () {
      final m = msg();
      final otro = MensajeBarrio.deTexto(m.textoJson, ahora: ahora)!;
      expect(otro.texto, 'Hay agua en la parroquia');
      expect(otro.nombre, 'Ana Q.');
      expect(otro.llaveFirma, llaveFirmaDe(ana.publica));
    });

    test('si alguien cambia el texto al pasarlo, se descarta', () {
      final j = msg().aJson()..['x'] = 'Hay agua en el mercado';
      expect(MensajeBarrio.deJson(j, ahora: ahora), isNull);
    });

    test('no viajan teléfonos y caduca a las 6 h', () {
      final m = msg(texto: 'Llamen al 987 654 321');
      expect(m.texto, isNot(contains('987')));
      expect(MensajeBarrio.deJson(m.aJson(), ahora: ahora), isNotNull);
      expect(
        MensajeBarrio.deJson(m.aJson(), ahora: ahora.add(ttlBarrio)),
        isNull,
      );
    });
  });

  group('contacto por QR', () {
    test('ida y vuelta', () {
      final qr = qrDeContacto(ana.publica, 'Ana Quispe');
      final c = leerQrContacto(qr)!;
      expect(c.llave, ana.publica);
      expect(c.nombre, 'Ana Quispe');
      expect(leerQrContacto('https://ejemplo.com'), isNull);
      expect(leerQrContacto('AYNI-C1:xx:yy'), isNull);
    });

    test('nombre corto', () {
      expect(nombreCorto('Carlos Mendoza'), 'Carlos M.');
      expect(nombreCorto('  rosa  '), 'rosa');
      expect(nombreCorto(''), '');
    });
  });

  group('protocolo v2', () {
    test('hola, inventario, ack y soy van y vuelven', () {
      for (final p in <Paquete>[
        PaqueteHola(etiqueta: ana.publica.etiqueta, lleva: true),
        const PaqueteInventario(barrio: [_id], sobres: [_id2]),
        const PaqueteAck(sobres: [_id]),
        PaqueteSoy(nombre: 'Ana', llave: ana.publica),
      ]) {
        final b = codificarPaquete(p, dispositivo: _disp);
        expect(pareceV2(b), isTrue);
        final r = decodificarPaquete(b, ahora: ahora);
        expect(r.dispositivo, _disp);
        expect(r.paquete.runtimeType, p.runtimeType);
      }
    });

    test('un lote deja caer lo inválido y conserva lo demás', () {
      final m = MensajeBarrio.crear(
        yo: ana,
        id: _id,
        nombre: 'Ana',
        texto: 'Hola',
        ahora: ahora,
      );
      final s = sellarMensaje(
        yo: ana,
        para: beto.publica,
        id: _id2,
        tipo: TipoContenido.texto,
        texto: 'x',
        ahora: ahora,
      );
      final b = codificarPaquete(
        PaqueteLote(barrio: [ItemBarrio(m, 2)], sobres: [ItemSobre(s, 4)]),
        dispositivo: _disp,
      );
      final j = jsonDecode(utf8.decode(b)) as Map<String, Object?>;
      final d = j['d']! as Map<String, Object?>;
      (d['b']! as List).add({
        'm': {'id': 'x'},
        's': 1,
      });
      final r =
          decodificarPaquete(
                Uint8List.fromList(utf8.encode(jsonEncode(j))),
                ahora: ahora,
              ).paquete
              as PaqueteLote;
      expect(r.barrio.single.saltos, 2);
      expect(r.sobres.single.copias, 4);
      expect(r.descartados, 1);
    });

    test('rechaza lo que no es v2', () {
      final v1 = Uint8List.fromList(utf8.encode('{"v":1,"t":"hola"}'));
      expect(pareceV2(v1), isFalse);
      expect(
        () => decodificarPaquete(v1, ahora: ahora),
        throwsA(isA<ErrorPaquete>()),
      );
      final malo = Uint8List.fromList(
        utf8.encode('{"v":2,"t":"zzz","o":"$_disp","d":{}}'),
      );
      expect(
        () => decodificarPaquete(malo, ahora: ahora),
        throwsA(isA<ErrorPaquete>()),
      );
    });
  });
}
