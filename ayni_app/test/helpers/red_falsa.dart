import 'dart:async';

import 'package:ayni_app/core/sync/sync_providers.dart';

/// Lo que "dice el sistema operativo" sobre la red, controlable en tests.
class RedFalsa implements FuenteRed {
  RedFalsa(this.hay);
  bool hay;
  final _c = StreamController<bool>.broadcast();
  void cambiar(bool h) {
    hay = h;
    _c.add(h);
  }

  @override
  Future<bool> hayRed() async => hay;
  @override
  Stream<bool> get cambios => _c.stream;
}

/// Espera (en tiempo real, fuera de fakeAsync) a que se cumpla [cond].
Future<void> esperarA(bool Function() cond, {int intentos = 200}) async {
  for (var i = 0; i < intentos; i++) {
    if (cond()) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  throw StateError('La condición no se cumplió a tiempo');
}
