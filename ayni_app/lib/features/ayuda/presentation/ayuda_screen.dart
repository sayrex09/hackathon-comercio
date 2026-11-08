import 'package:flutter/material.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_llamar_emergencias.dart';
import '../../../shared/widgets/ayni_ui.dart';

const _preguntas = [
  (
    '¿Ayni reemplaza a la Policía o a los bomberos?',
    'No. Si hay peligro, llama primero a los números oficiales. Ayni avisa a '
        'tus vecinos.',
  ),
  (
    '¿Funciona sin internet?',
    'Lo que publicas se guarda en tu celular y se envía cuando hay internet y '
        'la app está abierta. Puedes verlo en Perfil, en Pendientes de envío.',
  ),
  (
    '¿Quién ve mi ubicación?',
    'No se guarda en tu perfil. El GPS se usa en el celular para buscar cerca '
        'y para ubicar lo que publicas. Tus vecinos ven un punto aproximado, '
        'salvo en servicios y recursos, que muestran su ubicación. La exacta '
        'la ven quienes respondan que ayudan y los moderadores.',
  ),
  (
    '¿Qué pasa con los datos de Mi familia?',
    'Se guardan cifrados solo en este celular. Si alguien se pierde, solo se '
        'publica lo que marques en ese momento, y nunca sus datos médicos.',
  ),
  (
    '¿Para qué verificar mi cuenta?',
    'Para no perder tus datos si cambias de celular y para poder dar tu visto '
        'bueno a un vecino.',
  ),
];

/// Preguntas frecuentes: el contenido va en el código y funciona sin red.
class AyudaScreen extends StatelessWidget {
  const AyudaScreen({super.key});

  @override
  Widget build(BuildContext context) => AyniPantalla(
    lectura: ['Ayuda.', for (final (p, r) in _preguntas) '$p $r'].join(' '),
    hijos: [
      const AyniTitular(titulo: 'Ayuda'),
      const AyniLlamarEmergencias(),
      for (final (pregunta, respuesta) in _preguntas)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AyniEspacio.e4,
          children: [
            Text(
              pregunta,
              style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
            ),
            Text(
              respuesta,
              style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
            ),
          ],
        ),
    ],
  );
}
