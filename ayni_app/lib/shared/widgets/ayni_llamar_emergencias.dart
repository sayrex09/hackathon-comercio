import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tokens.dart';
import '../../core/accesibilidad/boton_oir.dart';
import '../../core/accesibilidad/voz_y_enlaces.dart';
import '../../features/emergencia/domain/numeros_oficiales.dart';
import 'ayni_boton.dart';
import 'ayni_fila.dart';
import 'ayni_hoja.dart';
import 'ayni_icono.dart';
import 'ayni_lista.dart';

const _avisoCorto = 'Ayni no reemplaza a la Policía, Bomberos ni SAMU.';

/// Fila «Llamar a emergencias», que abre la hoja con los números oficiales.
class AyniLlamarEmergencias extends StatelessWidget {
  const AyniLlamarEmergencias({super.key});

  @override
  Widget build(BuildContext context) => AyniLista(
    hijos: [
      AyniFila(
        key: const Key('llamar-emergencias'),
        icono: Icono.phone,
        titulo: 'Llamar a emergencias',
        detalle: _avisoCorto,
        tono: TonoFila.emergencia,
        alTocar: () => mostrarLlamarEmergencias(context),
      ),
    ],
  );
}

/// Los números están en el código: la hoja funciona sin red. Tocar uno abre
/// el marcador; nunca llama solo.
Future<void> mostrarLlamarEmergencias(BuildContext context) =>
    mostrarAyniHoja<void>(
      context,
      titulo: 'Llamar a emergencias',
      hijos: (hoja) => [
        AyniLista(hijos: [for (final n in numerosOficiales) _FilaNumero(n)]),
        Text(
          _avisoCorto,
          key: const Key('aviso-oficial'),
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: BotonOir(
            key: const Key('oir-aviso'),
            texto: [
              avisoNoReemplaza,
              for (final n in numerosOficiales)
                '${n.nombre}: ${n.numero.split('').join(' ')}, para ${n.para}.',
            ].join(' '),
            etiqueta: 'Oír este aviso',
          ),
        ),
        AyniBoton(
          'Cerrar',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(hoja).pop(),
        ),
      ],
    );

class _FilaNumero extends ConsumerWidget {
  const _FilaNumero(this.n);

  final NumeroOficial n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void llamar() =>
        ref.read(abrirEnlaceProvider)(Uri(scheme: 'tel', path: n.numero));
    return Semantics(
      button: true,
      label: 'Llamar a ${n.nombre}, ${n.numero}',
      onTap: llamar,
      excludeSemantics: true,
      child: AyniFila(
        key: Key('llamar-${n.numero}'),
        icono: Icono.phone,
        titulo: '${n.numero} · ${n.nombre}',
        tono: TonoFila.emergencia,
        flecha: false,
        alTocar: llamar,
      ),
    );
  }
}
