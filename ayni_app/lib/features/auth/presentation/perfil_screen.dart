import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../application/auth_providers.dart';
import '../domain/perfil.dart';

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mi perfil')),
      body: switch (perfil) {
        AsyncValue(:final value?) => _Contenido(perfil: value),
        AsyncValue(hasError: true) => const Center(
          child: Text('No se pudo cargar tu perfil. Revisa la conexión.'),
        ),
        AsyncData() => const Center(child: Text('Perfil no encontrado')),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.perfil});

  final Perfil perfil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ListTile(
          leading: const Icon(Icons.person),
          title: Text(perfil.nombre, key: const Key('perfil-nombre')),
          subtitle: Text(
            '${perfil.esModerador ? 'Moderador' : 'Vecino'} · '
            '${perfil.verificado ? 'verificado' : 'sin verificar'}',
            key: const Key('perfil-estado'),
          ),
        ),
        const Divider(),
        if (!perfil.verificado) ...[
          const _FormularioCorreo(modo: _Modo.verificar),
          const SizedBox(height: 24),
          const _FormularioCorreo(modo: _Modo.ingresar),
          const SizedBox(height: 16),
          const Text(
            'Google: pendiente (requiere deep link y credenciales OAuth).',
          ),
        ] else
          FilledButton.tonal(
            onPressed: () => ref.read(sesionProvider.notifier).cerrarSesion(),
            child: const Text('Cerrar sesión'),
          ),
      ],
    );
  }
}

enum _Modo { verificar, ingresar }

class _FormularioCorreo extends ConsumerStatefulWidget {
  const _FormularioCorreo({required this.modo});

  final _Modo modo;

  @override
  ConsumerState<_FormularioCorreo> createState() => _FormularioCorreoState();
}

class _FormularioCorreoState extends ConsumerState<_FormularioCorreo> {
  final _nombre = TextEditingController();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _enviando = false;
  String? _error;

  bool get _verificar => widget.modo == _Modo.verificar;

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
    final p = _verificar ? 'verificar' : 'ingresar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _verificar
              ? 'Verificar mi cuenta con correo'
              : 'Ya tengo cuenta: iniciar sesión',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (_verificar)
          TextField(
            key: Key('$p-nombre'),
            controller: _nombre,
            decoration: const InputDecoration(labelText: 'Nombre'),
          ),
        TextField(
          key: Key('$p-correo'),
          controller: _correo,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: const InputDecoration(labelText: 'Correo'),
        ),
        TextField(
          key: Key('$p-clave'),
          controller: _clave,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Contraseña'),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton(
          key: Key('$p-enviar'),
          onPressed: _enviando ? null : _enviar,
          child: Text(_verificar ? 'Verificar' : 'Iniciar sesión'),
        ),
      ],
    );
  }
}
