import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';

/// Tarjeta roja de acceso al SOS.
class AyniMosaicoSos extends StatelessWidget {
  const AyniMosaicoSos({
    required this.titulo,
    required this.detalle,
    required this.alTocar,
    super.key,
  });

  final String titulo;
  final String detalle;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(AyniRadio.r20);
    return Semantics(
      button: true,
      child: Material(
        color: AyniColor.emergencia,
        borderRadius: radio,
        child: InkWell(
          borderRadius: radio,
          onTap: alTocar,
          child: Padding(
            padding: const EdgeInsets.all(AyniEspacio.e20),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AyniColor.superficie,
                    shape: BoxShape.circle,
                  ),
                  child: const AyniIcono(
                    Icono.siren,
                    color: AyniColor.emergencia,
                    tamano: 32,
                  ),
                ),
                const SizedBox(width: AyniEspacio.e16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: AyniEspacio.e4,
                    children: [
                      Text(
                        titulo,
                        style: AyniTexto.seccion.copyWith(
                          color: AyniColor.sobreColor,
                        ),
                      ),
                      Text(
                        detalle,
                        style: AyniTexto.cuerpo.copyWith(
                          color: AyniColor.sobreColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
