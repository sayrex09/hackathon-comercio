import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';
import 'letra_grande.dart';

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
    final apilada = textoAccion != null && letraGrande(context);
    final etiqueta = Text(
      texto,
      style: AyniTexto.secundarioFuerte.copyWith(color: AyniColor.texto),
    );
    final accion = textoAccion == null
        ? null
        : TextButton(
            key: claveAccion,
            onPressed: alAccionar,
            child: Text(textoAccion!),
          );
    final contenido = Padding(
      // Con acción, el botón de 48 ya da el alto de la banda.
      padding: textoAccion == null || apilada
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
      child: apilada
          // Letra grande: el botón va debajo del texto, a todo el ancho.
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AyniIcono(icono, color: AyniColor.textoSec),
                    const SizedBox(width: AyniEspacio.e8),
                    Expanded(child: etiqueta),
                  ],
                ),
                Align(alignment: Alignment.centerRight, child: accion),
              ],
            )
          : Row(
              children: [
                AyniIcono(icono, color: AyniColor.textoSec),
                const SizedBox(width: AyniEspacio.e8),
                Expanded(child: etiqueta),
                ?accion,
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
