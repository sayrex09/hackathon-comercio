import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sync/api_remota.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/presentation/estado_sync_card.dart';
import '../application/auth_providers.dart';
import '../domain/perfil.dart';

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    return Scaffold(
      body: switch (perfil) {
        AsyncValue(:final value?) => _Contenido(perfil: value),
        // Sin red el perfil puede fallar, y es cuando más importa el estado
        // de envío.
        AsyncValue(hasError: true) => ListView(
          padding: const EdgeInsets.all(16),
          children: const [
            Text('No se pudo cargar tu perfil. Revisa la conexión.'),
            SizedBox(height: 16),
            EstadoSyncCard(),
            MisPublicacionesLocales(),
          ],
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
        if (!perfil.verificado)
          AyniLista(
            hijos: [
              AyniFila(
                key: const Key('ir-verificar'),
                icono: Icono.shield,
                titulo: 'Asegura tu cuenta',
                detalle: 'Verifícala con correo y clave',
                alTocar: () => context.push('/cuenta/verificar'),
              ),
              AyniFila(
                key: const Key('ir-ingresar'),
                icono: Icono.user,
                titulo: 'Ya tengo cuenta',
                detalle: 'Entra con tu correo y tu clave',
                alTocar: () => context.push('/cuenta/ingresar'),
              ),
            ],
          )
        else
          FilledButton.tonal(
            onPressed: () => ref.read(sesionProvider.notifier).cerrarSesion(),
            child: const Text('Cerrar sesión'),
          ),
        // Provisional: la etapa de Perfil les dará su sitio definitivo.
        const Divider(),
        const EstadoSyncCard(),
        const MisPublicacionesLocales(),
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
