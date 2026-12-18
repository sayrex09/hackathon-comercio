import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/familia_providers.dart';
import '../data/familia_database.dart';
import 'familia_comunes.dart';

// Datos para una posible búsqueda (estatura, ropa, lugares) y qué campos se
// autorizan a compartir. Vive solo en familia.db, cifrada en el teléfono;
// este archivo NO importa Supabase ni la red.

const _etiquetasCampo = {
  CampoCompartible.nombre: 'Nombre',
  CampoCompartible.edad: 'Edad',
  CampoCompartible.descripcionFisica: 'Descripción física',
  CampoCompartible.estatura: 'Estatura',
  CampoCompartible.senasParticulares: 'Señas particulares',
  CampoCompartible.ropaHabitual: 'Ropa habitual',
  CampoCompartible.lugaresFrecuentes: 'Lugares frecuentes',
  CampoCompartible.condicionesMedicas: 'Condiciones médicas',
};

class PerfilBusquedaForm extends ConsumerStatefulWidget {
  const PerfilBusquedaForm({required this.miembro, super.key});
  final Miembro miembro;
  @override
  ConsumerState<PerfilBusquedaForm> createState() => _PerfilState();
}

class _PerfilState extends ConsumerState<PerfilBusquedaForm> {
  final _estatura = TextEditingController();
  final _ropa = TextEditingController();
  final _lugares = TextEditingController();
  Set<CampoCompartible> _autorizados = {CampoCompartible.nombre};
  Map<String, Object>? _ficha;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final repo = await ref.read(familiaRepositorioProvider.future);
      final p = await repo.perfilBusqueda(widget.miembro.id);
      if (!mounted || p == null) return;
      setState(() {
        _estatura.text = p.estaturaCm?.toString() ?? '';
        _ropa.text = p.ropaHabitual ?? '';
        _lugares.text = p.lugaresFrecuentes ?? '';
        _autorizados = {
          for (final n in p.camposAutorizados.split(','))
            ...CampoCompartible.values.where((c) => c.name == n),
        };
      });
    });
  }

  @override
  void dispose() {
    for (final c in [_estatura, _ropa, _lugares]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Perfil de búsqueda',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const Text(
          'Más datos por si se pierde. Se guarda solo aquí; marca qué podría '
          'incluirse en un aviso (nada se envía sin tu confirmación).',
          style: TextStyle(fontSize: 16),
        ),
        TextField(
          controller: _estatura,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Estatura (cm)'),
        ),
        TextField(
          controller: _ropa,
          decoration: const InputDecoration(labelText: 'Ropa habitual'),
        ),
        TextField(
          controller: _lugares,
          decoration: const InputDecoration(labelText: 'Lugares frecuentes'),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            for (final c in CampoCompartible.values)
              FilterChip(
                key: Key('autoriza-${c.name}'),
                label: Text(_etiquetasCampo[c]!),
                selected: _autorizados.contains(c),
                onSelected: (s) => setState(() {
                  s ? _autorizados.add(c) : _autorizados.remove(c);
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.tonal(
          key: const Key('guardar-perfil-busqueda'),
          onPressed: () async {
            final repo = await ref.read(familiaRepositorioProvider.future);
            if (!context.mounted) return;
            String? t(TextEditingController c) =>
                c.text.trim().isEmpty ? null : c.text.trim();
            final ok = await guardarFamilia(
              context,
              // La descripción y las señas se editan arriba (formulario
              // principal); aquí no se tocan.
              () => repo.guardarPerfilBusquedaExtra(
                miembroId: widget.miembro.id,
                estaturaCm: int.tryParse(_estatura.text.trim()),
                ropaHabitual: t(_ropa),
                lugaresFrecuentes: t(_lugares),
                autorizados: _autorizados,
              ),
            );
            if (!ok) return;
            final ficha = await repo.fichaCompartible(widget.miembro.id);
            if (mounted) setState(() => _ficha = ficha);
          },
          child: const Text('Guardar perfil y ver ficha autorizada'),
        ),
        if (_ficha != null)
          Card(
            key: const Key('ficha-autorizada'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Una alerta incluiría SOLO:\n${_ficha!.entries.map((e) => '• ${e.key}: ${e.value}').join('\n')}',
              ),
            ),
          ),
      ],
    );
  }
}
