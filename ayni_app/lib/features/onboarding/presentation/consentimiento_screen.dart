import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/ayni_ui.dart';
import '../application/onboarding_providers.dart';

class ConsentimientoScreen extends ConsumerStatefulWidget {
  const ConsentimientoScreen({super.key});

  @override
  ConsumerState<ConsentimientoScreen> createState() =>
      _ConsentimientoScreenState();
}

class _ConsentimientoScreenState extends ConsumerState<ConsentimientoScreen> {
  static const _titulo = 'Antes de empezar';
  static const _texto = 'Cuidamos tus datos según la Ley N.º 29733.';
  static const _casilla = 'Acepto el tratamiento de mis datos personales.';
  static const _puntos = [
    (
      Icono.user,
      'Entras sin dar tus datos',
      'Puedes verificar tu cuenta con correo y clave cuando quieras.',
    ),
    (
      Icono.mapPin,
      'Tu ubicación es aproximada',
      'Los vecinos ven un punto (50 a 150 m). La exacta solo la ve quien te '
          'ayuda.',
    ),
    (
      Icono.lock,
      'Mi familia y los rostros',
      'Se guardan cifrados solo en este celular.',
    ),
  ];

  bool _acepta = false;
  bool _guardando = false;

  Future<void> _continuar() async {
    setState(() => _guardando = true);
    await ref.read(consentimientoProvider.notifier).aceptar();
    if (!mounted) return;
    setState(() => _guardando = false);
    context.push('/permiso-ubicacion');
  }

  @override
  Widget build(BuildContext context) {
    final puntos = _puntos.map((p) => '${p.$2}. ${p.$3}').join(' ');
    return AyniPantalla(
      lectura: '$_titulo. $_texto $puntos $_casilla',
      hijos: [
        const AyniTitular(titulo: _titulo, texto: _texto),
        AyniLista(
          hijos: [
            for (final (icono, titulo, detalle) in _puntos)
              AyniFila(
                icono: icono,
                titulo: titulo,
                detalle: detalle,
                flecha: false,
              ),
          ],
        ),
        // «Leer el texto completo» se añadirá con el texto legal (V4-26).
        AyniCasilla(
          _casilla,
          key: const Key('consentimiento-casilla'),
          marcada: _acepta,
          alCambiar: (v) => setState(() => _acepta = v),
        ),
      ],
      pie: [
        AyniBoton(
          'Aceptar y continuar',
          key: const Key('consentimiento-aceptar'),
          alPresionar: _acepta && !_guardando ? _continuar : null,
        ),
        if (!_acepta) const AyniNota('Marca la casilla para continuar.'),
      ],
    );
  }
}
