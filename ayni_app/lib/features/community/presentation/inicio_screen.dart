import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/ui/componentes.dart';
import '../../../shared/ui/indicadores.dart';
import '../../auth/application/auth_providers.dart';
import 'estado_sync_card.dart';
import 'widgets.dart';

/// Pantalla 1 — Inicio. Arriba, lo mínimo: logo, saludo, conexión y
/// ubicación, y las cuatro tareas en una cuadrícula 2 × 2 que entra sin
/// desplazarse. Debajo (deslizando) quedan el estado de envíos, la sesión y
/// lo cercano guardado en el teléfono.
class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    final emergencia = ref.watch(
      modoProvider.select((m) => m.value?.emergenciaDeclarada ?? false),
    );
    final esModerador = perfil.value?.esModerador ?? false;
    final nombre = _primerNombre(perfil.value?.nombre);

    return RefreshIndicator(
      onRefresh: () => ref.read(syncEngineProvider).sincronizar(forzar: true),
      // Scroll no perezoso: Inicio es corta y acotada (secciones de máximo
      // 3 ítems) y así el estado de envíos y la sesión siempre existen para
      // el lector de pantalla aunque estén bajo la cuadrícula.
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('ir-familia'),
                  tooltip: 'Mi familia',
                  icon: const Icon(Icons.family_restroom),
                  onPressed: () => context.push('/familia'),
                ),
                if (esModerador)
                  IconButton(
                    key: const Key('ir-moderacion'),
                    tooltip: 'Moderación',
                    icon: const Icon(Icons.admin_panel_settings_outlined),
                    onPressed: () => context.push('/moderacion'),
                  ),
                const Spacer(),
                const Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: IndicadorConexion(),
                  ),
                ),
              ],
            ),
            const _Marca(),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text(
                'Hola, $nombre 👋',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '¿Qué necesitas hoy?',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge
                  ?.copyWith(color: AyniPaleta.textoSuave),
            ),
            const SizedBox(height: 8),
            const Center(child: IndicadorUbicacion()),
            const SizedBox(height: 16),
            if (emergencia)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: BotonPrincipal(
                  key: const Key('acceso-sos'),
                  tono: AyniPaleta.emergencia,
                  icono: Icons.sos,
                  etiqueta: 'Emergencia activa · Ir a SOS',
                  onPressed: () => context.go('/sos'),
                ),
              ),
            const _Cuadricula(),
            const SizedBox(height: 24),
            const TituloSeccion('Tu actividad'),
            const EstadoSyncCard(),
            const _EstadoSesion(),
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
      ),
    );
  }

  static String _primerNombre(String? nombre) {
    final n = nombre?.trim() ?? '';
    if (n.isEmpty || n.toLowerCase() == 'vecino') return 'vecino';
    return n.split(RegExp(r'\s+')).first;
  }
}

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'AYNI',
    excludeSemantics: true,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/images/ayni_simbolo.png', height: 48),
        const SizedBox(width: 8),
        Text(
          'AYNI',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
            color: AyniPaleta.marca.principal,
          ),
        ),
      ],
    ),
  );
}

/// Las cuatro tareas principales. La altura se ajusta al ancho para que la
/// cuadrícula quepa sin desplazarse en un teléfono habitual (320–430 px).
class _Cuadricula extends StatelessWidget {
  const _Cuadricula();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const espacio = AyniMedidas.separacion;
        final ancho = (c.maxWidth - espacio) / 2;
        // Alto mínimo = contenido real de TarjetaAccion: padding 24 +
        // ícono 64 + separación 10 + 2 líneas del título (22 px × escala,
        // acotada a 1,3 como en la tarjeta) + holgura. Así con letra grande
        // en 320 dp no se desborda; en un teléfono común manda el ancho.
        final titulo = MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: 1.3)
            .scale(22);
        final contenido = 24 + 64 + 10 + 2 * 1.1 * titulo + 8;
        final porAncho = (ancho * 0.82).clamp(124.0, 176.0);
        final alto = porAncho > contenido ? porAncho : contenido;
        Widget tarjeta(Widget t) => SizedBox(height: alto, child: t);
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: tarjeta(
                    TarjetaAccion(
                      key: const Key('card-servicios'),
                      titulo: 'Servicios',
                      descripcion: 'Comercios y servicios cerca de ti',
                      icono: Icons.storefront,
                      tono: AyniPaleta.servicios,
                      onTap: () => context.go('/servicios'),
                    ),
                  ),
                ),
                const SizedBox(width: espacio),
                Expanded(
                  child: tarjeta(
                    TarjetaAccion(
                      key: const Key('card-favores'),
                      titulo: 'Favores',
                      descripcion: 'Pedir u ofrecer un favor',
                      icono: Icons.volunteer_activism,
                      tono: AyniPaleta.favores,
                      onTap: () => context.go('/favores'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: espacio),
            Row(
              children: [
                Expanded(
                  child: tarjeta(
                    TarjetaAccion(
                      key: const Key('card-sos'),
                      titulo: 'Emergencia (SOS)',
                      descripcion: 'Pedir ayuda ahora',
                      icono: Icons
                          .crisis_alert, // alerta (no hay sirena en Material)
                      tono: AyniPaleta.emergencia,
                      onTap: () => context.go('/sos'),
                    ),
                  ),
                ),
                const SizedBox(width: espacio),
                Expanded(
                  child: tarjeta(
                    TarjetaAccion(
                      key: const Key('card-buscar'),
                      titulo: 'Buscar persona',
                      descripcion: 'Buscar o avisar que encontraste a alguien',
                      icono: Icons.person_search,
                      tono: AyniPaleta.buscar,
                      onTap: () => context.go('/buscar-persona'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

/// Sesión y rol (vecino anónimo, cuenta verificada o sin servidor).
class _EstadoSesion extends ConsumerWidget {
  const _EstadoSesion();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    final perfil = ref.watch(miPerfilProvider);
    return Card(
      child: ListTile(
        key: const Key('estado-sesion'),
        leading: Icon(
          Icons.verified_user_outlined,
          color: AyniPaleta.marca.principal,
        ),
        // Riverpod reintenta solo los providers fallidos: durante el
        // reintento el estado es "cargando" pero conserva el error, por eso
        // se consulta hasError antes que el tipo.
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
      ),
    );
  }
}
