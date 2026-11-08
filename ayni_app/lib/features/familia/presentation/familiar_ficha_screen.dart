import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../application/familia_providers.dart';
import '../data/familia_database.dart';
import 'mi_familia_screen.dart';

/// Ficha de un familiar.
///
/// [alPerderse] lo aporta el enrutador: así Mi familia no depende de nada que
/// pueda enviar datos fuera del teléfono.
class FamiliarFichaScreen extends ConsumerWidget {
  const FamiliarFichaScreen({
    required this.id,
    required this.alPerderse,
    super.key,
  });

  final String id;
  final Future<void> Function(BuildContext, WidgetRef, Miembro) alPerderse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(miembroProvider(id)).value;
    if (m == null) {
      return const AyniPantalla(
        lectura: 'Familiar no encontrado.',
        hijos: [AyniCargando()],
      );
    }
    final senas = ref
        .watch(perfilBusquedaProvider(id))
        .value
        ?.senasParticulares;
    final aviso = ref.watch(avisoAbiertoProvider(id)).value;
    return AyniPantalla(
      lectura: 'Ficha de ${m.nombre}.',
      hijos: [
        AyniLista(
          hijos: [AyniPersona(nombre: m.nombre, detalle: detalleFamiliar(m))],
        ),
        if (senas != null)
          AyniLista(
            hijos: [AyniFila(icono: Icono.file, titulo: senas, flecha: false)],
          ),
      ],
      pie: [
        if (aviso == null) ...[
          AyniBoton(
            'Se perdió',
            key: const Key('familiar-se-perdio'),
            estilo: EstiloBoton.emergencia,
            alPresionar: () => alPerderse(context, ref, m),
          ),
          Text(
            'Dos toques: publica un SOS para que los vecinos ayuden a buscarlo.',
            textAlign: TextAlign.center,
            style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
          ),
        ] else
          AyniBoton(
            'Ver su SOS',
            key: const Key('familiar-ver-sos'),
            estilo: EstiloBoton.emergencia,
            alPresionar: () => context.push('/familia/$id/sos'),
          ),
        AyniBoton(
          'Editar datos',
          key: const Key('familiar-editar'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => context.push('/familia/$id/editar'),
        ),
      ],
    );
  }
}
