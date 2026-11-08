import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/sync/api_remota.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../application/auth_providers.dart';
import '../domain/perfil.dart';

/// Nombre y teléfono: las únicas columnas que el usuario puede cambiar en el
/// servidor. Requiere conexión.
class EditarDatosScreen extends ConsumerWidget {
  const EditarDatosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    return switch (perfil) {
      AsyncValue(:final value?) => _Formulario(perfil: value),
      AsyncValue(hasError: true) => const AyniPantalla(
        lectura: 'Sin conexión: tus datos se editan con conexión.',
        hijos: [
          AyniTitular(titulo: 'Editar mis datos'),
          AyniAviso(
            'Sin conexión: tus datos se editan con conexión.',
            tono: TonoAviso.aviso,
          ),
        ],
      ),
      _ => const AyniPantalla(
        lectura: 'Cargando tus datos.',
        hijos: [AyniCargando()],
      ),
    };
  }
}

class _Formulario extends ConsumerStatefulWidget {
  const _Formulario({required this.perfil});

  final Perfil perfil;

  @override
  ConsumerState<_Formulario> createState() => _FormularioState();
}

class _FormularioState extends ConsumerState<_Formulario> {
  late final _nombre = TextEditingController(text: widget.perfil.nombre);
  late final _telefono = TextEditingController(
    text: widget.perfil.telefono ?? '',
  );
  bool _ocupado = false;
  String? _errorNombre;
  String? _errorTelefono;
  String? _errorEnvio;

  @override
  void dispose() {
    _nombre.dispose();
    _telefono.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final telefono = _telefono.text.replaceAll(RegExp(r'[\s-]'), '');
    final nombreMalo = nombre.length < 2 || nombre.length > 60;
    final telefonoMalo =
        telefono.isNotEmpty && !RegExp(r'^\+?\d{6,15}$').hasMatch(telefono);
    setState(() {
      _errorNombre = nombreMalo ? 'Nombre: 2 a 60 letras.' : null;
      _errorTelefono = telefonoMalo ? 'Teléfono inválido.' : null;
      _errorEnvio = null;
    });
    if (nombreMalo || telefonoMalo) return;
    final mensajero = ScaffoldMessenger.of(context);
    final navegador = GoRouter.of(context);
    setState(() => _ocupado = true);
    try {
      await ref
          .read(apiComunidadProvider)
          .actualizarPerfil(
            nombre: nombre,
            telefono: telefono.isEmpty ? null : telefono,
          );
      ref.invalidate(miPerfilProvider);
      mensajero.showSnackBar(
        const SnackBar(content: Text('Perfil actualizado.')),
      );
      navegador.pop();
    } on ErrorRemoto catch (e) {
      if (!mounted) return;
      setState(() {
        _ocupado = false;
        _errorEnvio = e.clase == ClaseError.red
            ? 'Sin conexión: tus datos se editan con conexión.'
            : e.mensaje;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AyniPantalla(
    lectura: 'Editar mis datos.',
    hijos: [
      const AyniTitular(titulo: 'Editar mis datos'),
      AyniCampo(
        etiqueta: 'Nombre visible',
        controlador: _nombre,
        error: _errorNombre,
        claveCampo: const Key('perfil-editar-nombre'),
      ),
      AyniCampo(
        etiqueta: 'Teléfono (opcional, privado)',
        controlador: _telefono,
        error: _errorTelefono,
        teclado: TextInputType.phone,
        claveCampo: const Key('perfil-editar-telefono'),
      ),
      if (_errorEnvio != null)
        AyniAviso(
          _errorEnvio!,
          key: const Key('perfil-error'),
          tono: TonoAviso.aviso,
        ),
    ],
    pie: [
      AyniBoton(
        'Guardar',
        key: const Key('perfil-guardar'),
        alPresionar: _ocupado ? null : _guardar,
      ),
    ],
  );
}
