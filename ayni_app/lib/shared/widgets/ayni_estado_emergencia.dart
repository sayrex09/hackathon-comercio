import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// Punto y texto con el estado de la emergencia. Rojo solo si está confirmada.
class AyniEstadoEmergencia extends StatelessWidget {
  const AyniEstadoEmergencia(
    this.texto, {
    this.color = AyniColor.emergencia,
    super.key,
  });

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final estilo = AyniTexto.cuerpoFuerte.copyWith(color: color);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AyniEspacio.e8,
      children: [
        // El punto acompaña a la primera línea aunque el texto se parta.
        SizedBox(
          height: estilo.fontSize! * estilo.height!,
          child: Center(
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
        Expanded(child: Text(texto, style: estilo)),
      ],
    );
  }
}
