import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';

enum TonoFila { marca, emergencia, elegida }

/// V4 · Fila: mosaico con ícono, título, detalle opcional y flecha.
class AyniFila extends StatelessWidget {
  const AyniFila({
    required this.icono,
    required this.titulo,
    this.detalle,
    this.tono = TonoFila.marca,
    this.flecha = true,
    this.alTocar,
    super.key,
  });

  final Icono icono;
  final String titulo;
  final String? detalle;
  final TonoFila tono;

  /// Muestra el indicador final: flecha, o «check» si la fila está elegida.
  final bool flecha;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final elegida = tono == TonoFila.elegida;
    final (fondoMosaico, colorIcono) = switch (tono) {
      TonoFila.marca => (AyniColor.primarioSuave, AyniColor.primario),
      TonoFila.emergencia => (AyniColor.emergenciaSuave, AyniColor.emergencia),
      TonoFila.elegida => (AyniColor.superficie, AyniColor.primario),
    };
    final radio = BorderRadius.circular(elegida ? AyniRadio.r16 : 0);
    return Semantics(
      button: alTocar != null,
      selected: elegida,
      child: Material(
        color: elegida ? AyniColor.primarioSuave : Colors.transparent,
        borderRadius: radio,
        child: InkWell(
          borderRadius: radio,
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 80),
            child: Padding(
              padding: const EdgeInsets.all(AyniEspacio.e16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fondoMosaico,
                      borderRadius: BorderRadius.circular(AyniRadio.r16),
                    ),
                    child: AyniIcono(icono, color: colorIcono),
                  ),
                  const SizedBox(width: AyniEspacio.e12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          titulo,
                          style: AyniTexto.cuerpoFuerte.copyWith(
                            color: AyniColor.texto,
                          ),
                        ),
                        if (detalle != null)
                          Text(
                            detalle!,
                            style: AyniTexto.secundario.copyWith(
                              color: AyniColor.textoSec,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (flecha) ...[
                    const SizedBox(width: AyniEspacio.e12),
                    AyniIcono(
                      elegida ? Icono.checkCircle : Icono.chevronRight,
                      color: elegida ? AyniColor.primario : AyniColor.textoSec,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
