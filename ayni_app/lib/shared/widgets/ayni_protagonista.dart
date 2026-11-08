import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';

/// Ícono en círculo, título y texto centrados (bienvenida, confirmaciones).
class AyniProtagonista extends StatelessWidget {
  const AyniProtagonista({
    required this.icono,
    required this.titulo,
    this.texto,
    this.nota,
    super.key,
  });

  final Icono icono;
  final String titulo;
  final String? texto;

  /// Aclaración en letra secundaria, debajo de [texto].
  final String? nota;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: AyniEspacio.e16,
    children: [
      Container(
        width: 96,
        height: 96,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AyniColor.primarioSuave,
          shape: BoxShape.circle,
        ),
        child: AyniIcono(icono, color: AyniColor.primario, tamano: 48),
      ),
      Text(
        titulo,
        textAlign: TextAlign.center,
        style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
      ),
      if (texto != null)
        Text(
          texto!,
          textAlign: TextAlign.center,
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
        ),
      if (nota != null)
        Text(
          nota!,
          textAlign: TextAlign.center,
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
    ],
  );
}
