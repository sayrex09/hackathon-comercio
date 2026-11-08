import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/ui/componentes.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/domain/catalogo.dart';
import '../../community/presentation/widgets.dart';
import 'cerca_screen.dart';

/// Tablero provisional: estado de la emergencia, mis SOS, recursos y
/// directorio. Pedir SOS está en `presentation/sos/`. Se retira en la Etapa 9.
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  @override
  ConsumerState<SosScreen> createState() => _SosState();
}

class _SosState extends ConsumerState<SosScreen> {
  String _seccion = 'reportes';

  @override
  Widget build(BuildContext context) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              _EstadoEmergencia(modo),
              const SizedBox(height: 8),
              const BarraUbicacion(compacta: true),
              const _MisSos(),
              OutlinedButton.icon(
                key: const Key('ir-cerca'),
                onPressed: () => context.push('/cerca'),
                icon: const Icon(Icons.wifi_tethering),
                label: const Text(
                  'Sin internet: teléfonos cercanos (prototipo)',
                ),
              ),
              const TituloSeccion('Recursos comunitarios'),
              _secciones(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _secciones() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SegmentedButton<String>(
        key: const Key('secciones-sos'),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: 'reportes', label: Text('Piden ayuda')),
          ButtonSegment(value: 'recursos', label: Text('Recursos')),
          ButtonSegment(value: 'directorio', label: Text('Directorio')),
        ],
        selected: {_seccion},
        onSelectionChanged: (s) => setState(() => _seccion = s.first),
      ),
      const SizedBox(height: 8),
      switch (_seccion) {
        'recursos' => const _RecursosVecinos(),
        'directorio' => const _Directorio(),
        _ => const SeccionPublicaciones(
          titulo: 'Vecinos que piden ayuda',
          grupo: 'reportes',
          maximo: 50,
          vacio: 'Nadie ha pedido ayuda en tu radio (según lo descargado).',
        ),
      },
    ],
  );
}

class _EstadoEmergencia extends StatelessWidget {
  const _EstadoEmergencia(this.modo);
  final ModoOperacion modo;

  @override
  Widget build(BuildContext context) {
    final e = modo.emergencia;
    if (e == null) {
      return Card(
        key: const Key('sin-emergencia'),
        child: ListTile(
          leading: const Icon(Icons.shield_outlined),
          title: const Text('No hay emergencia declarada'),
          subtitle: Text(
            modo.enLinea
                ? 'Confirmado por el servidor. Puedes pedir ayuda igual.'
                : 'Sin conexión: no se puede confirmar. Puedes pedir ayuda '
                      'igual; se enviará al reconectar.',
          ),
        ),
      );
    }
    final (nombre, emoji) = emergenciaTipos[e.tipo] ?? ('Emergencia', '⚠️');
    final confirmada = modo.emergenciaConfirmadaEn;
    return Card(
      key: const Key('emergencia-activa'),
      color: AyniColor.emergencia,
      child: ListTile(
        leading: Text(emoji, style: const TextStyle(fontSize: 28)),
        title: Text(
          '$nombre: ${e.titulo}',
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          modo.emergenciaSinConfirmar
              ? 'Sin conexión · última confirmación '
                    '${confirmada == null ? '—' : '${horaCorta(confirmada)} (${haceCuanto(confirmada)})'}'
              : 'Confirmada ahora por el servidor · radio '
                    '${formatoRadio(e.radioM)}',
          key: const Key('emergencia-confirmacion'),
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}

/// Estado de mis SOS: solo lo comprobable.
class _MisSos extends ConsumerWidget {
  const _MisSos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(misSosProvider).value ?? const <ReporteSosLocal>[];
    if (lista.isEmpty) return const SizedBox.shrink();
    final servidor = ref.watch(estadosPropiosProvider).value ?? const {};
    return Card(
      key: const Key('mis-sos'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: const Text('Mis SOS'),
            trailing: IconButton(
              key: const Key('actualizar-mis-sos'),
              tooltip: 'Consultar estado en el servidor',
              icon: const Icon(Icons.refresh),
              onPressed: () => ejecutar(context, () async {
                await ref.read(syncEngineProvider).sincronizar(forzar: true);
                await ref.read(accionesProvider).refrescarPropias();
              }, ok: 'Estados actualizados.'),
            ),
          ),
          for (final s in lista.take(5))
            ListTile(
              key: Key('sos-item-${s.id}'),
              leading: Text(
                emojiCategoria(s.categoria),
                style: const TextStyle(fontSize: 20),
              ),
              title: Text(
                '${etiquetaCategoria(s.categoria)} · ${haceCuanto(s.creadoEn)}',
              ),
              subtitle: Text(
                textoEstadoSos(s, servidor[s.id]),
                key: Key('sos-estado-${s.id}'),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  switch (s.estado) {
                    'fallido' => TextButton(
                      onPressed: () => context.push('/cola'),
                      child: const Text('Ver error'),
                    ),
                    'pendiente' => const Icon(
                      Icons.schedule,
                      color: Colors.orange,
                    ),
                    _ => const Icon(
                      Icons.cloud_done,
                      color: AyniColor.primario,
                    ),
                  },
                  IconButton(
                    key: Key('compartir-cerca-${s.id}'),
                    tooltip: 'Compartir con teléfonos cercanos',
                    icon: const Icon(Icons.share_location),
                    onPressed: () async {
                      if (await confirmarCompartirSos(context, ref, s) &&
                          context.mounted) {
                        await context.push('/cerca');
                      }
                    },
                  ),
                ],
              ),
              onTap: s.publicacionId == null
                  ? null
                  : () => context.push('/p/${s.publicacionId}'),
            ),
        ],
      ),
    );
  }
}

