import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/comunidad_providers.dart';
import '../domain/oficios_v4.dart';
import 'caso_publicacion.dart';

/// Vecinos que ofrecen un oficio, los más cercanos primero.
class ServiciosCategoriaScreen extends ConsumerWidget {
  const ServiciosCategoriaScreen({required this.oficioId, super.key});

  final String oficioId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final oficio = oficioPorId(oficioId);
    if (oficio == null) {
      return const AyniPantalla(
        lectura: 'Oficio no disponible.',
        centrado: true,
        hijos: [AyniVacio('Este oficio no existe.')],
      );
    }
    final lista = ref.watch(
      publicacionesProvider((
        grupo: 'servicios',
        texto: oficio.texto,
        categoria: oficio.categoria,
      )),
    );
    final cuantos = lista.value?.length;
    final resumen = cuantos == null || cuantos == 0
        ? null
        : '$cuantos cerca de ti, los más cercanos primero';
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: '${oficio.etiqueta}. ${resumen ?? ''}',
      hijos: [
        AyniTitular(titulo: oficio.etiqueta, texto: resumen),
        ...switch (lista) {
          AsyncData(:final value) when value.isEmpty => const [
            AyniVacio(
              'Aún no hay publicaciones guardadas en tu radio. Se actualizan '
              'al tener conexión.',
            ),
          ],
          AsyncData(:final value) => [for (final v in value) CasoServicio(v)],
          AsyncError() => const [
            AyniAviso(
              'No se pudieron leer los datos guardados.',
              tono: TonoAviso.aviso,
            ),
          ],
          _ => const [AyniCargando()],
        },
      ],
    );
  }
}
