import 'dart:async';

/// Temporizador de sincronización que se puede reprogramar sin perder el
/// ritmo: cambiar a un intervalo distinto reinicia la cuenta; pedir el mismo
/// no hace nada (así los cambios de estado frecuentes no disparan syncs).
class PlanificadorSync {
  PlanificadorSync(this._sincronizar);

  final Future<void> Function() _sincronizar;
  Timer? _timer;
  Duration? _intervalo;
  bool _cerrado = false;

  Duration? get intervalo => _intervalo;

  void actualizar(Duration? intervalo) {
    if (_cerrado || intervalo == _intervalo) return;
    _timer?.cancel();
    _timer = null;
    _intervalo = intervalo;
    if (intervalo == null) return;
    _timer = Timer.periodic(intervalo, (_) => _disparar());
  }

  /// Sincroniza ya (al volver la app al frente).
  void ahora() => _disparar();

  void _disparar() {
    if (_cerrado) return;
    unawaited(_sincronizar().catchError((_) {}));
  }

  void cerrar() {
    _cerrado = true;
    _timer?.cancel();
    _timer = null;
  }
}
