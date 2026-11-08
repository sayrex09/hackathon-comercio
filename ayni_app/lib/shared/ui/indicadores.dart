import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/tokens.dart';
import '../../core/location/geo.dart';
import '../../core/location/proveedor_gps.dart';
import '../../core/location/ubicacion_providers.dart';

/// Línea con la fuente de la ubicación. No pide permisos ni abre Ajustes:
/// eso solo ocurre al tocar «Usar mi GPS».
///
/// «GPS activo» solo con una lectura de ESTA sesión y permiso concedido. Una
/// ubicación guardada de antes (p. ej. con el permiso ya retirado) se
/// muestra como «Última ubicación» con su hora, nunca como GPS en vivo.
class IndicadorUbicacion extends ConsumerWidget {
  const IndicadorUbicacion({this.sufijo, super.key});

  /// Se añade tras el estado, como el rol de quien usa la app.
  final String? sufijo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (texto, lector) = textoIndicadorUbicacion(
      ref.watch(ubicacionProvider),
    );
    final s = sufijo;
    return Semantics(
      key: const Key('indicador-ubicacion'),
      label: s == null ? lector : '$lector. $s',
      excludeSemantics: true,
      child: Text(
        s == null ? texto : '$texto · $s',
        style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
      ),
    );
  }
}

/// Texto visible y texto para el lector del indicador de ubicación.
(String, String) textoIndicadorUbicacion(EstadoUbicacion u) {
  final actual =
      u.fuente == FuenteUbicacion.gps && u.permiso == PermisoGps.concedido;
  if (actual) {
    return u.nivel == NivelPrecision.baja
        ? ('Ubicación aprox.', 'Ubicación aproximada del teléfono')
        : ('GPS activo', 'Ubicación actual por GPS');
  }
  if (u.esGps) {
    // Guardada de una sesión anterior, o lectura cuyo permiso ya no vale.
    final t = u.tomadaEn;
    final hora = t == null ? '' : horaCorta(t);
    return (
      hora.isEmpty ? 'Última ubicación' : 'Última ubicación · $hora',
      'Última ubicación conocida${hora.isEmpty ? '' : ', de las $hora'}. '
          'No es la ubicación actual',
    );
  }
  return (
    'Ubicación no disponible',
    'Ubicación no disponible. Se usa una zona de referencia para mostrar lo '
        'cercano',
  );
}
