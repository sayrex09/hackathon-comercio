import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../application/familia_providers.dart';
import '../data/familia_database.dart';
import '../rostro/application/rostro_providers.dart';
import '../rostro/presentation/rostro_comunes.dart';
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
    final rostroActivo = ref.watch(rostroActivoProvider).value ?? false;
    final muestras = rostroActivo
        ? ref.watch(muestrasRostroProvider(id)).value ?? 0
        : 0;
    return AyniPantalla(
      lectura: 'Ficha de ${m.nombre}.',
      hijos: [
        AyniLista(
          hijos: [AyniPersona(nombre: m.nombre, detalle: detalleFamiliar(m))],
        ),
        if (senas != null || rostroActivo)
          AyniLista(
            hijos: [
              if (senas != null)
                AyniFila(icono: Icono.file, titulo: senas, flecha: false),
              if (rostroActivo)
                AyniFila(
                  key: const Key('familiar-rostro'),
                  icono: Icono.user,
                  titulo: muestras > 0
                      ? 'Rostro registrado'
                      : 'Sin rostro registrado',
                  detalle: muestras > 0
                      ? '$muestras ${muestras == 1 ? 'muestra' : 'muestras'}, '
                            'solo en este celular'
                      : 'Igual puedes avisar si se pierde',
                  flecha: false,
                ),
            ],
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
            'Dos toques: publica un SOS para que los vecinos ayuden a buscar '
            'a ${primerNombre(m.nombre)}.',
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
        if (muestras > 0)
          AyniEnlace(
            'Borrar su rostro',
            key: const Key('familiar-borrar-rostro'),
            color: AyniColor.emergencia,
            alTocar: () =>
                borrarRostro(context, ref, miembroId: id, nombre: m.nombre),
          )
        else
          AyniEnlace(
            'Registrar su rostro',
            key: const Key('familiar-registrar-rostro'),
            alTocar: () => context.push('/familia/$id/rostro'),
          ),
      ],
    );
  }
}
