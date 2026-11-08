import 'package:flutter/material.dart';

import '../../app/tokens.dart';
import 'ayni_icono.dart';

/// Hasta dos iniciales en mayúscula: «Rosa Quispe» → «RQ».
String inicialesDe(String nombre) => nombre
    .trim()
    .split(RegExp(r'\s+'))
    .where((p) => p.isNotEmpty)
    .take(2)
    .map((p) => p.characters.first.toUpperCase())
    .join();

/// V4 · Persona: avatar con iniciales, nombre y detalle.
class AyniPersona extends StatelessWidget {
  const AyniPersona({
    required this.nombre,
    this.detalle,
    this.iniciales,
    this.flecha = false,
    this.alTocar,
    super.key,
  });

  final String nombre;
  final String? detalle;

  /// Sin valor se calculan a partir de [nombre].
  final String? iniciales;
  final bool flecha;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: alTocar != null,
    child: InkWell(
      onTap: alTocar,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 80),
        child: Padding(
          padding: const EdgeInsets.all(AyniEspacio.e16),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AyniColor.primarioSuave,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    iniciales ?? inicialesDe(nombre),
                    style: AyniTexto.secundarioFuerte.copyWith(
                      color: AyniColor.primario,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AyniEspacio.e12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      nombre,
                      style: AyniTexto.cuerpoFuerte.copyWith(
                        color: AyniColor.texto,
                      ),
                    ),
                    if (detalle != null)
                      Text(
                        detalle!,
                        style: AyniTexto.secundario.copyWith(
                          color: AyniColor.textoSec,
                        ),
                      ),
                  ],
                ),
              ),
              if (flecha)
                const AyniIcono(Icono.chevronRight, color: AyniColor.textoSec),
            ],
          ),
        ),
      ),
    ),
  );
}
