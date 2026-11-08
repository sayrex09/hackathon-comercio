import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../application/comunidad_providers.dart';

/// Respuestas de una publicación y campo para comentar.
class SeccionRespuestas extends ConsumerStatefulWidget {
  const SeccionRespuestas({
    required this.publicacion,
    required this.alComentar,
    this.miFavor = false,
    super.key,
  });

  final PublicacionLocal publicacion;
  final Future<void> Function(Future<void> Function(), String) alComentar;

  /// Encabezado «N vecinos se ofrecieron» en lugar de «Respuestas».
  final bool miFavor;

  @override
  ConsumerState<SeccionRespuestas> createState() => _SeccionRespuestasState();
}

class _SeccionRespuestasState extends ConsumerState<SeccionRespuestas> {
  final _comentario = TextEditingController();

  @override
  void dispose() {
    _comentario.dispose();
    super.dispose();
  }

  String _titulo(int ayudan) => !widget.miFavor
      ? 'Respuestas'
      : '$ayudan ${ayudan == 1 ? 'vecino se ofreció' : 'vecinos se ofrecieron'}';

  @override
  Widget build(BuildContext context) {
    final p = widget.publicacion;
    final r = ref.watch(respuestasProvider(p.id));
    final ayudan = r.value?.where((x) => x.esAyuda).length ?? 0;
    final vacia = widget.miFavor
        ? 'Aún nadie se ha ofrecido.'
        : 'Aún no hay respuestas.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AyniEspacio.e12,
      children: [
        Text(
          _titulo(ayudan),
          style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
        ),
        switch (r) {
          AsyncData(:final value) when value.isEmpty => AyniVacio(
            vacia,
            icono: Icono.message,
          ),
          AsyncData(:final value) => AyniLista(
            hijos: [
              for (final x in value)
                AyniFila(
                  icono: switch (x.tipo) {
                    'voy_en_camino' => Icono.navigation,
                    'ofrezco_ayuda' => Icono.heart,
                    _ => Icono.message,
                  },
                  titulo: x.nombre,
                  detalle:
                      '${x.texto ?? (x.tipo == 'voy_en_camino' ? 'Va en camino' : 'Puede ayudar')}'
                      ' · ${haceCuanto(x.creadoEn)}',
                  flecha: false,
                ),
            ],
          ),
          AsyncError() => const AyniAviso(
            'Las respuestas se consultan con conexión.',
            key: Key('respuestas-sin-red'),
          ),
          _ => const AyniCargando(),
        },
        AyniCampo(
          etiqueta: 'Comentar',
          controlador: _comentario,
          claveCampo: const Key('comentario'),
        ),
        AyniBoton(
          'Enviar comentario',
          key: const Key('comentar'),
          estilo: EstiloBoton.secundario,
          alPresionar: () {
            final texto = _comentario.text.trim();
            if (texto.isEmpty) return;
            _comentario.clear();
            widget.alComentar(
              () => ref
                  .read(accionesProvider)
                  .responder(p, 'comentario', texto: texto),
              'Comentario guardado.',
            );
          },
        ),
      ],
    );
  }
}
