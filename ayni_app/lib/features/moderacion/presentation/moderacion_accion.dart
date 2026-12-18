import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sync/api_remota.dart';
import '../../../core/sync/sync_providers.dart';
import '../../community/presentation/widgets.dart';
import '../application/moderacion_providers.dart';

/// Ejecuta una acción de moderación y actualiza el modo y la lista.
///
/// Devuelve el resultado, o `null` si falló. Si el servidor niega el rol
/// (42501) lleva a «Solo moderadores»; ocultar los botones es solo comodidad,
/// la barrera es el servidor.
Future<T?> ejecutarModeracion<T extends Object>(
  BuildContext context,
  WidgetRef ref,
  Future<T> Function() accion,
) async {
  try {
    final resultado = await accion();
    await ref.read(syncEngineProvider).sincronizar(forzar: true);
    ref.invalidate(emergenciasModeracionProvider);
    return resultado;
  } on ErrorRemoto catch (e) {
    if (!context.mounted) return null;
    if (e.codigo == '42501') {
      context.pushReplacement('/moderacion/sin-permiso');
    } else {
      avisar(
        context,
        e.clase == ClaseError.red
            ? 'Sin conexión: la moderación requiere conexión.'
            : e.mensaje,
      );
    }
    return null;
  }
}
