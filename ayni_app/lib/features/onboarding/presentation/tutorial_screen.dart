import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/ayni_ui.dart';

class TutorialScreen extends StatefulWidget {
  const TutorialScreen({super.key});

  // En Figma solo está dibujado el primer paso; los textos de los otros dos
  // son un borrador a la espera de V4-26.
  static const _pasos = [
    (
      Icono.heart,
      'Pide u ofrece ayuda',
      'Elige qué necesitas y publica en 3 toques. No hace falta escribir.',
    ),
    (
      Icono.siren,
      'Pide ayuda en una emergencia',
      'Usa SOS y tus vecinos cercanos reciben tu pedido. Si hay peligro para '
          'la vida, llama también a los números oficiales.',
    ),
    (
      Icono.wifiOff,
      'También funciona sin internet',
      'Lo que hagas se guarda cifrado en tu teléfono y se envía cuando vuelva '
          'la conexión.',
    ),
  ];

  @override
  State<TutorialScreen> createState() => _TutorialScreenState();
}

class _TutorialScreenState extends State<TutorialScreen> {
  int _paso = 0;

  void _siguiente() {
    if (_paso < TutorialScreen._pasos.length - 1) {
      setState(() => _paso++);
    } else {
      context.push('/consentimiento');
    }
  }

  @override
  Widget build(BuildContext context) {
    final (icono, titulo, texto) = TutorialScreen._pasos[_paso];
    return AyniPantalla(
      lectura: '$titulo. $texto',
      centrado: true,
      alVolver: _paso > 0 ? () => setState(() => _paso--) : null,
      hijos: [
        AyniProgreso(paso: _paso + 1, total: TutorialScreen._pasos.length),
        AyniProtagonista(icono: icono, titulo: titulo, texto: texto),
      ],
      pie: [
        AyniBoton(
          'Siguiente',
          key: const Key('tutorial-siguiente'),
          alPresionar: _siguiente,
        ),
        AyniBoton(
          'Saltar',
          key: const Key('tutorial-saltar'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => context.push('/consentimiento'),
        ),
      ],
    );
  }
}
