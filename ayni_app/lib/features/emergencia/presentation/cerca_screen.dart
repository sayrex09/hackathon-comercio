import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/nearby/almacen_nearby.dart';
import '../../../core/nearby/nearby_communication_service.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../core/nearby/permisos_nearby.dart';
import '../../../core/nearby/protocolo_nearby.dart';
import '../../community/domain/catalogo.dart';
import '../../community/presentation/widgets.dart';

/// PROTOTIPO: SOS directo entre teléfonos cercanos, sin internet.
///
/// Toda la pantalla dice solo lo comprobable: «confirmado» = la app Ayni de
/// ESE teléfono lo guardó. Nunca «llegó ayuda» ni «entregado».
class CercaScreen extends ConsumerWidget {
  const CercaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado =
        ref.watch(estadoNearbyProvider).value ?? const EstadoNearby();
    return Scaffold(
      appBar: AppBar(title: const Text('Teléfonos cercanos')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const Card(
            key: Key('aviso-prototipo'),
            color: Color(0xFFFFF7E0),
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text(
                'Prototipo. Conecta este teléfono DIRECTAMENTE con otro que '
                'tenga Ayni, sin internet. Los mensajes no se reenvían a '
                'terceros. Aún no se ha probado entre teléfonos reales.',
              ),
            ),
          ),
          const SizedBox(height: 8),
          _Interruptor(estado),
          if (estado.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                estado.error!,
                key: const Key('nearby-error'),
                style: const TextStyle(color: AyniColors.rojo),
              ),
            ),
          if (estado.activo) ...[
            const SizedBox(height: 8),
            for (final p in estado.pares.values) _TarjetaPar(p),
            if (estado.pares.isEmpty)
              const ListTile(
                key: Key('buscando'),
                leading: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                title: Text('Buscando teléfonos con Ayni…'),
              ),
          ],
          const Divider(height: 32),
          const _Salientes(),
          const Divider(height: 32),
          const _Entrantes(),
        ],
      ),
    );
  }
}

class _Interruptor extends ConsumerWidget {
  const _Interruptor(this.estado);
  final EstadoNearby estado;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (estado.activo) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Este teléfono aparece como «${estado.alias}»',
            key: const Key('mi-alias'),
          ),
          OutlinedButton.icon(
            key: const Key('nearby-detener'),
            onPressed: () => ref.read(nearbyServiceProvider).detener(),
            icon: const Icon(Icons.stop),
            label: const Text('Dejar de buscar'),
          ),
        ],
      );
    }
    return FilledButton.icon(
      key: const Key('nearby-iniciar'),
      onPressed: () async {
        final permisos = await ref.read(permisosNearbyProvider).solicitar();
        if (!context.mounted) return;
        if (!permisos.concedidos) {
          avisar(
            context,
            permisos.bloqueados
                ? 'Activa Bluetooth, Wi-Fi cercano y ubicación para Ayni en '
                      'Ajustes.'
                : 'Sin esos permisos no se pueden encontrar teléfonos cerca.',
          );
          if (permisos.bloqueados) await abrirAjustesApp();
          return;
        }
        try {
          await ref.read(nearbyServiceProvider).iniciar();
        } catch (_) {
          // El servicio deja el error en el estado; se muestra arriba.
        }
      },
      icon: const Icon(Icons.wifi_tethering),
      label: const Text('Buscar teléfonos cercanos'),
    );
  }
}

