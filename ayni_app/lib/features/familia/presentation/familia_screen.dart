import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/familia_providers.dart';
import '../data/familia_database.dart';
import '../data/familia_repository.dart';
import 'familia_comunes.dart';
import 'familiar_form_screen.dart';

// Este archivo NO importa Supabase, la red ni el motor de sincronización
// (test/familia/familia_aislamiento_test.dart lo comprueba). Todo lo que se
// ve y edita aquí vive solo en familia.db, cifrada en el teléfono.

class FamiliaScreen extends ConsumerWidget {
  const FamiliaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final abierta = ref.watch(familiaAbiertaProvider);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mi familia'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Integrantes'),
              Tab(text: 'Contactos del hogar'),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              key: const Key('menu-familia'),
              onSelected: (_) async {
                final si = await confirmarFamilia(
                  context,
                  '¿Borrar todo "Mi familia"?',
                  'Se eliminan todos los integrantes, contactos y perfiles '
                      'de búsqueda, y se destruye su clave de cifrado. No se '
                      'puede deshacer.',
                );
                if (!si || !context.mounted) return;
                await guardarFamilia(context, () => borrarTodaLaFamilia(ref));
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'borrar', child: Text('Borrar todo')),
              ],
            ),
          ],
        ),
        body: switch (abierta) {
          AsyncError(:final error) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('No se pudo abrir la base cifrada: $error'),
            ),
          ),
          // El aviso de privacidad va DENTRO de cada lista (se desplaza con
          // ella): fijo arriba, con letra al 200 % tapaba la lista entera.
          AsyncData(:final value) => Column(
            children: [
              if (value.reiniciada)
                const MaterialBanner(
                  content: Text(
                    'La clave de "Mi familia" no estaba disponible: se creó '
                    'una base nueva y vacía.',
                  ),
                  actions: [SizedBox.shrink()],
                ),
              Expanded(
                child: TabBarView(
                  children: [
                    _Integrantes(cifrada: value.cifrada),
                    ListaContactosFamilia(
                      miembroId: null,
                      encabezado: _AvisoPrivacidad(cifrada: value.cifrada),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _AvisoPrivacidad extends StatelessWidget {
  const _AvisoPrivacidad({required this.cifrada});
  final bool cifrada;
  @override
  Widget build(BuildContext context) => Container(
    key: const Key('aviso-privacidad-familia'),
    width: double.infinity,
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    padding: const EdgeInsets.all(8),
    child: Row(
      children: [
        Icon(cifrada ? Icons.lock : Icons.phone_android, size: 16),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            cifrada
                ? 'Solo en este teléfono, cifrado. No se envía a Ayni ni a '
                      'otros teléfonos. Funciona sin internet.'
                : 'Solo en este teléfono. No se envía a Ayni ni a otros '
                      'teléfonos. Funciona sin internet.',
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ],
    ),
  );
}

class _Integrantes extends ConsumerWidget {
  const _Integrantes({required this.cifrada});
  final bool cifrada;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final miembros = ref.watch(miembrosProvider).value ?? const <Miembro>[];
    void agregar() => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const MiembroScreen()));
    // Con letra grande el botón con texto no cabe: queda solo el ícono (el
    // tooltip le da su nombre a TalkBack).
    final grande = MediaQuery.textScalerOf(context).scale(10) > 15;
    return Scaffold(
      floatingActionButton: grande
          ? FloatingActionButton(
              key: const Key('agregar-integrante'),
              onPressed: agregar,
              tooltip: 'Agregar familiar',
              child: const Icon(Icons.person_add),
            )
          : FloatingActionButton.extended(
              key: const Key('agregar-integrante'),
              onPressed: agregar,
              tooltip: 'Agregar familiar',
              icon: const Icon(Icons.person_add),
              label: const Text('Agregar'),
            ),
      body: ListView(
        // Espacio final para que el botón flotante no tape a nadie.
        padding: const EdgeInsets.only(bottom: 112),
        children: [
          _AvisoPrivacidad(cifrada: cifrada),
          if (miembros.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Registra a las personas de tu hogar: datos médicos, '
                'contactos y un perfil para encontrarlas si se pierden.',
                textAlign: TextAlign.center,
              ),
            ),
          for (final m in miembros)
            ListTile(
              key: Key('miembro-${m.nombre}'),
              leading: AvatarFamiliar(miembroId: m.id),
              title: Text(m.nombre),
              subtitle: Text(
                [
                  if (m.parentesco != null) m.parentesco!,
                  if (FamiliaRepository.edadEn(m, DateTime.now()) case final e?)
                    '${m.nacimientoAproximado ? '~' : ''}$e años',
                  if (m.grupoSanguineo != null) m.grupoSanguineo!,
                ].join(' · '),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => MiembroScreen(id: m.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ListaContactosFamilia extends ConsumerWidget {
  const ListaContactosFamilia({
    required this.miembroId,
    this.incrustada = false,
    this.encabezado,
    super.key,
  });
  final String? miembroId;
  final bool incrustada;

  /// Va al inicio de la lista (y se desplaza con ella).
  final Widget? encabezado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista =
        ref.watch(contactosProvider(miembroId)).value ??
        const <ContactoEmergencia>[];
    final hijos = [
      // Wrap: con letra grande y poco ancho, «Agregar» baja de línea en vez
      // de salirse de la pantalla.
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            miembroId == null
                ? 'Contactos de emergencia del hogar'
                : 'Contactos de emergencia',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          TextButton.icon(
            key: Key('agregar-contacto-${miembroId ?? 'hogar'}'),
            onPressed: () => _editarContacto(context, ref, miembroId, null),
            icon: const Icon(Icons.add),
            label: const Text('Agregar'),
          ),
        ],
      ),
      if (lista.isEmpty) const Text('Sin contactos.'),
      for (final c in lista)
        ListTile(
          key: Key('contacto-${c.nombre}'),
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(child: Text('${c.prioridad}')),
          title: Text(c.nombre),
          subtitle: Text(
            [c.telefono, if (c.relacion != null) c.relacion!].join(' · '),
          ),
          onTap: () => _editarContacto(context, ref, miembroId, c),
          trailing: IconButton(
            key: Key('eliminar-contacto-${c.nombre}'),
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final si = await confirmarFamilia(
                context,
                '¿Eliminar a ${c.nombre}?',
                'Se borra del teléfono.',
              );
              if (!si) return;
              final repo = await ref.read(familiaRepositorioProvider.future);
              await repo.eliminarContacto(c.id);
            },
          ),
        ),
    ];
    if (incrustada) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: hijos,
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (encabezado != null) ...[encabezado!, const SizedBox(height: 8)],
        ...hijos,
      ],
    );
  }
}

Future<void> _editarContacto(
  BuildContext context,
  WidgetRef ref,
  String? miembroId,
  ContactoEmergencia? c,
) async {
  final nombre = TextEditingController(text: c?.nombre);
  final tel = TextEditingController(text: c?.telefono);
  final relacion = TextEditingController(text: c?.relacion);
  var prioridad = c?.prioridad ?? 1;
  String? error;
  final repo = await ref.read(familiaRepositorioProvider.future);
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (d) => StatefulBuilder(
      builder: (d, setD) => AlertDialog(
        title: Text(c == null ? 'Nuevo contacto' : 'Editar contacto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('c-nombre'),
                controller: nombre,
                maxLength: 80,
                decoration: const InputDecoration(labelText: 'Nombre *'),
              ),
              TextField(
                key: const Key('c-telefono'),
                controller: tel,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Teléfono *'),
              ),
              TextField(
                controller: relacion,
                decoration: const InputDecoration(labelText: 'Relación'),
              ),
              DropdownButtonFormField<int>(
                initialValue: prioridad,
                decoration: const InputDecoration(labelText: 'Prioridad'),
                items: [
                  for (final p in const [1, 2, 3])
                    DropdownMenuItem(value: p, child: Text('$p')),
                ],
                onChanged: (p) => setD(() => prioridad = p ?? 1),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error!,
                    key: const Key('c-error'),
                    style: TextStyle(color: Theme.of(d).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('guardar-contacto'),
            onPressed: () async {
              try {
                await (c == null
                    ? repo
                          .agregarContacto(
                            miembroId: miembroId,
                            nombre: nombre.text,
                            telefono: tel.text,
                            relacion: relacion.text,
                            prioridad: prioridad,
                          )
                          .then((_) {})
                    : repo.actualizarContacto(
                        c.copyWith(
                          nombre: nombre.text,
                          telefono: tel.text,
                          relacion: Value(
                            relacion.text.trim().isEmpty
                                ? null
                                : relacion.text.trim(),
                          ),
                          prioridad: prioridad,
                        ),
                      ));
                if (d.mounted) Navigator.pop(d);
              } on ArgumentError catch (e) {
                setD(() => error = '${e.message}');
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    ),
  );
}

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

/// Perfil de búsqueda: datos para encontrar al integrante y qué campos
/// autoriza a incluir en una futura alerta. Hoy NO se envía nada.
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
