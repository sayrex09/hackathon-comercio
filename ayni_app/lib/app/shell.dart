import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/location/geo.dart';
import '../core/sync/modo.dart';
import '../core/sync/sync_providers.dart';
import '../features/emergencia/presentation/control_nearby.dart';
import 'theme.dart';

/// AppShell: barra inferior persistente (Inicio | Mapa | Publicar | Perfil)
/// y, arriba, bandas independientes: emergencia declarada por el servidor
/// (rojo), sin conexión (gris, nunca rojo) y Nearby. Cada pantalla dibuja
/// su propio encabezado.
class AyniShell extends ConsumerWidget {
  const AyniShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final emergencia = modo.emergencia;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            if (emergencia != null)
              Material(
                key: const Key('banda-emergencia'),
                color: AyniColors.rojoOscuro,
                child: InkWell(
                  onTap: () => context.go('/sos'),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber, color: Colors.white),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'EMERGENCIA: ${emergencia.titulo}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Text(
                            'SOS ›',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (modo.offline)
              Container(
                key: const Key('banda-offline'),
                width: double.infinity,
                color: const Color(0xFF334155), // slate-700, 10:1 con blanco
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Text(
                  'Sin conexión · lo que hagas se guarda cifrado en el '
                  'teléfono'
                  '${modo.ultimoContacto == null ? '' : ' · último contacto ${haceCuanto(modo.ultimoContacto!)}'}',
                  style: const TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            const BandaNearby(),
            Expanded(child: shell),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AyniPaleta.borde)),
        ),
        child: NavigationBar(
          selectedIndex: shell.currentIndex,
          // Tocar la pestaña activa vuelve a su pantalla inicial.
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Inicio',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined),
              selectedIcon: Icon(Icons.map),
              label: 'Mapa',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Publicar',
            ),
            NavigationDestination(
              key: Key('ir-perfil'),
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
      ),
    );
  }
}
