import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'theme.dart';

/// Navegación principal: mismas 5 pestañas que la PWA (app-shell.tsx).
class AyniShell extends StatelessWidget {
  const AyniShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayni'),
        actions: [
          IconButton(
            key: const Key('ir-perfil'),
            tooltip: 'Mi perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/perfil'),
          ),
        ],
      ),
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Inicio',
          ),
          NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Mapa'),
          NavigationDestination(
            icon: Icon(Icons.handyman_outlined),
            label: 'Servicios',
          ),
          NavigationDestination(
            icon: Icon(Icons.volunteer_activism_outlined),
            label: 'Favores',
          ),
          NavigationDestination(
            icon: Icon(Icons.sos_outlined, color: AyniColors.rojo),
            label: 'SOS',
          ),
        ],
      ),
    );
  }
}
