import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/api_comunidad.dart';
import '../../community/presentation/widgets.dart';
import '../../emergencia/presentation/cerca_screen.dart';
import '../../familia/application/familia_providers.dart';
import '../../familia/data/familia_database.dart';
import '../application/busqueda_providers.dart';
import 'confirmar_perdido.dart';

/// Aviso de búsqueda abierto de un familiar.
class FamiliarSosScreen extends ConsumerWidget {
  const FamiliarSosScreen({required this.miembroId, super.key});

  final String miembroId;

  Future<void> _cerrar(
    BuildContext context,
    WidgetRef ref,
    SolicitudBusqueda s, {
    required bool encontrada,
  }) async {
    var retirado = false;
    final ok = await ejecutar(context, () async {
      retirado = await ref
          .read(accionesBusquedaProvider)
          .cerrar(s, encontrada: encontrada);
    });
    if (!ok || !context.mounted) return;
    avisar(
      context,
      retirado
          ? 'El aviso se retiró antes de salir de tu celular.'
          : 'Avisaremos a tus vecinos en cuanto haya conexión.',
    );
    context.go('/familia/$miembroId');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(miembroProvider(miembroId)).value;
    final aviso = ref.watch(avisoAbiertoProvider(miembroId));
    final s = aviso.value;
    if (m == null || s == null) {
      return AyniPantalla(
        alVolver: () => context.go('/familia/$miembroId'),
        lectura: 'Este aviso ya está cerrado.',
        centrado: true,
        hijos: [
          if (aviso.isLoading)
            const AyniCargando()
          else
            const AyniVacio('Este aviso ya está cerrado.'),
        ],
      );
    }
    final id = s.publicacionId;
    final publicacion = id == null
        ? null
        : ref.watch(publicacionProvider(id)).value;
    final confirmado = publicacion != null && !publicacion.pendiente;
    final respuestas = confirmado
        ? ref.watch(respuestasProvider(publicacion.id))
        : null;
    final ayudan = [
      for (final r in respuestas?.value ?? const <Respuesta>[])
        if (r.esAyuda) r,
    ];
    ReporteSosLocal? reporte;
    for (final x
        in ref.watch(misSosProvider).value ?? const <ReporteSosLocal>[]) {
      if (x.id == id) reporte = x;
    }
    final nombre = m.nombre.split(' ').first;
    return AyniPantalla(
      alVolver: () => context.go('/familia/$miembroId'),
      lectura:
          '$nombre se perdió. SOS publicado a las ${horaCorta(s.creadaEn)}.',
      hijos: [
        AyniTitular(titulo: '$nombre se perdió'),
        AyniEstadoEmergencia(
          'SOS · Persona desaparecida · ${horaCorta(s.creadaEn)}',
          // Rojo solo si el servidor ya lo confirmó.
          color: confirmado ? AyniColor.emergencia : AyniColor.textoSec,
        ),
        if (confirmado)
          const AyniAviso(
            'Tus vecinos ya pueden verlo en el tablero de ayuda.',
            tono: TonoAviso.exito,
          )
        else
          const AyniAviso(
            'Guardado en tu celular. Se publicará cuando haya conexión.',
            key: Key('familiar-sos-pendiente'),
          ),
        if (confirmado) ...[
          Text(
            'Quién ayuda a buscar',
            style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
          ),
          if (ayudan.isNotEmpty)
            AyniLista(
              hijos: [
                for (final r in ayudan)
                  AyniPersona(
                    nombre: r.nombre,
                    detalle: '${detalleAyuda(r)} · ${haceCuanto(r.creadoEn)}',
                  ),
              ],
            )
          else
            const AyniVacio(
              'Aún nadie ha avisado que ayuda a buscar.',
              icono: Icono.users,
            ),
        ],
        AyniEnlace(
          'Cancelar aviso',
          key: const Key('familiar-cancelar-aviso'),
          alTocar: () => _cerrar(context, ref, s, encontrada: false),
        ),
      ],
      pie: [
        AyniBoton(
          'Ya apareció',
          key: const Key('familiar-aparecio'),
          alPresionar: () => _cerrar(context, ref, s, encontrada: true),
        ),
        if (reporte case final r?)
          AyniBoton(
            'Compartir sin internet',
            key: const Key('familiar-compartir'),
            estilo: EstiloBoton.secundario,
            alPresionar: () async {
              if (await confirmarCompartirSos(context, ref, r) &&
                  context.mounted) {
                await context.push('/cerca');
              }
            },
          ),
        Text(
          'Sin internet, «Ya apareció» queda en cola y se envía solo.',
          textAlign: TextAlign.center,
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
      ],
    );
  }
}
