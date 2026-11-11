import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/location/geo.dart';
import '../../../core/nearby/nearby_communication_service.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/mensajes_providers.dart';
import '../application/motor_mensajes.dart';
import '../data/almacen_mensajes.dart';
import 'mensajes_widgets.dart';

/// Flujo 11 · Bandeja: canal del barrio y conversaciones con contactos de
/// confianza. Con internet de vuelta muestra antes «Todo al día».
class MensajesScreen extends ConsumerWidget {
  const MensajesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(
      modoProvider.select((m) => m.value?.offline ?? false),
    );
    final enLinea = ref.watch(
      modoProvider.select((m) => m.value?.enLinea ?? false),
    );
    final resumen = enLinea ? ref.watch(resumenVueltaProvider).value : null;
    final bandeja = ref.watch(bandejaProvider);
    final conversaciones = bandeja.value ?? const <ResumenConversacion>[];
    final nearby =
        ref.watch(estadoNearbyProvider).value ?? const EstadoNearby();
    final nuevosBarrio = ref.watch(noLeidosBarrioProvider).value ?? 0;
    final explicacion = offline
        ? 'Sin internet: tus mensajes van de celular en celular. Puede tardar.'
        : 'Con internet salen al instante. Sin internet, van de celular en '
              'celular.';
    return AyniPantalla(
      lectura: 'Mensajes. $explicacion',
      banda: resumen != null
          ? const AyniBanda(
              'Volvió el internet',
              key: Key('banda-volvio'),
              tono: TonoBanda.exito,
            )
          : const BandaNearby(),
      hijos: [
        if (resumen != null) _TodoAlDia(resumen, redEncendida: nearby.activo),
        AyniTitular(
          key: const Key('mensajes-titulo'),
          titulo: 'Mensajes',
          texto: explicacion,
        ),
        AyniLista(
          hijos: [
            AyniFila(
              key: const Key('ir-barrio'),
              icono: Icono.users,
              titulo: 'Canal del barrio',
              detalle: [
                if (nearby.activo)
                  '${nearby.conectados} '
                      '${nearby.conectados == 1 ? 'celular' : 'celulares'} '
                      'cerca'
                else
                  'Mensajes públicos de quien está cerca',
                if (nuevosBarrio > 0)
                  '$nuevosBarrio ${nuevosBarrio == 1 ? 'nuevo' : 'nuevos'}',
              ].join(' · '),
              alTocar: () => context.push('/mensajes/barrio'),
            ),
          ],
        ),
        if (bandeja.isLoading && conversaciones.isEmpty)
          const AyniCargando()
        else if (conversaciones.isEmpty)
          const AyniVacio(
            'Agrega a un contacto de confianza para escribirle en privado, '
            'con o sin internet.',
            icono: Icono.lock,
          )
        else
          AyniLista(
            hijos: [for (final c in conversaciones) _FilaConversacion(c)],
          ),
      ],
      pie: [
        AyniBoton(
          'Escribir a un contacto',
          key: const Key('escribir-contacto'),
          alPresionar: conversaciones.isEmpty
              ? null
              : () => _elegirContacto(context, conversaciones),
        ),
        AyniBoton(
          'Agregar contacto de confianza',
          key: const Key('agregar-contacto'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => context.push('/mensajes/contacto'),
        ),
      ],
    );
  }

  Future<void> _elegirContacto(
    BuildContext context,
    List<ResumenConversacion> cs,
  ) async {
    final huella = await mostrarAyniHoja<String>(
      context,
      titulo: '¿A quién le escribes?',
      hijos: (hoja) => [
        AyniLista(
          hijos: [
            for (final c in cs)
              AyniPersona(
                key: Key('elegir-${c.contacto.nombre}'),
                nombre: c.contacto.nombre,
                detalle: 'Contacto de confianza',
                flecha: true,
                alTocar: () => Navigator.of(hoja).pop(c.contacto.huella),
              ),
          ],
        ),
      ],
    );
    if (huella != null && context.mounted) {
      await context.push('/mensajes/$huella');
    }
  }
}

class _FilaConversacion extends ConsumerWidget {
  const _FilaConversacion(this.c);
  final ResumenConversacion c;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = c.ultimo;
    final String detalle;
    if (u == null) {
      detalle = 'Sin mensajes todavía';
    } else if (u.direccion == 'entrante') {
      detalle = c.noLeidos > 0
          ? '${c.noLeidos} ${c.noLeidos == 1 ? 'nuevo' : 'nuevos'} · '
                '${haceCuanto(u.creadoEn)}'
          : 'Recibido · ${haceCuanto(u.creadoEn)}';
    } else {
      detalle = estadoMensaje(
        u,
        portadores:
            ref.watch(entregasProvider((id: u.id, rol: 'portador'))).value ?? 0,
        subido: ref.watch(sobreProvider(u.id)).value?.subido ?? false,
        redCercana: ref.watch(cercaProvider).value?.isNotEmpty ?? false,
      );
    }
    return AyniPersona(
      key: Key('conversacion-${c.contacto.nombre}'),
      nombre: c.contacto.nombre,
      detalle: detalle,
      flecha: true,
      alTocar: () => context.push('/mensajes/${c.contacto.huella}'),
    );
  }
}

/// Flujo 11 · 7: «Volvió el internet». Resumen de lo que salió y de lo que
/// este teléfono entregó por otros.
class _TodoAlDia extends ConsumerWidget {
  const _TodoAlDia(this.r, {required this.redEncendida});
  final ResumenVuelta r;
  final bool redEncendida;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Container(
    key: const Key('resumen-vuelta'),
    padding: const EdgeInsets.all(AyniEspacio.e16),
    decoration: BoxDecoration(
      color: AyniColor.superficie,
      borderRadius: BorderRadius.circular(AyniRadio.r16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AyniEspacio.e12,
      children: [
        Text(
          'Todo al día',
          style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
        ),
        if (r.enviados > 0)
          Text(
            r.enviados == 1
                ? 'Se envió 1 mensaje que estaba esperando.'
                : 'Se enviaron ${r.enviados} mensajes que estaban esperando.',
            style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
          ),
        if (r.entregados.isNotEmpty || r.ajenos > 0)
          AyniLista(
            hijos: [
              for (final e in r.entregados)
                AyniPersona(
                  nombre: e.nombre,
                  detalle: 'Entregado por internet · ${horaCorta(e.en)}',
                ),
              if (r.ajenos > 0)
                AyniFila(
                  icono: Icono.lock,
                  titulo: r.ajenos == 1
                      ? 'Entregaste 1 mensaje de un vecino'
                      : 'Entregaste ${r.ajenos} mensajes de vecinos',
                  detalle: 'Lo llevabas sellado',
                  flecha: false,
                ),
            ],
          ),
        if (redEncendida) ...[
          const AyniAviso(
            'La red cercana sigue encendida. Apágala para ahorrar batería.',
            tono: TonoAviso.aviso,
          ),
          AyniBoton(
            'Apagar red cercana',
            key: const Key('resumen-apagar-red'),
            estilo: EstiloBoton.secundario,
            alPresionar: () => ref.read(activacionNearbyProvider).desactivar(),
          ),
        ],
        AyniBoton(
          'Ver mensajes',
          key: const Key('resumen-ver'),
          alPresionar: () => ref.read(motorMensajesProvider).olvidarResumen(),
        ),
      ],
    ),
  );
}
