import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';

enum TonoAviso { info, aviso, emergencia, exito }

/// V4 · Aviso.
class AyniAviso extends StatelessWidget {
  const AyniAviso(this.texto, {this.tono = TonoAviso.info, super.key});

  final String texto;
  final TonoAviso tono;

  @override
  Widget build(BuildContext context) {
    final (fondo, icono, color) = switch (tono) {
      TonoAviso.info => (AyniColor.neutroSuave, Icono.info, AyniColor.textoSec),
      TonoAviso.aviso => (
        AyniColor.avisoSuave,
        Icono.alert,
        AyniColor.avisoTexto,
      ),
      TonoAviso.emergencia => (
        AyniColor.emergenciaSuave,
        Icono.alert,
        AyniColor.emergencia,
      ),
      TonoAviso.exito => (
        AyniColor.primarioSuave,
        Icono.checkCircle,
        AyniColor.primario,
      ),
    };
    return Container(
      padding: const EdgeInsets.all(AyniEspacio.e16),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(AyniRadio.r16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AyniIcono(icono, color: color),
          const SizedBox(width: AyniEspacio.e12),
          Expanded(
            child: Text(
              texto,
              style: AyniTexto.secundario.copyWith(color: AyniColor.texto),
            ),
          ),
        ],
      ),
    );
  }
}
