import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/modos/modos_providers.dart';
import '../features/mensajes/application/mensajes_providers.dart';
import 'router.dart';
import 'theme.dart';

/// Idioma de toda la app, incluidos los textos que genera Material y que
/// lee TalkBack (Volver, Cerrar, «pestaña 1 de 4»).
const idiomaAyni = Locale('es', 'PE');

class AyniApp extends ConsumerStatefulWidget {
  const AyniApp({super.key});

  @override
  ConsumerState<AyniApp> createState() => _AyniAppState();
}

class _AyniAppState extends ConsumerState<AyniApp> {
  late final AppLifecycleListener _ciclo;

  @override
  void initState() {
    super.initState();
    _ciclo = AppLifecycleListener(
      onStateChange: (s) => ref
          .read(primerPlanoProvider.notifier)
          .cambiar(s == AppLifecycleState.resumed),
    );
  }

  @override
  void dispose() {
    _ciclo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Mantiene viva la sync periódica (su ritmo depende del modo).
    ref.watch(planificadorSyncProvider);
    // Mensajes sin internet: escucha la red cercana y el buzón en línea.
    ref.watch(motorMensajesProvider);
    return MaterialApp.router(
      title: 'Ayni',
      debugShowCheckedModeBanner: false,
      locale: idiomaAyni,
      supportedLocales: const [idiomaAyni],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AyniTheme.normal,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
