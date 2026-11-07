import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/perfil_screen.dart';
import '../features/community/presentation/inicio_screen.dart';
import '../shared/widgets/pantalla_pendiente.dart';
import 'shell.dart';

GoRoute _pendiente(String path, String titulo, IconData icono, String fase) =>
    GoRoute(
      path: path,
      builder: (_, _) => PantallaPendiente(
        titulo: titulo,
        icono: icono,
        detalle: 'Se migra desde la PWA en la $fase.',
      ),
    );

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AyniShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (_, _) => const InicioScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [_pendiente('/mapa', 'Mapa', Icons.map_outlined, 'Fase 2')],
          ),
          StatefulShellBranch(
            routes: [
              _pendiente(
                '/servicios',
                'Servicios',
                Icons.handyman_outlined,
                'Fase 2',
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _pendiente(
                '/favores',
                'Cadena de Favores',
                Icons.volunteer_activism_outlined,
                'Fase 2',
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _pendiente(
                '/sos',
                'Emergencia y SOS',
                Icons.sos_outlined,
                'Fase 4',
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/perfil', builder: (_, _) => const PerfilScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
