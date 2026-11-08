import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import 'widgets.dart';

String _ultimaSincronizacion(DateTime? d) {
  if (d == null) return 'Aún no se ha sincronizado.';
  final l = d.toLocal();
  final h = DateTime.now();
  final hoy = l.year == h.year && l.month == h.month && l.day == h.day;
  final dia = hoy ? 'hoy' : '${l.day}/${l.month}';
  return 'Última sincronización: $dia ${horaCorta(d)}.';
}

String _detalle(OperacionCola o) {
  if (o.fallida) return 'No se pudo enviar';
  if (o.estado == 'enviando') return 'Enviando…';
  return [
    if (o.tipo == 'sos') 'Va primero',
    if (o.intentos > 0 && o.proximoIntentoEn != null)
      'próximo intento ${horaCorta(o.proximoIntentoEn!)}'
    else
      'Se enviará al haber conexión',
  ].join(' · ');
}

Widget _fila(OperacionCola o) => AyniFila(
  key: Key('op-${o.origen}-${o.seq}'),
  icono: switch (o.tipo) {
    'sos' => Icono.siren,
    'aval' => Icono.thumbsUp,
    'respuesta' => Icono.message,
    'estado' => Icono.checkCircle,
    _ => Icono.file,
  },
  tono: o.tipo == 'sos' ? TonoFila.emergencia : TonoFila.marca,
  titulo: o.descripcion,
  detalle: _detalle(o),
  flecha: false,
);

/// Lo guardado en el teléfono que el servidor aún no confirmó: estado, último
/// error, reintento y descarte (solo de lo que falló y no es un SOS).
class ColaScreen extends ConsumerWidget {
  const ColaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ops = ref.watch(colaProvider).value ?? const <OperacionCola>[];
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final enEspera = ops.where((o) => !o.fallida).toList();
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: 'Pendientes de envío. ${ops.length} en cola.',
      hijos: [
        AyniTitular(
          titulo: 'Pendientes de envío',
          texto: ops.isEmpty
              ? null
              : 'Se envían solos cuando hay internet y la app está abierta.',
        ),
        if (ops.isEmpty)
          const AyniVacio(
            'Todo lo que creaste ya fue confirmado por el servidor.',
            icono: Icono.checkCircle,
          ),
        for (final o in ops.where((o) => o.fallida)) _Fallida(o),
        if (enEspera.isNotEmpty)
          AyniLista(hijos: [for (final o in enEspera) _fila(o)]),
        Text(
          _ultimaSincronizacion(modo.ultimoContacto),
          key: const Key('resumen-cola'),
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
      ],
      pie: [
        if (ops.isNotEmpty)
          AyniBoton(
            'Reintentar ahora',
            key: const Key('reintentar-todas'),
            alPresionar: () => ejecutar(
              context,
              () => ref.read(accionesProvider).reintentarTodas(),
            ),
          ),
      ],
    );
  }
}

class _Fallida extends ConsumerWidget {
  const _Fallida(this.o);

  final OperacionCola o;

  Future<void> _descartar(BuildContext context, WidgetRef ref) async {
    final si = await mostrarAyniHoja<bool>(
      context,
      titulo: '¿Descartar?',
      hijos: (hoja) => [
        Text(
          'Se borrará del celular y no se enviará.',
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
        ),
        AyniBoton(
          'Descartar',
          key: const Key('confirmar-descartar'),
          alPresionar: () => Navigator.of(hoja).pop(true),
        ),
        AyniBoton(
          'Cancelar',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(hoja).pop(false),
        ),
      ],
    );
    if (si ?? false) await ref.read(accionesProvider).descartar(o);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AyniEspacio.e8,
    children: [
      AyniLista(hijos: [_fila(o)]),
      if (o.ultimoError != null)
        AyniAviso(
          'Último error: ${o.ultimoError}',
          key: Key('error-${o.seq}'),
          tono: TonoAviso.aviso,
        ),
      AyniBoton(
        'Reintentar',
        key: Key('reintentar-${o.seq}'),
        estilo: EstiloBoton.secundario,
        alPresionar: () =>
            ejecutar(context, () => ref.read(accionesProvider).reintentar(o)),
      ),
      if (o.tipo != 'sos')
        AyniEnlace(
          'Descartar',
          key: Key('descartar-${o.seq}'),
          alTocar: () => _descartar(context, ref),
        ),
    ],
  );
}
