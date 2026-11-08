import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../core/db/ayni_database.dart';
import '../../../shared/widgets/ayni_llamar_emergencias.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/domain/catalogo.dart';
import 'control_nearby.dart';

/// Directorio descargado (bomberos, SAMU, albergues…): disponible sin red.
class DirectorioScreen extends ConsumerWidget {
  const DirectorioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(recursosProvider).value ?? const <RecursoLocal>[];
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: 'Grupos y teléfonos. Esta lista funciona sin internet.',
      hijos: [
        const AyniTitular(
          titulo: 'Grupos y teléfonos',
          texto: 'Esta lista funciona sin internet.',
        ),
        const AyniLlamarEmergencias(),
        Text(
          'En tu barrio',
          style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
        ),
        if (lista.isEmpty)
          const AyniVacio(
            'El directorio se descarga la primera vez que hay conexión.',
            icono: Icono.phone,
          )
        else
          AyniLista(
            key: const Key('directorio'),
            hijos: [
              for (final x in lista)
                AyniFila(
                  key: Key('directorio-${x.id}'),
                  icono: x.telefono == null ? Icono.mapPin : Icono.phone,
                  titulo: x.nombre,
                  detalle: [
                    recursosTipo[x.tipo]?.$1 ?? x.tipo,
                    ?x.direccion,
                    ?x.zona,
                  ].join(' · '),
                  flecha: x.telefono != null,
                  alTocar: x.telefono == null
                      ? null
                      : () => ref.read(abrirEnlaceProvider)(
                          Uri(scheme: 'tel', path: x.telefono),
                        ),
                ),
            ],
          ),
      ],
    );
  }
}
