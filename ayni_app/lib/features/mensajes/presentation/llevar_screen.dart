import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/mensajes_providers.dart';
import '../data/almacen_mensajes.dart';
import 'mensajes_widgets.dart';

/// Flujo 11 · 6: ayudar a que lleguen los mensajes de los vecinos.
class LlevarScreen extends ConsumerWidget {
  const LlevarScreen({super.key});

  Future<void> _borrar(BuildContext context, WidgetRef ref) async {
    final si = await confirmarMensajes(
      context,
      titulo: '¿Borrar lo que llevas?',
      texto:
          'Se borran los sobres sellados de vecinos que llevas. Tus mensajes '
          'no se borran.',
      accion: 'Borrar todo lo guardado',
    );
    if (!si || !context.mounted) return;
    await ref.read(motorMensajesProvider).borrarLoQueLlevo();
    if (context.mounted) avisarMensajes(context, 'Listo: ya no llevas sobres.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final motor = ref.watch(motorMensajesProvider);
    final llevar = ref.watch(llevarProvider).value ?? false;
    final compartir = ref.watch(compartirInternetProvider).value ?? false;
    final cuidar = ref.watch(cuidarBateriaProvider).value ?? true;
    final carga =
        ref.watch(cargaAjenaProvider).value ?? (sobres: 0, vecinos: 0);
    final resumen = carga.sobres == 0
        ? 'Ahora no llevas mensajes de vecinos.'
        : 'Hoy llevas ${carga.sobres} '
              '${carga.sobres == 1 ? 'mensaje sellado' : 'mensajes sellados'} '
              'de ${carga.vecinos} '
              '${carga.vecinos == 1 ? 'vecino' : 'vecinos'}.';
    return AyniPantalla(
      lectura:
          'Ayuda a que lleguen. Tu celular puede llevar mensajes sellados de '
          'tus vecinos y entregarlos cuando se crucen. $resumen',
      banda: const BandaNearby(),
      hijos: [
        const AyniTitular(
          titulo: 'Ayuda a que lleguen',
          texto:
              'Tu celular puede llevar mensajes sellados de tus vecinos y '
              'entregarlos cuando se crucen.',
        ),
        Material(
          color: AyniColor.superficie,
          borderRadius: BorderRadius.circular(AyniRadio.r16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              FilaInterruptor(
                key: const Key('llevar-mensajes'),
                titulo: 'Llevar mensajes de vecinos',
                detalle:
                    'Hasta $capacidadAjenos sobres sellados. No puedes '
                    'leerlos.',
                valor: llevar,
                alCambiar: motor.fijarLlevar,
              ),
              const Divider(height: 1, color: AyniColor.separador),
              FilaInterruptor(
                key: const Key('compartir-internet'),
                titulo: 'Compartir mi internet',
                detalle:
                    'Si tienes datos, envía lo que llegó por la red cercana.',
                valor: compartir,
                alCambiar: motor.fijarCompartirInternet,
              ),
              const Divider(height: 1, color: AyniColor.separador),
              FilaInterruptor(
                key: const Key('cuidar-bateria'),
                titulo: 'Cuidar mi batería',
                detalle: 'Deja de llevar mensajes con menos de 20 %.',
                valor: cuidar,
                alCambiar: motor.fijarCuidarBateria,
              ),
            ],
          ),
        ),
        AyniAviso(resumen, key: const Key('llevar-resumen')),
        AyniEnlace(
          'Borrar todo lo guardado',
          key: const Key('llevar-borrar'),
          color: AyniColor.emergencia,
          alTocar: carga.sobres == 0
              ? () => avisarMensajes(context, 'No llevas sobres de vecinos.')
              : () => _borrar(context, ref),
        ),
      ],
    );
  }
}
