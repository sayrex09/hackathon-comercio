import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/sync/sync_providers.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../application/comunidad_providers.dart';
import '../../application/publicar_borrador.dart';
import '../../data/comunidad_repository.dart';

const _queVen = {
  'favor_pide': 'pedido',
  'favor_ofrece': 'ofrecimiento',
  'servicio': 'servicio',
  'recomendacion': 'recomendación',
  'emergencia_reporte': 'pedido de ayuda',
  'emergencia_recurso': 'recurso',
};

/// Desenlace de publicar. «¡Listo!» solo aparece cuando el servidor confirmó.
class ResultadoScreen extends ConsumerStatefulWidget {
  const ResultadoScreen({required this.id, required this.tipo, super.key});

  final String id;
  final String tipo;

  @override
  ConsumerState<ResultadoScreen> createState() => _ResultadoScreenState();
}

class _ResultadoScreenState extends ConsumerState<ResultadoScreen> {
  bool _devuelto = false;

  OperacionCola? _operacion(List<OperacionCola>? cola) {
    for (final o in cola ?? const <OperacionCola>[]) {
      if (o.origen == 'outbox' && o.ref == widget.id) return o;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      colaProvider,
      (_, cola) => _devolverSiRechazada(_operacion(cola.value)),
      fireImmediately: true,
    );
  }

  /// Un rechazo se corrige en el formulario, con el dato marcado.
  void _devolverSiRechazada(OperacionCola? op) {
    if (_devuelto || op == null || !op.fallida || op.tipo != 'publicar') return;
    _devuelto = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(borradorProvider(widget.tipo).notifier).marcarRechazada(op);
      context.pushReplacement('/publicar/nuevo/frase?tipo=${widget.tipo}');
    });
  }

  void _inicio() => context.go('/');

  @override
  Widget build(BuildContext context) {
    final op = _operacion(ref.watch(colaProvider).value);
    final publicacion = ref.watch(publicacionProvider(widget.id)).value;
    final modo = ref.watch(modoProvider).value;
    final offline = modo?.offline ?? false;

    if (op == null && publicacion != null && !publicacion.pendiente) {
      return AyniPantalla(
        alVolver: _inicio,
        lectura: '¡Listo! Tu publicación ya está visible.',
        centrado: true,
        hijos: [
          AyniProtagonista(
            icono: Icono.checkCircle,
            titulo: '¡Listo!',
            texto:
                'Tus vecinos ya pueden ver tu '
                '${_queVen[widget.tipo] ?? 'publicación'}.',
          ),
        ],
        pie: [
          AyniBoton(
            'Ver mi publicación',
            key: const Key('ver-publicacion'),
            alPresionar: () => context.pushReplacement('/p/${publicacion.id}'),
          ),
          AyniBoton(
            'Volver al inicio',
            key: const Key('volver-inicio'),
            estilo: EstiloBoton.secundario,
            alPresionar: _inicio,
          ),
        ],
      );
    }

    final banda = offline ? const AyniBanda('Sin internet') : null;
    final irACola = AyniBoton(
      'Ver pendientes de envío',
      key: const Key('ver-pendientes'),
      alPresionar: () => context.pushReplacement('/cola'),
    );

    if (op != null && op.fallida) {
      return AyniPantalla(
        alVolver: _inicio,
        banda: banda,
        lectura: 'No se pudo enviar.',
        centrado: true,
        hijos: [
          AyniAviso(
            op.ultimoError ?? 'No se pudo enviar.',
            tono: TonoAviso.aviso,
          ),
        ],
        pie: [irACola],
      );
    }

    final primerIntento =
        op == null || (op.intentos == 0 && op.ultimoError == null);
    if (!offline && primerIntento) {
      return AyniPantalla(
        alVolver: _inicio,
        lectura: 'Publicando.',
        centrado: true,
        hijos: const [AyniCargando()],
      );
    }

    return AyniPantalla(
      alVolver: _inicio,
      banda: banda,
      lectura: 'Lo guardamos. Se publicará cuando vuelva la señal.',
      centrado: true,
      hijos: const [
        AyniProtagonista(
          icono: Icono.clock,
          titulo: 'Lo guardamos',
          texto:
              'Se publicará solo cuando vuelva la señal. Si cierras la app, '
              'se enviará al abrirla de nuevo.',
          enEspera: true,
        ),
      ],
      pie: [irACola],
    );
  }
}
