import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/perfil_screen.dart';
import '../features/community/presentation/cola_screen.dart';
import '../features/community/presentation/inicio_screen.dart';
import '../features/community/presentation/lista_publicaciones_screen.dart';
import '../features/community/presentation/publicacion_screen.dart';
import '../features/community/presentation/publicar_screen.dart';
import '../features/emergencia/presentation/cerca_screen.dart';
import '../features/emergencia/presentation/sos_screen.dart';
import '../features/familia/presentation/familia_screen.dart';
import '../features/mapa/presentation/mapa_screen.dart';
import '../features/moderacion/presentation/moderacion_screen.dart';
import 'shell.dart';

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
            routes: [
              GoRoute(path: '/mapa', builder: (_, _) => const MapaScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/servicios',
                builder: (_, _) => const ListaPublicacionesScreen(
                  grupo: 'servicios',
                  titulo: 'Servicios',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favores',
                builder: (_, _) => const ListaPublicacionesScreen(
                  grupo: 'favores',
                  titulo: 'Cadena de Favores',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/sos', builder: (_, _) => const SosScreen()),
            ],
          ),
        ],
      ),
      GoRoute(path: '/perfil', builder: (_, _) => const PerfilScreen()),
      GoRoute(
        path: '/publicar',
        builder: (_, s) => PublicarScreen(
          tipoInicial: s.uri.queryParameters['tipo'] ?? 'servicio',
        ),
      ),
      GoRoute(
        path: '/p/:id',
        builder: (_, s) => PublicacionScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/cola', builder: (_, _) => const ColaScreen()),
      GoRoute(path: '/cerca', builder: (_, _) => const CercaScreen()),
      GoRoute(path: '/moderacion', builder: (_, _) => const ModeracionScreen()),
      GoRoute(path: '/familia', builder: (_, _) => const FamiliaScreen()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
