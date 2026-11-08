import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../data/comunidad_repository.dart';

/// Distancia con la marca de aproximada: «~300 m».
String distanciaAprox(int metros) {
  final texto = formatoDistancia(metros);
  return texto.startsWith('a ') ? '~${texto.substring(2)}' : texto;
}

Future<void> llamarA(String contacto) => launchUrl(
  Uri(scheme: 'tel', path: contacto.replaceAll(RegExp(r'[^\d+]'), '')),
);

Future<void> escribirPorWhatsApp(String contacto) {
  final tel = contacto.replaceAll(RegExp(r'[^\d+]'), '');
  final wa = tel.startsWith('+')
      ? tel.substring(1)
      : (tel.length == 9 ? '51$tel' : tel);
  return launchUrl(
    Uri.https('wa.me', '/$wa'),
    mode: LaunchMode.externalApplication,
  );
}

void abrirPublicacion(BuildContext context, PublicacionVista v) =>
    context.push('/p/${v.p.pendiente ? v.p.clientId : v.p.id}');

/// Servicio en una lista. Si el servidor no entregó contacto no hay «Llamar».
class CasoServicio extends StatelessWidget {
  const CasoServicio(this.v, {super.key});

  final PublicacionVista v;

  @override
  Widget build(BuildContext context) {
    final p = v.p;
    final contacto = p.contacto;
    return AyniCaso(
      key: Key('tarjeta-${p.clientId}'),
      etiqueta: p.avales == 0
          ? null
          : '${p.avales} ${p.avales == 1 ? 'visto bueno' : 'vistos buenos'}',
      tonoEtiqueta: TonoEtiqueta.neutral,
      titulo: p.esMia ? 'Tú' : p.autorNombre,
      detalle: p.titulo,
      pie: [
        distanciaAprox(v.distanciaM),
        if (p.pendiente) 'Pendiente de envío',
      ].join(' · '),
      textoBoton: contacto == null ? null : 'Llamar',
      alBoton: contacto == null ? null : () => llamarA(contacto),
      alTocar: () => abrirPublicacion(context, v),
    );
  }
}

/// Favor en el muro. El botón abre el detalle: responder es una decisión que
/// se toma viendo el pedido completo.
class CasoFavor extends StatelessWidget {
  const CasoFavor(this.v, {super.key});

  final PublicacionVista v;

  @override
  Widget build(BuildContext context) {
    final p = v.p;
    final pide = p.tipo == 'favor_pide';
    return AyniCaso(
      key: Key('tarjeta-${p.clientId}'),
      etiqueta: pide ? 'Necesita' : 'Ofrece',
      tonoEtiqueta: TonoEtiqueta.neutral,
      titulo: p.esMia ? 'Tú' : p.autorNombre,
      detalle: p.titulo,
      pie: [
        haceCuanto(p.creadoEn),
        distanciaAprox(v.distanciaM),
        if (p.pendiente) 'Pendiente de envío',
      ].join(' · '),
      textoBoton: p.esMia ? null : (pide ? 'Ayudar' : 'Me interesa'),
      alBoton: p.esMia ? null : () => abrirPublicacion(context, v),
      alTocar: () => abrirPublicacion(context, v),
    );
  }
}
