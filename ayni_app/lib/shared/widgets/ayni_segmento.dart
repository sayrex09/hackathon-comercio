import 'package:flutter/material.dart';

import '../../app/tokens.dart';

/// V4 · Segmento. Alto 56, radio 16.
class AyniSegmento extends StatelessWidget {
  const AyniSegmento(
    this.texto, {
    required this.activo,
    required this.alTocar,
    super.key,
  });

  final String texto;
  final bool activo;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(AyniRadio.r16);
    return Semantics(
      button: true,
      selected: activo,
      child: Material(
        color: activo ? AyniColor.primarioSuave : AyniColor.superficie,
        borderRadius: radio,
        child: InkWell(
          borderRadius: radio,
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AyniEspacio.e16),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  texto,
                  textAlign: TextAlign.center,
                  style: activo
                      ? AyniTexto.cuerpoFuerte.copyWith(
                          color: AyniColor.primario,
                        )
                      : AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Fila de [AyniSegmento] con selección única. Baja de línea si no cabe.
class AyniGrupoSegmentos<T> extends StatelessWidget {
  const AyniGrupoSegmentos({
    required this.opciones,
    required this.valor,
    required this.alCambiar,
    super.key,
  });

  final Map<T, String> opciones;
  final T valor;
  final ValueChanged<T> alCambiar;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AyniEspacio.e8,
    runSpacing: AyniEspacio.e8,
    children: [
      for (final o in opciones.entries)
        AyniSegmento(
          o.value,
          activo: o.key == valor,
          alTocar: () => alCambiar(o.key),
        ),
    ],
  );
}
