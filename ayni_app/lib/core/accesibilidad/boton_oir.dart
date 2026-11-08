import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'voz_y_enlaces.dart';

/// Lee [texto] en voz alta y avisa si el teléfono no tiene voz en español.
Future<void> leerEnVoz(
  BuildContext context,
  WidgetRef ref,
  String texto,
) async {
  try {
    await ref.read(lectorProvider).leer(texto);
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Este teléfono no tiene voz en español instalada.'),
        ),
      );
    }
  }
}

/// Botón «Oír»: lee [texto] en voz alta. Grande y con etiqueta visible
/// (no solo un icono) para adultos mayores.
class BotonOir extends ConsumerWidget {
  const BotonOir({super.key, required this.texto, this.etiqueta = 'Oír'});

  final String texto;
  final String etiqueta;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    // TalkBack ya lee la pantalla; aclaramos qué hace el botón.
    hint: 'Lee este contenido en voz alta',
    child: OutlinedButton.icon(
      onPressed: () => leerEnVoz(context, ref, texto),
      icon: const Icon(Icons.volume_up),
      label: Text(etiqueta),
    ),
  );
}
