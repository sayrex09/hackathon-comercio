import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/modos/modo_app.dart';
import '../../../core/modos/modos_providers.dart';
import '../../../core/nearby/activacion_nearby.dart';
import '../../../core/nearby/nearby_communication_service.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../core/nearby/permisos_nearby.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/presentation/widgets.dart';

/// Texto que se muestra UNA vez antes de pedir permisos. Lo que dice debe
/// ser cierto: ver docs/ayni-2.0/nearby-limites.md.
const textoExplicacionNearby =
    'Ayni buscará teléfonos con Ayni a unos metros, usando Bluetooth y '
    'Wi-Fi, sin internet.\n\n'
    '• Este teléfono será visible con un nombre al azar (por ejemplo '
    '«Ayni-7F3A»), nunca con tu nombre.\n'
    '• Solo se envía lo que tú decidas compartir (tus SOS), y solo a '
    'teléfonos que conectes comparando un código.\n'
    '• Gasta más batería mientras está encendido. Puedes apagarlo cuando '
    'quieras.\n\n'
    'Android te pedirá permiso para Bluetooth, dispositivos Wi-Fi cercanos '
    'y ubicación.';

/// Flujo único para encender Nearby desde cualquier botón.
///
/// Si ya se autorizó antes y Android mantiene los permisos, no se muestra
/// nada: se enciende en el acto.
Future<void> activarNearbyDesdeUi(BuildContext context, WidgetRef ref) async {
  final act = ref.read(activacionNearbyProvider);
  var r = await act.activar();
  if (r == ResultadoActivacion.faltaConsentimiento) {
    if (!context.mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        key: const Key('dialogo-nearby'),
        title: const Text('Comunicación con teléfonos cercanos'),
        content: const SingleChildScrollView(
          child: Text(textoExplicacionNearby),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Ahora no'),
          ),
          FilledButton(
            key: const Key('dialogo-nearby-aceptar'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Entendido, activar'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    r = await act.activar(conConsentimiento: true);
  }
  if (!context.mounted) return;
  switch (r) {
    case ResultadoActivacion.sinPermisos:
      avisar(
        context,
        'Sin esos permisos no se pueden encontrar teléfonos cerca.',
      );
    case ResultadoActivacion.permisosBloqueados:
      avisar(
        context,
        'Activa Bluetooth, dispositivos Wi-Fi cercanos y ubicación para '
        'Ayni en Ajustes.',
      );
      await abrirAjustesApp();
    case ResultadoActivacion.error:
      final e = ref.read(nearbyServiceProvider).estado.error;
      if (e != null) avisar(context, e);
    case ResultadoActivacion.activado ||
        ResultadoActivacion.yaActivo ||
        ResultadoActivacion.faltaConsentimiento:
      break;
  }
}

/// (icono, texto, color) de cada fase. Siempre hay texto: el color nunca
/// es la única señal.
(IconData, String, Color) aspectoFase(EstadoNearby e) => switch (e.fase) {
  FaseNearby.desactivado => (
    Icons.portable_wifi_off,
    'Nearby desactivado',
    Colors.grey.shade700,
  ),
  FaseNearby.buscando => (
    Icons.wifi_tethering,
    'Nearby: buscando teléfonos…',
    Colors.blue.shade800,
  ),
  FaseNearby.conectado => (
    Icons.link,
    'Nearby: conectado a ${e.conectados} '
        '${e.conectados == 1 ? 'teléfono' : 'teléfonos'}',
    AyniColors.verde,
  ),
  FaseNearby.transmitiendo => (
    Icons.cell_tower,
    'Nearby: transmitiendo SOS…',
    Colors.deepOrange.shade800,
  ),
};

/// Estado + interruptor manual de Nearby. Va en la banda del shell y en
/// «Teléfonos cercanos».
class ControlNearby extends ConsumerWidget {
  const ControlNearby({this.oscuro = false, super.key});

  /// Sobre fondo oscuro/rojo (bandas del shell).
  final bool oscuro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final e = ref.watch(estadoNearbyProvider).value ?? const EstadoNearby();
    final directa = ref.watch(reconexionDirectaProvider).value ?? false;
    final (icono, texto, color) = aspectoFase(e);
    final fg = oscuro ? Colors.white : color;
    return Row(
      key: Key('nearby-fase-${e.fase.name}'),
      children: [
        Icon(icono, color: fg, semanticLabel: ''),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            key: const Key('nearby-fase-texto'),
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        if (e.activo)
          OutlinedButton(
            key: const Key('nearby-apagar'),
            style: oscuro
                ? OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white),
                  )
                : null,
            onPressed: () => ref.read(activacionNearbyProvider).desactivar(),
            child: const Text('Apagar'),
          )
        else
          FilledButton(
            key: const Key('nearby-encender'),
            style: oscuro
                ? FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                  )
                : null,
            onPressed: () => activarNearbyDesdeUi(context, ref),
            // «Reconectar» cuando es un toque; «Activar» si hará preguntas.
            child: Text(directa ? 'Reconectar' : 'Activar'),
          ),
      ],
    );
  }
}

/// Banda de estado sin internet o en emergencia, o con la red cercana
/// encendida. En modo normal y con la red apagada no ocupa espacio.
class BandaNearby extends ConsumerWidget {
  const BandaNearby({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoAppProvider);
    final offline = ref.watch(
      modoProvider.select((m) => m.value?.offline ?? false),
    );
    final e = ref.watch(estadoNearbyProvider).value ?? const EstadoNearby();
    if (modo == ModoApp.normal && !e.activo) return const SizedBox.shrink();
    final (tono, texto) = switch (e.fase) {
      FaseNearby.desactivado =>
        offline
            ? (TonoBanda.neutro, 'Sin internet · Red apagada')
            : (TonoBanda.aviso, 'Emergencia · Red apagada'),
      FaseNearby.buscando => (TonoBanda.aviso, 'Buscando celulares cercanos…'),
      FaseNearby.conectado => (
        TonoBanda.exito,
        'Conectada a ${e.conectados} '
            '${e.conectados == 1 ? 'celular' : 'celulares'}',
      ),
      FaseNearby.transmitiendo => (
        TonoBanda.aviso,
        'Enviando tu SOS a celulares cercanos…',
      ),
    };
    return AyniBanda(
      texto,
      key: const Key('banda-nearby'),
      tono: tono,
      textoAccion: e.activo ? 'Apagar' : 'Encender',
      claveAccion: Key(e.activo ? 'nearby-apagar' : 'nearby-encender'),
      alAccionar: e.activo
          ? () => ref.read(activacionNearbyProvider).desactivar()
          : () => activarNearbyDesdeUi(context, ref),
      alTocar: () => context.push('/cerca'),
    );
  }
}
