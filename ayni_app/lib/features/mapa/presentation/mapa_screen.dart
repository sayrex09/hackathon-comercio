import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/comunidad_repository.dart';
import '../../community/domain/oficios_v4.dart';
import '../../community/presentation/widgets.dart';

/// Los tiles de OpenStreetMap necesitan red; en pruebas se desactivan.
final mapaConTilesProvider = Provider<bool>((_) => true);

Icono _iconoDe(PublicacionLocal p) {
  if (p.tipo == 'emergencia_reporte') return Icono.siren;
  if (p.tipo == 'emergencia_recurso') return Icono.droplet;
  if (p.tipo.startsWith('favor')) return Icono.heart;
  for (final o in oficios) {
    if (o.categoria == p.categoria) return o.icono;
  }
  return Icono.mapPin;
}

/// Mapa: mi ubicación, radio de búsqueda y lo guardado en el teléfono. Las
/// coordenadas son las que entregó el servidor: aproximadas (±150 m) en los
/// reportes y favores ajenos sin autorización, y el marcador lo indica. Sin
/// red no hay mapa de fondo y se muestra la lista.
class MapaScreen extends ConsumerStatefulWidget {
  const MapaScreen({this.destino, this.grupo, super.key});

  /// Publicación en la que centrar el mapa.
  final String? destino;

  /// Filtro con el que abrir.
  final String? grupo;

  @override
  ConsumerState<MapaScreen> createState() => _MapaState();
}

class _MapaState extends ConsumerState<MapaScreen> {
  final _mapa = MapController();
  late String _grupo = widget.grupo ?? 'todo';
  PublicacionVista? _sel;
  String? _destinoAplicado;

  @override
  void didUpdateWidget(MapaScreen antes) {
    super.didUpdateWidget(antes);
    final g = widget.grupo;
    if (g != null && g != antes.grupo) {
      _grupo = g;
      _sel = null;
    }
  }

  /// Centra el mapa una sola vez por destino.
  void _irADestino(PublicacionVista v) {
    if (_destinoAplicado == v.p.id) return;
    _destinoAplicado = v.p.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _mapa.move(LatLng(v.p.lat, v.p.lng), 17);
      setState(() => _sel = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lista =
        ref
            .watch(
              publicacionesProvider((
                grupo: _grupo,
                texto: '',
                categoria: null,
              )),
            )
            .value ??
        const <PublicacionVista>[];
    final sinRed = ref.watch(
      modoProvider.select((m) => m.value?.conectividad == Conectividad.sinRed),
    );
    ref.listen(ubicacionProvider.select((x) => x.ubicacion), (_, n) {
      if (!sinRed) _mapa.move(LatLng(n.lat, n.lng), _mapa.camera.zoom);
    });
    // El encabezado y la banda los pone AyniShell.
    if (!sinRed) {
      final id = widget.destino;
      final p = id == null ? null : ref.watch(publicacionProvider(id)).value;
      if (p == null) return _conMapa(lista);
      final centro = ref.watch(ubicacionProvider.select((u) => u.ubicacion));
      final v = PublicacionVista(
        p,
        distanciaM(centro.lat, centro.lng, p.lat, p.lng),
      );
      _irADestino(v);
      // Puede quedar fuera del radio o del filtro elegido.
      return _conMapa([...lista.where((x) => x.p.id != p.id), v]);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AyniEspacio.e16,
        0,
        AyniEspacio.e16,
        AyniEspacio.e16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AyniEspacio.e16,
        children: _listaGuardada(lista),
      ),
    );
  }

  List<Widget> _listaGuardada(List<PublicacionVista> lista) => [
    Text(
      'El mapa necesita internet. Te mostramos la lista guardada.',
      key: const Key('mapa-sin-internet'),
      style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
    ),
    Text(
      'Cerca de ti',
      style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
    ),
    if (lista.isEmpty)
      const AyniVacio('Aún no hay nada guardado en tu radio.')
    else
      AyniLista(
        hijos: [
          for (final v in lista)
            AyniFila(
              key: Key('mapa-fila-${v.p.id}'),
              icono: _iconoDe(v.p),
              titulo: v.p.titulo,
              detalle: [
                formatoDistancia(v.distanciaM),
                if (v.ubicacionAproximada) 'aproximado',
              ].join(' · '),
              alTocar: () => context.push('/p/${v.p.id}'),
            ),
        ],
      ),
  ];

