import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/editar_datos_screen.dart';
import '../features/auth/presentation/ingreso_screen.dart';
import '../features/ayuda/presentation/ayuda_screen.dart';
import '../features/auth/presentation/perfil_screen.dart';
import '../features/auth/presentation/verificar_cuenta_screen.dart';
import '../features/community/presentation/buscar_persona_screen.dart';
import '../features/community/presentation/cola_screen.dart';
import '../features/community/presentation/mis_publicaciones_screen.dart';
import '../features/community/presentation/inicio_screen.dart';
import '../features/community/presentation/favores_screen.dart';
import '../features/community/presentation/publicacion_screen.dart';
import '../features/busqueda/presentation/familiar_sos_screen.dart';
import '../features/busqueda/presentation/confirmar_perdido.dart';
import '../features/busqueda/presentation/reportar_desaparecido_screen.dart';
import '../features/community/domain/catalogo.dart';
import '../features/community/presentation/publicar/categoria_screen.dart';
import '../features/community/presentation/publicar/plantilla_screen.dart';
import '../features/community/presentation/publicar/resultado_screen.dart';
import '../features/community/presentation/publicar/servicio_datos_screen.dart';
import '../features/community/presentation/publicar/tipo_screen.dart';
import '../features/community/presentation/servicios_categoria_screen.dart';
import '../features/community/presentation/servicios_screen.dart';
import '../features/emergencia/presentation/cerca_screen.dart';
import '../features/emergencia/presentation/control_nearby.dart';
import '../features/emergencia/presentation/sos_recibido_screen.dart';
import '../features/emergencia/presentation/sos/codigo_screen.dart';
import '../features/emergencia/presentation/sos/estado_screen.dart';
import '../features/emergencia/presentation/sos/que_pasa_screen.dart';
import '../features/emergencia/presentation/sos/sos_inicio_screen.dart';
import '../features/emergencia/presentation/directorio_screen.dart';
import '../features/emergencia/presentation/recursos_screen.dart';
import '../features/emergencia/presentation/tablero_screen.dart';
import '../features/emergencia/presentation/voy_en_camino.dart';
import '../features/familia/presentation/familiar_ficha_screen.dart';
import '../features/familia/presentation/familiar_form_screen.dart';
import '../features/familia/presentation/mi_familia_screen.dart';
import '../features/familia/rostro/presentation/mi_rostro_screen.dart';
import '../features/familia/rostro/presentation/reconocer_screen.dart';
import '../features/familia/rostro/presentation/registrar_rostro_screen.dart';
import '../features/mapa/presentation/mapa_screen.dart';
import '../features/mensajes/presentation/barrio_screen.dart';
import '../features/mensajes/presentation/camino_screen.dart';
import '../features/mensajes/presentation/contacto_screen.dart';
import '../features/mensajes/presentation/conversacion_screen.dart';
import '../features/mensajes/presentation/llevar_screen.dart';
import '../features/mensajes/presentation/mensajes_screen.dart';
import '../features/moderacion/presentation/declarar_screen.dart';
import '../features/moderacion/presentation/emergencia_activa_screen.dart';
import '../features/moderacion/presentation/moderacion_screen.dart';
import '../features/moderacion/presentation/sin_permiso_screen.dart';
import '../features/onboarding/application/onboarding_providers.dart';
import '../features/onboarding/presentation/bienvenida_screen.dart';
import '../features/onboarding/presentation/consentimiento_screen.dart';
import '../features/onboarding/presentation/permiso_ubicacion_screen.dart';
import '../features/onboarding/presentation/tutorial_screen.dart';
import '../shared/widgets/ayni_ui.dart';
import 'shell.dart';

/// Tipo de publicación pedido en la ruta, o `servicio` si no es válido.
String _tipoPublicar(GoRouterState s) {
  final tipo = s.uri.queryParameters['tipo'];
  return tipos.containsKey(tipo) ? tipo! : 'servicio';
}

