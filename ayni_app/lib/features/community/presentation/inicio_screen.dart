import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_providers.dart';
import 'estado_sync_card.dart';

class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sesion = ref.watch(sesionProvider);
    final perfil = ref.watch(miPerfilProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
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
          ),
        ),
        const SizedBox(height: 8),
        const EstadoSyncCard(),
        const SizedBox(height: 8),
        const MisPublicacionesLocales(),
        const SizedBox(height: 16),
        Text(
          'El feed de publicaciones cercanas se migra en la Fase 2 '
          '(paridad con la PWA).',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}
