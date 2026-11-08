import 'package:flutter/material.dart';

import '../../app/tokens.dart';

enum TonoEtiqueta { emergencia, aviso, neutral }

/// V4 · Etiqueta.
class AyniEtiqueta extends StatelessWidget {
  const AyniEtiqueta(this.texto, {this.tono = TonoEtiqueta.neutral, super.key});

  final String texto;
  final TonoEtiqueta tono;

  @override
  Widget build(BuildContext context) {
    final (fondo, color) = switch (tono) {
      TonoEtiqueta.emergencia => (
        AyniColor.emergenciaSuave,
        AyniColor.emergencia,
      ),
      TonoEtiqueta.aviso => (AyniColor.avisoSuave, AyniColor.avisoTexto),
      TonoEtiqueta.neutral => (AyniColor.neutroSuave, AyniColor.textoSec),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AyniEspacio.e8,
        vertical: AyniEspacio.e4,
      ),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(AyniRadio.r8),
      ),
      child: Text(
        texto,
        style: AyniTexto.secundarioFuerte.copyWith(color: color),
      ),
    );
  }
}