/// Barra inferior: Inicio | Mapa | Publicar | Perfil. Servicios, Favores, SOS
/// y Buscar persona son pantallas interiores que se abren desde Inicio.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/',
    redirect: (_, s) => redirigirPrimerUso(
      aceptado: ref.read(consentimientoProvider.notifier).vigente,
      destino: s.uri,
    ),
    routes: [
      GoRoute(path: '/bienvenida', builder: (_, _) => const BienvenidaScreen()),
      GoRoute(path: '/tutorial', builder: (_, _) => const TutorialScreen()),
      GoRoute(
        path: '/consentimiento',
        builder: (_, _) => const ConsentimientoScreen(),
      ),
      GoRoute(
        path: '/permiso-ubicacion',
        builder: (_, _) => const PermisoUbicacionScreen(),
      ),
      GoRoute(
        path: '/cuenta/verificar',
        builder: (_, _) => const VerificarCuentaScreen(),
      ),
      GoRoute(
        path: '/cuenta/ingresar',
        builder: (_, _) => const IngresoScreen(),
      ),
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
              GoRoute(
                path: '/mapa',
                builder: (_, s) => MapaScreen(
                  destino: s.uri.queryParameters['destino'],
                  grupo: s.uri.queryParameters['grupo'],
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/publicar',
                builder: (_, _) => const PublicarTipoScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/perfil', builder: (_, _) => const PerfilScreen()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/publicar/nuevo',
        builder: (_, s) => CategoriaScreen(tipo: _tipoPublicar(s)),
      ),
      GoRoute(
        path: '/publicar/nuevo/frase',
        builder: (_, s) {
          final tipo = _tipoPublicar(s);
          return tipo == 'servicio'
              ? ServicioDatosScreen(tipo: tipo)
              : PlantillaScreen(tipo: tipo);
        },
      ),
      GoRoute(
        path: '/publicar/listo/:id',
        builder: (_, s) => ResultadoScreen(
          id: s.pathParameters['id']!,
          tipo: _tipoPublicar(s),
        ),
      ),
      GoRoute(path: '/servicios', builder: (_, _) => const ServiciosScreen()),
      GoRoute(
        path: '/servicios/:oficio',
        builder: (_, s) =>
            ServiciosCategoriaScreen(oficioId: s.pathParameters['oficio']!),
      ),
      GoRoute(path: '/favores', builder: (_, _) => const FavoresScreen()),
      GoRoute(path: '/sos', builder: (_, _) => const SosInicioScreen()),
      GoRoute(path: '/sos/que-pasa', builder: (_, _) => const QuePasaScreen()),
      GoRoute(
        path: '/sos/enviando',
        builder: (_, _) => const SosEstadoScreen(),
      ),
      GoRoute(
        path: '/sos/estado/:id',
        builder: (_, s) => SosEstadoScreen(id: s.pathParameters['id']),
      ),
      GoRoute(
        path: '/sos/codigo/:id',
        builder: (_, s) => SosCodigoScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/emergencia/tablero',
        builder: (_, _) => const TableroScreen(),
      ),
      GoRoute(
        path: '/emergencia/voy/:id',
        builder: (_, s) => VasEnCaminoScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/emergencia/recursos',
        builder: (_, _) => const RecursosScreen(),
      ),
      GoRoute(
        path: '/emergencia/directorio',
        builder: (_, _) => const DirectorioScreen(),
      ),
      GoRoute(
        path: '/buscar-persona',
        builder: (_, _) => const AyniPantalla(
          lectura: 'Buscar a una persona o avisar que la encontraste.',
          banda: BandaNearby(),
          cuerpo: BuscarPersonaScreen(),
        ),
      ),
      GoRoute(
        path: '/p/:id',
        builder: (_, s) => PublicacionScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/cola', builder: (_, _) => const ColaScreen()),
      GoRoute(
        path: '/perfil/datos',
        builder: (_, _) => const EditarDatosScreen(),
      ),
      GoRoute(
        path: '/perfil/publicaciones',
        builder: (_, _) => const MisPublicacionesScreen(),
      ),
      GoRoute(path: '/ayuda', builder: (_, _) => const AyudaScreen()),
      GoRoute(path: '/cerca', builder: (_, _) => const CercaScreen()),
      // Flujo 11 · Mensajes sin internet. Las rutas fijas van antes de
      // `/mensajes/:contacto`.
      GoRoute(path: '/mensajes', builder: (_, _) => const MensajesScreen()),
      GoRoute(
        path: '/mensajes/barrio',
        builder: (_, _) => const BarrioScreen(),
      ),
      GoRoute(
        path: '/mensajes/contacto',
        builder: (_, _) => const ContactoScreen(),
      ),
      GoRoute(
        path: '/mensajes/contacto/escanear',
        builder: (_, _) => const EscanearContactoScreen(),
      ),
      GoRoute(
        path: '/mensajes/:id/camino',
        builder: (_, s) => CaminoScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/mensajes/:contacto',
        builder: (_, s) =>
            ConversacionScreen(huella: s.pathParameters['contacto']!),
      ),
      GoRoute(
        path: '/perfil/llevar-mensajes',
        builder: (_, _) => const LlevarScreen(),
      ),
      GoRoute(
        path: '/cerca/recibido/:id',
        builder: (_, s) => SosRecibidoScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/moderacion', builder: (_, _) => const ModeracionScreen()),
      GoRoute(
        path: '/moderacion/declarar',
        builder: (_, _) => const DeclararScreen(),
      ),
      GoRoute(
        path: '/moderacion/activa/:id',
        builder: (_, s) => EmergenciaActivaScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/moderacion/sin-permiso',
        builder: (_, _) => const SinPermisoScreen(),
      ),
      GoRoute(path: '/familia', builder: (_, _) => const MiFamiliaScreen()),
      GoRoute(path: '/familia/nuevo', builder: (_, _) => const MiembroScreen()),
      GoRoute(
        path: '/familia/contactos',
        builder: (_, _) => const ContactosHogarScreen(),
      ),
      // Reconocimiento facial (antes de /familia/:id para que no lo capture).
      GoRoute(
        path: '/familia/reconocer',
        builder: (_, _) => const ReconocerScreen(),
      ),
      GoRoute(
        path: '/familia/:id/rostro',
        builder: (_, s) =>
            RegistrarRostroScreen(miembroId: s.pathParameters['id']),
      ),
      GoRoute(
        path: '/perfil/rostro',
        builder: (_, _) => const MiRostroScreen(),
      ),
      GoRoute(
        path: '/perfil/rostro/registrar',
        builder: (_, _) => const RegistrarRostroScreen(),
      ),
      GoRoute(
        path: '/perfil/rostro/verificar',
        builder: (_, _) => const VerificarRostroScreen(),
      ),
      GoRoute(
        path: '/familia/:id',
        builder: (_, s) => FamiliarFichaScreen(
          id: s.pathParameters['id']!,
          alPerderse: confirmarPerdido,
        ),
      ),
      GoRoute(
        path: '/familia/:id/editar',
        builder: (_, s) => MiembroScreen(id: s.pathParameters['id']),
      ),
      GoRoute(
        path: '/familia/:id/reportar',
        builder: (_, s) =>
            ReportarDesaparecidoScreen(miembroId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/familia/:id/sos',
        builder: (_, s) =>
            FamiliarSosScreen(miembroId: s.pathParameters['id']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
