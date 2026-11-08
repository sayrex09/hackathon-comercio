import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/ayni_ui.dart';
import '../application/auth_providers.dart';
import 'formulario_cuenta.dart';

class VerificarCuentaScreen extends ConsumerWidget {
  const VerificarCuentaScreen({super.key});

  void _salir(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => FormularioCuenta(
    prefijo: 'verificar',
    titulo: 'Asegura tu cuenta',
    texto: 'Conservas todo: tus publicaciones, vistos buenos y SOS.',
    etiquetaClave: 'Crea una clave',
    ayudaClave: 'Mínimo 8 letras o números.',
    textoEnviar: 'Verificar mi cuenta',
    enviar: (correo, clave) => ref
        .read(sesionProvider.notifier)
        .verificarConCorreo(correo: correo, clave: clave),
    alTerminar: () => _salir(context),
    pie: [
      AyniBoton(
        'Más tarde',
        key: const Key('verificar-mas-tarde'),
        estilo: EstiloBoton.secundario,
        alPresionar: () => _salir(context),
      ),
    ],
  );
}
