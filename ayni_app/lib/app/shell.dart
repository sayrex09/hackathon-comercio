import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/location/geo.dart';
import '../core/sync/modo.dart';
import '../core/sync/sync_providers.dart';
import '../features/emergencia/presentation/control_nearby.dart';
import 'theme.dart';

/// Navegación principal: mismas 5 pestañas que la PWA (app-shell.tsx), más
/// dos bandas independientes: emergencia (servidor) y conectividad.
class AyniShell extends ConsumerWidget {
  const AyniShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final emergencia = modo.emergencia;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayni'),
        backgroundColor: emergencia == null ? null : AyniColors.rojo,
        foregroundColor: emergencia == null ? null : Colors.white,
        actions: [
          IconButton(
            key: const Key('ir-familia'),
            tooltip: 'Mi familia',
            icon: const Icon(Icons.family_restroom),
            onPressed: () => context.push('/familia'),
          ),
          IconButton(
            key: const Key('ir-perfil'),
            tooltip: 'Mi perfil',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/perfil'),
          ),
        ],
      ),
      body: Column(
        children: [
          if (emergencia != null)
            Material(
              key: const Key('banda-emergencia'),
              color: AyniColors.rojoOscuro,
              child: InkWell(
                onTap: () => shell.goBranch(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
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
          if (modo.offline)
            Container(
              key: const Key('banda-offline'),
              width: double.infinity,
              color: Colors.grey.shade800,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                'Sin conexión · lo que hagas se guarda cifrado en el '
                'teléfono'
                '${modo.ultimoContacto == null ? '' : ' · último contacto ${haceCuanto(modo.ultimoContacto!)}'}',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
          // Nearby: invitación sin internet / en emergencia, y estado
          // mientras esté encendido. Debajo de la banda de emergencia: el
          // SOS va primero.
          const BandaNearby(),
          Expanded(child: shell),
        ],
      ),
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
