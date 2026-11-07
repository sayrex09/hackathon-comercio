import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/comunidad_providers.dart';
import '../domain/catalogo.dart';
import '../domain/plantillas.dart';
import 'widgets.dart';

/// Formulario de publicación. Escribir es OPCIONAL (RF-07, RNF-03):
/// tipo → categoría (íconos) → plantilla ya escrita → Publicar. Los campos
/// de texto quedan para quien quiera cambiar o agregar algo.
/// Se guarda en la base cifrada y entra en la cola; el SyncEngine la envía
/// con `publicar` (idempotente por client_id), que vuelve a validar todo en
/// el servidor (categoría del tipo, título, teléfono, precio).
class PublicarScreen extends ConsumerStatefulWidget {
  const PublicarScreen({this.tipoInicial = 'servicio', super.key});
  final String tipoInicial;

  @override
  ConsumerState<PublicarScreen> createState() => _PublicarState();
}

class _PublicarState extends ConsumerState<PublicarScreen> {
  late String _tipo = tipos.containsKey(widget.tipoInicial)
      ? widget.tipoInicial
      : 'servicio';
  String? _categoria;
  String? _plantilla;
  int _urgencia = 3;
  late final List<String> _tiposPermitidos = _tipo.startsWith('emergencia_')
      ? tiposEmergencia
      : tiposNormales;
  final _titulo = TextEditingController();
  final _desc = TextEditingController();
  final _precio = TextEditingController();
  final _contacto = TextEditingController();
  bool _enviando = false;

  @override
  void dispose() {
    for (final c in [_titulo, _desc, _precio, _contacto]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = infoTipo(_tipo);
    final publico = tiposPublicos.contains(_tipo);
    final titulo = Theme.of(context).textTheme.titleMedium;
    final listo = _titulo.text.trim().length >= 3;
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva publicación')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in _tiposPermitidos)
                ChoiceChip(
                  key: Key('tipo-$t'),
                  label: Text('${infoTipo(t).emoji} ${infoTipo(t).label}'),
                  selected: _tipo == t,
                  onSelected: (_) => setState(() {
                    _tipo = t;
                    _categoria = null;
                    _usarPlantilla(null);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(info.descripcion, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          Text('1. ¿De qué se trata?', style: titulo),
          const SizedBox(height: 6),
          Wrap(
            key: ValueKey('categorias-$_tipo'),
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in info.categorias)
                ChoiceChip(
                  key: Key('categoria-$c'),
                  avatar: Text(emojiCategoria(c)),
                  label: Text(etiquetaCategoria(c)),
                  selected: _categoria == c,
                  onSelected: (_) => setState(() {
                    _categoria = c;
                    _usarPlantilla(plantillasDe(_tipo, c).first);
                  }),
                ),
            ],
          ),
          if (_categoria != null) ...[
            const SizedBox(height: 16),
            Text('2. Elige un texto (ya está escrito)', style: titulo),
            const SizedBox(height: 6),
            RadioGroup<String>(
              groupValue: _plantilla,
              onChanged: (v) => setState(() => _usarPlantilla(v)),
              child: Column(
                children: [
                  for (final (i, pl) in plantillasDe(
                    _tipo,
                    _categoria!,
                  ).indexed)
                    RadioListTile<String>(
                      key: Key('plantilla-$i'),
                      value: pl,
                      title: Text(pl),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          ExpansionTile(
            key: const Key('publicar-escribir'),
            tilePadding: EdgeInsets.zero,
            title: const Text('Cambiar o agregar texto (opcional)'),
            children: [
              TextField(
                key: const Key('publicar-titulo'),
                controller: _titulo,
                maxLength: 80,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Título',
                  hintText: info.placeholder,
                ),
              ),
              TextField(
                key: const Key('publicar-descripcion'),
                controller: _desc,
                maxLength: 500,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Detalle (opcional)',
                ),
              ),
              if (_tipo == 'servicio')
                TextField(
                  controller: _precio,
                  decoration: const InputDecoration(
                    labelText: 'Precio referencial (opcional)',
                    hintText: 'S/ 50 la visita',
                  ),
                ),
              TextField(
                key: const Key('publicar-contacto'),
                controller: _contacto,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Teléfono o WhatsApp (opcional)',
                  helperMaxLines: 3,
                  helperText: publico
                      ? 'Visible para los vecinos (publicación pública).'
                      : 'Solo lo verán quienes ofrezcan ayuda y los moderadores. '
                            'Los demás ven tu ubicación aproximada (50–150 m).',
                ),
              ),
            ],
          ),
          if (_tipo == 'emergencia_reporte') ...[
            const SizedBox(height: 12),
            SegmentedButton<int>(
              key: const Key('urgencia'),
              segments: [
                for (final e in urgencias.entries)
                  ButtonSegment(value: e.key, label: Text(e.value)),
              ],
              selected: {_urgencia},
              onSelectionChanged: (s) => setState(() => _urgencia = s.first),
            ),
          ],
          const SizedBox(height: 12),
          const BarraUbicacion(compacta: true),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('publicar-enviar'),
            onPressed: _enviando || !listo ? null : _enviar,
            icon: const Icon(Icons.send),
            label: Text(listo ? 'Publicar' : 'Elige de qué se trata'),
          ),
          const SizedBox(height: 8),
          Text(
            'Se guarda primero en este teléfono. Si no hay conexión, se '
            'enviará automáticamente al recuperarla.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  /// Pone la plantilla como título. Si la persona ya había escrito un
  /// título propio (distinto de la plantilla anterior), no se lo pisa.
  void _usarPlantilla(String? nueva) {
    final actual = _titulo.text.trim();
    if (actual.isEmpty || actual == _plantilla) {
      _titulo.text = nueva ?? '';
    }
    _plantilla = nueva;
  }

  Future<void> _enviar() async {
    final categoria = _categoria ?? 'otro';
    setState(() => _enviando = true);
    final acciones = ref.read(accionesProvider);
    final ok = await ejecutar(
      context,
      // Un reporte de emergencia es un SOS (historial propio + estado).
      () => _tipo == 'emergencia_reporte'
          ? acciones.sos(
              categoria: categoria,
              descripcion: [
                _titulo.text.trim(),
                _desc.text.trim(),
              ].where((s) => s.isNotEmpty).join('. '),
              urgencia: _urgencia,
            )
          : acciones.publicar(
              tipo: _tipo,
              titulo: _titulo.text,
              categoria: categoria,
              descripcion: _desc.text,
              precioRef: _tipo == 'servicio' ? _precio.text : null,
              contacto: _contacto.text,
            ),
      ok: 'Guardado en este teléfono. Su estado de envío se ve en Inicio.',
    );
    if (!mounted) return;
    setState(() => _enviando = false);
    if (ok) context.pop();
  }
}