/// Texto del estado de un SOS propio. Nunca afirma entrega a una persona.
String textoEstadoSos(ReporteSosLocal s, String? estadoServidor) =>
    switch (s.estado) {
      'pendiente' =>
        'Guardado solo en este teléfono · aún NO enviado. Se enviará al '
            'recuperar la conexión.',
      'fallido' => 'No se pudo enviar · revisa el error y reintenta.',
      _ => [
        'Recibido por el servidor'
            '${s.enviadoEn == null ? '' : ' a las ${horaCorta(s.enviadoEn!)}'}',
        if (estadoServidor != null) estados[estadoServidor] ?? estadoServidor,
      ].join(' · '),
    };

class _RecursosVecinos extends StatelessWidget {
  const _RecursosVecinos();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton.icon(
        key: const Key('ofrecer-recurso'),
        onPressed: () =>
            context.push('/publicar/nuevo?tipo=emergencia_recurso'),
        icon: const Icon(Icons.volunteer_activism),
        label: const Text('Ofrecer agua, albergue, movilidad…'),
      ),
      const SeccionPublicaciones(
        titulo: 'Recursos de vecinos',
        grupo: 'recursos',
        maximo: 50,
        vacio: 'Aún nadie ofrece recursos.',
      ),
    ],
  );
}

/// Directorio descargado (bomberos, SAMU, albergues…): disponible sin red.
class _Directorio extends ConsumerWidget {
  const _Directorio();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(recursosProvider).value ?? const <RecursoLocal>[];
    if (r.isEmpty) {
      return const Vacio(
        'El directorio se descarga la primera vez que hay conexión.',
      );
    }
    return Column(
      key: const Key('directorio'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Guardado en el teléfono · actualizado '
          '${haceCuanto(r.map((x) => x.actualizadoEn).reduce((a, b) => a.isAfter(b) ? a : b))}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        for (final x in r)
          ListTile(
            leading: Text(
              recursosTipo[x.tipo]?.$2 ?? '📍',
              style: const TextStyle(fontSize: 22),
            ),
            title: Text(x.nombre),
            subtitle: Text(
              [
                recursosTipo[x.tipo]?.$1 ?? x.tipo,
                if (x.direccion != null) x.direccion!,
                if (x.zona != null) x.zona!,
              ].join(' · '),
            ),
            trailing: x.telefono == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.call),
                    tooltip: 'Llamar ${x.telefono}',
                    onPressed: () => ref.read(abrirEnlaceProvider)(
                      Uri(scheme: 'tel', path: x.telefono),
                    ),
                  ),
          ),
      ],
    );
  }
}
