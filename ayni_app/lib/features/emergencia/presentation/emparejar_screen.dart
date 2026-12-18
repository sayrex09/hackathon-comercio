import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../core/nearby/nearby_communication_service.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import 'control_nearby.dart';

/// Iniciales del alias: «Ayni-7F3A» → «7F».
String inicialesPar(String alias) {
  final sufijo = alias.split('-').last;
  return sufijo.substring(0, sufijo.length < 2 ? sufijo.length : 2);
}

/// «¿Ves el mismo código?». La muestra [CercaScreen] mientras un celular
/// espera confirmación; desaparece sola al aceptar, rechazar o perderlo.
class VistaEmparejar extends ConsumerWidget {
  const VistaEmparejar({required this.par, super.key});

  final ParNearby par;

  static const _nota =
      'El otro celular muestra este mismo código. Si no coincide, no te '
      'conectes.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(nearbyServiceProvider);
    final id = par.endpointId;
    final codigo = (par.codigo ?? '').split('');
    final deletreado = codigo.join(', ');
    return AyniPantalla(
      banda: const BandaNearby(enCerca: true),
      lectura: '¿Ves el mismo código? $deletreado. $_nota',
      hijos: [
        const AyniTitular(titulo: '¿Ves el mismo código?'),
        AyniLista(
          hijos: [
            AyniPersona(
              nombre: par.alias,
              iniciales: inicialesPar(par.alias),
              detalle: 'Cerca de ti',
            ),
          ],
        ),
        Semantics(
          key: Key('codigo-$id'),
          label: 'Código: $deletreado',
          child: ExcludeSemantics(
            child: Row(
              spacing: AyniEspacio.e8,
              children: [for (final c in codigo) _Digito(c)],
            ),
          ),
        ),
        Text(
          _nota,
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
      ],
      pie: [
        AyniBoton(
          'Sí, es el mismo',
          key: Key('aceptar-$id'),
          alPresionar: () => s.aceptar(id),
        ),
        AyniBoton(
          'No coincide',
          key: Key('rechazar-$id'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => s.rechazar(id),
        ),
      ],
    );
  }
}

class _Digito extends StatelessWidget {
  const _Digito(this.caracter);

  final String caracter;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AyniColor.superficie,
        borderRadius: BorderRadius.circular(AyniRadio.r16),
      ),
      child: Text(
        caracter,
        style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
      ),
    ),
  );
}
