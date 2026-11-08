import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';

enum TonoBanda { neutro, aviso, exito }

/// V4 · Banda de estado, sobre el encabezado.
class AyniBanda extends StatelessWidget {
  const AyniBanda(
    this.texto, {
    this.tono = TonoBanda.neutro,
    this.textoAccion,
    this.alAccionar,
    this.claveAccion,
    this.alTocar,
    super.key,
  });

  final String texto;
  final TonoBanda tono;
  final String? textoAccion;
  final VoidCallback? alAccionar;
  final Key? claveAccion;

  /// Toque en la banda, fuera de la acción.
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final (fondo, icono) = switch (tono) {
      TonoBanda.neutro => (AyniColor.neutroSuave, Icono.wifiOff),
      TonoBanda.aviso => (AyniColor.avisoSuave, Icono.users),
      TonoBanda.exito => (AyniColor.primarioSuave, Icono.users),
    };
    final contenido = Padding(
      // Con acción, el botón de 48 ya da el alto de la banda.
      padding: textoAccion == null
          ? const EdgeInsets.fromLTRB(
              AyniEspacio.e24,
              AyniEspacio.e16,
              AyniEspacio.e24,
              AyniEspacio.e8,
            )
          : const EdgeInsets.fromLTRB(
              AyniEspacio.e24,
              AyniEspacio.e4,
              AyniEspacio.e8,
              AyniEspacio.e4,
            ),
      child: Row(
        children: [
          AyniIcono(icono, color: AyniColor.textoSec),
          const SizedBox(width: AyniEspacio.e8),
          Expanded(
            child: Text(
              texto,
              style: AyniTexto.secundarioFuerte.copyWith(
                color: AyniColor.texto,
              ),
            ),
          ),
          if (textoAccion != null)
            TextButton(
              key: claveAccion,
              onPressed: alAccionar,
              child: Text(textoAccion!),
            ),
        ],
      ),
    );
    return Material(
      color: fondo,
      child: alTocar == null
          ? contenido
          : InkWell(onTap: alTocar, child: contenido),
    );
  }
}
