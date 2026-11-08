import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../app/tokens.dart';
import '../../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../../core/db/ayni_database.dart';
import '../../../../core/location/ubicacion_providers.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../../community/application/comunidad_providers.dart';
import '../../application/sos_en_curso.dart';
import 'sms_respaldo.dart';

/// SOS · mensaje y QR para avisar sin internet (D4).
///
/// Lleva texto legible además del código `AYNI1`, porque Ayni todavía no
/// tiene pantalla para recibirlo: hoy lo lee la persona que lo recibe.
class SosCodigoScreen extends ConsumerWidget {
  const SosCodigoScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ReporteSosLocal? s;
    for (final x
        in ref.watch(misSosProvider).value ?? const <ReporteSosLocal>[]) {
      if (x.id == id) s = x;
    }
    final offline = ref.watch(modoProvider).value?.offline ?? false;
    final banda = offline ? const AyniBanda('Sin internet') : null;
    if (s == null) {
      return AyniPantalla(
        banda: banda,
        lectura: 'Este SOS ya no está en tu celular.',
        centrado: true,
        hijos: const [AyniVacio('Este SOS ya no está en tu celular.')],
      );
    }
    final mensaje = mensajeDeSos(
      s,
      esGps: ref.watch(ubicacionProvider).fuente != FuenteUbicacion.referencia,
    );
    return AyniPantalla(
      banda: banda,
      lectura:
          'Tu SOS en un código. Quien lo reciba puede leerlo aunque no tenga '
          'Ayni.',
      hijos: [
        const AyniTitular(
          titulo: 'Tu SOS en un código',
          texto:
              'Ya lo escribimos por ti: dice qué pasa y tu zona. Quien lo '
              'reciba puede leerlo aunque no tenga Ayni.',
        ),
        Container(
          padding: const EdgeInsets.all(AyniEspacio.e20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AyniColor.superficie,
            borderRadius: BorderRadius.circular(AyniRadio.r16),
          ),
          child: Semantics(
            label: 'Código QR con tu SOS',
            image: true,
            child: QrImageView(
              key: const Key('sos-qr'),
              data: mensaje,
              size: 196,
              padding: EdgeInsets.zero,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AyniColor.texto,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AyniColor.texto,
              ),
            ),
          ),
        ),
      ],
      pie: [
        AyniBoton(
          'Abrir mensaje',
          key: const Key('sos-abrir-mensaje'),
          alPresionar: () => abrirSmsRespaldo(context, ref, cuerpo: mensaje),
        ),
        AyniBoton(
          'Compartir',
          key: const Key('sos-compartir'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => ref.read(compartirTextoProvider)(mensaje),
        ),
      ],
    );
  }
}
