import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';

/// Publicar · paso 1: elegir el tipo de publicación.
class PublicarTipoScreen extends StatelessWidget {
  const PublicarTipoScreen({super.key});

  static const _opciones = [
    ('favor_pide', Icono.heart, 'Pido un favor', 'Para mí o para mi casa'),
    (
      'favor_ofrece',
      Icono.users,
      'Ofrezco un favor',
      'Prestar algo o dar una mano',
    ),
    (
      'servicio',
      Icono.wrench,
      'Ofrezco mi servicio',
      'Mi oficio, con precio y teléfono',
    ),
    (
      'recomendacion',
      Icono.thumbsUp,
      'Recomiendo a alguien',
      'Un vecino que hizo buen trabajo',
    ),
  ];

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(
      AyniEspacio.e16,
      0,
      AyniEspacio.e16,
      AyniEspacio.e16,
    ),
    children: [
      const AyniProgreso(paso: 1),
      const SizedBox(height: AyniEspacio.e16),
      Text(
        '¿Qué quieres publicar?',
        style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
      ),
      const SizedBox(height: AyniEspacio.e16),
      AyniLista(
        hijos: [
          for (final (tipo, icono, titulo, detalle) in _opciones)
            AyniFila(
              key: Key('publicar-tipo-$tipo'),
              icono: icono,
              titulo: titulo,
              detalle: detalle,
              alTocar: () => context.push('/publicar/nuevo?tipo=$tipo'),
            ),
        ],
      ),
    ],
  );
}
