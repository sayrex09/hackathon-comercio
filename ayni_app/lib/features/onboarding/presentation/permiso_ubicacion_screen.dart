import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/location/proveedor_gps.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';

class PermisoUbicacionScreen extends ConsumerWidget {
  const PermisoUbicacionScreen({super.key});

  static const _titulo = 'Activa tu ubicación';
  static const _texto =
      'Así te mostramos primero a los vecinos y servicios más cercanos.';
  static const _nota =
      'Los vecinos ven un punto aproximado (50 a 150 m), no tu casa. La exacta '
      'solo la ve quien responde a tu pedido o SOS, y la moderación.';

  /// El permiso se pide solo aquí, al tocar: nunca al abrir la pantalla.
  Future<void> _activar(BuildContext context, WidgetRef ref) async {
    await ref.read(ubicacionProvider.notifier).usarGps();
    if (!context.mounted) return;
    final estado = ref.read(ubicacionProvider);
    if (estado.permiso == PermisoGps.concedido || estado.esGps) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(ubicacionProvider);
    final soloEnAjustes =
        estado.permiso == PermisoGps.denegadoSiempre ||
        estado.permiso == PermisoGps.servicioApagado;
    final aviso = estado.aviso;
    return AyniPantalla(
      lectura: '$_titulo. $_texto $_nota',
      centrado: true,
      hijos: [
        const AyniProtagonista(
          icono: Icono.mapPin,
          titulo: _titulo,
          texto: _texto,
          nota: _nota,
        ),
        if (aviso != null) AyniAviso(aviso, tono: TonoAviso.aviso),
      ],
      pie: [
        AyniBoton(
          'Activar ubicación',
          key: const Key('permiso-activar'),
          alPresionar: estado.buscando ? null : () => _activar(context, ref),
        ),
        AyniBoton(
          'Ahora no',
          key: const Key('permiso-ahora-no'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => context.go('/'),
        ),
        if (aviso != null && soloEnAjustes)
          AyniEnlace(
            'Abrir ajustes del teléfono',
            key: const Key('permiso-ajustes'),
            alTocar: ref.read(ubicacionProvider.notifier).abrirAjustes,
          ),
      ],
    );
  }
}
