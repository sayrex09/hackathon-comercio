import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import '../domain/catalogo.dart';
import 'widgets.dart';

/// Servicios (servicio + recomendación) o Cadena de favores (pide + ofrece):
/// búsqueda, filtro por categoría y publicar. Todo sobre la caché local.
class ListaPublicacionesScreen extends ConsumerStatefulWidget {
  const ListaPublicacionesScreen({
    required this.grupo,
    required this.titulo,
    super.key,
  });

  final String grupo;
  final String titulo;

  @override
  ConsumerState<ListaPublicacionesScreen> createState() => _ListaState();
}

class _ListaState extends ConsumerState<ListaPublicacionesScreen> {
  final _buscar = TextEditingController();
  String _texto = '';
  String? _categoria;

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lista = ref.watch(
      publicacionesProvider((
        grupo: widget.grupo,
        texto: _texto,
        categoria: _categoria,
      )),
    );
    final tiposGrupo = tiposDeGrupo(widget.grupo);
    final cats = <String>{for (final t in tiposGrupo) ...infoTipo(t).categorias}
        .where((c) => c != 'otro')
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: Key('publicar-${widget.grupo}'),
        onPressed: () =>
            context.push('/publicar/nuevo?tipo=${tiposGrupo.first}'),
        icon: const Icon(Icons.add),
        label: Text(widget.grupo == 'favores' ? 'Pedir u ofrecer' : 'Publicar'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            sliver: SliverList.list(
              children: [
                Text(
                  widget.titulo,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const BarraUbicacion(),
                TextField(
                  key: const Key('buscar'),
                  controller: _buscar,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Buscar (sin conexión también)',
                    border: const OutlineInputBorder(),
                    isDense: true,
                    suffixIcon: _texto.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() {
                              _buscar.clear();
                              _texto = '';
                            }),
                          ),
                  ),
                  onChanged: (s) => setState(() => _texto = s),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 56,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: const Text('Todas'),
                          selected: _categoria == null,
                          onSelected: (_) => setState(() => _categoria = null),
                        ),
                      ),
                      for (final c in cats)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            key: Key('cat-$c'),
                            label: Text(
                              '${emojiCategoria(c)} ${etiquetaCategoria(c)}',
                            ),
                            selected: _categoria == c,
                            onSelected: (s) =>
                                setState(() => _categoria = s ? c : null),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
          switch (lista) {
            AsyncData(:final value) when value.isEmpty => SliverToBoxAdapter(
              child: Vacio(
                _texto.isNotEmpty || _categoria != null
                    ? 'Sin resultados con esos filtros.'
                    : 'Aún no hay publicaciones descargadas en tu radio. '
                          'Se actualizan al tener conexión.',
              ),
            ),
            AsyncData(:final value) => SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
              sliver: SliverList.builder(
                itemCount: value.length,
                itemBuilder: (_, i) => TarjetaPublicacion(value[i]),
              ),
            ),
            AsyncError(:final error) => SliverToBoxAdapter(
              child: Vacio('No se pudo leer la caché local: $error'),
            ),
            _ => const SliverToBoxAdapter(
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ),
    );
  }
}
