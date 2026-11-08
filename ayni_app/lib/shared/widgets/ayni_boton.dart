import 'package:flutter/material.dart';

import '../../app/tokens.dart';

enum EstiloBoton { principal, secundario, emergencia }

/// V4 · Botón. Alto 56, radio 16. Ocupa todo el ancho salvo [expandir] falso.
class AyniBoton extends StatelessWidget {
  const AyniBoton(
    this.texto, {
    required this.alPresionar,
    this.estilo = EstiloBoton.principal,
    this.expandir = true,
    super.key,
  });

  final String texto;

  /// `null` deshabilita el botón.
  final VoidCallback? alPresionar;
  final EstiloBoton estilo;
  final bool expandir;

  @override
  Widget build(BuildContext context) {
    final etiqueta = Text(texto, textAlign: TextAlign.center);
    final boton = switch (estilo) {
      EstiloBoton.principal => FilledButton(
        onPressed: alPresionar,
        child: etiqueta,
      ),
      EstiloBoton.secundario => OutlinedButton(
        onPressed: alPresionar,
        child: etiqueta,
      ),
      EstiloBoton.emergencia => FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AyniColor.emergencia,
          foregroundColor: AyniColor.sobreColor,
        ),
        onPressed: alPresionar,
        child: etiqueta,
      ),
    };
    return expandir ? SizedBox(width: double.infinity, child: boton) : boton;
  }
}
