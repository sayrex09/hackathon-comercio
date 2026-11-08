import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/location/geo.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../core/nearby/protocolo_nearby.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/domain/catalogo.dart';
import 'control_nearby.dart';

/// SOS que llegó de otro celular sin pasar por el servidor.
///
/// Figma dibuja un botón «Voy», pero responder exige que el pedido exista en
/// el servidor: aquí solo se conoce la zona, así que no se ofrece.
class SosRecibidoScreen extends ConsumerWidget {
  const SosRecibidoScreen({required this.id, super.key});

  final String id;

  static const _aviso =
      'Llegó de otro celular y puede no ser real. Si puedes, confirma antes '
      'de ir.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref
        .watch(entrantesNearbyProvider)
        .value
        ?.where((e) => e.id == id)
        .firstOrNull;
    final d = m == null
        ? null
        : DatosSos.deJson((jsonDecode(m.datos) as Map).cast<String, Object?>());
    if (m == null || d == null) {
      return const AyniPantalla(
        lectura: 'Esta alerta ya no está disponible.',
        centrado: true,
        hijos: [AyniVacio('Esta alerta ya no está disponible.')],
      );
    }
    final titulo = '${etiquetaCategoria(d.categoria)} · urgencia ${d.urgencia}';
    final origen =
        'De Ayni-${m.dispositivoOrigen.substring(0, 4).toUpperCase()}';
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: 'SOS recibido. $titulo. ${d.descripcion ?? ''} $_aviso',
      hijos: [
        const AyniTitular(titulo: 'SOS recibido'),
        AyniCaso(
          etiqueta: 'Sin verificar',
          tonoEtiqueta: TonoEtiqueta.aviso,
          titulo: titulo,
          detalle: d.descripcion,
          pie: [
            'Zona aproximada (~1 km): ${d.lat.toStringAsFixed(2)}, '
                '${d.lng.toStringAsFixed(2)}',
            origen,
            if (m.recibidoEn != null) haceCuanto(m.recibidoEn!),
          ].join(' · '),
        ),
        const AyniAviso(_aviso, tono: TonoAviso.aviso),
      ],
      pie: [
        AyniBoton(
          'Llamar al 105',
          estilo: EstiloBoton.secundario,
          alPresionar: () => launchUrl(Uri(scheme: 'tel', path: '105')),
        ),
      ],
    );
  }
}
