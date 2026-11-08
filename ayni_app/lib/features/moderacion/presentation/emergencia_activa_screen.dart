import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/sync/api_remota.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/api_comunidad.dart';
import '../../../core/location/geo.dart';
import '../application/moderacion_providers.dart';
import 'moderacion_accion.dart';

String _plural(int n, String uno, String varios) =>
    '$n ${n == 1 ? uno : varios}';

/// Estado de una emergencia activa: los totales los da el servidor.
class EmergenciaActivaScreen extends ConsumerStatefulWidget {
  const EmergenciaActivaScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<EmergenciaActivaScreen> createState() =>
      _EmergenciaActivaScreenState();
}

class _EmergenciaActivaScreenState
    extends ConsumerState<EmergenciaActivaScreen> {
  bool _ocupado = false;

  // Provisional: el tablero propio llega en la Etapa 9.
  void _verTablero() => context.push('/emergencia/tablero');

  /// Consulta de nuevo antes de cerrar. `null` si no se pudo saber.
  Future<ResumenEmergencia?> _resumenFresco() async {
    try {
      return await ref.refresh(resumenEmergenciaProvider(widget.id).future);
    } on ErrorRemoto {
      return null;
    }
  }

  Future<void> _cerrar() async {
    setState(() => _ocupado = true);
    final resumen = await _resumenFresco();
    if (!mounted) return;
    setState(() => _ocupado = false);
    final si = await mostrarAyniHoja<bool>(
      context,
      titulo: '¿Cerrar la emergencia?',
      hijos: (hoja) => [
        Text(
          'Todos vuelven al modo normal y regresan Servicios y Favores.',
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
        ),
        if (resumen == null)
          const AyniAviso(
            'No pudimos comprobar si quedan SOS sin respuesta. Revisa el '
            'tablero antes de cerrarla.',
            tono: TonoAviso.aviso,
          )
        else if (resumen.sinRespuesta > 0)
          AyniAviso(
            'Aún hay ${resumen.sinRespuesta} SOS sin respuesta. Revisa el '
            'tablero antes de cerrarla.',
            tono: TonoAviso.aviso,
          ),
        AyniBoton(
          'Sí, cerrar emergencia',
          key: const Key('confirmar-cierre'),
          estilo: EstiloBoton.emergencia,
          alPresionar: () => Navigator.pop(hoja, true),
        ),
        AyniBoton(
          'No, mantenerla',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.pop(hoja, false),
        ),
      ],
    );
    if (si != true || !mounted) return;
    setState(() => _ocupado = true);
    final api = ref.read(apiComunidadProvider);
    final hecho = await ejecutarModeracion<bool>(context, ref, () async {
      await api.cerrarEmergencia(widget.id);
      return true;
    });
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (hecho == true) context.pop();
  }

  List<Widget> _filas(ResumenEmergencia r) => [
    AyniFila(
      icono: Icono.siren,
      tono: r.sosActivos > 0 ? TonoFila.emergencia : TonoFila.marca,
      titulo: _plural(r.sosActivos, 'SOS activo', 'SOS activos'),
      detalle: r.sinRespuesta == 0
          ? 'Ninguno sin respuesta'
          : '${r.sinRespuesta} todavía sin respuesta',
      alTocar: _verTablero,
    ),
    AyniFila(
      icono: Icono.navigation,
      titulo: '${r.enCamino} con ayuda en camino',
      detalle: 'Alguien respondió «Voy en camino»',
      alTocar: _verTablero,
    ),
    AyniFila(
      icono: Icono.users,
      titulo: _plural(r.voluntarios, 'voluntario', 'voluntarios'),
      detalle: 'Respondieron a algún SOS',
      alTocar: _verTablero,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final lista = ref.watch(emergenciasModeracionProvider);
    final emergencia = lista.value
        ?.where((e) => e.id == widget.id && e.activa)
        .firstOrNull;
    if (emergencia == null) {
      return AyniPantalla(
        lectura: 'Emergencia no disponible.',
        centrado: true,
        cuerpo: lista.isLoading ? const AyniCargando() : null,
        hijos: const [
          AyniVacio(
            'Esta emergencia ya no está activa o no se pudo cargar.',
            icono: Icono.info,
          ),
        ],
      );
    }
    final estado =
        '${emergencia.titulo} · desde las ${horaCorta(emergencia.creadoEn)}';
    final resumen = ref.watch(resumenEmergenciaProvider(widget.id));
    return AyniPantalla(
      lectura: 'Emergencia activa. $estado',
      hijos: [
        const AyniTitular(titulo: 'Emergencia activa'),
        AyniEstadoEmergencia(estado),
        Text(
          'Cómo están los vecinos',
          style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
        ),
        switch (resumen) {
          AsyncData(:final value) => AyniLista(hijos: _filas(value)),
          AsyncError() => const AyniAviso(
            'No se pudieron cargar los totales: requiere conexión.',
            tono: TonoAviso.aviso,
          ),
          _ => const AyniCargando(),
        },
      ],
      pie: [
        AyniBoton('Ver tablero de ayuda', alPresionar: _verTablero),
        AyniBoton(
          'Cerrar emergencia',
          key: Key('cerrar-${emergencia.id}'),
          estilo: EstiloBoton.emergencia,
          alPresionar: _ocupado ? null : _cerrar,
        ),
        Text(
          'Al cerrarla, vuelven Servicios y Favores.',
          textAlign: TextAlign.center,
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
      ],
    );
  }
}
