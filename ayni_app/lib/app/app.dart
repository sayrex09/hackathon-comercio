import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/sync/sync_providers.dart';
import 'router.dart';
import 'theme.dart';

class AyniApp extends ConsumerWidget {
  const AyniApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Rojo SOLO si el servidor declaró una emergencia (o la última
    // confirmación conocida lo era). Perder la red no lo activa.
    final emergencia = ref.watch(
      modoProvider.select((m) => m.value?.emergenciaDeclarada ?? false),
    );
    return MaterialApp.router(
      title: 'Ayni',
      debugShowCheckedModeBanner: false,
      theme: emergencia ? AyniTheme.emergencia : AyniTheme.normal,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
