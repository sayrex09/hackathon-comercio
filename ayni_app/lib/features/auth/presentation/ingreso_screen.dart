import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/ayni_ui.dart';
import '../../onboarding/application/onboarding_providers.dart';
import '../application/auth_providers.dart';
import 'formulario_cuenta.dart';

class IngresoScreen extends ConsumerWidget {
  const IngresoScreen({super.key});

  /// Tener cuenta no equivale a haber aceptado en este teléfono: quien entra
  /// en un primer uso pasa también por el consentimiento.
  void _continuar(BuildContext context, WidgetRef ref) {
    if (!ref.read(consentimientoProvider.notifier).vigente) {
      context.pushReplacement('/consentimiento');
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final primerUso = !ref.read(consentimientoProvider.notifier).vigente;
    return FormularioCuenta(
      prefijo: 'ingresar',
      titulo: '¡Hola de nuevo!',
      texto: 'Entra con tu correo y tu clave.',
      etiquetaClave: 'Tu clave',
      textoEnviar: 'Entrar',
      enviar: (correo, clave) => ref
          .read(sesionProvider.notifier)
          .iniciarSesionConCorreo(correo: correo, clave: clave),
      alTerminar: () => _continuar(context, ref),
      // «Olvidé mi clave» queda oculto hasta tener recuperación (D8).
      pie: [
        if (primerUso)
          const AyniNota('¿No tienes cuenta? Toca «Empezar» en la bienvenida.'),
      ],
    );
  }
}
