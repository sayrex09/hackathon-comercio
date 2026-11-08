import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// Punto rojo con el estado de la emergencia.
class AyniEstadoEmergencia extends StatelessWidget {
  const AyniEstadoEmergencia(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AyniEspacio.e8,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: const BoxDecoration(
          color: AyniColor.emergencia,
          shape: BoxShape.circle,
        ),
      ),
      Expanded(
        child: Text(
          texto,
          style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.emergencia),
        ),
      ),
    ],
  );
}
