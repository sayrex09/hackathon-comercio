import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/db/db_providers.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../auth/application/auth_providers.dart';

String _hora(DateTime d) {
  final l = d.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}:'
      '${l.minute.toString().padLeft(2, '0')}';
}

/// Estado de conexión y de la cola. Offline y emergencia son cosas
/// distintas: perder la red se muestra en gris, sin alarma; la emergencia
/// solo aparece si el servidor la declaró.
class EstadoSyncCard extends ConsumerWidget {
  const EstadoSyncCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final pendientes = ref.watch(pendientesProvider).value ?? 0;
    final fallidas = ref.watch(fallidasProvider).value ?? 0;
    final reiniciada = ref.watch(baseReiniciadaProvider);

    final (icono, color, texto) = switch (modo.conectividad) {
      Conectividad.enLinea => (
        Icons.cloud_done_outlined,
        AyniColors.verde,
        'En línea',
      ),
      Conectividad.sinRed => (
        Icons.cloud_off_outlined,
        Colors.grey,
        'Sin conexión · modo local',
      ),
      Conectividad.servidorInalcanzable => (
        Icons.cloud_off_outlined,
        Colors.grey,
        'Servidor no disponible · modo local',
      ),
      Conectividad.desconocida => (
        Icons.cloud_queue_outlined,
        Colors.grey,
        'Comprobando conexión…',
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (modo.emergencia case final e?)
          Card(
            key: const Key('banner-emergencia'),
            color: AyniColors.rojo,
            child: ListTile(
              leading: const Icon(Icons.warning_amber, color: Colors.white),
              title: Text(
                'Emergencia declarada: ${e.titulo}',
                style: const TextStyle(color: Colors.white),
              ),
              subtitle: Text(
                modo.emergenciaSinConfirmar
                    ? 'Sin conexión: última confirmación '
                          '${modo.emergenciaConfirmadaEn == null ? '—' : _hora(modo.emergenciaConfirmadaEn!)}'
                    : 'Confirmada por la red Ayni',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
          ),
        if (reiniciada)
          const Card(
            child: ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Se reinició el almacenamiento local'),
              subtitle: Text(
                'La clave de cifrado anterior no estaba disponible; '
                'los datos locales previos no se podían leer.',
              ),
            ),
          ),
        Card(
          child: ListTile(
            key: const Key('estado-conexion'),
            leading: Icon(icono, color: color),
            title: Text(texto),
            subtitle: Text(
              [
                '$pendientes pendientes de enviar',
                if (fallidas > 0) '$fallidas con error',
                if (modo.ultimoContacto != null)
                  'último contacto ${_hora(modo.ultimoContacto!)}',
              ].join(' · '),
              key: const Key('pendientes'),
            ),
            trailing: modo.sincronizando
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : IconButton(
                    key: const Key('sincronizar-ahora'),
                    tooltip: 'Sincronizar ahora',
                    icon: const Icon(Icons.sync),
                    onPressed: () async {
                      if (fallidas > 0) {
                        await ref
                            .read(colaOfflineProvider)
                            .reintentarFallidas();
                      }
                      await ref
                          .read(syncEngineProvider)
                          .sincronizar(forzar: true);
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

/// Publicaciones propias guardadas en el teléfono, con su estado de envío.
class MisPublicacionesLocales extends ConsumerWidget {
  const MisPublicacionesLocales({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(misPublicacionesProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Mis publicaciones en este teléfono (${lista.length})',
                key: const Key('mis-publicaciones-titulo'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            FilledButton.tonalIcon(
              key: const Key('nueva-publicacion'),
              onPressed: () => _nueva(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Nueva'),
            ),
          ],
        ),
        for (final p in lista)
          ListTile(
            key: Key('pub-${p.clientId}'),
            dense: true,
            leading: Icon(
              p.pendiente ? Icons.schedule : Icons.cloud_done_outlined,
              color: p.pendiente ? Colors.orange : AyniColors.verde,
            ),
            title: Text(p.titulo),
            subtitle: Text(
              '${p.tipo} · ${p.pendiente ? 'pendiente' : 'enviada'}',
            ),
          ),
      ],
    );
  }

  Future<void> _nueva(BuildContext context, WidgetRef ref) async {
    final autor = ref.read(sesionProvider).value?.usuarioId;
    final messenger = ScaffoldMessenger.of(context);
    if (autor == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Abre la app una vez con conexión para crear tu sesión; '
            'después podrás publicar sin red.',
          ),
        ),
      );
      return;
    }
    final titulo = await showDialog<String>(
      context: context,
      builder: (_) => const _DialogoTitulo(),
    );
    if (titulo == null) return;
    try {
      await ref
          .read(colaOfflineProvider)
          .crearPublicacion(
            autorId: autor,
            tipo: 'servicio',
            titulo: titulo,
            lat: ubicacionDemo.lat,
            lng: ubicacionDemo.lng,
          );
      // Intento inmediato; si no hay red queda en la cola.
      await ref.read(syncEngineProvider).sincronizar();
    } on ArgumentError catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('${e.message}')));
    }
  }
}

class _DialogoTitulo extends StatefulWidget {
  const _DialogoTitulo();
  @override
  State<_DialogoTitulo> createState() => _DialogoTituloState();
}

class _DialogoTituloState extends State<_DialogoTitulo> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nueva publicación (servicio)'),
    content: TextField(
      key: const Key('campo-titulo'),
      controller: _c,
      autofocus: true,
      maxLength: 80,
      decoration: const InputDecoration(labelText: 'Título'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        key: const Key('publicar-guardar'),
        onPressed: () => Navigator.pop(context, _c.text),
        child: const Text('Guardar'),
      ),
    ],
  );
}
