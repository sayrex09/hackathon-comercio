import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_boton.dart';
import 'ayni_etiqueta.dart';

/// V4 · Caso: tarjeta de un pedido o servicio, con acción opcional.
class AyniCaso extends StatelessWidget {
  const AyniCaso({
    required this.titulo,
    this.etiqueta,
    this.tonoEtiqueta = TonoEtiqueta.emergencia,
    this.detalle,
    this.pie,
    this.textoBoton,
    this.alBoton,
    this.alTocar,
    super.key,
  });

  final String titulo;
  final String? etiqueta;
  final TonoEtiqueta tonoEtiqueta;
  final String? detalle;
  final String? pie;
  final String? textoBoton;
  final VoidCallback? alBoton;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(AyniRadio.r20);
    return Material(
      color: AyniColor.superficie,
      borderRadius: radio,
      child: InkWell(
        borderRadius: radio,
        onTap: alTocar,
        child: Padding(
          padding: const EdgeInsets.all(AyniEspacio.e16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AyniEspacio.e4,
                  children: [
                    if (etiqueta != null)
                      AyniEtiqueta(etiqueta!, tono: tonoEtiqueta),
                    Text(
                      titulo,
                      style: AyniTexto.cuerpoFuerte.copyWith(
                        color: AyniColor.texto,
                      ),
                    ),
                    if (detalle != null)
                      Text(
                        detalle!,
                        style: AyniTexto.cuerpo.copyWith(
                          color: AyniColor.texto,
                        ),
                      ),
                    if (pie != null)
                      Text(
                        pie!,
                        style: AyniTexto.secundario.copyWith(
                          color: AyniColor.textoSec,
                        ),
                      ),
                  ],
                ),
              ),
              if (textoBoton != null) ...[
                const SizedBox(width: AyniEspacio.e12),
                AyniBoton(textoBoton!, alPresionar: alBoton, expandir: false),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
