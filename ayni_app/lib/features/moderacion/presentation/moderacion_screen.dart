import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/api_remota.dart';
import '../../../core/sync/sync_providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/api_comunidad.dart';
import '../../community/domain/catalogo.dart';
import '../../community/presentation/widgets.dart';

final emergenciasModeracionProvider =
    FutureProvider.autoDispose<List<EmergenciaResumen>>(
      (ref) => ref.watch(apiComunidadProvider).emergencias(),
    );

/// Declarar y cerrar emergencias. Requiere conexión. El rol sale de la RPC
/// `mi_perfil` (servidor) y además `declarar_emergencia`/`cerrar_emergencia`
/// lo comprueban otra vez: ocultar el formulario es solo comodidad, la
/// barrera es el servidor (error 42501).
class ModeracionScreen extends ConsumerWidget {
  const ModeracionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Moderación')),
      body: switch (perfil) {
        AsyncData(value: final p?) when p.esModerador => const _Panel(),
        AsyncData() => const Vacio(
          'Solo los moderadores verificados por el servidor pueden declarar '
          'o cerrar emergencias.',
          icono: Icons.lock_outline,
        ),
        AsyncError() => const Vacio(
          'No se pudo verificar tu rol con el servidor (sin conexión). '
          'La moderación requiere conexión.',
          icono: Icons.cloud_off,
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _Panel extends ConsumerStatefulWidget {
  const _Panel();
  @override
  ConsumerState<_Panel> createState() => _PanelState();
}

class _PanelState extends ConsumerState<_Panel> {
  final _titulo = TextEditingController();
  final _desc = TextEditingController();
  String _tipo = 'sismo';
  int _radio = 2000;
  bool _ocupado = false;

  @override
  void dispose() {
    _titulo.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _hacer(Future<void> Function() f, String ok) async {
    setState(() => _ocupado = true);
    try {
      await f();
      // Refresca el modo (banner/tema rojo) y la lista.
      await ref.read(syncEngineProvider).sincronizar(forzar: true);
      ref.invalidate(emergenciasModeracionProvider);
      if (mounted) avisar(context, ok);
    } on ErrorRemoto catch (e) {
      if (mounted) {
        avisar(
          context,
          e.clase == ClaseError.red
              ? 'Sin conexión: la moderación requiere conexión.'
              : e.mensaje,
        );
      }
    }
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    final lista = ref.watch(emergenciasModeracionProvider);
    final api = ref.read(apiComunidadProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Declarar emergencia',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          children: [
            for (final e in emergenciaTipos.entries)
              ChoiceChip(
                key: Key('em-tipo-${e.key}'),
                label: Text('${e.value.$2} ${e.value.$1}'),
                selected: _tipo == e.key,
                onSelected: (_) => setState(() => _tipo = e.key),
              ),
          ],
        ),
        TextField(
          key: const Key('em-titulo'),
          controller: _titulo,
          maxLength: 120,
          decoration: const InputDecoration(
            labelText: 'Título',
            hintText: 'Sismo 7.0 — Lima',
          ),
        ),
        TextField(
          controller: _desc,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Indicaciones (opcional)',
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          initialValue: _radio,
          decoration: const InputDecoration(labelText: 'Radio afectado'),
          items: [
            for (final m in const [1000, 2000, 5000, 10000, 20000])
              DropdownMenuItem(value: m, child: Text(formatoRadio(m))),
          ],
          onChanged: (m) => setState(() => _radio = m ?? 2000),
        ),
        const SizedBox(height: 8),
        const BarraUbicacion(compacta: true),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const Key('declarar'),
          style: FilledButton.styleFrom(backgroundColor: AyniColors.rojo),
          onPressed: _ocupado
              ? null
              : () {
                  final t = _titulo.text.trim();
                  if (t.length < 3) {
                    avisar(context, 'Escribe un título.');
                    return;
                  }
                  final u = ref.read(ubicacionProvider).ubicacion;
                  _hacer(
                    () => api.declararEmergencia(
                      titulo: t,
                      tipo: _tipo,
                      lat: u.lat,
                      lng: u.lng,
                      radioM: _radio,
                      descripcion: _desc.text.trim().isEmpty
                          ? null
                          : _desc.text.trim(),
                    ),
                    'Emergencia declarada.',
                  );
                },
          icon: const Icon(Icons.campaign),
          label: const Text('Declarar emergencia'),
        ),
        const Divider(height: 32),
        Text('Emergencias', style: Theme.of(context).textTheme.titleLarge),
        switch (lista) {
          AsyncData(:final value) when value.isEmpty => const Vacio(
            'No hay emergencias registradas.',
          ),
          AsyncData(:final value) => Column(
            children: [
              for (final e in value)
                ListTile(
                  key: Key('em-${e.id}'),
                  leading: Text(
                    emergenciaTipos[e.tipo]?.$2 ?? '⚠️',
                    style: const TextStyle(fontSize: 22),
                  ),
                  title: Text(e.titulo),
                  subtitle: Text(
                    '${e.activa ? 'ACTIVA' : 'cerrada'} · '
                    '${formatoRadio(e.radioM)} · ${haceCuanto(e.creadoEn)}',
                  ),
                  trailing: e.activa
                      ? OutlinedButton(
                          key: Key('cerrar-${e.id}'),
                          onPressed: _ocupado
                              ? null
                              : () async {
                                  final si = await showDialog<bool>(
                                    context: context,
                                    builder: (c) => AlertDialog(
                                      title: const Text('¿Cerrar emergencia?'),
                                      content: const Text(
                                        'También se cerrarán sus reportes '
                                        'abiertos.',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(c, false),
                                          child: const Text('No'),
                                        ),
                                        FilledButton(
                                          key: const Key('confirmar-cierre'),
                                          onPressed: () =>
                                              Navigator.pop(c, true),
                                          child: const Text('Cerrar'),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (si == true) {
                                    await _hacer(
                                      () => api.cerrarEmergencia(e.id),
                                      'Emergencia cerrada.',
                                    );
                                  }
                                },
                          child: const Text('Cerrar'),
                        )
                      : null,
                ),
            ],
          ),
          AsyncError() => const Vacio(
            'La lista requiere conexión.',
            icono: Icons.cloud_off,
          ),
          _ => const LinearProgressIndicator(),
        },
      ],
    );
  }
}
