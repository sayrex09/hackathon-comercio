import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/cuenta_screen.dart';
import '../features/auth/presentation/perfil_screen.dart';
import '../features/busqueda/presentation/reportar_desaparecido_screen.dart';
import '../features/community/presentation/buscar_persona_screen.dart';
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

/// Barra inferior: Inicio | Mapa | Publicar | Perfil.
///
/// Servicios, Favores, SOS y Buscar persona cuelgan de Inicio (un toque
/// desde sus tarjetas): la barra inferior sigue visible y «Volver» regresa
/// a Inicio. `/nueva?tipo=` es el formulario contextual que abren esas
/// secciones; la pestaña Publicar es el asistente de 3 pasos.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AyniShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, _) => const InicioScreen(),
                routes: [
                  GoRoute(
                    path: 'servicios',
                    builder: (_, _) => const ListaPublicacionesScreen(
                      grupo: 'servicios',
                      titulo: 'Servicios',
                    ),
                  ),
                  GoRoute(
                    path: 'favores',
                    builder: (_, _) => const ListaPublicacionesScreen(
                      grupo: 'favores',
                      titulo: 'Favores',
                    ),
                  ),
                  GoRoute(path: 'sos', builder: (_, _) => const SosScreen()),
                  GoRoute(
                    path: 'buscar-persona',
                    builder: (_, _) => const BuscarPersonaScreen(),
                  ),
                  GoRoute(
                    path: 'nueva',
                    builder: (_, s) => PublicarScreen(
                      tipoInicial: s.uri.queryParameters['tipo'] ?? 'servicio',
                    ),
                  ),
                ],
              ),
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
                path: '/publicar',
                builder: (_, _) => const PublicarScreen(asistente: true),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/perfil',
                builder: (_, _) => const PerfilScreen(),
                routes: [
                  GoRoute(
                    path: 'cuenta',
                    builder: (_, s) => CuentaScreen(
                      modo: s.uri.queryParameters['modo'] == 'ingresar'
                          ? ModoCuenta.ingresar
                          : ModoCuenta.verificar,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/p/:id',
        builder: (_, s) => PublicacionScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/cola', builder: (_, _) => const ColaScreen()),
      GoRoute(path: '/cerca', builder: (_, _) => const CercaScreen()),
      GoRoute(path: '/moderacion', builder: (_, _) => const ModeracionScreen()),
      GoRoute(
        path: '/familia',
        builder: (_, _) => const FamiliaScreen(),
        routes: [
          GoRoute(
            path: 'reportar/:id',
            builder: (_, s) =>
                ReportarDesaparecidoScreen(miembroId: s.pathParameters['id']!),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
