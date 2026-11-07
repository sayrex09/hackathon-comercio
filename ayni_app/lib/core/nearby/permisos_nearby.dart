import 'package:permission_handler/permission_handler.dart';

/// Permisos que Nearby Connections necesita según la versión de Android.
///
/// | Android        | Permisos en tiempo de ejecución                      |
/// |----------------|------------------------------------------------------|
/// | ≤ 11 (API 30)  | Ubicación precisa (escaneo BLE/Wi-Fi la requiere)   |
/// | 12 (31–32)     | BLUETOOTH_SCAN, BLUETOOTH_ADVERTISE, BLUETOOTH_CONNECT, ubicación precisa |
/// | ≥ 13 (API 33+) | Los de 12 + NEARBY_WIFI_DEVICES                      |
///
/// En el manifest, `BLUETOOTH_SCAN` y `NEARBY_WIFI_DEVICES` NO llevan
/// `neverForLocation`: Nearby Connections sí los usa para descubrir, y
/// marcarlo rompería el descubrimiento en algunos equipos.
abstract interface class PermisosNearby {
  /// Pide lo que falte. `true` si todo quedó concedido.
  Future<ResultadoPermisos> solicitar();

  /// Consulta sin mostrar ningún diálogo.
  Future<bool> yaConcedidos();
}

class ResultadoPermisos {
  const ResultadoPermisos({required this.concedidos, this.bloqueados = false});
  final bool concedidos;

  /// El usuario marcó «no volver a preguntar»: hay que ir a Ajustes.
  final bool bloqueados;
}

class PermisosNearbyAndroid implements PermisosNearby {
  const PermisosNearbyAndroid();

  /// `permission_handler` devuelve «concedido» para los permisos que no
  /// existen en la versión del equipo, así que se puede pedir la lista
  /// completa en todas las versiones.
  static const lista = [
    Permission.locationWhenInUse,
    Permission.bluetoothScan,
    Permission.bluetoothAdvertise,
    Permission.bluetoothConnect,
    Permission.nearbyWifiDevices,
  ];

  @override
  Future<bool> yaConcedidos() async {
    for (final p in lista) {
      final s = await p.status;
      if (!(s.isGranted || s.isLimited)) return false;
    }
    return true;
  }

  @override
  Future<ResultadoPermisos> solicitar() async {
    final r = await lista.request();
    final ok = r.values.every((s) => s.isGranted || s.isLimited);
    return ResultadoPermisos(
      concedidos: ok,
      bloqueados: r.values.any((s) => s.isPermanentlyDenied),
    );
  }
}

Future<void> abrirAjustesApp() => openAppSettings();
