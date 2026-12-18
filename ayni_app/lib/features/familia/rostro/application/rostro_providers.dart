import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/familia_providers.dart';
import '../data/camara_rostro.dart';
import '../data/motor_rostro.dart';
import '../data/rostros_repositorio.dart';

final rostrosRepositorioProvider = FutureProvider<RostrosRepositorio>(
  (ref) async =>
      RostrosRepositorio((await ref.watch(familiaAbiertaProvider.future)).db),
);

/// El usuario aceptó «Activar reconocimiento facial».
final rostroActivoProvider = StreamProvider<bool>((ref) async* {
  final repo = await ref.watch(rostrosRepositorioProvider.future);
  yield* repo.vigilarActivo();
});

/// Muestras de un familiar o, con `null`, las propias («Mi rostro»).
final muestrasRostroProvider = StreamProvider.family<int, String?>((
  ref,
  miembroId,
) async* {
  final repo = await ref.watch(rostrosRepositorioProvider.future);
  yield* repo.vigilarCantidad(miembroId);
});

/// Familiar → muestras, solo de los que tienen alguna.
final rostrosFamiliaProvider = StreamProvider<Map<String, int>>((ref) async* {
  final repo = await ref.watch(rostrosRepositorioProvider.future);
  yield* repo.vigilarCantidadesFamilia();
});

/// Detector y red del rostro. En pruebas se sustituye por uno falso.
final motorRostroProvider = Provider<MotorRostro>(
  (_) => const MotorRostroAndroid(),
);

/// Cada pantalla abre su propia cámara y la cierra al salir.
final camaraRostroProvider = Provider<CamaraRostro Function()>(
  (_) => CamaraRostroReal.new,
);

/// Pausa entre fotos al registrar (y antes de la primera, para que la persona
/// se acomode). En pruebas es cero.
final pausaCapturaProvider = Provider<Duration>(
  (_) => const Duration(milliseconds: 700),
);
