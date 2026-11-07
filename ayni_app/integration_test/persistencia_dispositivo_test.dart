import 'dart:io';

import 'package:ayni_app/core/db/cifrado.dart';
import 'package:ayni_app/core/db/db_providers.dart';
import 'package:ayni_app/core/sync/cola_offline.dart';
import 'package:ayni_app/features/familia/data/familia_almacen.dart';
import 'package:ayni_app/features/familia/data/familia_database.dart';
import 'package:ayni_app/features/familia/data/familia_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;

/// Persistencia en el dispositivo con Keystore y SQLite3MultipleCiphers
/// reales, a través de un reinicio del proceso. `flutter test` desinstala la
/// app al terminar, así que se usa el MISMO APK lanzado dos veces
/// (tool/verificar_persistencia_android.sh):
///   1er arranque: no hay familia.db -> fase "escribir"
///   am force-stop (mata el proceso)
///   2º arranque: familia.db existe -> fase "verificar"
/// No usa la red ni Supabase: autor ficticio, nada se sincroniza.
const faseForzada = String.fromEnvironment('FASE');
const autor = 'prueba-dispositivo';
const tituloMarcador = 'MarcadorPersistenciaAyni';
const medicoMarcador = 'MarcadorMedicoAyni';

Future<String> textoCrudo(File f) async =>
    String.fromCharCodes(await f.readAsBytes());

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('persistencia en dispositivo', (tester) async {
    final dir = await directorioDatos();
    final fPrincipal = File(p.join(dir.path, 'ayni.db'));
    final fFamilia = await archivoFamilia();
    final fase = faseForzada.isNotEmpty
        ? faseForzada
        : (fFamilia.existsSync() ? 'verificar' : 'escribir');
    // ignore: avoid_print
    print('RESULTADO fase=$fase');

    final principal = await abrirBaseDeLaApp();
    final familia = await abrirFamiliaDeLaApp();
    final motor = await principal.db
        .customSelect('select sqlite3mc_version() v')
        .getSingle();
    // ignore: avoid_print
    print('RESULTADO motor=${motor.read<String>('v')} dir=${dir.path}');

    if (fase == 'escribir') {
      expect(fPrincipal.existsSync(), isTrue);
      await ColaOffline(principal.db).crearPublicacion(
        autorId: autor,
        tipo: 'servicio',
        titulo: tituloMarcador,
        lat: -12.1196,
        lng: -77.03,
      );
      final repo = FamiliaRepository(familia.db);
      final id = await repo.agregarMiembro(
        nombre: 'Rosa Persistencia',
        condicionesMedicas: medicoMarcador,
      );
      await repo.agregarContacto(
        miembroId: id,
        nombre: 'Luis',
        telefono: '987654321',
      );
    } else {
      expect(principal.reiniciada, isFalse, reason: 'la clave sobrevivió');
      expect(familia.reiniciada, isFalse, reason: 'la clave sobrevivió');
      final outbox = await principal.db.select(principal.db.outbox).get();
      expect(outbox, hasLength(1));
      final pubs = await principal.db.select(principal.db.publicaciones).get();
      expect(pubs.single.titulo, tituloMarcador);
      expect(pubs.single.pendiente, isTrue);
      final repo = FamiliaRepository(familia.db);
      final miembros = await repo.miembros();
      expect(miembros.single.condicionesMedicas, medicoMarcador);
      expect((await repo.contactos()).single.telefono, '987654321');

      // Claves en el Keystore: existen, son distintas y no están en SQLite.
      final kP = await AlmacenClavesSeguro(espacio: 'ayni_principal')
          .leer('ayni.bd.principal.v1');
      final kF = await almacenFamilia().leer(nombreClaveFamilia);
      expect(kP, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(kF, matches(RegExp(r'^[0-9a-f]{64}$')));
      expect(kP, isNot(kF));
      // ignore: avoid_print
      print(
        'RESULTADO verificar: outbox=1 publicacion=1 miembros=1 contactos=1',
      );
    }

    await principal.db.close();
    await familia.db.close();

    // En disco: ni cabecera SQLite estándar ni texto en claro.
    for (final f in [fPrincipal, fFamilia]) {
      final crudo = await textoCrudo(f);
      expect(crudo.startsWith('SQLite format 3'), isFalse, reason: f.path);
      expect(crudo.contains(tituloMarcador), isFalse, reason: f.path);
      expect(crudo.contains(medicoMarcador), isFalse, reason: f.path);
      expect(crudo.contains('Rosa Persistencia'), isFalse, reason: f.path);
    }
    // ignore: avoid_print
    print(
      'RESULTADO $fase OK tamaños: ayni.db=${fPrincipal.lengthSync()} '
      'familia.db=${fFamilia.lengthSync()}',
    );
  });
}