class _TarjetaPar extends ConsumerWidget {
  const _TarjetaPar(this.par);
  final ParNearby par;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(nearbyServiceProvider);
    final id = par.endpointId;
    return Card(
      key: Key('par-$id'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(par.alias, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            switch (par.fase) {
              FasePar.encontrado => Align(
                alignment: Alignment.centerLeft,
                child: FilledButton.tonal(
                  key: Key('conectar-$id'),
                  onPressed: () => s.conectar(id),
                  child: const Text('Conectar'),
                ),
              ),
              FasePar.solicitando => const Text('Pidiendo conexión…'),
              FasePar.porConfirmar => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Compara este código con el que muestra el otro '
                    'teléfono. Acepta solo si es IDÉNTICO.',
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      par.codigo ?? '',
                      key: Key('codigo-$id'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        letterSpacing: 6,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          key: Key('rechazar-$id'),
                          onPressed: () => s.rechazar(id),
                          child: const Text('No coincide'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FilledButton(
                          key: Key('aceptar-$id'),
                          onPressed: () => s.aceptar(id),
                          child: const Text('Coincide'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              FasePar.aceptado => const Text(
                'Esperando que el otro teléfono también acepte…',
              ),
              FasePar.conectado => const Text('Conectado, presentándose…'),
              FasePar.listo => Row(
                children: [
                  const Icon(Icons.link, color: AyniColors.verde),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Conectado directamente',
                      key: Key('listo-$id'),
                    ),
                  ),
                  TextButton(
                    key: Key('desconectar-$id'),
                    onPressed: () => s.desconectar(id),
                    child: const Text('Desconectar'),
                  ),
                ],
              ),
            },
          ],
        ),
      ),
    );
  }
}

/// Texto honesto del estado de entrega a UN teléfono.
String textoEntrega(String estado) => switch (estado) {
  EstadoEntrega.pendiente => 'pendiente',
  EstadoEntrega.enviado => 'enviado al dispositivo',
  EstadoEntrega.confirmado => 'confirmado por el receptor',
  EstadoEntrega.rechazado => 'rechazado por el receptor',
  _ => estado,
};

class _Salientes extends ConsumerWidget {
  const _Salientes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista =
        ref.watch(salientesNearbyProvider).value ??
        const <SalienteConEntregas>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Mis SOS compartidos con teléfonos cercanos',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const Text(
          '«Confirmado por el receptor» significa que la app Ayni de ese '
          'teléfono lo guardó. No significa que haya llegado ayuda.',
          style: TextStyle(fontSize: 12),
        ),
        if (lista.isEmpty)
          const ListTile(
            dense: true,
            title: Text(
              'Ninguno. Comparte un SOS desde «Mis SOS» en la pestaña SOS.',
            ),
          ),
        for (final s in lista)
          _TarjetaSaliente(s, key: Key('saliente-${s.mensaje.id}')),
      ],
    );
  }
}

class _TarjetaSaliente extends ConsumerWidget {
  const _TarjetaSaliente(this.s, {super.key});
  final SalienteConEntregas s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = DatosSos.deJson(
      (jsonDecode(s.mensaje.datos) as Map).cast<String, Object?>(),
    );
    final vigente = s.mensaje.expiraEn.isAfter(DateTime.now());
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            leading: Text(
              emojiCategoria(d?.categoria ?? 'otro'),
              style: const TextStyle(fontSize: 22),
            ),
            title: Text(etiquetaCategoria(d?.categoria ?? 'otro')),
            subtitle: Text(
              vigente
                  ? 'Se ofrece hasta las ${horaCorta(s.mensaje.expiraEn.toLocal())}'
                  : 'Caducado',
            ),
            trailing: TextButton(
              key: Key('retirar-${s.mensaje.id}'),
              onPressed: () => ref
                  .read(nearbyServiceProvider)
                  .dejarDeCompartir(s.mensaje.id),
              child: const Text('Dejar de compartir'),
            ),
          ),
          if (s.entregas.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Text(
                'Pendiente: aún no hay ningún teléfono conectado.',
                key: Key('sin-entregas'),
              ),
            ),
          for (final e in s.entregas)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Ayni-${e.dispositivo.substring(0, 4).toUpperCase()}: '
                '${textoEntrega(e.estado)}',
                key: Key('entrega-${e.dispositivo}'),
              ),
            ),
        ],
      ),
    );
  }
}

