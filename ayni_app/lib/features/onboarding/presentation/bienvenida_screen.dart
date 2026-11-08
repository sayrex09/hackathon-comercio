import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';

class BienvenidaScreen extends StatelessWidget {
  const BienvenidaScreen({super.key});

  static const _titulo = 'La app de tu comunidad';
  static const _texto =
      'Pide y ofrece ayuda a tus vecinos, y mantente a salvo en una '
      'emergencia.';

  @override
  Widget build(BuildContext context) => AyniPantalla(
    saludo: 'Ayni',
    lectura: '$_titulo. $_texto',
    centrado: true,
    hijos: const [
      AyniProtagonista(icono: Icono.users, titulo: _titulo, texto: _texto),
    ],
    pie: [
      AyniBoton(
        'Empezar',
        key: const Key('bienvenida-empezar'),
        alPresionar: () => context.push('/tutorial'),
      ),
      AyniBoton(
        'Ya tengo cuenta',
        key: const Key('bienvenida-ingresar'),
        estilo: EstiloBoton.secundario,
        alPresionar: () => context.push('/cuenta/ingresar'),
      ),
      // No está en Figma: sin esto, quien abre la app por primera vez en
      // plena emergencia tendría que pasar antes por todo el registro.
      AyniEnlace(
        'Es una emergencia: pedir ayuda',
        key: const Key('bienvenida-sos'),
        color: AyniColor.emergencia,
        alTocar: () => context.push('/sos'),
      ),
    ],
  );
}
