import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../application/rostro_providers.dart';
import '../data/camara_rostro.dart';
import '../data/motor_rostro.dart';

/// «Mateo» de «Mateo Quispe».
String primerNombre(String nombre) {
  final t = nombre.trim();
  final i = t.indexOf(' ');
  return i < 0 ? t : t.substring(0, i);
}

enum EtapaCamara {
  apagada,
  preparando,
  lista,
  sinPermiso,
  sinCamara,
  noDisponible,
}

/// Pantalla con cámara frontal: carga el motor, pide permiso, enciende la
/// cámara y la apaga al salir o al pasar la app a segundo plano.
abstract class EstadoConCamara<T extends ConsumerStatefulWidget>
    extends ConsumerState<T>
    with WidgetsBindingObserver {
  CamaraRostro? _camara;
  EtapaCamara etapa = EtapaCamara.apagada;
  bool _fueAAjustes = false;
  bool _pausada = false;
  int _turno = 0;

  CamaraRostro? get camara => _camara;
  MotorRostro get motor => ref.read(motorRostroProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _turno++;
    final c = _camara;
    _camara = null;
    c?.cerrar();
    super.dispose();
  }

  /// Llamado cuando la cámara queda lista.
  void alEncender() {}

  Future<void> encender() async {
    final turno = ++_turno;
    setState(() => etapa = EtapaCamara.preparando);
    try {
      await motor.preparar();
    } on MotorRostroNoDisponible {
      if (mounted && turno == _turno) {
        setState(() => etapa = EtapaCamara.noDisponible);
      }
      return;
    }
    if (!mounted || turno != _turno) return;
    final c = ref.read(camaraRostroProvider)();
    final r = await c.abrir();
    if (!mounted || turno != _turno) {
      await c.cerrar();
      return;
    }
    if (r != AperturaCamara.lista) {
      await c.cerrar();
      setState(
        () => etapa = r == AperturaCamara.sinPermiso
            ? EtapaCamara.sinPermiso
            : EtapaCamara.sinCamara,
      );
      return;
    }
    _camara = c;
    setState(() => etapa = EtapaCamara.lista);
    alEncender();
  }

  Future<void> apagar() async {
    _turno++;
    final c = _camara;
    _camara = null;
    if (mounted) setState(() => etapa = EtapaCamara.apagada);
    await c?.cerrar();
  }

  Future<void> abrirAjustes() async {
    _fueAAjustes = true;
    await ref.read(camaraRostroProvider)().abrirAjustes();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused && etapa == EtapaCamara.lista) {
      _pausada = true;
      apagar();
    } else if (state == AppLifecycleState.resumed) {
      // Volvió de los ajustes del sistema o de otra app: reintenta.
      if (_pausada || (_fueAAjustes && etapa == EtapaCamara.sinPermiso)) {
        _pausada = false;
        _fueAAjustes = false;
        encender();
      }
    }
  }

  /// Pantallas de cámara que no dependen de lo que se esté haciendo: sin
  /// permiso, sin motor o sin cámara. `null` en las demás etapas.
  AyniPantalla? pantallaDeEtapa({
    required VoidCallback alSalir,
  }) => switch (etapa) {
    EtapaCamara.sinPermiso => AyniPantalla(
      lectura: 'Ayni no puede usar la cámara.',
      centrado: true,
      hijos: const [
        AyniProtagonista(
          key: Key('rostro-sin-permiso'),
          icono: Icono.camera,
          titulo: 'Ayni no puede usar la cámara',
          texto:
              'Permite la cámara en los ajustes del celular. Solo se usa '
              'mientras esta pantalla está abierta.',
        ),
      ],
      pie: [
        AyniBoton(
          'Abrir ajustes',
          key: const Key('rostro-abrir-ajustes'),
          alPresionar: abrirAjustes,
        ),
        AyniBoton(
          'Ahora no',
          estilo: EstiloBoton.secundario,
          alPresionar: alSalir,
        ),
      ],
    ),
    EtapaCamara.noDisponible || EtapaCamara.sinCamara => AyniPantalla(
      lectura: 'No se pudo preparar el reconocimiento.',
      centrado: true,
      hijos: [
        AyniProtagonista(
          key: const Key('rostro-no-disponible'),
          icono: Icono.alert,
          titulo: 'No se pudo preparar el reconocimiento',
          texto: etapa == EtapaCamara.sinCamara
              ? 'No encontramos una cámara que Ayni pueda usar. Mi familia y '
                    '«Se perdió» siguen funcionando sin rostro.'
              : 'Puede faltar memoria en el celular. Mi familia y «Se '
                    'perdió» siguen funcionando sin rostro.',
        ),
      ],
      pie: [
        AyniBoton(
          'Intentar de nuevo',
          key: const Key('rostro-reintentar-motor'),
          alPresionar: encender,
        ),
        AyniBoton(
          'Volver',
          estilo: EstiloBoton.secundario,
          alPresionar: alSalir,
        ),
      ],
    ),
    _ => null,
  };

  /// Vista previa con el óvalo; mientras prepara, un indicador.
  Widget recuadroCamara({
    required String estado,
    required String guia,
    bool problema = false,
  }) => RecuadroCamara(
    vista: etapa == EtapaCamara.lista ? _camara?.vista() : null,
    estado: etapa == EtapaCamara.lista || problema
        ? estado
        : 'Preparando el reconocimiento…',
    guia: etapa == EtapaCamara.lista || problema
        ? guia
        : 'La primera vez tarda unos segundos.',
    problema: problema,
  );
}

