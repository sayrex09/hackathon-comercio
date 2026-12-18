import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/tokens.dart';
import '../../../../core/db/ayni_database.dart';
import '../../../../shared/widgets/ayni_llamar_emergencias.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../../auth/application/auth_providers.dart';
import '../../../community/application/comunidad_providers.dart';
import '../../../community/domain/catalogo.dart';
import '../../../community/presentation/widgets.dart';
import '../../application/sos_en_curso.dart';
import '../control_nearby.dart';
import 'sms_respaldo.dart';

/// SOS · paso 1. D1: se mantiene la pulsación de 3 s, con alternativa para
/// quien no puede sostenerla y acción directa para TalkBack.
class SosInicioScreen extends ConsumerStatefulWidget {
  const SosInicioScreen({super.key});

  @override
  ConsumerState<SosInicioScreen> createState() => _SosInicioScreenState();
}

class _SosInicioScreenState extends ConsumerState<SosInicioScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _carga = AnimationController(
    vsync: this,
    duration: const Duration(seconds: segundosPulsacionSos),
  )..addStatusListener(_alCompletar);

  /// La pulsación ya llegó a los 3 s: al soltar no hay nada que corregir.
  bool _completada = false;

  @override
  void dispose() {
    _carga.dispose();
    super.dispose();
  }

  void _alCompletar(AnimationStatus s) {
    if (s != AnimationStatus.completed) return;
    _completada = true;
    _carga.value = 0;
    _abrirCategorias();
  }

  bool _puede() {
    if (ref.read(sesionProvider).value != null) return true;
    avisar(context, mensajeSinSesion);
    return false;
  }

  void _abrirCategorias() {
    if (!mounted || !_puede()) return;
    context.push('/sos/que-pasa');
  }

  Future<void> _sinMantener() async {
    if (!_puede()) return;
    final ok = await mostrarAyniHoja<bool>(
      context,
      titulo: '¿Pedir ayuda a tus vecinos?',
      hijos: (hoja) => [
        Text(
          'Después eliges qué pasa y tienes 5 segundos para cancelar.',
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
        ),
        AyniBoton(
          'Sí, pedir ayuda',
          key: const Key('sos-confirmar-sin-mantener'),
          estilo: EstiloBoton.emergencia,
          alPresionar: () => Navigator.of(hoja).pop(true),
        ),
        AyniBoton(
          'No',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(hoja).pop(false),
        ),
      ],
    );
    if (ok == true) _abrirCategorias();
  }

  /// SOS propio que sigue abierto, para poder volver a él y cerrarlo.
  ReporteSosLocal? _sosAbierto() {
    final servidor = ref.watch(estadosPropiosProvider).value ?? const {};
    final limite = DateTime.now().subtract(const Duration(hours: 24));
    for (final s in ref.watch(misSosProvider).value ?? const []) {
      final abierto = switch (servidor[s.id]) {
        null || 'activa' || 'en_atencion' => true,
        _ => false,
      };
      if (s.estado != 'fallido' &&
          s.categoria != categoriaDesaparecido &&
          s.creadoEn.isAfter(limite) &&
          abierto) {
        return s;
      }
    }
    return null;
  }

  Widget _boton() => Semantics(
    button: true,
    label: 'Pedir ayuda. Mantén presionado 3 segundos',
    // TalkBack: la pulsación larga del lector abre las categorías sin que
    // haya que contar 3 segundos.
    onLongPress: _abrirCategorias,
    excludeSemantics: true,
    child: GestureDetector(
      key: const Key('boton-sos'),
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        _completada = false;
        _carga.forward(from: 0);
      },
      onTapUp: (_) {
        if (_completada) return;
        _carga.reverse();
        avisar(
          context,
          'Mantén presionado el botón 3 segundos para pedir ayuda.',
        );
      },
      onTapCancel: () => _carga.reverse(),
      child: AnimatedBuilder(animation: _carga, builder: _pintarBoton),
    ),
  );

  Widget _pintarBoton(BuildContext context, Widget? _) {
    final restan = (segundosPulsacionSos * (1 - _carga.value)).ceil();
    return Center(
      child: Container(
        width: 272,
        height: 272,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AyniColor.emergenciaSuave,
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (_carga.value > 0)
              SizedBox.square(
                dimension: 244,
                child: CircularProgressIndicator(
                  value: _carga.value,
                  strokeWidth: 12,
                  color: AyniColor.emergencia,
                ),
              ),
            Container(
              width: 216,
              height: 216,
              padding: const EdgeInsets.all(AyniEspacio.e16),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AyniColor.emergencia,
                shape: BoxShape.circle,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'SOS',
                      style: AyniTexto.protagonista.copyWith(
                        color: AyniColor.sobreColor,
                      ),
                    ),
                    Text(
                      _carga.value == 0
                          ? 'Mantén 3 segundos'
                          : 'Sigue… $restan',
                      style: AyniTexto.cuerpoFuerte.copyWith(
                        color: AyniColor.sobreColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final abierto = _sosAbierto();
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura:
          '¿Necesitas ayuda urgente? Mantén presionado el botón SOS tres '
          'segundos. Después eliges qué pasa.',
      centrado: true,
      separacion: AyniEspacio.e24,
      hijos: [
        if (abierto != null)
          AyniLista(
            hijos: [
              AyniFila(
                key: const Key('sos-abierto'),
                icono: Icono.clock,
                titulo: 'Tu SOS sigue abierto',
                detalle: 'Ver cómo va o cancelarlo',
                alTocar: () => context.push('/sos/estado/${abierto.id}'),
              ),
            ],
          ),
        Text(
          '¿Necesitas ayuda urgente?',
          textAlign: TextAlign.center,
          style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
        ),
        _boton(),
        Text(
          'Paso 1 de 2. Después eliges qué pasa.',
          textAlign: TextAlign.center,
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
        ),
        AyniEnlace(
          'No puedo mantener presionado',
          key: const Key('sos-sin-mantener'),
          alTocar: _sinMantener,
        ),
        AyniEnlace(
          'Avisar por SMS a mi familia',
          key: const Key('sms-respaldo'),
          alTocar: () => abrirSmsRespaldo(context, ref),
        ),
      ],
      pie: const [AyniLlamarEmergencias()],
    );
  }
}
