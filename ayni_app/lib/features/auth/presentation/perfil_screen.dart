import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../../../app/theme.dart';
import '../../../core/sync/api_remota.dart';
import '../../../shared/ui/componentes.dart';
import '../../community/application/comunidad_providers.dart';
import '../application/auth_providers.dart';
import '../domain/perfil.dart';

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    return Scaffold(
      body: Column(
        children: [
          const EncabezadoSeccion(
            titulo: 'Mi perfil',
            icono: Icons.account_circle_outlined,
            tono: AyniPaleta.marca,
            mostrarVolver: false,
          ),
          Expanded(
            child: switch (perfil) {
              AsyncValue(:final value?) => _Contenido(perfil: value),
              AsyncValue(hasError: true) => const EstadoVacio(
                'No se pudo cargar tu perfil. Revisa la conexión.',
                icono: Icons.cloud_off_outlined,
              ),
              AsyncData() => const EstadoVacio(
                'Perfil no encontrado',
                icono: Icons.person_off_outlined,
              ),
              _ => const EsqueletoCarga(),
            },
          ),
        ],
      ),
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
        _DatosEditables(perfil: perfil),
        const Divider(),
        ListTile(
          key: const Key('perfil-privacidad'),
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Tu ubicación no se guarda en tu perfil'),
          subtitle: const Text(
            'El GPS solo se usa en el teléfono para buscar cerca y para '
            'ubicar lo que publicas. Otros vecinos ven un punto aproximado '
            'hasta que el servidor los autoriza.',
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

/// Datos que el propio usuario puede editar (columnas con `grant update`
/// en el servidor: nombre y teléfono). Requiere conexión; el teléfono solo
/// lo leen tú (`mi_perfil`) y quien el servidor autorice.
class _DatosEditables extends ConsumerStatefulWidget {
  const _DatosEditables({required this.perfil});
  final Perfil perfil;
  @override
  ConsumerState<_DatosEditables> createState() => _DatosEditablesState();
}

class _DatosEditablesState extends ConsumerState<_DatosEditables> {
  late final _nombre = TextEditingController(text: widget.perfil.nombre);
  late final _tel = TextEditingController(text: widget.perfil.telefono ?? '');
  bool _ocupado = false;

  @override
  void dispose() {
    _nombre.dispose();
    _tel.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final tel = _tel.text.replaceAll(RegExp(r'[\s-]'), '');
    final m = ScaffoldMessenger.of(context);
    if (nombre.length < 2 || nombre.length > 60) {
      m.showSnackBar(const SnackBar(content: Text('Nombre: 2 a 60 letras.')));
      return;
    }
    if (tel.isNotEmpty && !RegExp(r'^\+?\d{6,15}$').hasMatch(tel)) {
      m.showSnackBar(const SnackBar(content: Text('Teléfono inválido.')));
      return;
    }
    setState(() => _ocupado = true);
    try {
      await ref
          .read(apiComunidadProvider)
          .actualizarPerfil(nombre: nombre, telefono: tel.isEmpty ? null : tel);
      ref.invalidate(miPerfilProvider);
      m.showSnackBar(const SnackBar(content: Text('Perfil actualizado.')));
    } on ErrorRemoto catch (e) {
      m.showSnackBar(
        SnackBar(
          content: Text(
            e.clase == ClaseError.red
                ? 'Sin conexión: el perfil se edita con conexión.'
                : e.mensaje,
          ),
        ),
      );
    }
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      key: const Key('editar-perfil'),
      title: const Text('Editar mis datos'),
      childrenPadding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        TextField(
          key: const Key('perfil-editar-nombre'),
          controller: _nombre,
          maxLength: 60,
          decoration: const InputDecoration(labelText: 'Nombre visible'),
        ),
        TextField(
          key: const Key('perfil-editar-telefono'),
          controller: _tel,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Teléfono (opcional, privado)',
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            key: const Key('perfil-guardar'),
            onPressed: _ocupado ? null : _guardar,
            child: const Text('Guardar'),
          ),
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
