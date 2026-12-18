import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/tokens.dart';
import '../../core/accesibilidad/boton_oir.dart';
import 'ayni_icono.dart';
import 'ayni_marca.dart';

/// V4 · Encabezado de una sola fila.
///
/// [AyniEncabezado.inicio] muestra el saludo de las pestañas raíz e
/// [AyniEncabezado.interior] el botón Volver. Ambos llevan «Escuchar», que
/// lee en voz alta [lectura].
class AyniEncabezado extends ConsumerWidget {
  const AyniEncabezado.inicio({
    required String this.saludo,
    required this.lectura,
    this.sos = false,
    super.key,
  }) : alVolver = null,
       marca = false;

  const AyniEncabezado.interior({
    required this.lectura,
    this.alVolver,
    super.key,
  }) : saludo = null,
       marca = false,
       sos = false;

  /// Logo de AYNI en vez de saludo: la pestaña Inicio lleva el saludo en
  /// su propio cuerpo.
  const AyniEncabezado.marca({required this.lectura, super.key})
    : saludo = null,
      alVolver = null,
      marca = true,
      sos = false;

  final String? saludo;
  final String lectura;
  final bool marca;

  /// Botón SOS rojo a un toque. Inicio ya tiene el suyo grande; las demás
  /// pestañas lo llevan aquí para que pedir ayuda nunca quede a dos pasos.
  final bool sos;

  /// Por defecto vuelve a la pantalla anterior o, si no hay, a Inicio.
  final VoidCallback? alVolver;

  void _volver(BuildContext context) {
    if (alVolver != null) {
      alVolver!();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = saludo;
    // Con letra grande (≥ 150 %) «Escuchar» queda solo con su ícono: si no,
    // en 320-360 dp al 200 % ocupaba toda la fila y dejaba «Volver» con
    // ancho cero, imposible de tocar. TalkBack sigue leyendo su etiqueta.
    final compacto = MediaQuery.textScalerOf(context).scale(10) >= 15;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 84),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AyniEspacio.e16,
          AyniEspacio.e20,
          AyniEspacio.e16,
          AyniEspacio.e8,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (marca)
              const Flexible(child: AyniMarca())
            else if (s != null)
              Expanded(
                child: Text(
                  s,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
                ),
              )
            else
              Flexible(child: _Volver(alTocar: () => _volver(context))),
            const SizedBox(width: AyniEspacio.e8),
            if (sos) ...[
              _BotonSos(alTocar: () => context.push('/sos')),
              const SizedBox(width: AyniEspacio.e8),
            ],
            _Escuchar(
              soloIcono: compacto,
              alTocar: () => leerEnVoz(context, ref, lectura),
            ),
          ],
        ),
      ),
    );
  }
}

class _Volver extends StatelessWidget {
  const _Volver({required this.alTocar});

  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Volver',
    // excludeSemantics descarta la acción del InkWell hijo: sin este onTap,
    // TalkBack anuncia «botón» pero el doble toque no hace nada.
    onTap: alTocar,
    excludeSemantics: true,
    child: InkWell(
      key: const Key('encabezado-volver'),
      borderRadius: BorderRadius.circular(AyniRadio.r16),
      onTap: alTocar,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AyniIcono(Icono.arrowLeft, color: AyniColor.texto),
            const SizedBox(width: AyniEspacio.e8),
            Flexible(
              child: Text(
                'Volver',
                overflow: TextOverflow.ellipsis,
                style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _BotonSos extends StatelessWidget {
  const _BotonSos({required this.alTocar});

  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'SOS, pedir ayuda urgente',
    onTap: alTocar, // ver _Volver
    excludeSemantics: true,
    child: Material(
      color: AyniColor.emergencia,
      shape: const StadiumBorder(),
      child: InkWell(
        key: const Key('encabezado-sos'),
        customBorder: const StadiumBorder(),
        onTap: alTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AyniEspacio.e16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AyniIcono(Icono.siren, color: AyniColor.sobreColor),
                const SizedBox(width: AyniEspacio.e4),
                Text(
                  'SOS',
                  // Sin escalar más allá de 150 %: es una palabra de 3 letras
                  // junto a un ícono, y debe caber al lado del título.
                  textScaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.5),
                  style: AyniTexto.cuerpoFuerte.copyWith(
                    color: AyniColor.sobreColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Escuchar extends StatelessWidget {
  const _Escuchar({required this.alTocar, required this.soloIcono});

  final VoidCallback alTocar;
  final bool soloIcono;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Escuchar esta pantalla',
    onTap: alTocar, // ver _Volver
    excludeSemantics: true,
    child: Material(
      color: AyniColor.superficie,
      shape: const StadiumBorder(),
      child: InkWell(
        key: const Key('encabezado-escuchar'),
        customBorder: const StadiumBorder(),
        onTap: alTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56, minWidth: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AyniEspacio.e16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const AyniIcono(Icono.volume, color: AyniColor.texto),
                if (!soloIcono) ...[
                  const SizedBox(width: AyniEspacio.e8),
                  Text(
                    'Escuchar',
                    style: AyniTexto.cuerpoFuerte.copyWith(
                      color: AyniColor.texto,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
