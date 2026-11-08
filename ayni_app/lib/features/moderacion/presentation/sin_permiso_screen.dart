import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/ayni_ui.dart';

/// Se muestra cuando el servidor no reconoce el rol de moderador (42501).
class SinPermisoScreen extends StatelessWidget {
  const SinPermisoScreen({super.key});

  static const _texto =
      'Tu cuenta no tiene permiso para declarar o cerrar emergencias.';
  static const _nota = 'Si crees que es un error, habla con el equipo de Ayni.';

  @override
  Widget build(BuildContext context) => AyniPantalla(
    lectura: 'Solo moderadores. $_texto $_nota',
    centrado: true,
    hijos: const [
      AyniProtagonista(
        icono: Icono.lock,
        titulo: 'Solo moderadores',
        texto: _texto,
        nota: _nota,
      ),
    ],
    pie: [
      AyniBoton('Volver al inicio', alPresionar: () => context.go('/')),
      AyniBoton(
        'Pedir ayuda',
        key: const Key('pedir-ayuda'),
        estilo: EstiloBoton.secundario,
        alPresionar: () => context.push('/ayuda'),
      ),
    ],
  );
}
