import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/location/geo.dart';
import '../../core/location/proveedor_gps.dart';
import '../../core/location/ubicacion_providers.dart';
import '../../core/sync/modo.dart';
import '../../core/sync/sync_providers.dart';

/// Pastilla con el estado de la conexión (ConnectivityBanner compacto).
/// Sin red se muestra en gris, nunca en rojo: perder internet no es una
/// emergencia. No ocupa más de una línea para no desplazar las tarjetas.
class IndicadorConexion extends ConsumerWidget {
  const IndicadorConexion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c =
        (ref.watch(modoProvider).value ?? const ModoOperacion()).conectividad;
    final (icono, texto, color, fondo, lector) = switch (c) {
      Conectividad.enLinea => (
        Icons.wifi,
        'Conectado',
        AyniPaleta.marca.principal,
        AyniPaleta.marca.suave,
        'Conectado a internet',
      ),
      Conectividad.sinRed => (
        Icons.wifi_off,
        'Sin internet',
        AyniPaleta.textoSuave,
        AyniPaleta.borde,
        'Sin internet. Lo que hagas se guarda en el teléfono',
      ),
      Conectividad.servidorInalcanzable => (
        Icons.cloud_off_outlined,
        'Sin servidor',
        AyniPaleta.textoSuave,
        AyniPaleta.borde,
        'El servidor no responde. Lo que hagas se guarda en el teléfono',
      ),
      Conectividad.desconocida => (
        Icons.wifi_find,
        'Comprobando',
        AyniPaleta.textoSuave,
        AyniPaleta.borde,
        'Comprobando la conexión',
      ),
    };
    return _Pastilla(
      key: const Key('indicador-conexion'),
      icono: icono,
      texto: texto,
      color: color,
      fondo: fondo,
      lector: lector,
    );
  }
}

/// Pastilla con la fuente de la ubicación (LocationIndicator compacto).
/// No pide permisos ni abre Ajustes: eso solo ocurre al tocar «Usar mi GPS».
///
/// «GPS activo» solo con una lectura de ESTA sesión y permiso concedido. Una
/// ubicación guardada de antes (p. ej. con el permiso ya retirado) se
/// muestra como «Última ubicación» con su hora, nunca como GPS en vivo.
class IndicadorUbicacion extends ConsumerWidget {
  const IndicadorUbicacion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icono, texto, lector) = textoIndicadorUbicacion(
      ref.watch(ubicacionProvider),
    );
    return _Pastilla(
      key: const Key('indicador-ubicacion'),
      icono: icono,
      texto: texto,
      color: AyniPaleta.textoSuave,
      fondo: AyniPaleta.superficie,
      lector: lector,
      borde: true,
    );
  }
}

/// Icono, texto visible y texto para el lector del indicador de ubicación.
(IconData, String, String) textoIndicadorUbicacion(EstadoUbicacion u) {
  final actual =
      u.fuente == FuenteUbicacion.gps && u.permiso == PermisoGps.concedido;
  if (actual) {
    return u.nivel == NivelPrecision.baja
        ? (
            Icons.location_searching,
            'Ubicación aprox.',
            'Ubicación aproximada del teléfono',
          )
        : (Icons.location_on, 'GPS activo', 'Ubicación actual por GPS');
  }
  if (u.esGps) {
    // Guardada de una sesión anterior, o lectura cuyo permiso ya no vale.
    final t = u.tomadaEn;
    final hora = t == null ? '' : horaCorta(t);
    return (
      Icons.history,
      hora.isEmpty ? 'Última ubicación' : 'Última ubicación · $hora',
      'Última ubicación conocida${hora.isEmpty ? '' : ', de las $hora'}. '
          'No es la ubicación actual',
    );
  }
  return (
    Icons.location_off_outlined,
    'Ubicación no disponible',
    'Ubicación no disponible. Se usa una zona de referencia para mostrar lo '
        'cercano',
  );
}

class _Pastilla extends StatelessWidget {
  const _Pastilla({
    required this.icono,
    required this.texto,
    required this.color,
    required this.fondo,
    required this.lector,
    this.borde = false,
    super.key,
  });

  final IconData icono;
  final String texto;
  final Color color;
  final Color fondo;
  final String lector;
  final bool borde;

  @override
  Widget build(BuildContext context) => Semantics(
    label: lector,
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: fondo,
        // En una línea se ve como píldora (el radio se limita a la mitad
        // del alto); si el texto parte en dos líneas, esquinas redondeadas.
        borderRadius: BorderRadius.circular(20),
        border: borde ? Border.all(color: AyniPaleta.borde) : null,
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final etiqueta = Text(
            texto,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          );
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icono, size: 18, color: color),
              const SizedBox(width: 6),
              // Con ancho acotado (poco espacio o letra grande) el texto
              // parte en líneas en vez de desbordar. Sin límite (p. ej.
              // dentro de un FittedBox) se mide en una sola línea.
              if (c.hasBoundedWidth) Flexible(child: etiqueta) else etiqueta,
            ],
          );
        },
      ),
    ),
  );
}
