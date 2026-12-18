import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';

/// Lista sin elementos. No está dibujado en Figma: sale de los tokens.
class AyniVacio extends StatelessWidget {
  const AyniVacio(this.texto, {this.icono = Icono.search, super.key});

  final String texto;
  final Icono icono;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AyniEspacio.e16,
      vertical: AyniEspacio.e24,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: AyniEspacio.e8,
      children: [
        AyniIcono(icono, color: AyniColor.textoSec, tamano: 48),
        Text(
          texto,
          textAlign: TextAlign.center,
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
        ),
      ],
    ),
  );
}

/// Carga en curso. No está dibujado en Figma: sale de los tokens.
class AyniCargando extends StatelessWidget {
  const AyniCargando({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: 'Cargando',
      child: const Padding(
        padding: EdgeInsets.all(AyniEspacio.e24),
        child: CircularProgressIndicator(color: AyniColor.primario),
      ),
    ),
  );
}
