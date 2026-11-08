import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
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
/// No pide permisos: eso solo ocurre al tocar «Usar mi GPS».
class IndicadorUbicacion extends ConsumerWidget {
  const IndicadorUbicacion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(ubicacionProvider);
    final (icono, texto, lector) = switch (u.nivel) {
      NivelPrecision.sinGps => (
        Icons.location_city,
        'Zona de referencia',
        'Sin GPS. Se usa una ubicación de referencia',
      ),
      NivelPrecision.baja => (
        Icons.location_searching,
        'Ubicación aprox.',
        'Ubicación aproximada del teléfono',
      ),
      _ => (Icons.location_on, 'GPS activo', 'Ubicación por GPS'),
    };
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
        borderRadius: BorderRadius.circular(999),
        border: borde ? Border.all(color: AyniPaleta.borde) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    ),
  );
}
