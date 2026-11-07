import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/comunidad_providers.dart';
import '../domain/catalogo.dart';
import 'widgets.dart';

/// Formulario de publicación (port de publicar-sheet.tsx). Se guarda en la
/// base cifrada y entra en la cola; el SyncEngine la envía con `publicar`
/// (idempotente por client_id).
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
  String _categoria = 'otro';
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
                    _categoria = 'otro';
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(info.descripcion, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey('categoria-$_tipo'),
            initialValue: _categoria,
            decoration: const InputDecoration(labelText: 'Categoría'),
            items: [
              for (final c in info.categorias)
                DropdownMenuItem(
                  value: c,
                  child: Text('${emojiCategoria(c)} ${etiquetaCategoria(c)}'),
                ),
            ],
            onChanged: (c) => setState(() => _categoria = c ?? 'otro'),
          ),
          TextField(
            key: const Key('publicar-titulo'),
            controller: _titulo,
            maxLength: 80,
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
            decoration: const InputDecoration(labelText: 'Detalle (opcional)'),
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
            onPressed: _enviando ? null : _enviar,
            icon: const Icon(Icons.send),
            label: const Text('Publicar'),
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

  Future<void> _enviar() async {
    setState(() => _enviando = true);
    final acciones = ref.read(accionesProvider);
    final ok = await ejecutar(
      context,
      // Un reporte de emergencia es un SOS (historial propio + estado).
      () => _tipo == 'emergencia_reporte'
          ? acciones.sos(
              categoria: _categoria,
              descripcion: [
                _titulo.text.trim(),
                _desc.text.trim(),
              ].where((s) => s.isNotEmpty).join('. '),
              urgencia: _urgencia,
            )
          : acciones.publicar(
              tipo: _tipo,
              titulo: _titulo.text,
              categoria: _categoria,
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
