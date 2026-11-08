import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/application/auth_providers.dart';
import '../shared/widgets/ayni_ui.dart';
import 'bandas_estado.dart';
import 'tokens.dart';

/// Navegación principal del Rediseño v4: cuatro pestañas, con bandas de
/// estado y encabezado comunes. Servicios, Favores y SOS se abren desde
/// Inicio, como pantallas interiores.
class AyniShell extends ConsumerWidget {
  const AyniShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final nombre = ref.watch(miPerfilProvider).value?.nombre;
    final saludo = nombre == null ? 'Hola' : 'Hola, $nombre';
    final (titulo, lectura) = switch (shell.currentIndex) {
      0 => (saludo, '$saludo. Estás en Inicio.'),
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
            const AyniBandasEstado(),
            AyniEncabezado.inicio(saludo: titulo, lectura: lectura),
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
