import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// V4 · Progreso: «Paso n de total» con una barra por paso.
class AyniProgreso extends StatelessWidget {
  const AyniProgreso({
    required this.paso,
    this.total = 3,
    this.unidad = 'Paso',
    super.key,
  });

  final int paso;
  final int total;

  /// Lo que se cuenta: «Paso 2 de 3», «Muestra 2 de 3».
  final String unidad;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        '$unidad $paso de $total',
        style: AyniTexto.secundarioFuerte.copyWith(color: AyniColor.textoSec),
      ),
      const SizedBox(height: AyniEspacio.e8),
      ExcludeSemantics(
        child: Row(
          spacing: AyniEspacio.e8,
          children: [
            for (var i = 1; i <= total; i++)
              Expanded(
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: i <= paso ? AyniColor.primario : AyniColor.separador,
                    borderRadius: BorderRadius.circular(AyniRadio.completo),
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}
