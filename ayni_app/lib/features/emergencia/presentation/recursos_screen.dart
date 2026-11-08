import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/comunidad_repository.dart';
import '../../community/domain/catalogo.dart';
import '../../community/presentation/caso_publicacion.dart';
import 'control_nearby.dart';

/// Recursos que ofrecen los vecinos, guardados en el teléfono.
class RecursosScreen extends ConsumerWidget {
  const RecursosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final lista =
        ref
            .watch(
              publicacionesProvider((
                grupo: 'recursos',
                texto: '',
                categoria: null,
              )),
            )
            .value ??
        const <PublicacionVista>[];
    final contacto = modo.ultimoContacto;
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: 'Recursos cerca. Disponible sin internet.',
      hijos: [
        AyniTitular(
          titulo: 'Recursos cerca',
          texto: contacto == null
              ? 'Disponible sin internet'
              : 'Disponible sin internet · actualizado ${horaCorta(contacto)}',
        ),
        if (lista.isEmpty)
          const AyniVacio('Aún nadie ofrece recursos.', icono: Icono.droplet)
        else
          AyniLista(
            hijos: [
              for (final v in lista)
                AyniFila(
                  key: Key('recurso-${v.p.clientId}'),
                  icono: Icono.droplet,
                  titulo: v.p.titulo,
                  detalle:
                      '${etiquetaCategoria(v.p.categoria)} · '
                      '${distanciaAprox(v.distanciaM)}',
                  alTocar: () => abrirPublicacion(context, v),
                ),
            ],
          ),
        AyniEnlace(
          'Ofrecer un recurso',
          key: const Key('ofrecer-recurso'),
          alTocar: () =>
              context.push('/publicar/nuevo?tipo=emergencia_recurso'),
        ),
      ],
      pie: [
        AyniBoton(
          'Ver en el mapa',
          key: const Key('recursos-mapa'),
          alPresionar: () => context.go('/mapa?grupo=recursos'),
        ),
      ],
    );
  }
}