/// Recuadro oscuro con la vista previa, un óvalo guía y el estado debajo.
class RecuadroCamara extends StatelessWidget {
  const RecuadroCamara({
    required this.vista,
    required this.estado,
    required this.guia,
    this.problema = false,
    super.key,
  });

  /// `null` mientras la cámara se enciende.
  final Widget? vista;
  final String estado;
  final String guia;
  final bool problema;

  @override
  Widget build(BuildContext context) {
    final borde = problema ? AyniColor.emergencia : AyniColor.sobreColor;
    return Semantics(
      liveRegion: true,
      label: '$estado. $guia',
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AyniRadio.r20),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: ColoredBox(
              color: AyniColor.texto,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (vista != null)
                    vista!
                  else
                    const Center(
                      child: CircularProgressIndicator(
                        color: AyniColor.sobreColor,
                      ),
                    ),
                  // Óvalo guía.
                  Align(
                    alignment: const Alignment(0, -0.25),
                    child: FractionallySizedBox(
                      widthFactor: 0.62,
                      heightFactor: 0.6,
                      child: DecoratedBox(
                        decoration: ShapeDecoration(
                          shape: OvalBorder(
                            side: BorderSide(color: borde, width: 4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AyniEspacio.e16),
                      color: AyniColor.texto.withValues(alpha: 0.72),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AyniEspacio.e4,
                        children: [
                          Text(
                            estado,
                            key: const Key('rostro-estado'),
                            textAlign: TextAlign.center,
                            style: AyniTexto.cuerpoFuerte.copyWith(
                              color: AyniColor.sobreColor,
                            ),
                          ),
                          Text(
                            guia,
                            textAlign: TextAlign.center,
                            style: AyniTexto.secundario.copyWith(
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
          ),
        ),
      ),
    );
  }
}

/// Hoja de confirmación del reconocimiento facial (borrar o desactivar).
Future<bool> confirmarRostro(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String confirmar,
}) async =>
    await mostrarAyniHoja<bool>(
      context,
      titulo: titulo,
      hijos: (hoja) => [
        Text(texto, style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto)),
        AyniBoton(
          confirmar,
          key: const Key('confirmar-rostro'),
          estilo: EstiloBoton.emergencia,
          alPresionar: () => Navigator.of(hoja).pop(true),
        ),
        AyniBoton(
          'Cancelar',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(hoja).pop(false),
        ),
      ],
    ) ??
    false;

/// «¿Borrar el rostro de Mateo?» o, sin [nombre], el propio.
Future<void> borrarRostro(
  BuildContext context,
  WidgetRef ref, {
  required String? miembroId,
  String? nombre,
}) async {
  final n = ref.read(muestrasRostroProvider(miembroId)).value ?? 0;
  final muestras = n == 1 ? 'su muestra' : 'sus $n muestras';
  final si = await confirmarRostro(
    context,
    titulo: miembroId == null
        ? '¿Borrar tu rostro?'
        : '¿Borrar el rostro de ${primerNombre(nombre ?? '')}?',
    texto: miembroId == null
        ? 'Se borran tus muestras de este celular. Puedes registrarte otra '
              'vez cuando quieras.'
        : 'Se borran $muestras de este celular. Su ficha y «Se perdió» '
              'siguen igual. Puedes registrarlo otra vez cuando quieras.',
    confirmar: miembroId == null
        ? 'Sí, borrar mi rostro'
        : 'Sí, borrar su rostro',
  );
  if (!si) return;
  final repo = await ref.read(rostrosRepositorioProvider.future);
  await repo.borrarMuestras(miembroId);
}

/// Apaga el reconocimiento y borra todos los rostros del celular.
Future<bool> desactivarRostro(BuildContext context, WidgetRef ref) async {
  final si = await confirmarRostro(
    context,
    titulo: '¿Desactivar el reconocimiento facial?',
    texto:
        'Se borran de este celular los rostros de toda tu familia y el tuyo. '
        'Las fichas y «Se perdió» siguen igual.',
    confirmar: 'Sí, desactivar y borrar',
  );
  if (!si) return false;
  final repo = await ref.read(rostrosRepositorioProvider.future);
  await repo.desactivar();
  return true;
}
