import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Garantía estática: "Mi familia" no tiene ningún camino hacia la red.
void main() {
  Iterable<File> dart(String ruta) => !Directory(ruta).existsSync()
      ? const []
      : Directory(ruta)
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'));

  test('features/familia no importa Supabase, http ni el motor de sync', () {
    final prohibidos = RegExp(
      "import\\s+['\"](package:(supabase|supabase_flutter|http|gotrue|"
      "postgrest|realtime_client)/|.*core/sync/)",
    );
    // Control del propio patrón: debe detectar una importación prohibida.
    expect(
      prohibidos.hasMatch("import 'package:supabase_flutter/x.dart';"),
      isTrue,
    );
    expect(prohibidos.hasMatch("import '../../core/sync/a.dart';"), isTrue);
    final archivos = dart('lib/features/familia').toList();
    expect(archivos, isNotEmpty);
    for (final f in archivos) {
      expect(
        prohibidos.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: f.path,
      );
    }
  });

  test('los rostros solo se usan en Mi familia, el enrutador y Perfil', () {
    // Biométricos: nada que publique, sincronice o transmita (búsqueda, SOS,
    // Red cercana, comunidad) puede llegar a las muestras.
    final importaRostro = RegExp("^import\\s+['\"].*rostro/", multiLine: true);
    expect(
      importaRostro.hasMatch(
        "import '../../familia/rostro/application/rostro_providers.dart';",
      ),
      isTrue,
    );
    const permitidos = {
      'lib/app/router.dart',
      'lib/features/auth/presentation/perfil_screen.dart',
    };
    final archivos = dart('lib')
        .where((f) => !f.path.startsWith('lib/features/familia/'))
        .where((f) => !permitidos.contains(f.path))
        .toList();
    expect(archivos, isNotEmpty);
    for (final f in archivos) {
      expect(
        importaRostro.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: f.path,
      );
    }
  });

  test('ni el motor de sync ni la base principal importan "Mi familia"', () {
    final importaFamilia = RegExp(
      "^import\\s+['\"].*features/familia/",
      multiLine: true,
    );
    expect(
      importaFamilia.hasMatch("import '../features/familia/x.dart';"),
      isTrue,
    );
    final archivos = [...dart('lib/core/sync'), ...dart('lib/core/db')];
    expect(archivos, isNotEmpty);
    for (final f in archivos) {
      expect(
        importaFamilia.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: f.path,
      );
    }
  });
}
