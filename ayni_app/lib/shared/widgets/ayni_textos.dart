import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// Título de pantalla con su texto explicativo.
class AyniTitular extends StatelessWidget {
  const AyniTitular({required this.titulo, this.texto, super.key});

  final String titulo;
  final String? texto;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: AyniEspacio.e16,
    children: [
      Text(titulo, style: AyniTexto.titulo.copyWith(color: AyniColor.texto)),
      if (texto != null)
        Text(
          texto!,
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
        ),
    ],
  );
}

/// Nota centrada, habitual en el pie de las pantallas.
class AyniNota extends StatelessWidget {
  const AyniNota(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    textAlign: TextAlign.center,
    style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
  );
}
