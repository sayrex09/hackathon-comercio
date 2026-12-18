import 'dart:convert';
import 'dart:io';

import 'package:ayni_app/features/familia/rostro/data/motor_rostro.dart';
import 'package:ayni_app/features/familia/rostro/domain/vector_facial.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Motor de rostro real (ML Kit + LiteRT, RostroCanal.kt) sobre fotos de
/// retratos de dominio público que tool/rostro/verificar_rostro_android.sh
/// copia a la caché de la app (las fotos no van en el repositorio).
///
/// Imprime una línea `RESULTADO {json}` por foto para compararla con los
/// vectores de face-api (tool/rostro/comparar_dispositivo.py). Las fotos se
/// llaman `<persona>_<n>.jpg`: exige que fotos de la misma persona queden
/// bajo el umbral.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('motor de rostro en el dispositivo', (tester) async {
    // Debug: caché interna (run-as). Release no es depurable: caché externa
    // de la app, donde adb sí puede escribir.
    final externas = await getExternalCacheDirectories() ?? const [];
    final candidatas = [
      Directory(p.join((await getTemporaryDirectory()).path, 'rostro_pd')),
      // La carpeta la crea la app: si la creara adb, la app no podría leerla.
      for (final d in externas) Directory(p.join(d.path, 'rostro_pd')),
    ];
    for (final d in externas) {
      Directory(p.join(d.path, 'rostro_pd')).createSync(recursive: true);
    }
    final dir = candidatas.firstWhere(
      (d) => d.existsSync() && d.listSync().any((f) => f.path.endsWith('.jpg')),
      orElse: () => candidatas.first,
    );
    final fotos = !dir.existsSync()
        ? <File>[]
        : (dir
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.jpg'))
              .toList()
            ..sort((a, b) => a.path.compareTo(b.path)));
    expect(fotos, isNotEmpty, reason: 'faltan fotos en ${dir.path}');

    const motor = MotorRostroAndroid();
    final reloj = Stopwatch()..start();
    await motor.preparar();
    // ignore: avoid_print
    print('RESULTADO {"preparar_ms": ${reloj.elapsedMilliseconds}}');

    final vectores = <String, List<double>>{};
    for (final f in fotos) {
      reloj.reset();
      final a = await motor.analizar(f.path);
      final nombre = p.basenameWithoutExtension(f.path);
      // ignore: avoid_print
      print(
        'RESULTADO ${jsonEncode({'foto': nombre, 'ms': reloj.elapsedMilliseconds, 'caras': a.caras, 'ancho': a.ancho, 'giro': a.giro, 'puntos': a.puntos})}',
      );
      // logcat corta las líneas de ~1 KB: el vector va en trozos de 32.
      final v = a.vector?.toList() ?? const <double>[];
      for (var i = 0; i < v.length; i += 32) {
        // ignore: avoid_print
        print(
          'RESULTADO ${jsonEncode({'foto': nombre, 'desde': i, 'v': v.sublist(i, i + 32)})}',
        );
      }
      expect(a.caras, 1, reason: nombre);
      expect(vectorValido(a.vector), isTrue, reason: nombre);
      vectores[nombre] = a.vector!;
    }

    String persona(String n) => n.split('_').first;
    final nombres = vectores.keys.toList();
    for (var i = 0; i < nombres.length; i++) {
      for (var j = i + 1; j < nombres.length; j++) {
        final d = distancia(vectores[nombres[i]]!, vectores[nombres[j]]!);
        // ignore: avoid_print
        print('RESULTADO {"par": "${nombres[i]}~${nombres[j]}", "d": $d}');
        if (persona(nombres[i]) == persona(nombres[j])) {
          expect(
            d,
            lessThan(umbralRostro),
            reason: '${nombres[i]}~${nombres[j]}',
          );
        }
      }
    }
    // ignore: avoid_print
    print('RESULTADO FIN OK');
  });
}
