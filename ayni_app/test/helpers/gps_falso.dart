import 'package:ayni_app/core/location/proveedor_gps.dart';

/// GPS falso: cuenta cuántas veces se CONSULTA y cuántas se PIDE el permiso
/// (lo segundo es lo que muestra el diálogo del sistema).
class GpsFalso implements ProveedorGps {
  GpsFalso({
    this.permiso = PermisoGps.denegado,
    this.alSolicitar,
    this.lectura,
    this.reducida = false,
  });

  PermisoGps permiso;

  /// Lo que "responde el usuario" al diálogo; null = no cambia.
  PermisoGps? alSolicitar;
  LecturaGps? lectura;
  bool reducida;

  int consultas = 0;
  int solicitudes = 0;
  int lecturas = 0;
  int ajustesAbiertos = 0;

  @override
  Future<PermisoGps> estado() async {
    consultas++;
    return permiso;
  }

  @override
  Future<PermisoGps> solicitar() async {
    solicitudes++;
    if (alSolicitar != null) permiso = alSolicitar!;
    return permiso;
  }

  @override
  Future<LecturaGps?> leer({required Duration limite}) async {
    lecturas++;
    return lectura;
  }

  @override
  Future<bool> precisionReducida() async => reducida;

  @override
  Future<void> abrirAjustes(PermisoGps motivo) async => ajustesAbiertos++;
}
