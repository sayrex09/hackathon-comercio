import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_encabezado.dart';

/// Layout de una pantalla interior: banda opcional, encabezado con Volver,
/// contenido con scroll y pie fijo.
///
/// El contenido se indica con [hijos], o con [cuerpo] si la pantalla ya
/// gestiona su propio scroll.
class AyniPantalla extends StatelessWidget {
  const AyniPantalla({
    required this.lectura,
    this.hijos = const [],
    this.cuerpo,
    this.pie = const [],
    this.banda,
    this.separacion = AyniEspacio.e16,
    this.centrado = false,
    this.alVolver,
    this.saludo,
    super.key,
  });

  /// Texto que lee «Escuchar».
  final String lectura;
  final List<Widget> hijos;
  final Widget? cuerpo;
  final List<Widget> pie;
  final Widget? banda;
  final double separacion;

  /// Centra [hijos] en vertical; siguen haciendo scroll si no caben.
  final bool centrado;
  final VoidCallback? alVolver;

  /// Con valor, el encabezado muestra este título en lugar de Volver.
  final String? saludo;

  Widget _contenido() => LayoutBuilder(
    builder: (_, c) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AyniEspacio.e16,
        0,
        AyniEspacio.e16,
        AyniEspacio.e16,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: centrado ? c.maxHeight - AyniEspacio.e16 : 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: centrado
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          spacing: separacion,
          children: hijos,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?banda,
          if (saludo case final s?)
            AyniEncabezado.inicio(saludo: s, lectura: lectura)
          else
            AyniEncabezado.interior(lectura: lectura, alVolver: alVolver),
          Expanded(child: cuerpo ?? _contenido()),
          if (pie.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AyniEspacio.e16,
                0,
                AyniEspacio.e16,
                AyniEspacio.e24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                spacing: AyniEspacio.e8,
                children: pie,
              ),
            ),
        ],
      ),
    ),
  );
}
