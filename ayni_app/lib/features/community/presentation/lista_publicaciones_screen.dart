import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../shared/ui/componentes.dart';
import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import '../domain/catalogo.dart';
import 'widgets.dart';

/// Pantallas 2 y 3 — Servicios (servicio + recomendación) y Favores
/// (pide + ofrece): buscador, categorías en chips grandes y lo cercano,
/// ordenado por distancia. Todo sobre la caché local cifrada: funciona sin
/// conexión. Abrir = 2 toques desde Inicio; contactar, en el detalle (3).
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

  bool get _favores => widget.grupo == 'favores';
  TonoFuncion get _tono => _favores ? AyniPaleta.favores : AyniPaleta.servicios;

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
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.list(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          widget.titulo,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('ir-mapa'),
                      tooltip: 'Ver en el mapa',
                      icon: const Icon(Icons.map_outlined),
                      onPressed: () => context.go('/mapa'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _Buscador(
                  controller: _buscar,
                  pista: _favores
                      ? 'Buscar favor (ej. escalera)'
                      : 'Buscar servicio (ej. gasfitero)',
                  onChanged: (s) => setState(() => _texto = s),
                  onLimpiar: () => setState(() {
                    _buscar.clear();
                    _texto = '';
                  }),
                ),
              ],
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverList.list(
              children: [
                if (_favores)
                  Row(
                    children: [
                      Expanded(
                        child: TarjetaOpcion(
                          key: const Key('publicar-favores'),
                          titulo: 'Pedir un favor',
                          icono: Icons.add_circle_outline,
                          tono: AyniPaleta.favores,
                          onTap: () =>
                              context.push('/publicar/nuevo?tipo=favor_pide'),
                        ),
                      ),
                      const SizedBox(width: AyniMedidas.separacion),
                      Expanded(
                        child: TarjetaOpcion(
                          key: const Key('ofrecer-favor'),
                          titulo: 'Ofrecer un favor',
                          icono: Icons.volunteer_activism_outlined,
                          tono: AyniPaleta.favores,
                          onTap: () =>
                              context.push('/publicar/nuevo?tipo=favor_ofrece'),
                        ),
                      ),
                    ],
                  )
                else
                  OutlinedButton.icon(
                    key: const Key('publicar-servicios'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _tono.texto,
                      side: BorderSide(color: _tono.texto),
                    ),
                    onPressed: () =>
                        context.push('/publicar/nuevo?tipo=servicio'),
                    icon: const Icon(Icons.add_business_outlined),
                    label: const Text('Ofrecer mi servicio'),
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 56,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8, top: 4),
                        child: ChipCategoria(
                          key: const Key('cat-todas'),
                          etiqueta: 'Todas',
                          tono: _tono,
                          seleccionado: _categoria == null,
                          onTap: () => setState(() => _categoria = null),
                        ),
                      ),
                      for (final c in cats)
                        Padding(
                          padding: const EdgeInsets.only(right: 8, top: 4),
                          child: ChipCategoria(
                            key: Key('cat-$c'),
                            etiqueta: etiquetaCategoria(c),
                            emoji: emojiCategoria(c),
                            tono: _tono,
                            seleccionado: _categoria == c,
                            onTap: () => setState(
                              () => _categoria = _categoria == c ? null : c,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                TituloSeccion(
                  _favores
                      ? 'Favores en la comunidad'
                      : 'Servicios cerca de ti',
                ),
              ],
            ),
          ),
          switch (lista) {
            AsyncData(:final value) when value.isEmpty => SliverToBoxAdapter(
              child: EstadoVacio(
                _texto.isNotEmpty || _categoria != null
                    ? 'Sin resultados con esos filtros.'
                    : 'Aún no hay publicaciones descargadas en tu radio. '
                          'Se actualizan al tener conexión.',
                icono: _texto.isNotEmpty || _categoria != null
                    ? Icons.search_off
                    : Icons.inbox_outlined,
              ),
            ),
            AsyncData(:final value) => SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverList.builder(
                itemCount: value.length,
                itemBuilder: (_, i) => TarjetaPublicacion(value[i]),
              ),
            ),
            AsyncError(:final error) => SliverToBoxAdapter(
              child: EstadoVacio(
                'No se pudo leer la caché local: $error',
                icono: Icons.error_outline,
              ),
            ),
            _ => const SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: EsqueletoCarga()),
            ),
          },
        ],
      ),
    );
  }
}

/// Buscador blanco dentro del encabezado de color.
class _Buscador extends StatelessWidget {
  const _Buscador({
    required this.controller,
    required this.pista,
    required this.onChanged,
    required this.onLimpiar,
  });

  final TextEditingController controller;
  final String pista;
  final ValueChanged<String> onChanged;
  final VoidCallback onLimpiar;

  @override
  Widget build(BuildContext context) => TextField(
    key: const Key('buscar'),
    controller: controller,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search),
      hintText: pista,
      suffixIcon: controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: 'Borrar búsqueda',
              icon: const Icon(Icons.clear),
              onPressed: onLimpiar,
            ),
    ),
    onChanged: onChanged,
  );
}
