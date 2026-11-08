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

/// Pantalla 1 — Inicio. Estilo Friendly Minimalist Dashboard idéntico a la referencia visual.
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
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header superior con logo y accesos rápidos (Familia / Moderación)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _Marca(),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (esModerador)
                      IconButton(
                        key: const Key('ir-moderacion'),
                        tooltip: 'Moderación',
                        icon: const Icon(
                          Icons.admin_panel_settings_outlined,
                          color: AyniPaleta.textoSuave,
                        ),
                        onPressed: () => context.push('/moderacion'),
                      ),
                    IconButton(
                      key: const Key('ir-familia'),
                      tooltip: 'Mi familia',
                      icon: const Icon(
                        Icons.family_restroom,
                        color: AyniPaleta.textoSuave,
                      ),
                      onPressed: () => context.push('/familia'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Saludo principal
            Semantics(
              header: true,
              child: Text(
                'Hola, $nombre 👋',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: AyniPaleta.texto,
                      fontSize: 28,
                    ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Elige lo que necesitas',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AyniPaleta.textoSuave,
                    fontWeight: FontWeight.w600,
                    fontSize: 18,
                  ),
            ),
            const SizedBox(height: 16),

            // Barra combinada de estado (Conectado | Ubicación activa)
            const Center(child: _BarraEstadoCombinada()),
            const SizedBox(height: 16),

            if (emergencia)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: BotonPrincipal(
                  key: const Key('acceso-sos'),
                  tono: AyniPaleta.emergencia,
                  icono: Icons.sos,
                  etiqueta: 'Emergencia activa · Ir a SOS',
                  onPressed: () => context.go('/sos'),
                ),
              ),

            // Cuadrícula 2x2 de tarjetas principales
            const _Cuadricula(),
            const SizedBox(height: 20),

            // Estado de sincronización y sesión (con claves requeridas por tests)
            const EstadoSyncCard(),
            const _EstadoSesion(),
            const SizedBox(height: 16),

            // Secciones comunitarias adicionales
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
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/images/ayni_simbolo.png', height: 44),
        const SizedBox(width: 8),
        Text(
          'AYNI',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.2,
            color: AyniPaleta.marca.principal,
          ),
        ),
      ],
    ),
  );
}

/// Barra combinada [ Conectado | Ubicación activa ]
class _BarraEstadoCombinada extends StatelessWidget {
  const _BarraEstadoCombinada();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AyniPaleta.superficie,
        // Píldora en una línea (radio ≥ mitad del alto); si las pastillas
        // pasan a dos líneas, esquinas redondeadas que no las recortan.
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AyniPaleta.borde),
        boxShadow: AyniMedidas.sombra,
      ),
      // Wrap: con pantalla pequeña o letra al 150–200 % la ubicación baja a
      // una segunda línea en vez de desbordar. Sin separador «|»: el lector
      // de pantalla lo anunciaba como un elemento más.
      child: const Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [IndicadorConexion(), IndicadorUbicacion()],
      ),
    );
  }
}

/// Las cuatro tareas principales en cuadrícula 2x2.
class _Cuadricula extends StatelessWidget {
  const _Cuadricula();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const espacio = AyniMedidas.separacion;
        final ancho = (c.maxWidth - espacio) / 2;
        final titulo = MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: 1.3)
            .scale(22);
        final contenido = 24 + 64 + 10 + 2 * 1.1 * titulo + 8;
        final porAncho = (ancho * 0.82).clamp(130.0, 180.0);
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
                      descripcion: 'Comercios y servicios',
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
                      descripcion: 'Pedir u ofrecer favor',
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
                      titulo: 'SOS',
                      descripcion: 'Pedir ayuda ahora',
                      icono: Icons.crisis_alert,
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
                      descripcion: 'Buscar o reportar',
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

/// Sesión y rol (con clave 'estado-sesion' requerida por tests).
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
