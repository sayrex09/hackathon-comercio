import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/mensajes_providers.dart';
import 'mensajes_widgets.dart';

/// «mañana 10:16», «hoy 18:30».
String _cuando(DateTime t) {
  final l = t.toLocal();
  final hoy = DateTime.now();
  final dia = DateTime(l.year, l.month, l.day);
  final diferencia = dia.difference(DateTime(hoy.year, hoy.month, hoy.day));
  final d = switch (diferencia.inDays) {
    0 => 'hoy',
    1 => 'mañana',
    _ => '${l.day}/${l.month}',
  };
  return '$d ${horaCorta(l)}';
}

/// Flujo 11 · 4: ¿dónde está mi mensaje? Solo para mensajes propios.
class CaminoScreen extends ConsumerWidget {
  const CaminoScreen({required this.id, super.key});

  final String id;

  Future<void> _borrar(BuildContext context, WidgetRef ref) async {
    final si = await confirmarMensajes(
      context,
      titulo: '¿Borrar este mensaje?',
      texto:
          'Se borra de este celular y dejas de llevarlo. Si alguien ya lleva '
          'una copia sellada, puede llegar igual.',
      accion: 'Borrar mensaje',
    );
    if (!si || !context.mounted) return;
    await ref.read(motorMensajesProvider).borrarMensaje(id);
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = ref.watch(mensajeProvider(id)).value;
    if (m == null) {
      return const AyniPantalla(
        lectura: 'Camino del mensaje',
        hijos: [AyniVacio('Este mensaje ya no está.', icono: Icono.message)],
      );
    }
    final contacto = m.contacto == null
        ? null
        : ref.watch(contactoProvider(m.contacto!)).value;
    final para = contacto?.nombre ?? 'tu contacto';
    final nombre = primerNombreDe(para);
    final portadores =
        ref.watch(entregasProvider((id: id, rol: 'portador'))).value ?? 0;
    final subido = ref.watch(sobreProvider(id)).value?.subido ?? false;
    final entregado = m.estado == 'entregado';
    final caducado = m.estado == 'caducado';
    final lleva = switch (portadores) {
      0 when subido => (
        'Subido por internet',
        'El servidor lo guarda sellado hasta que $nombre lo recoja.',
      ),
      0 => (
        'Nadie lo lleva todavía',
        'Se lo darás a un vecino que lleve mensajes, o a $nombre si se '
            'cruzan.',
      ),
      1 => ('Lo lleva 1 vecino', 'Se lo dará a $nombre si se cruzan con él.'),
      _ => (
        'Lo llevan $portadores vecinos',
        'Se lo darán a $nombre si se cruzan con él.',
      ),
    };
    final pasos = [
      (
        hecho: true,
        titulo: 'Guardado en tu celular',
        detalle: 'Sellado: nadie más puede leerlo',
      ),
      (
        hecho: portadores > 0 || subido || entregado,
        titulo: lleva.$1,
        detalle: lleva.$2,
      ),
      (
        hecho: entregado,
        titulo: entregado ? 'Le llegó a $nombre' : 'Esperando a $nombre',
        detalle: caducado
            ? 'Pasaron 24 horas sin que llegara.'
            : entregado
            ? (m.entregadoPor == 'internet'
                  ? 'Por internet'
                  : 'Por la red '
                        'cercana')
            : 'Se intentará hasta ${_cuando(m.expiraEn)}',
      ),
      (
        hecho: entregado,
        titulo: caducado ? 'No llegó' : 'Entregado',
        detalle: entregado
            ? 'Recibo firmado de $nombre · ${horaCorta(m.entregadoEn!)}'
            : caducado
            ? 'Puedes enviarlo por SMS.'
            : 'Te avisaremos cuando llegue',
      ),
    ];
    return AyniPantalla(
      lectura: 'Camino del mensaje para $para.',
      banda: const BandaNearby(),
      hijos: [
        AyniTitular(
          titulo: 'Camino del mensaje',
          texto: '«${m.texto}» · para $para',
        ),
        Container(
          key: const Key('camino-pasos'),
          padding: const EdgeInsets.all(AyniEspacio.e16),
          decoration: BoxDecoration(
            color: AyniColor.superficie,
            borderRadius: BorderRadius.circular(AyniRadio.r16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AyniEspacio.e16,
            children: [
              for (final p in pasos)
                MergeSemantics(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AyniEspacio.e12,
                    children: [
                      AyniIcono(
                        p.hecho ? Icono.checkCircle : Icono.clock,
                        color: p.hecho
                            ? AyniColor.primario
                            : AyniColor.textoSec,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.titulo,
                              style: AyniTexto.cuerpoFuerte.copyWith(
                                color: AyniColor.texto,
                              ),
                            ),
                            Text(
                              p.detalle,
                              style: AyniTexto.secundario.copyWith(
                                color: AyniColor.textoSec,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (!entregado)
          const AyniNota(
            'Si vuelve el internet, se envía por ahí al instante.',
          ),
        AyniEnlace(
          'Borrar mensaje',
          key: const Key('camino-borrar'),
          color: AyniColor.emergencia,
          alTocar: () => _borrar(context, ref),
        ),
      ],
      pie: [
        if (!entregado)
          AyniBoton(
            'Enviar por SMS',
            key: const Key('camino-sms'),
            estilo: EstiloBoton.secundario,
            // Sin destinatario: la persona elige a quién en su app de SMS.
            alPresionar: () => ref.read(abrirEnlaceProvider)(
              Uri.parse('sms:?body=${Uri.encodeComponent(m.texto)}'),
            ),
          ),
      ],
    );
  }
}
