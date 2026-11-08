import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// Superficie blanca de radio 20 con separadores entre sus filas.
class AyniLista extends StatelessWidget {
  const AyniLista({required this.hijos, super.key});

  final List<Widget> hijos;

  @override
  Widget build(BuildContext context) => Material(
    color: AyniColor.superficie,
    borderRadius: BorderRadius.circular(AyniRadio.r20),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < hijos.length; i++) ...[
          if (i > 0) const Divider(),
          hijos[i],
        ],
      ],
    ),
  );
}
