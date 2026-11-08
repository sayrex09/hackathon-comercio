import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../../../app/theme.dart';
import '../../../shared/ui/componentes.dart';
import '../application/auth_providers.dart';

/// Qué hace el flujo de cuenta abierto desde «Mi perfil».
enum ModoCuenta {
  /// Convierte la sesión anónima en cuenta con correo (conserva el id).
  verificar,

  /// Entra a una cuenta con correo que ya existe.
  ingresar,
}

/// Flujo independiente de «Proteger mi cuenta» / «Ya tengo una cuenta»
/// (ruta `/perfil/cuenta?modo=`). La lógica es la misma que antes vivía en
/// la pantalla de perfil: `SesionController.verificarConCorreo` e
/// `iniciarSesionConCorreo`.
class CuentaScreen extends StatelessWidget {
  const CuentaScreen({required this.modo, super.key});

  final ModoCuenta modo;

  @override
  Widget build(BuildContext context) {
    final verificar = modo == ModoCuenta.verificar;
    return Scaffold(
      body: Column(
        children: [
          EncabezadoSeccion(
            titulo: verificar ? 'Proteger mi cuenta' : 'Entrar a mi cuenta',
            icono: verificar ? Icons.shield_outlined : Icons.login,
            tono: AyniPaleta.marca,
            alVolver: () => _volverAlPerfil(context),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AyniMedidas.margen),
              children: [
                Text(
                  verificar
                      ? 'Escribe un correo y una contraseña. Así podrás entrar '
                            'a tu cuenta desde otro teléfono.'
                      : 'Escribe el correo y la contraseña de tu cuenta.',
                ),
                const SizedBox(height: 12),
                FormularioCorreo(modo: modo),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _volverAlPerfil(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/perfil');

class FormularioCorreo extends ConsumerStatefulWidget {
  const FormularioCorreo({required this.modo, super.key});

  final ModoCuenta modo;

  @override
  ConsumerState<FormularioCorreo> createState() => _FormularioCorreoState();
}

class _FormularioCorreoState extends ConsumerState<FormularioCorreo> {
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _enviando = false;
  String? _error;

  /// Correo al que Supabase envió el enlace de confirmación. Pasa cuando el
  /// proyecto exige confirmar el correo («Confirm email»): la contraseña
  /// queda guardada pero la cuenta sigue anónima hasta abrir el enlace.
  String? _correoPorConfirmar;

  bool get _verificar => widget.modo == ModoCuenta.verificar;

  @override
  void dispose() {
    _nombre.dispose();
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_clave.text.length < 8 || !_correo.text.contains('@')) {
      setState(() => _error = 'Correo válido y contraseña de 8+ caracteres.');
      return;
    }
    setState(() {
      _enviando = true;
      _error = null;
    });
    final ctrl = ref.read(sesionProvider.notifier);
    try {
      if (_verificar) {
        await ctrl.verificarConCorreo(
          correo: _correo.text,
          clave: _clave.text,
          nombre: _nombre.text,
        );
      } else {
        await ctrl.iniciarSesionConCorreo(
          correo: _correo.text,
          clave: _clave.text,
        );
      }
      if (!mounted) return;
      final anonima = ref.read(sesionProvider).value?.anonima ?? true;
      if (_verificar && anonima) {
        setState(() => _correoPorConfirmar = _correo.text.trim());
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _verificar ? 'Tu cuenta quedó protegida.' : 'Entraste a tu cuenta.',
          ),
        ),
      );
      _volverAlPerfil(context);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } on Object {
      if (mounted) setState(() => _error = 'No se pudo completar. Reintenta.');
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendiente = _correoPorConfirmar;
    if (pendiente != null) {
      return Column(
        key: const Key('verificar-pendiente'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.mark_email_unread_outlined,
            size: 48,
            color: AyniPaleta.pendiente,
          ),
          const SizedBox(height: 8),
          Text(
            'Revisa tu correo',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Te enviamos un enlace a $pendiente. Ábrelo para terminar. '
            'Hasta entonces tu cuenta sigue sin verificar.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          BotonPrincipal(
            etiqueta: 'Volver a mi perfil',
            onPressed: () => _volverAlPerfil(context),
          ),
        ],
      );
    }
    final p = _verificar ? 'verificar' : 'ingresar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_verificar) ...[
          TextField(
            key: Key('$p-nombre'),
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          key: Key('$p-correo'),
          controller: _correo,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(labelText: 'Correo'),
        ),
        const SizedBox(height: 12),
        TextField(
          key: Key('$p-clave'),
          controller: _clave,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Contraseña',
            helperText: 'Mínimo 8 caracteres',
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              key: Key('$p-error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 16),
        BotonPrincipal(
          key: Key('$p-enviar'),
          etiqueta: _verificar ? 'Proteger mi cuenta' : 'Entrar',
          onPressed: _enviando ? null : _enviar,
        ),
      ],
    );
  }
}
