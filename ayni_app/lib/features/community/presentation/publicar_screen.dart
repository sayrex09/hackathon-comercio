import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../shared/ui/componentes.dart';
import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import '../domain/catalogo.dart';
import '../domain/plantillas.dart';
import 'widgets.dart';

/// Pantalla 6 — Publicar, asistente de tres pasos:
///   1. Elegir acción (Servicios · Favores · SOS · Buscar persona).
///   2. Escribir: categoría (íconos) → texto ya escrito (plantilla), con la
///      opción de cambiarlo, y la ubicación con su precisión real.
///   3. Confirmar: «Publicar» guarda en la base cifrada del teléfono y lo
///      pone en la cola; el SyncEngine lo envía con `publicar` (idempotente
///      por client_id) y el servidor vuelve a validar todo.
/// Desde la pestaña Publicar se empieza en el paso 1 ([asistente]); desde
/// Servicios/Favores («Pedir un favor», «Ofrecer mi servicio») el paso 1 ya
/// está hecho y se entra directo al 2. SOS y Buscar persona tienen flujos
/// propios con sus verificaciones, así que el paso 1 lleva a ellos.
class PublicarScreen extends ConsumerStatefulWidget {
  const PublicarScreen({
    this.tipoInicial = 'servicio',
    this.asistente = false,
    super.key,
  });
  final String tipoInicial;
  final bool asistente;

  @override
  ConsumerState<PublicarScreen> createState() => _PublicarState();
}

class _PublicarState extends ConsumerState<PublicarScreen> {
  late String _tipo = tipos.containsKey(widget.tipoInicial)
      ? widget.tipoInicial
      : 'servicio';

  /// En modo asistente, si ya se eligió la acción del paso 1.
  late bool _accionElegida = !widget.asistente;
  String? _categoria;
  String? _plantilla;
  int _urgencia = 3;
  final _titulo = TextEditingController();
  final _desc = TextEditingController();
  final _precio = TextEditingController();
  final _contacto = TextEditingController();
  bool _enviando = false;

  /// Tipos que se pueden alternar sin volver al paso 1 (los del mismo
  /// grupo: servicio/recomendación, pide/ofrece, reporte/recurso).
  List<String> get _tiposPermitidos {
    if (_tipo.startsWith('emergencia_')) return tiposEmergencia;
    for (final g in const ['servicios', 'favores']) {
      final ts = tiposDeGrupo(g);
      if (ts.contains(_tipo)) return ts;
    }
    return tiposNormales;
  }

  TonoFuncion get _tono => tonoDeTipo(_tipo);

