import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../application/publicar_borrador.dart';
import '../../domain/plantillas.dart';

/// Publicar · paso 2: de qué se trata.
class CategoriaScreen extends ConsumerWidget {
  const CategoriaScreen({required this.tipo, super.key});

  final String tipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = ref.watch(borradorProvider(tipo));
    final elegido = b.listo ? b.tema!.id : null;
    return AyniPantalla(
      lectura: 'Paso 2 de 3. ¿De qué se trata?',
      hijos: [
        const AyniProgreso(paso: 2),
        Text(
          '¿De qué se trata?',
          style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
        ),
        AyniLista(
          hijos: [
            for (final t in temasDe(tipo))
              AyniFila(
                key: Key('categoria-${t.id}'),
                icono: t.icono,
                titulo: t.etiqueta,
                detalle: t.detalle,
                tono: t.id == elegido ? TonoFila.elegida : TonoFila.marca,
                alTocar: () {
                  ref.read(borradorProvider(tipo).notifier).elegirTema(t);
                  context.push('/publicar/nuevo/frase?tipo=$tipo');
                },
              ),
          ],
        ),
      ],
    );
  }
}
