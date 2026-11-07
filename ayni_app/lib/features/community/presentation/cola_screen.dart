import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import 'widgets.dart';

/// Operaciones guardadas en el teléfono que aún no confirmó el servidor:
/// estado, último error, reintento individual o de todas, y descarte (solo
/// fallidas que no sean SOS).
class ColaScreen extends ConsumerWidget {
  const ColaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cola = ref.watch(colaProvider);
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final ops = cola.value ?? const <OperacionCola>[];
    final fallidas = ops.where((o) => o.fallida).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Envíos pendientes')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: ListTile(
              leading: Icon(
                modo.enLinea ? Icons.cloud_done_outlined : Icons.cloud_off,
              ),
              title: Text(
                modo.enLinea ? 'En línea' : 'Sin conexión con el servidor',
              ),
              subtitle: Text(
                '${ops.length} en cola · $fallidas con error'
                '${modo.ultimoContacto == null ? '' : ' · último contacto ${horaCorta(modo.ultimoContacto!)}'}',
                key: const Key('resumen-cola'),
              ),
              trailing: FilledButton.tonal(
                key: const Key('reintentar-todas'),
                onPressed: ops.isEmpty
                    ? null
                    : () => ejecutar(
                        context,
                        () => ref.read(accionesProvider).reintentarTodas(),
                      ),
                child: const Text('Reintentar'),
              ),
            ),
          ),
          if (ops.isEmpty)
            const Vacio(
              'Todo lo que creaste ya fue confirmado por el servidor.',
              icono: Icons.done_all,
            ),
          for (final o in ops) _Operacion(o),
        ],
      ),
    );
  }
}

class _Operacion extends ConsumerWidget {
  const _Operacion(this.o);
  final OperacionCola o;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icono, color, estado) = switch (o.estado) {
      'fallida' => (Icons.error_outline, Colors.red, 'Error'),
      'enviando' => (Icons.upload, Colors.blue, 'Enviando…'),
      _ => (Icons.schedule, Colors.orange, 'Pendiente'),
    };
    return Card(
      key: Key('op-${o.origen}-${o.seq}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    o.descripcion,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(estado, style: TextStyle(color: color)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              [
                'creada ${haceCuanto(o.creadoEn)}',
                if (o.intentos > 0) '${o.intentos} intentos',
                if (o.proximoIntentoEn != null && !o.fallida)
                  'próximo intento ${horaCorta(o.proximoIntentoEn!)}',
              ].join(' · '),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (o.ultimoError != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Último error: ${o.ultimoError}',
                  key: Key('error-${o.seq}'),
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (o.fallida)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (o.tipo != 'sos')
                    TextButton(
                      key: Key('descartar-${o.seq}'),
                      onPressed: () async {
                        final si = await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            title: const Text('¿Descartar?'),
                            content: const Text(
                              'Se borrará del teléfono y no se enviará.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(c, false),
                                child: const Text('No'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(c, true),
                                child: const Text('Descartar'),
                              ),
                            ],
                          ),
                        );
                        if (si == true) {
                          await ref.read(accionesProvider).descartar(o);
                        }
                      },
                      child: const Text('Descartar'),
                    ),
                  FilledButton.tonal(
                    key: Key('reintentar-${o.seq}'),
                    onPressed: () => ejecutar(
                      context,
                      () => ref.read(accionesProvider).reintentar(o),
                    ),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
