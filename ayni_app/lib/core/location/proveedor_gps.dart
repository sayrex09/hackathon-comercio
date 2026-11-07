import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Estado del permiso de ubicación, ya traducido a lo que la app necesita.
enum PermisoGps {
  concedido,

  /// Aún no se pidió o el usuario dijo "no" (se puede volver a preguntar).
  denegado,

  /// "No volver a preguntar": solo se arregla en Ajustes.
  denegadoSiempre,

  /// Permiso concedido pero el GPS del teléfono está apagado.
  servicioApagado,
}

class LecturaGps {
  const LecturaGps({
    required this.lat,
    required this.lng,
    required this.tomadaEn,
    this.precisionM,
  });

  final double lat;
  final double lng;

  /// Radio de incertidumbre en metros (68 %), según el sistema.
  final double? precisionM;
  final DateTime tomadaEn;
}

/// Acceso al GPS detrás de una interfaz: la UI y los tests no dependen de
/// geolocator, y en iOS se usará la misma (geolocator también lo soporta).
abstract interface class ProveedorGps {
  /// Consulta el permiso SIN mostrar ningún diálogo.
  Future<PermisoGps> estado();

  /// Pide el permiso (puede mostrar el diálogo del sistema). Solo se llama
  /// desde una acción explícita del usuario.
  Future<PermisoGps> solicitar();

  /// Lectura actual; si no llega a tiempo, la última conocida del sistema;
  /// `null` si no hay ninguna.
  Future<LecturaGps?> leer({required Duration limite});

  /// Android 12+/iOS 14+: el usuario eligió "ubicación aproximada".
  Future<bool> precisionReducida();

  Future<void> abrirAjustes(PermisoGps motivo);
}

class ProveedorGpsGeolocator implements ProveedorGps {
  static PermisoGps _traducir(LocationPermission p) => switch (p) {
    LocationPermission.always ||
    LocationPermission.whileInUse => PermisoGps.concedido,
    LocationPermission.deniedForever => PermisoGps.denegadoSiempre,
    _ => PermisoGps.denegado,
  };

  Future<PermisoGps> _conServicio(PermisoGps p) async {
    if (p != PermisoGps.concedido) return p;
    return await Geolocator.isLocationServiceEnabled()
        ? p
        : PermisoGps.servicioApagado;
  }

  @override
  Future<PermisoGps> estado() async =>
      _conServicio(_traducir(await Geolocator.checkPermission()));

  @override
  Future<PermisoGps> solicitar() async {
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied ||
        p == LocationPermission.unableToDetermine) {
      p = await Geolocator.requestPermission();
    }
    return _conServicio(_traducir(p));
  }

  static LecturaGps _lectura(Position p) => LecturaGps(
    lat: p.latitude,
    lng: p.longitude,
    precisionM: p.accuracy > 0 ? p.accuracy : null,
    tomadaEn: p.timestamp,
  );

  @override
  Future<LecturaGps?> leer({required Duration limite}) async {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: limite,
        ),
      );
      return _lectura(p);
    } on TimeoutException {
      final p = await Geolocator.getLastKnownPosition();
      return p == null ? null : _lectura(p);
    } on Exception {
      return null;
    }
  }

  @override
  Future<bool> precisionReducida() async {
    try {
      return await Geolocator.getLocationAccuracy() ==
          LocationAccuracyStatus.reduced;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> abrirAjustes(PermisoGps motivo) async {
    if (motivo == PermisoGps.servicioApagado) {
      await Geolocator.openLocationSettings();
    } else {
      await Geolocator.openAppSettings();
    }
  }
}
