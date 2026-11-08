import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/comunidad_repository.dart';
import '../../community/domain/catalogo.dart';
import '../../community/presentation/widgets.dart';
import '../../../shared/ui/componentes.dart';

/// Los tiles de OpenStreetMap necesitan red; en pruebas se desactivan.
/// Sin red los marcadores (de la caché cifrada) siguen visibles sobre fondo
/// liso.
final mapaConTilesProvider = Provider<bool>((_) => true);

/// Mapa: mi ubicación (GPS real si se autorizó), radio de búsqueda y
/// marcadores de las publicaciones guardadas en el teléfono. Las coordenadas
/// de los marcadores son las que entregó el servidor: aproximadas (±150 m)
/// para reportes/favores ajenos sin autorización; el marcador lo indica.
class MapaScreen extends ConsumerStatefulWidget {
  const MapaScreen({super.key});
  @override
  ConsumerState<MapaScreen> createState() => _MapaState();
}

class _MapaState extends ConsumerState<MapaScreen> {
  final _mapa = MapController();
  String _grupo = 'todo';
  PublicacionVista? _sel;

  @override
  Widget build(BuildContext context) {
    final u = ref.watch(ubicacionProvider);
    final radio = ref.watch(radioProvider);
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
    final centro = LatLng(u.ubicacion.lat, u.ubicacion.lng);
    ref.listen(ubicacionProvider.select((x) => x.ubicacion), (_, n) {
      _mapa.move(LatLng(n.lat, n.lng), _mapa.camera.zoom);
    });
    return Column(
      children: [
        const EncabezadoSeccion(
          titulo: 'Mapa',
          icono: Icons.map_outlined,
          tono: AyniPaleta.marca,
          mostrarVolver: false,
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: BarraUbicacion(compacta: true),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              for (final (g, t) in const [
                ('todo', 'Todo'),
                ('servicios', 'Servicios'),
                ('favores', 'Favores'),
                ('reportes', 'SOS'),
                ('recursos', 'Recursos'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    key: Key('mapa-$g'),
                    label: Text(t),
                    selected: _grupo == g,
                    onSelected: (_) => setState(() {
                      _grupo = g;
                      _sel = null;
                    }),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapa,
                options: MapOptions(
                  initialCenter: centro,
                  initialZoom: 15,
                  minZoom: 10,
                  maxZoom: 19,
                  backgroundColor: const Color(0xFFE8EDE5),
                  onTap: (_, _) => setState(() => _sel = null),
                ),
                children: [
                  if (ref.watch(mapaConTilesProvider))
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
                        color: AyniColors.verde.withValues(alpha: 0.06),
                        borderColor: AyniColors.verde,
                        borderStrokeWidth: 1,
                      ),
                      if (u.esGps && u.precisionM != null)
                        CircleMarker(
                          point: centro,
                          radius: u.precisionM!,
                          useRadiusInMeter: true,
                          color: Colors.blue.withValues(alpha: 0.15),
                        ),
                      for (final v in lista.where((v) => v.ubicacionAproximada))
                        CircleMarker(
                          point: LatLng(v.p.lat, v.p.lng),
                          radius: 150,
                          useRadiusInMeter: true,
                          color: Colors.grey.withValues(alpha: 0.12),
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
                            color: u.esGps ? Colors.blue : Colors.grey,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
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
                  if (ref.watch(mapaConTilesProvider))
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
                left: 8,
                top: 8,
                child: Chip(
                  key: const Key('mapa-conteo'),
                  label: Text(
                    '${lista.length} en el teléfono · radio ${formatoRadio(radio)}',
                  ),
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: FloatingActionButton.small(
                  heroTag: 'centrar',
                  tooltip: 'Centrar en mí',
                  onPressed: () => _mapa.move(centro, 15),
                  child: const Icon(Icons.my_location),
                ),
              ),
              if (_sel != null)
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: TarjetaPublicacion(_sel!),
                ),
            ],
          ),
        ),
      ],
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
        color: sos ? AyniColors.rojo : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: v.ubicacionAproximada ? Colors.grey : AyniColors.verde,
          width: 2,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        emojiCategoria(v.p.categoria),
        style: const TextStyle(fontSize: 18),
      ),
    );
  }
}
