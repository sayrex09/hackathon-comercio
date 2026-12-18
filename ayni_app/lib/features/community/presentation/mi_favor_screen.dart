import 'package:flutter/material.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import 'seccion_respuestas.dart';

/// Un favor pedido por la propia persona. Lo muestra [PublicacionScreen].
class VistaMiFavor extends StatelessWidget {
  const VistaMiFavor({
    required this.p,
    required this.ocupado,
    required this.alCambiarEstado,
    required this.alComentar,
    this.aviso,
    super.key,
  });

  final PublicacionLocal p;
  final bool ocupado;
  final String? aviso;
  final void Function(String estado) alCambiarEstado;
  final Future<void> Function(Future<void> Function(), String) alComentar;

  @override
  Widget build(BuildContext context) => AyniPantalla(
    banda: const BandaNearby(),
    lectura: 'Mi favor. ${p.titulo}',
    hijos: [
      const AyniTitular(titulo: 'Mi favor'),
      if (aviso != null) AyniAviso(aviso!, key: const Key('aviso-detalle')),
      AyniCaso(
        etiqueta: 'Necesito',
        tonoEtiqueta: TonoEtiqueta.neutral,
        titulo: p.titulo,
        detalle: p.descripcion,
        pie: 'Publicado ${haceCuanto(p.creadoEn)}',
      ),
      SeccionRespuestas(publicacion: p, alComentar: alComentar, miFavor: true),
      AyniEnlace(
        'Cerrar sin resolver',
        key: const Key('estado-cerrada'),
        alTocar: ocupado ? null : () => alCambiarEstado('cerrada'),
      ),
    ],
    pie: [
      AyniBoton(
        'Ya me ayudaron: resuelto',
        key: const Key('estado-resuelta'),
        alPresionar: ocupado ? null : () => alCambiarEstado('resuelta'),
      ),
      Text(
        'Al marcarlo resuelto, sale del muro.',
        textAlign: TextAlign.center,
        style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
      ),
    ],
  );
}
