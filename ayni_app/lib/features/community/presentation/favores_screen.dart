import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/comunidad_providers.dart';
import 'caso_publicacion.dart';

const _orden = {
  'todos': 'Todos',
  'favor_pide': 'Necesitan',
  'favor_ofrece': 'Ofrecen',
};

/// Muro de favores entre vecinos. Filtra sobre la caché local.
class FavoresScreen extends ConsumerStatefulWidget {
  const FavoresScreen({super.key});

  @override
  ConsumerState<FavoresScreen> createState() => _FavoresScreenState();
}

class _FavoresScreenState extends ConsumerState<FavoresScreen> {
  final _buscar = TextEditingController();
  String _texto = '';
  String _filtro = 'todos';

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lista = ref
        .watch(
          publicacionesProvider((
            grupo: 'favores',
            texto: _texto,
            categoria: null,
          )),
        )
        .whenData(
          (filas) => _filtro == 'todos'
              ? filas
              : filas.where((v) => v.p.tipo == _filtro).toList(),
        );
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: 'Favores entre vecinos.',
      hijos: [
        const AyniTitular(titulo: 'Favores'),
        AyniGrupoSegmentos<String>(
          opciones: _orden,
          valor: _filtro,
          alCambiar: (f) => setState(() => _filtro = f),
        ),
        AyniCampo(
          etiqueta: 'Buscar',
          pista: 'Ej. escalera',
          controlador: _buscar,
          claveCampo: const Key('buscar'),
          alCambiar: (s) => setState(() => _texto = s),
        ),
        ...switch (lista) {
          AsyncData(:final value) when value.isEmpty => [
            AyniVacio(
              _texto.isNotEmpty || _filtro != 'todos'
                  ? 'Sin resultados con esos filtros.'
                  : 'Aún no hay favores guardados en tu radio. Se actualizan '
                        'al tener conexión.',
            ),
          ],
          AsyncData(:final value) => [for (final v in value) CasoFavor(v)],
          AsyncError() => const [
            AyniAviso(
              'No se pudieron leer los datos guardados.',
              tono: TonoAviso.aviso,
            ),
          ],
          _ => const [AyniCargando()],
        },
        AyniEnlace(
          'Pedir un favor',
          key: const Key('publicar-favores'),
          alTocar: () => context.push('/publicar/nuevo?tipo=favor_pide'),
        ),
        AyniEnlace(
          'Ofrecer un favor',
          key: const Key('ofrecer-favor'),
          alTocar: () => context.push('/publicar/nuevo?tipo=favor_ofrece'),
        ),
      ],
    );
  }
}
