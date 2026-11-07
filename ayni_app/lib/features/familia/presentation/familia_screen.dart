import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../application/familia_providers.dart';
import '../data/familia_database.dart';

// Este archivo NO importa Supabase, la red ni el motor de sincronización
// (test/familia/familia_aislamiento_test.dart lo comprueba). Todo lo que se
// ve y edita aquí vive solo en familia.db, cifrada en el teléfono.

void _avisar(BuildContext c, String t) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));

Future<bool> _confirmar(BuildContext c, String titulo, String texto) async =>
    await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(titulo),
        content: Text(texto),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            key: const Key('confirmar-borrado'),
            onPressed: () => Navigator.pop(d, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    ) ??
    false;

/// Ejecuta una escritura y traduce los errores de validación a un aviso.
Future<bool> _guardar(BuildContext c, Future<void> Function() f) async {
  try {
    await f();
    return true;
  } on ArgumentError catch (e) {
    if (c.mounted) _avisar(c, '${e.message}');
  } on Object catch (e) {
    if (c.mounted) _avisar(c, 'No se pudo guardar: $e');
  }
  return false;
}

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
                final si = await _confirmar(
                  context,
                  '¿Borrar todo "Mi familia"?',
                  'Se eliminan todos los integrantes, contactos y perfiles '
                      'de búsqueda, y se destruye su clave de cifrado. No se '
                      'puede deshacer.',
                );
                if (!si || !context.mounted) return;
                await _guardar(context, () => borrarTodaLaFamilia(ref));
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
          AsyncData(:final value) => Column(
            children: [
              const _AvisoPrivacidad(),
              if (value.reiniciada)
                const MaterialBanner(
                  content: Text(
                    'La clave de "Mi familia" no estaba disponible: se creó '
                    'una base nueva y vacía.',
                  ),
                  actions: [SizedBox.shrink()],
                ),
              const Expanded(
                child: TabBarView(
                  children: [_Integrantes(), _ListaContactos(miembroId: null)],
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
  const _AvisoPrivacidad();
  @override
  Widget build(BuildContext context) => Container(
    key: const Key('aviso-privacidad-familia'),
    width: double.infinity,
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    padding: const EdgeInsets.all(8),
    child: const Row(
      children: [
        Icon(Icons.lock, size: 16),
        SizedBox(width: 8),
        Expanded(
          child: Text(
            'Solo en este teléfono, cifrado. No se envía a Ayni ni a otros '
            'teléfonos. Funciona sin internet.',
            style: TextStyle(fontSize: 16),
          ),
        ),
      ],
    ),
  );
}

class _Integrantes extends ConsumerWidget {
  const _Integrantes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final miembros = ref.watch(miembrosProvider).value ?? const <Miembro>[];
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('agregar-integrante'),
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const MiembroScreen())),
        icon: const Icon(Icons.person_add),
        label: const Text('Agregar'),
      ),
      body: miembros.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Registra a las personas de tu hogar: datos médicos, '
                  'contactos y un perfil para encontrarlas si se pierden.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 80),
              children: [
                for (final m in miembros)
                  ListTile(
                    key: Key('miembro-${m.nombre}'),
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(m.nombre),
                    subtitle: Text(
                      [
                        if (m.parentesco != null) m.parentesco!,
                        if (m.anioNacimiento != null)
                          '${DateTime.now().year - m.anioNacimiento!} años',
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

/// Alta (id nulo) o edición de un integrante, con sus contactos y su
/// perfil de búsqueda.
class MiembroScreen extends ConsumerStatefulWidget {
  const MiembroScreen({this.id, super.key});
  final String? id;

  @override
  ConsumerState<MiembroScreen> createState() => _MiembroState();
}

class _MiembroState extends ConsumerState<MiembroScreen> {
  final _nombre = TextEditingController();
  final _parentesco = TextEditingController();
  final _anio = TextEditingController();
  final _sangre = TextEditingController();
  final _condiciones = TextEditingController();
  final _medicacion = TextEditingController();
  final _notas = TextEditingController();
  Miembro? _original;
  bool _cargado = false;

  @override
  void initState() {
    super.initState();
    if (widget.id == null) {
      _cargado = true;
    } else {
      Future.microtask(() async {
        final repo = await ref.read(familiaRepositorioProvider.future);
        final m = await repo.miembro(widget.id!);
        if (!mounted) return;
        setState(() {
          _original = m;
          _cargado = true;
          if (m != null) {
            _nombre.text = m.nombre;
            _parentesco.text = m.parentesco ?? '';
            _anio.text = m.anioNacimiento?.toString() ?? '';
            _sangre.text = m.grupoSanguineo ?? '';
            _condiciones.text = m.condicionesMedicas ?? '';
            _medicacion.text = m.medicacion ?? '';
            _notas.text = m.notas ?? '';
          }
        });
      });
    }
  }

  @override
  void dispose() {
    for (final c in [
      _nombre,
      _parentesco,
      _anio,
      _sangre,
      _condiciones,
      _medicacion,
      _notas,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _t(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  Future<void> _guardarMiembro() async {
    final anio = int.tryParse(_anio.text.trim());
    if (_anio.text.trim().isNotEmpty &&
        (anio == null || anio < 1900 || anio > DateTime.now().year)) {
      _avisar(context, 'Año de nacimiento inválido');
      return;
    }
    final repo = await ref.read(familiaRepositorioProvider.future);
    if (!mounted) return;
    final o = _original;
    final ok = await _guardar(context, () async {
      if (o == null) {
        await repo.agregarMiembro(
          nombre: _nombre.text,
          parentesco: _t(_parentesco),
          anioNacimiento: anio,
          grupoSanguineo: _t(_sangre),
          condicionesMedicas: _t(_condiciones),
          medicacion: _t(_medicacion),
          notas: _t(_notas),
        );
      } else {
        await repo.actualizarMiembro(
          o.copyWith(
            nombre: _nombre.text,
            parentesco: Value(_t(_parentesco)),
            anioNacimiento: Value(anio),
            grupoSanguineo: Value(_t(_sangre)),
            condicionesMedicas: Value(_t(_condiciones)),
            medicacion: Value(_t(_medicacion)),
            notas: Value(_t(_notas)),
          ),
        );
      }
    });
    if (ok && mounted) {
      _avisar(context, 'Guardado en el teléfono.');
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _original;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? 'Nuevo integrante' : 'Integrante'),
        actions: [
          if (o != null)
            IconButton(
              key: const Key('eliminar-integrante'),
              tooltip: 'Eliminar',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final si = await _confirmar(
                  context,
                  '¿Eliminar a ${o.nombre}?',
                  'También se eliminan sus contactos y su perfil de búsqueda.',
                );
                if (!si || !context.mounted) return;
                final repo = await ref.read(familiaRepositorioProvider.future);
                await repo.eliminarMiembro(o.id);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
      body: !_cargado
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  key: const Key('m-nombre'),
                  controller: _nombre,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'Nombre *'),
                ),
                TextField(
                  key: const Key('m-parentesco'),
                  controller: _parentesco,
                  decoration: const InputDecoration(
                    labelText: 'Parentesco',
                    hintText: 'Madre, hijo, abuela…',
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('m-anio'),
                        controller: _anio,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Año de nacimiento',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _sangre,
                        decoration: const InputDecoration(
                          labelText: 'Grupo sanguíneo',
                        ),
                      ),
                    ),
                  ],
                ),
                TextField(
                  key: const Key('m-condiciones'),
                  controller: _condiciones,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Condiciones médicas / alergias',
                  ),
                ),
                TextField(
                  controller: _medicacion,
                  decoration: const InputDecoration(labelText: 'Medicación'),
                ),
                TextField(
                  controller: _notas,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notas'),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('guardar-integrante'),
                  onPressed: _guardarMiembro,
                  child: const Text('Guardar'),
                ),
                if (o != null) ...[
                  const Divider(height: 32),
                  _ListaContactos(miembroId: o.id, incrustada: true),
                  const Divider(height: 32),
                  _PerfilBusquedaForm(miembro: o),
                ],
              ],
            ),
    );
  }
}

class _ListaContactos extends ConsumerWidget {
  const _ListaContactos({required this.miembroId, this.incrustada = false});
  final String? miembroId;
  final bool incrustada;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista =
        ref.watch(contactosProvider(miembroId)).value ??
        const <ContactoEmergencia>[];
    final hijos = [
      Row(
        children: [
          Expanded(
            child: Text(
              miembroId == null
                  ? 'Contactos de emergencia del hogar'
                  : 'Contactos de emergencia',
              style: Theme.of(context).textTheme.titleMedium,
            ),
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
              final si = await _confirmar(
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
    return ListView(padding: const EdgeInsets.all(16), children: hijos);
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
class _PerfilBusquedaForm extends ConsumerStatefulWidget {
  const _PerfilBusquedaForm({required this.miembro});
  final Miembro miembro;
  @override
  ConsumerState<_PerfilBusquedaForm> createState() => _PerfilState();
}

class _PerfilState extends ConsumerState<_PerfilBusquedaForm> {
  final _desc = TextEditingController();
  final _estatura = TextEditingController();
  final _senas = TextEditingController();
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
        _desc.text = p.descripcionFisica ?? '';
        _estatura.text = p.estaturaCm?.toString() ?? '';
        _senas.text = p.senasParticulares ?? '';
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
    for (final c in [_desc, _estatura, _senas, _ropa, _lugares]) {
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
          'Por si se pierde. Se guarda solo aquí; marca qué podría incluirse '
          'en una alerta futura (nada se envía hoy).',
          style: TextStyle(fontSize: 16),
        ),
        TextField(
          key: const Key('pb-descripcion'),
          controller: _desc,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'Descripción física'),
        ),
        TextField(
          controller: _estatura,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Estatura (cm)'),
        ),
        TextField(
          controller: _senas,
          decoration: const InputDecoration(labelText: 'Señas particulares'),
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
            final ok = await _guardar(
              context,
              () => repo.guardarPerfilBusqueda(
                miembroId: widget.miembro.id,
                descripcionFisica: t(_desc),
                estaturaCm: int.tryParse(_estatura.text.trim()),
                senasParticulares: t(_senas),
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