  Widget _conMapa(List<PublicacionVista> lista) {
    final u = ref.watch(ubicacionProvider);
    final radio = ref.watch(radioProvider);
    final centro = LatLng(u.ubicacion.lat, u.ubicacion.lng);
    final conTiles = ref.watch(mapaConTilesProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AyniEspacio.e16,
        0,
        AyniEspacio.e16,
        AyniEspacio.e16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AyniEspacio.e8,
        children: [
          AyniGrupoSegmentos<int>(
            opciones: {for (final m in radiosBusqueda) m: formatoRadio(m)},
            valor: radio,
            alCambiar: (m) => ref.read(radioProvider.notifier).fijar(m),
          ),
          const BarraUbicacion(compacta: true),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: AyniEspacio.e4,
              children: [
                for (final (g, t) in const [
                  ('todo', 'Todo'),
                  ('servicios', 'Servicios'),
                  ('favores', 'Favores'),
                  ('reportes', 'SOS'),
                  ('recursos', 'Recursos'),
                ])
                  ChoiceChip(
                    key: Key('mapa-$g'),
                    label: Text(t),
                    selected: _grupo == g,
                    onSelected: (_) => setState(() {
                      _grupo = g;
                      _sel = null;
                    }),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AyniRadio.r20),
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapa,
                    options: MapOptions(
                      initialCenter: centro,
                      initialZoom: 15,
                      minZoom: 10,
                      maxZoom: 19,
                      backgroundColor: AyniColor.neutroSuave,
                      onTap: (_, _) => setState(() => _sel = null),
                    ),
                    children: [
                      if (conTiles)
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'pe.ayni.app',
                        ),
                      CircleLayer(
                        circles: [
                          CircleMarker(
                            point: centro,
                            radius: radio.toDouble(),
                            useRadiusInMeter: true,
                            color: AyniColor.primario.withValues(alpha: 0.08),
                            borderColor: AyniColor.primario,
                            borderStrokeWidth: 1,
                          ),
                          if (u.esGps && u.precisionM != null)
                            CircleMarker(
                              point: centro,
                              radius: u.precisionM!,
                              useRadiusInMeter: true,
                              color: AyniColor.primario.withValues(alpha: 0.15),
                            ),
                          for (final v in lista.where(
                            (v) => v.ubicacionAproximada,
                          ))
                            CircleMarker(
                              point: LatLng(v.p.lat, v.p.lng),
                              radius: 150,
                              useRadiusInMeter: true,
                              color: AyniColor.textoSec.withValues(alpha: 0.12),
                            ),
                        ],
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: centro,
                            width: 22,
                            height: 22,
                            child: Container(
                              key: const Key('marcador-yo'),
                              decoration: BoxDecoration(
                                color: u.esGps
                                    ? AyniColor.primario
                                    : AyniColor.textoSec,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AyniColor.superficie,
                                  width: 3,
                                ),
                              ),
                            ),
                          ),
                          for (final v in lista)
                            Marker(
                              point: LatLng(v.p.lat, v.p.lng),
                              width: 48,
                              height: 48,
                              child: GestureDetector(
                                key: Key('marcador-${v.p.id}'),
                                onTap: () => setState(() => _sel = v),
                                child: _Pin(v),
                              ),
                            ),
                        ],
                      ),
                      if (conTiles)
                        RichAttributionWidget(
                          attributions: [
                            TextSourceAttribution(
                              'OpenStreetMap',
                              onTap: () => launchUrl(
                                Uri.parse(
                                  'https://www.openstreetmap.org/copyright',
                                ),
                                mode: LaunchMode.externalApplication,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  Positioned(
                    left: AyniEspacio.e8,
                    top: AyniEspacio.e8,
                    child: Chip(
                      key: const Key('mapa-conteo'),
                      label: Text(
                        '${lista.length} en el teléfono · radio '
                        '${formatoRadio(radio)}',
                      ),
                    ),
                  ),
                  Positioned(
                    right: AyniEspacio.e8,
                    top: AyniEspacio.e8,
                    child: FloatingActionButton.small(
                      heroTag: 'centrar',
                      tooltip: 'Centrar en mí',
                      onPressed: () => _mapa.move(centro, 15),
                      child: const Icon(Icons.my_location),
                    ),
                  ),
                  if (_sel != null)
                    Positioned(
                      left: AyniEspacio.e8,
                      right: AyniEspacio.e8,
                      bottom: AyniEspacio.e8,
                      child: TarjetaPublicacion(_sel!),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin(this.v);

  final PublicacionVista v;

  @override
  Widget build(BuildContext context) {
    final sos = v.p.tipo == 'emergencia_reporte';
    return Container(
      decoration: BoxDecoration(
        color: sos ? AyniColor.emergencia : AyniColor.superficie,
        shape: BoxShape.circle,
        border: Border.all(
          color: v.ubicacionAproximada
              ? AyniColor.textoSec
              : AyniColor.primario,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: AyniIcono(
        _iconoDe(v.p),
        color: sos ? AyniColor.sobreColor : AyniColor.primario,
      ),
    );
  }
}
