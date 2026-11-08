import 'package:flutter/material.dart';

/// Enlace de texto verde; el área táctil mide 56 de alto.
class AyniEnlace extends StatelessWidget {
  const AyniEnlace(this.texto, {required this.alTocar, super.key});

  final String texto;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) => TextButton(
    style: TextButton.styleFrom(minimumSize: const Size.fromHeight(56)),
    onPressed: alTocar,
    child: Text(texto, textAlign: TextAlign.center),
  );
}
