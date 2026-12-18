import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// Casilla de aceptación. Toda la tarjeta es tocable.
class AyniCasilla extends StatelessWidget {
  const AyniCasilla(
    this.texto, {
    required this.marcada,
    required this.alCambiar,
    super.key,
  });

  final String texto;
  final bool marcada;
  final ValueChanged<bool> alCambiar;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(AyniRadio.r16);
    return MergeSemantics(
      child: Semantics(
        checked: marcada,
        child: Material(
          color: AyniColor.superficie,
          borderRadius: radio,
          child: InkWell(
            borderRadius: radio,
            onTap: () => alCambiar(!marcada),
            child: Padding(
              padding: const EdgeInsets.all(AyniEspacio.e16),
              child: Row(
                spacing: AyniEspacio.e12,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: marcada ? AyniColor.primario : null,
                      border: Border.all(
                        color: marcada
                            ? AyniColor.primario
                            : AyniColor.textoSec,
                      ),
                      borderRadius: BorderRadius.circular(AyniRadio.r8),
                    ),
                    child: marcada
                        ? const Icon(
                            Icons.check,
                            size: 18,
                            color: AyniColor.sobreColor,
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      texto,
                      style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
