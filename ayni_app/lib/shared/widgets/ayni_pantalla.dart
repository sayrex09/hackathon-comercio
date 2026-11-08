import 'dart:math';

import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_encabezado.dart';
import 'letra_grande.dart';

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

  Widget _contenido({Widget? arriba}) => LayoutBuilder(
    builder: (_, c) => SingleChildScrollView(
      key: const Key('pantalla-contenido'),
      padding: const EdgeInsets.fromLTRB(
        AyniEspacio.e16,
        0,
        AyniEspacio.e16,
        AyniEspacio.e16,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: centrado
              ? max(0, c.maxHeight - AyniEspacio.e16).toDouble()
              : 0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: centrado
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          spacing: separacion,
          children: [?arriba, ...hijos],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, c) {
          // Letra grande: la banda de estado se desplaza con el contenido
          // para que lo fijo (encabezado y pie) no tape toda la pantalla.
          final bandaFija = cuerpo != null || !letraGrande(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (bandaFija) ?banda,
              if (saludo case final s?)
                AyniEncabezado.inicio(saludo: s, lectura: lectura)
              else
                AyniEncabezado.interior(lectura: lectura, alVolver: alVolver),
              Expanded(
                child:
                    cuerpo ??
                    _contenido(
                      arriba: bandaFija || banda == null
                          ? null
                          : Padding(
                              padding: const EdgeInsets.only(
                                top: AyniEspacio.e8,
                              ),
                              child: banda,
                            ),
                    ),
              ),
              if (pie.isNotEmpty)
                // Fijo para que «Llamar» o «Enviar» sigan a la vista, pero con
                // letra al 200 % no puede comerse la pantalla: hasta el 45 % del
                // alto y, si no cabe, se desplaza dentro.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: c.maxHeight * 0.45),
                  child: SingleChildScrollView(
                    key: const Key('pantalla-pie'),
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
                ),
            ],
          );
        },
      ),
    ),
  );
}