  @override
  void dispose() {
    for (final c in [_titulo, _desc, _precio, _contacto]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final paso = !_accionElegida
        ? 1
        : _titulo.text.trim().length >= 3
        ? 3
        : 2;
    return Scaffold(
      body: Column(
        children: [
          EncabezadoSeccion(
            titulo: 'Publicar',
            icono: Icons.add_circle_outline,
            tono: _accionElegida ? _tono : AyniPaleta.marca,
            // En el asistente, «volver» desde el paso 2 regresa al paso 1.
            alVolver: widget.asistente && _accionElegida
                ? () => setState(() => _accionElegida = false)
                : null,
            debajo: _Progreso(paso: paso),
          ),
          Expanded(
            child: _accionElegida ? _formulario(context) : _pasoAccion(),
          ),
        ],
      ),
    );
  }

  /// Paso 1: cuatro opciones grandes, una por función.
  Widget _pasoAccion() {
    void elegir(String tipo) => setState(() {
      _tipo = tipo;
      _categoria = null;
      _usarPlantilla(null);
      _accionElegida = true;
    });
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const IndicadorPasos(numero: 1, titulo: '¿Qué quieres publicar?'),
        TarjetaOpcion(
          key: const Key('accion-servicios'),
          titulo: 'Servicios',
          subtitulo: 'Ofrecer o recomendar un servicio',
          icono: Icons.storefront,
          tono: AyniPaleta.servicios,
          onTap: () => elegir('servicio'),
        ),
        const SizedBox(height: AyniMedidas.separacion),
        TarjetaOpcion(
          key: const Key('accion-favores'),
          titulo: 'Favores',
          subtitulo: 'Pedir u ofrecer un favor',
          icono: Icons.volunteer_activism,
          tono: AyniPaleta.favores,
          onTap: () => elegir('favor_pide'),
        ),
        const SizedBox(height: AyniMedidas.separacion),
        TarjetaOpcion(
          key: const Key('accion-sos'),
          titulo: 'Emergencia (SOS)',
          subtitulo: 'Abre la pantalla SOS',
          icono: Icons.sos,
          tono: AyniPaleta.emergencia,
          onTap: () => context.go('/sos'),
        ),
        const SizedBox(height: AyniMedidas.separacion),
        TarjetaOpcion(
          key: const Key('accion-buscar'),
          titulo: 'Buscar persona',
          subtitulo: 'Reportar a alguien buscado o encontrado',
          icono: Icons.person_search,
          tono: AyniPaleta.buscar,
          onTap: () => context.go('/buscar-persona'),
        ),
      ],
    );
  }

  /// Pasos 2 y 3.
  Widget _formulario(BuildContext context) {
    final info = infoTipo(_tipo);
    final publico = tiposPublicos.contains(_tipo);
    final listo = _titulo.text.trim().length >= 3;
    final suave = Theme.of(context).textTheme.bodySmall;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        IndicadorPasos(
          numero: 2,
          titulo: '¿De qué se trata?',
          completo: listo,
          tono: _tono,
        ),
        if (_tiposPermitidos.length > 1) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _tiposPermitidos)
                ChipCategoria(
                  key: Key('tipo-$t'),
                  etiqueta: infoTipo(t).label,
                  emoji: infoTipo(t).emoji,
                  tono: tonoDeTipo(t),
                  seleccionado: _tipo == t,
                  onTap: () => setState(() {
                    _tipo = t;
                    _categoria = null;
                    _usarPlantilla(null);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Text(info.descripcion, style: suave),
        const SizedBox(height: 12),
        Wrap(
          key: ValueKey('categorias-$_tipo'),
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in info.categorias)
              ChipCategoria(
                key: Key('categoria-$c'),
                etiqueta: etiquetaCategoria(c),
                emoji: emojiCategoria(c),
                tono: _tono,
                seleccionado: _categoria == c,
                onTap: () => setState(() {
                  _categoria = c;
                  _usarPlantilla(plantillasDe(_tipo, c).first);
                }),
              ),
          ],
        ),
        if (_categoria != null) ...[
          const SizedBox(height: 16),
          Text(
            'Elige un texto (ya está escrito)',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          RadioGroup<String>(
            groupValue: _plantilla,
            onChanged: (v) => setState(() => _usarPlantilla(v)),
            child: Column(
              children: [
                for (final (i, pl) in plantillasDe(_tipo, _categoria!).indexed)
                  RadioListTile<String>(
                    key: Key('plantilla-$i'),
                    contentPadding: EdgeInsets.zero,
                    value: pl,
                    title: Text(pl),
                  ),
              ],
            ),
          ),
        ],
        ExpansionTile(
          key: const Key('publicar-escribir'),
          tilePadding: EdgeInsets.zero,
          leading: const Icon(Icons.edit_outlined),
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
        const SizedBox(height: 8),
        // La ubicación se usa con la precisión que realmente hay y se puede
        // corregir con el GPS desde aquí.
        const BarraUbicacion(compacta: true),
        IndicadorPasos(numero: 3, titulo: 'Confirmar', tono: _tono),
        if (listo)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${info.emoji} ${info.corto} · «${_titulo.text.trim()}»',
              key: const Key('publicar-resumen'),
            ),
          ),
        FilledButton.icon(
          key: const Key('publicar-enviar'),
          style: FilledButton.styleFrom(
            backgroundColor: _tono == AyniPaleta.emergencia
                ? AyniColors.rojo
                : _tono.texto,
          ),
          onPressed: _enviando || !listo ? null : _enviar,
          icon: const Icon(Icons.send),
          label: Text(listo ? 'Publicar' : 'Elige de qué se trata'),
        ),
        const SizedBox(height: 8),
        Text(
          'Se guarda primero en este teléfono. Si no hay conexión, se '
          'enviará automáticamente al recuperarla.',
          style: suave,
        ),
      ],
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
    if (!ok) return;
    if (widget.asistente) {
      // Pestaña Publicar: se reinicia el asistente y se muestra Inicio,
      // donde está el estado de envío.
      setState(() {
        _accionElegida = false;
        _categoria = null;
        _usarPlantilla(null);
        _desc.clear();
        _precio.clear();
        _contacto.clear();
      });
      context.go('/');
    } else {
      context.pop();
    }
  }
}

/// Barra de progreso de 3 segmentos (paso actual resaltado), legible por
/// lector de pantalla.
class _Progreso extends StatelessWidget {
  const _Progreso({required this.paso});
  final int paso;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Paso $paso de 3',
    excludeSemantics: true,
    child: Row(
      children: [
        for (var i = 1; i <= 3; i++) ...[
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i <= paso
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          if (i < 3) const SizedBox(width: 6),
        ],
        const SizedBox(width: 10),
        Text(
          'Paso $paso de 3',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
