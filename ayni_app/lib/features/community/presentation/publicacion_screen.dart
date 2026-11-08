import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import '../domain/catalogo.dart';
import 'widgets.dart';

/// Detalle de una publicación (port de `p/[id]`). Lo que se ve es la copia
/// local; al abrirla, si hay conexión, se pide al servidor la versión que
/// nos corresponde ver (ubicación exacta y contacto SOLO si las políticas
/// del servidor lo autorizan) y se guarda para consultarla sin red.
class PublicacionScreen extends ConsumerStatefulWidget {
  const PublicacionScreen({required this.id, super.key});
  final String id;

  @override
  ConsumerState<PublicacionScreen> createState() => _PublicacionState();
}

class _PublicacionState extends ConsumerState<PublicacionScreen> {
  String? _aviso;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refrescar);
  }

  Future<void> _refrescar() async {
    // El detalle local debe seguir siendo navegable sin red. No iniciamos una
    // lectura remota cuando el motor ya sabe que Supabase no es alcanzable:
    // evitamos dejar una petición pendiente y dejamos claro que mostramos la
    // última copia disponible.
    if (ref.read(syncEngineProvider).modo.offline) {
      if (mounted) {
        setState(
          () => _aviso = 'Sin conexión: se muestra la última copia guardada.',
        );
      }
      return;
    }
    final p = await ref.read(publicacionProvider(widget.id).future);
    if (!mounted) return;
    if (p != null && p.pendiente) return; // aún no existe en el servidor
    // La ruta puede traer el id local (client_id); al servidor va su id.
    final id = p?.id ?? widget.id;
    try {
      final existe = await ref.read(accionesProvider).refrescar(id);
      if (!mounted) return;
      setState(() => _aviso = existe ? null : 'Ya no está disponible.');
    } on AccionError catch (e) {
      if (mounted) setState(() => _aviso = e.mensaje);
    }
    if (!mounted) return;
    ref.invalidate(respuestasProvider(id));
  }

  Future<void> _accion(Future<void> Function() f, String ok) async {
    setState(() => _ocupado = true);
    final hecho = await ejecutar(context, f, ok: ok);
    if (!mounted) return;
    if (hecho) {
      // Si hay red se envía ya y se vuelve a pedir el detalle (p. ej. tras
      // ofrecer ayuda el servidor nos autoriza el contacto).
      await ref.read(syncEngineProvider).sincronizar();
      if (!mounted) return;
      await _refrescar();
    }
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    final asincrono = ref.watch(publicacionProvider(widget.id));
    final centro = ref.watch(ubicacionProvider.select((u) => u.ubicacion));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publicación'),
        actions: [
          IconButton(
            key: const Key('refrescar-detalle'),
            tooltip: 'Actualizar',
            onPressed: _refrescar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (asincrono) {
        AsyncData(value: null) => Vacio(
          _aviso ?? 'Esta publicación no está guardada en el teléfono.',
          icono: Icons.search_off,
        ),
        AsyncData(value: final p?) => _cuerpo(
          context,
          PublicacionVista(p, distanciaM(centro.lat, centro.lng, p.lat, p.lng)),
        ),
        AsyncError(:final error) => Vacio('Error: $error'),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _cuerpo(BuildContext context, PublicacionVista v) {
    final p = v.p;
    final tema = Theme.of(context).textTheme;
    final abierta = p.estado != 'resuelta' && p.estado != 'cerrada';
    final esPedido = p.tipo == 'favor_pide' || p.tipo == 'emergencia_reporte';
    final publico = tiposPublicos.contains(p.tipo);
    final acciones = ref.read(accionesProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_aviso != null)
          Card(
            color: Colors.grey.shade200,
            child: ListTile(
              key: const Key('aviso-detalle'),
              leading: const Icon(Icons.cloud_off_outlined),
              title: Text(_aviso!),
              subtitle: p.sincronizadoEn == null
                  ? null
                  : Text('Copia guardada ${haceCuanto(p.sincronizadoEn!)}'),
            ),
          ),
        Row(
          children: [
            EtiquetaTipo(p.tipo),
            const SizedBox(width: 8),
            Text(
              '${emojiCategoria(p.categoria)} ${etiquetaCategoria(p.categoria)}',
            ),
            const Spacer(),
            Chip(
              key: const Key('estado-publicacion'),
              label: Text(
                p.pendiente
                    ? 'Guardada en el teléfono'
                    : estados[p.estado] ?? p.estado,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(p.titulo, style: tema.headlineSmall),
        if (p.tipo == 'emergencia_reporte' && p.urgencia != null)
          Text(
            urgencias[p.urgencia] ?? '',
            style: const TextStyle(color: AyniColors.rojo),
          ),
        if (p.descripcion != null) ...[
          const SizedBox(height: 8),
          Text(p.descripcion!),
        ],
        if (p.precioRef != null) Text('Precio ref.: ${p.precioRef}'),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.person_outline),
          title: Text(p.esMia ? 'Tú' : p.autorNombre),
          subtitle: Text(
            [
              if (p.autorVerificado) 'verificado',
              haceCuanto(p.creadoEn),
              if (p.avales > 0) '${p.avales} avales',
            ].join(' · '),
          ),
        ),
        ListTile(
          key: const Key('ubicacion-publicacion'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            v.ubicacionAproximada ? Icons.blur_circular : Icons.place_outlined,
          ),
          title: Text(
            v.ubicacionAproximada
                ? 'Ubicación aproximada · ${formatoDistancia(v.distanciaM)}'
                : 'A ${formatoDistancia(v.distanciaM).replaceFirst('a ', '')}',
          ),
          subtitle: v.ubicacionAproximada
              ? const Text(
                  'Por privacidad se muestra un punto desplazado 50–150 m '
                  'hasta que el servidor te autorice (al ofrecer ayuda).',
                )
              : null,
        ),
        _Contacto(p: p, publico: publico),
        const Divider(),
        if (!p.esMia && !p.pendiente && esPedido && abierta) ...[
          if (p.tipo == 'emergencia_reporte')
            FilledButton.icon(
              key: const Key('voy-en-camino'),
              style: FilledButton.styleFrom(
                backgroundColor: AyniColors.rojo,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _ocupado
                  ? null
                  : () => _accion(
                      () => acciones.responder(p, 'voy_en_camino'),
                      'Avisaremos que vas en camino.',
                    ),
              icon: const Icon(Icons.directions_walk),
              label: const Text('Voy en camino'),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('ofrezco-ayuda'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _ocupado
                ? null
                : () => _accion(
                    () => acciones.responder(p, 'ofrezco_ayuda'),
                    'Ofrecimiento guardado.',
                  ),
            icon: const Text('🤝'),
            label: const Text('Puedo ayudar'),
          ),
        ],
        if (!p.esMia &&
            !p.pendiente &&
            !p.avaladoPorMi &&
            (p.tipo == 'servicio' || p.tipo == 'recomendacion'))
          FilledButton.tonalIcon(
            key: const Key('avalar'),
            onPressed: _ocupado
                ? null
                : () => _accion(() => acciones.avalar(p), 'Aval guardado.'),
            icon: const Icon(Icons.thumb_up_alt_outlined),
            label: const Text('Avalar (Visto Bueno Vecinal)'),
          ),
        if (p.avaladoPorMi) const Text('Ya lo avalaste.'),
        if (p.esMia && !p.pendiente && abierta)
          Wrap(
            spacing: 8,
            children: [
              for (final e in const ['en_atencion', 'resuelta', 'cerrada'])
                if (e != p.estado)
                  OutlinedButton(
                    key: Key('estado-$e'),
                    onPressed: _ocupado
                        ? null
                        : () => _accion(
                            () => acciones.cambiarEstado(p, e),
                            'Cambio guardado.',
                          ),
                    child: Text('Marcar: ${estados[e]}'),
                  ),
            ],
          ),
        if (p.pendiente)
          const Text(
            'Aún no se ha enviado al servidor: nadie más la ve todavía.',
            key: Key('aviso-pendiente'),
          ),
        const SizedBox(height: 16),
        if (!p.pendiente) _Respuestas(publicacion: p, alComentar: _accion),
      ],
    );
  }
}

class _Contacto extends StatelessWidget {
  const _Contacto({required this.p, required this.publico});
  final PublicacionLocal p;
  final bool publico;

  @override
  Widget build(BuildContext context) {
    final c = p.contacto;
    if (c == null) {
      if (p.esMia || publico) return const SizedBox.shrink();
      return const ListTile(
        key: Key('contacto-oculto'),
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.lock_outline),
        title: Text('Contacto protegido'),
        subtitle: Text(
          'Se mostrará cuando ofrezcas ayuda y el servidor lo autorice.',
        ),
      );
    }
    final tel = c.replaceAll(RegExp(r'[^\d+]'), '');
    final wa = tel.startsWith('+')
        ? tel.substring(1)
        : (tel.length == 9 ? '51$tel' : tel);
    return Wrap(
      key: const Key('contacto-visible'),
      spacing: 8,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => launchUrl(Uri(scheme: 'tel', path: tel)),
          icon: const Icon(Icons.call),
          label: Text('Llamar $c'),
        ),
        FilledButton.tonalIcon(
          onPressed: () => launchUrl(
            Uri.https('wa.me', '/$wa'),
            mode: LaunchMode.externalApplication,
          ),
          icon: const Icon(Icons.chat),
          label: const Text('WhatsApp'),
        ),
      ],
    );
  }
}

class _Respuestas extends ConsumerStatefulWidget {
  const _Respuestas({required this.publicacion, required this.alComentar});
  final PublicacionLocal publicacion;
  final Future<void> Function(Future<void> Function(), String) alComentar;

  @override
  ConsumerState<_Respuestas> createState() => _RespuestasState();
}

class _RespuestasState extends ConsumerState<_Respuestas> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.publicacion;
    final r = ref.watch(respuestasProvider(p.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Respuestas', style: Theme.of(context).textTheme.titleMedium),
        switch (r) {
          AsyncData(:final value) when value.isEmpty => const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text('Aún no hay respuestas.'),
          ),
          AsyncData(:final value) => Column(
            children: [
              for (final x in value)
                ListTile(
                  leading: Text(switch (x.tipo) {
                    'voy_en_camino' => '🚶',
                    'ofrezco_ayuda' => '🤝',
                    _ => '💬',
                  }),
                  title: Text(x.nombre),
                  subtitle: Text(
                    x.texto ??
                        (x.tipo == 'voy_en_camino'
                            ? 'va en camino'
                            : 'puede ayudar'),
                  ),
                  trailing: Text(haceCuanto(x.creadoEn)),
                ),
            ],
          ),
          AsyncError() => const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Las respuestas se consultan con conexión.',
              key: Key('respuestas-sin-red'),
            ),
          ),
          _ => const LinearProgressIndicator(),
        },
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('comentario'),
                controller: _c,
                maxLength: 500,
                decoration: const InputDecoration(hintText: 'Comentar…'),
              ),
            ),
            IconButton(
              key: const Key('comentar'),
              icon: const Icon(Icons.send),
              onPressed: () {
                final t = _c.text;
                _c.clear();
                widget.alComentar(
                  () => ref
                      .read(accionesProvider)
                      .responder(p, 'comentario', texto: t),
                  'Comentario guardado.',
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
