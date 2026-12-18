import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/db/ayni_database.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../domain/catalogo.dart';

/// Publicaciones propias guardadas en el teléfono, con su estado de envío.
class MisPublicacionesScreen extends ConsumerWidget {
  const MisPublicacionesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista =
        ref.watch(misPublicacionesProvider).value ?? const <PublicacionLocal>[];
    return AyniPantalla(
      lectura: 'Mis publicaciones. ${lista.length} en este celular.',
      hijos: [
        const AyniTitular(titulo: 'Mis publicaciones'),
        if (lista.isEmpty) ...[
          const AyniVacio(
            'Aún no has publicado nada desde este celular.',
            icono: Icono.file,
          ),
          AyniEnlace('Publicar algo', alTocar: () => context.go('/publicar')),
        ] else
          AyniLista(
            hijos: [
              for (final p in lista)
                AyniFila(
                  key: Key('pub-${p.clientId}'),
                  icono: p.pendiente ? Icono.clock : Icono.file,
                  titulo: p.titulo,
                  detalle: p.pendiente
                      ? 'Se enviará cuando haya conexión'
                      : estados[p.estado] ?? p.estado,
                  alTocar: () => context.push('/p/${p.id}'),
                ),
            ],
          ),
      ],
    );
  }
}
