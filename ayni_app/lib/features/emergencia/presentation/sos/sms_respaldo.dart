import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../../core/location/ubicacion_providers.dart';
import '../../../community/presentation/widgets.dart';
import '../../../familia/application/familia_providers.dart';
import '../../application/sos_en_curso.dart';

/// Abre la app de mensajes con el texto de SOS y los contactos de
/// "Mi familia". NO envía: la persona revisa y toca enviar. Funciona sin
/// datos móviles, porque el SMS va por la red celular.
Future<void> abrirSmsRespaldo(
  BuildContext context,
  WidgetRef ref, {
  String? cuerpo,
}) async {
  var telefonos = const <String>[];
  try {
    final repo = await ref.read(familiaRepositorioProvider.future);
    telefonos = [for (final c in await repo.contactos()) c.telefono];
  } on Object {
    // "Mi familia" no se pudo abrir: el SMS sale sin destinatarios y la
    // persona los elige en su app de mensajes.
  }
  final u = ref.read(ubicacionProvider);
  final uri = uriSms(
    telefonos,
    cuerpo ??
        textoSmsSos(
          ubicacion: u.ubicacion,
          esGps: u.fuente != FuenteUbicacion.referencia,
        ),
  );
  final abierta = await ref.read(abrirEnlaceProvider)(uri);
  if (!context.mounted) return;
  avisar(
    context,
    !abierta
        ? 'No se pudo abrir la app de mensajes.'
        : telefonos.isEmpty
        ? 'Elige a quién enviarlo. Tip: agrega contactos en Mi familia.'
        : 'Revisa el mensaje y toca Enviar en tu app de mensajes.',
  );
}
