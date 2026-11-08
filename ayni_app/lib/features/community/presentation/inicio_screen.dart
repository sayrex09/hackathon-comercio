import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../auth/application/auth_providers.dart';
import 'estado_sync_card.dart';
import 'widgets.dart';

/// Inicio (port de `src/app/page.tsx`): estado de sesión y de envíos, y
/// lo cercano guardado en el teléfono: pedidos de ayuda, servicios y
/// favores. Todo se lee de la base cifrada; con red se refresca solo.
class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    final perfil = ref.watch(miPerfilProvider);
    final emergencia = ref.watch(
      modoProvider.select((m) => m.value?.emergenciaDeclarada ?? false),
    );
    return RefreshIndicator(
      onRefresh: () => ref.read(syncEngineProvider).sincronizar(forzar: true),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AyniEspacio.e16,
          0,
          AyniEspacio.e16,
          AyniEspacio.e16,
        ),
        children: [
          AyniMosaicoSos(
            key: Key(emergencia ? 'acceso-sos' : 'ir-sos'),
            titulo: emergencia ? 'Pedir ayuda (SOS)' : 'Emergencia (SOS)',
            detalle: 'Pide ayuda a tus vecinos',
            alTocar: () => context.push('/sos'),
          ),
          const SizedBox(height: AyniEspacio.e24),
          AyniLista(
            hijos: [
              AyniFila(
                key: const Key('ir-servicios'),
                icono: Icono.wrench,
                titulo: 'Servicios',
                detalle: 'Vecinos que ofrecen su oficio',
                alTocar: () => context.push('/servicios'),
              ),
              AyniFila(
                key: const Key('ir-favores'),
                icono: Icono.heart,
                titulo: 'Favores',
                detalle: 'Pide u ofrece una mano',
                alTocar: () => context.push('/favores'),
              ),
              AyniFila(
                key: const Key('ir-familia'),
                icono: Icono.users,
                titulo: 'Mi familia',
                detalle: 'Los tuyos, en este teléfono',
                alTocar: () => context.push('/familia'),
              ),
            ],
          ),
          const SizedBox(height: AyniEspacio.e24),
          Card(
            child: ListTile(
              key: const Key('estado-sesion'),
              leading: const Icon(Icons.verified_user_outlined),
              // Riverpod reintenta solo los providers fallidos: durante el
              // reintento el estado es "cargando" pero conserva el error,
              // por eso se consulta hasError antes que el tipo.
              title: Text(
                sesion.hasError && !sesion.hasValue
                    ? 'Sin sesión (sin conexión con el servidor)'
                    : switch (sesion.value) {
                        final s? =>
                          s.anonima ? 'Sesión anónima' : 'Cuenta verificada',
                        null => 'Conectando…',
                      },
              ),
              subtitle: Text(
                perfil.hasError && !perfil.hasValue
                    ? 'No se pudo cargar tu perfil'
                    : switch (perfil.value) {
                        final p? => 'Hola, ${p.nombre} · rol: ${p.rol}',
                        null => '',
                      },
              ),
              trailing: (perfil.value?.esModerador ?? false)
                  ? IconButton(
                      key: const Key('ir-moderacion'),
                      tooltip: 'Moderación',
                      icon: const Icon(Icons.admin_panel_settings_outlined),
                      onPressed: () => context.push('/moderacion'),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          const EstadoSyncCard(),
          const SizedBox(height: 8),
          const BarraUbicacion(),
          const SizedBox(height: 8),
          const SeccionPublicaciones(
            titulo: '🆘 Piden ayuda cerca',
            grupo: 'reportes',
            verTodo: '/sos',
            vacio: 'Nadie pide ayuda cerca (según lo descargado).',
          ),
          const SeccionPublicaciones(
            titulo: '🔧 Servicios cerca',
            grupo: 'servicios',
            verTodo: '/servicios',
          ),
          const SeccionPublicaciones(
            titulo: '🤝 Favores',
            grupo: 'favores',
            verTodo: '/favores',
          ),
          const SizedBox(height: 8),
          const MisPublicacionesLocales(),
        ],
      ),
    );
  }
}
