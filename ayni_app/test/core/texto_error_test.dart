import 'dart:io';

import 'package:ayni_app/core/db/cifrado.dart';
import 'package:ayni_app/core/errores/texto_error.dart';
import 'package:ayni_app/core/nearby/transporte_nearby_connections.dart';
import 'package:ayni_app/core/sync/api_remota.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('textoDeError: siempre algo que una persona entienda', () {
    test('las validaciones propias pasan tal cual', () {
      expect(
        textoDeError(ArgumentError('Escribe un título de 3 a 80 letras')),
        'Escribe un título de 3 a 80 letras',
      );
    });

    test('sin red: dice que queda guardado y se enviará', () {
      expect(
        textoDeError(const SocketException('Failed host lookup')),
        textoSinConexion,
      );
      expect(
        textoDeError(ErrorRemoto(ClaseError.red, 'ClientException: refused')),
        textoSinConexion,
      );
    });

    test('mensajes del servidor de Ayni (AY0xx, P0001) se conservan', () {
      expect(
        textoDeError(
          ErrorRemoto(
            ClaseError.permanente,
            'Verifica tu cuenta',
            codigo: 'AY004',
          ),
        ),
        'Verifica tu cuenta',
      );
      expect(
        textoDeError(
          ErrorRemoto(
            ClaseError.permanente,
            'Elige una plantilla',
            codigo: 'P0001',
          ),
        ),
        'Elige una plantilla',
      );
    });

    test('errores técnicos de Postgres/PostgREST no se muestran', () {
      final rls = textoDeError(
        ErrorRemoto(
          ClaseError.permanente,
          'new row violates row-level security policy for table "x"',
          codigo: '42501',
        ),
      );
      expect(rls, 'No tienes permiso para hacer esto.');
      final tipo = textoDeError(
        ErrorRemoto(
          ClaseError.permanente,
          'invalid input syntax for type uuid: "abc"',
          codigo: '22P02',
        ),
      );
      expect(tipo, textoErrorGenerico);
    });

    test('excepciones desconocidas: texto genérico, nunca toString()', () {
      final t = textoDeError(StateError('Bad state: No element'));
      expect(t, textoErrorGenerico);
      expect(t, isNot(contains('Bad state')));
      expect(
        textoDeError(Exception('boom'), generico: 'Reintenta.'),
        'Reintenta.',
      );
    });

    test('base cifrada: el mensaje apto, sin la causa técnica', () {
      final t = textoDeError(
        ErrorBaseCifrada('La clave no es válida.', 'SqliteException(26)'),
      );
      expect(t, 'La clave no es válida.');
    });

    test('Nearby: el texto en español del código', () {
      expect(
        textoDeError(const EstadoNearbyException(8007, 'x')),
        contains('Bluetooth'),
      );
    });
  });
}
