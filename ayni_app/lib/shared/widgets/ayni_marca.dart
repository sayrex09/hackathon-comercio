import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// Logo de AYNI (símbolo + nombre), como en el Inicio anterior al
/// Rediseño v4. El nombre no crece con la letra del sistema: es un logo.
class AyniMarca extends StatelessWidget {
  const AyniMarca({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    key: const Key('ayni-marca'),
    label: 'AYNI',
    header: true,
    excludeSemantics: true,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset('assets/images/ayni_simbolo.png', height: 44),
        const SizedBox(width: AyniEspacio.e8),
        Flexible(
          child: Text(
            'AYNI',
            maxLines: 1,
            overflow: TextOverflow.clip,
            textScaler: TextScaler.noScaling,
            style: AyniTexto.titulo.copyWith(
              color: AyniColor.primario,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    ),
  );
}