class _Entrantes extends ConsumerWidget {
  const _Entrantes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista =
        ref.watch(entrantesNearbyProvider).value ?? const <MensajeNearbyFila>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Alertas recibidas de teléfonos cercanos',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const Text(
          'Llegaron por conexión directa y no están verificadas por el '
          'servidor. La ubicación es solo la zona (~1 km).',
          style: TextStyle(fontSize: 12),
        ),
        if (lista.isEmpty)
          const ListTile(dense: true, title: Text('Ninguna por ahora.')),
        for (final m in lista) _TarjetaEntrante(m),
      ],
    );
  }
}

class _TarjetaEntrante extends StatelessWidget {
  const _TarjetaEntrante(this.m);
  final MensajeNearbyFila m;

  @override
  Widget build(BuildContext context) {
    final d = DatosSos.deJson(
      (jsonDecode(m.datos) as Map).cast<String, Object?>(),
    );
    if (d == null) return const SizedBox.shrink();
    return Card(
      key: Key('entrante-${m.id}'),
      child: ListTile(
        leading: Text(
          emojiCategoria(d.categoria),
          style: const TextStyle(fontSize: 22),
        ),
        title: Text(
          '${etiquetaCategoria(d.categoria)} · urgencia ${d.urgencia}',
        ),
        subtitle: Text(
          [
            if (d.descripcion != null) d.descripcion!,
            'Zona ${d.lat.toStringAsFixed(2)}, ${d.lng.toStringAsFixed(2)}',
            'De Ayni-${m.dispositivoOrigen.substring(0, 4).toUpperCase()}'
                '${m.recibidoEn == null ? '' : ' · ${haceCuanto(m.recibidoEn!)}'}',
          ].join('\n'),
        ),
        isThreeLine: true,
      ),
    );
  }
}

/// Confirmación explícita antes de compartir un SOS por Nearby: muestra
/// exactamente qué viaja. Devuelve `true` si se autorizó.
Future<bool> confirmarCompartirSos(
  BuildContext context,
  WidgetRef ref,
  ReporteSosLocal sos,
) async {
  final nota = await showDialog<String>(
    context: context,
    builder: (_) => _DialogoCompartir(sos),
  );
  if (nota == null) return false;
  await ref.read(nearbyServiceProvider).compartirSos(sos, descripcion: nota);
  return true;
}

/// Devuelve la nota (posiblemente vacía) al compartir, o `null` al cancelar.
/// Es dueño de su controlador: se libera al desmontarse, no antes de que
/// termine la animación de cierre.
class _DialogoCompartir extends StatefulWidget {
  const _DialogoCompartir(this.sos);
  final ReporteSosLocal sos;

  @override
  State<_DialogoCompartir> createState() => _DialogoCompartirState();
}

class _DialogoCompartirState extends State<_DialogoCompartir> {
  final _nota = TextEditingController();

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sos = widget.sos;
    return AlertDialog(
      title: const Text('¿Compartir con teléfonos cercanos?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Se enviará SOLO esto a cada teléfono que conectes:'),
            const SizedBox(height: 8),
            Text(
              '• ${etiquetaCategoria(sos.categoria)}, urgencia ${sos.urgencia}\n'
              '• Zona aproximada (~1 km): '
              '${redondearZona(sos.lat).toStringAsFixed(2)}, '
              '${redondearZona(sos.lng).toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            const Text(
              'No se envían tu nombre, teléfono, fotos ni tu ubicación '
              'exacta. Caduca en 6 horas.',
              style: TextStyle(fontSize: 12),
            ),
            TextField(
              key: const Key('nearby-descripcion'),
              controller: _nota,
              maxLength: maxDescripcion,
              decoration: const InputDecoration(
                labelText: 'Nota corta (opcional, sin teléfonos)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('confirmar-compartir'),
          onPressed: () => Navigator.pop(context, _nota.text),
          child: const Text('Compartir'),
        ),
      ],
    );
  }
}
