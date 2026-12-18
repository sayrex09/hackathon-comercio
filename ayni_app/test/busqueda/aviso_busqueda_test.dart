import 'dart:convert';
import 'dart:io';

import 'package:ayni_app/core/nearby/protocolo_nearby.dart';
import 'package:ayni_app/features/busqueda/domain/aviso_busqueda.dart';
import 'package:flutter_test/flutter_test.dart';

/// Equivalencia con happyface: las salidas esperadas las produjo el código
/// ORIGINAL (`tool/equivalencia_happyface.sh` lo ejecuta con Node desde
/// `origin/happyface:src/lib/familia.ts`).
void main() {
  group('equivalencia con happyface', () {
    final datos = jsonDecode(
      File('test/busqueda/equivalencia_happyface.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final casos = (datos['casos'] as List).cast<Map<String, dynamic>>();

    test('hay casos generados', () => expect(casos, hasLength(5)));

    for (final c in casos) {
      final e = c['entrada'] as Map<String, dynamic>;
      test('«${e['nombre']}» da el mismo título y descripción', () {
        final ficha = <String, Object>{
          'nombre': e['nombre'] as String,
          if (e['edad'] != null) 'edad': e['edad'] as int,
          if ((e['senas'] as String).isNotEmpty)
            'senasParticulares': e['senas'] as String,
        };
        final a = componerAviso(ficha);
        expect(a.titulo, c['titulo']);
        expect(a.descripcion, c['descripcion']);
      });
    }
  });

  group('diferencias a propósito', () {
    test('sin nombre autorizado: «persona», con la edad si se autorizó', () {
      expect(
        componerAviso({'edad': 8}).titulo,
        'Desaparecido/a: persona (8 años)',
      );
      expect(componerAviso({}).titulo, 'Desaparecido/a: persona');
    });

    test('un nombre con emoji no se parte por la mitad al recortar', () {
      // 77 unidades + un emoji (2 unidades) cruzando el límite de 80.
      final nombre = '${'a' * 62}😀b';
      final t = tituloDesaparecido(nombre: nombre);
      expect(t.length, lessThanOrEqualTo(maxTituloAviso));
      expect(() => utf8.encode(t), returnsNormally);
      expect(t.runes.last, isNot(inInclusiveRange(0xD800, 0xDFFF)));
    });

    test(
      'la descripción cabe en un SOS de Nearby y no pierde la frase final',
      () {
        final a = componerAviso({
          'descripcionFisica': 'x' * 400,
          'senasParticulares': 'y' * 400,
        });
        expect(a.descripcion.length, lessThanOrEqualTo(maxDescripcion));
        expect(a.descripcion, endsWith(fraseUltimoLugar));
        expect(limpiarDescripcion(a.descripcion), a.descripcion);
      },
    );

    test('orden y etiquetas de los campos autorizados', () {
      final a = componerAviso({
        'nombre': 'Rosa',
        'descripcionFisica': 'Cabello canoso',
        'estatura': 150,
        'senasParticulares': 'Usa lentes',
        'ropaHabitual': 'Chompa roja',
        'lugaresFrecuentes': 'Mercado central',
      });
      expect(
        a.descripcion,
        'Cabello canoso. Estatura: 150 cm. Señas: Usa lentes. '
        'Ropa: Chompa roja. Suele estar en: Mercado central. $fraseUltimoLugar',
      );
    });

    test('oculta teléfonos escritos en las señas', () {
      final a = componerAviso({'senasParticulares': 'llamar al 987 654 321'});
      expect(a.descripcion, isNot(contains('987')));
      expect(a.descripcion, contains('[número oculto]'));
    });

    test('ignora claves que no conoce (p. ej. datos médicos)', () {
      final a = componerAviso({'condicionesMedicas': 'diabetes'});
      expect(a.descripcion, fraseUltimoLugar);
    });
  });

  test('recortarSeguro no parte pares sustitutos', () {
    expect(recortarSeguro('ab😀', 3), 'ab');
    expect(recortarSeguro('ab😀', 4), 'ab😀');
    expect(recortarSeguro('abc', 10), 'abc');
  });
}
