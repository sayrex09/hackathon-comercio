import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/sync/modo.dart';
import '../core/sync/sync_providers.dart';
import '../features/auth/application/auth_providers.dart';
import '../features/community/presentation/inicio_screen.dart';
import '../features/emergencia/presentation/control_nearby.dart';
import '../shared/widgets/ayni_ui.dart';
import 'tokens.dart';

/// Navegación principal del Rediseño v4: cuatro pestañas, con bandas de
/// estado y encabezado comunes. Servicios, Favores y SOS se abren desde
/// Inicio, como pantallas interiores; el SOS además está a un toque en el
/// encabezado de Mapa, Publicar y Perfil.
class AyniShell extends ConsumerWidget {
  const AyniShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nombre = ref.watch(miPerfilProvider).value?.nombre;
    final saludo = nombre == null ? 'Hola' : 'Hola, $nombre';
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final (titulo, lectura) = switch (shell.currentIndex) {
      0 => (saludo, lecturaInicio(modo, saludo)),
      1 => ('Mapa', 'Mapa de lo que hay cerca de ti.'),
      2 => ('Publicar', 'Elige qué quieres publicar.'),
      _ => ('Mi perfil', 'Tu perfil y tu cuenta.'),
    };
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const BandaNearby(),
            // Inicio lleva el logo arriba y el saludo en su propio cuerpo.
            if (shell.currentIndex == 0)
              AyniEncabezado.marca(lectura: lectura)
            else
              AyniEncabezado.inicio(
                saludo: titulo,
                lectura: lectura,
                sos: true,
              ),
            Expanded(child: shell),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AyniColor.separador)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(icon: AyniIcono(Icono.home), label: 'Inicio'),
            NavigationDestination(icon: AyniIcono(Icono.map), label: 'Mapa'),
            NavigationDestination(
              icon: AyniIcono(Icono.plusCircle),
              label: 'Publicar',
            ),
            NavigationDestination(
              key: Key('ir-perfil'),
              icon: AyniIcono(Icono.user),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
