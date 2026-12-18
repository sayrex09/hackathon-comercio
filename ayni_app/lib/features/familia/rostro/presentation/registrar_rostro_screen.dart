import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../application/familia_providers.dart';
import '../application/captura_rostro.dart';
import '../application/rostro_providers.dart';
import '../data/motor_rostro.dart';
import '../domain/analisis_rostro.dart';
import '../domain/vector_facial.dart';
import 'activar_rostro.dart';
import 'rostro_comunes.dart';

/// Registro del rostro de un familiar o, con `miembroId` nulo, el propio.
/// Toma [muestrasPorRostro] fotos seguidas y guarda solo sus vectores.
class RegistrarRostroScreen extends StatelessWidget {
  const RegistrarRostroScreen({this.miembroId, super.key});

  final String? miembroId;

  @override
  Widget build(BuildContext context) =>
      PuertaRostro(hijo: _Registro(miembroId: miembroId));
}

enum _Paso { antes, camara, listo }

class _Registro extends ConsumerStatefulWidget {
  const _Registro({required this.miembroId});

  final String? miembroId;

  @override
  ConsumerState<_Registro> createState() => _RegistroState();
}

class _RegistroState extends EstadoConCamara<_Registro> {
  _Paso _paso = _Paso.antes;
  final _registro = RegistroMuestras();
  ProblemaRostro? _problema;
  bool _capturando = false;
  bool _fallo = false;

  bool get _mio => widget.miembroId == null;

  String _nombre() {
    final id = widget.miembroId;
    if (id == null) return '';
    return primerNombre(ref.watch(miembroProvider(id)).value?.nombre ?? '');
  }

  void _abrirCamara() {
    _registro.reiniciar();
    setState(() {
      _paso = _Paso.camara;
      _problema = null;
      _fallo = false;
    });
    encender();
  }

  @override
  void alEncender() => _capturar();

  /// Fotos seguidas hasta completar las muestras o encontrar un problema.
  Future<void> _capturar() async {
    if (_capturando) return;
    _capturando = true;
    final pausa = ref.read(pausaCapturaProvider);
    try {
      while (mounted &&
          _paso == _Paso.camara &&
          etapa == EtapaCamara.lista &&
          _problema == null &&
          !_registro.completo) {
        await Future<void>.delayed(pausa);
        final c = camara;
        if (!mounted || c == null) return;
        final AnalisisRostro a;
        try {
          a = await fotografiarYAnalizar(c, motor);
        } on MotorRostroNoDisponible {
          if (mounted) setState(() => etapa = EtapaCamara.noDisponible);
          return;
        } on Object {
          // Foto fallida (cámara ocupada, app en pausa): se sigue intentando
          // solo si la cámara sigue encendida.
          if (!mounted || camara == null) return;
          setState(() => _problema = ProblemaRostro.sinVector);
          return;
        }
        if (!mounted) return;
        setState(() => _problema = _registro.agregar(a));
      }
      if (mounted && _registro.completo) await _guardar();
    } finally {
      _capturando = false;
    }
  }

  Future<void> _guardar() async {
    await apagar();
    try {
      final repo = await ref.read(rostrosRepositorioProvider.future);
      await repo.guardarMuestras(widget.miembroId, _registro.muestras);
      if (mounted) setState(() => _paso = _Paso.listo);
    } on Object {
      if (mounted) setState(() => _fallo = true);
    } finally {
      _registro.reiniciar();
    }
  }

  void _reintentar() {
    setState(() => _problema = null);
    _capturar();
  }

  void _salir() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    final nombre = _nombre();
    return switch (_paso) {
      _Paso.antes => AyniPantalla(
        lectura: _mio
            ? 'Registrar mi rostro.'
            : 'Registrar el rostro de $nombre.',
        hijos: [
          AyniProtagonista(
            key: const Key('rostro-antes'),
            icono: Icono.user,
            titulo: _mio
                ? 'Registrar mi rostro'
                : 'Registrar el rostro de $nombre',
            texto:
                'Tomaremos $muestrasPorRostro fotos seguidas. Busca buena luz, '
                'de frente, sin lentes oscuros ni gorra.',
            nota:
                'Solo guardamos números que describen el rostro, no la foto. '
                'Nunca sale de este celular.',
          ),
          const AyniAviso(
            'Es experimental: puede equivocarse.',
            tono: TonoAviso.aviso,
          ),
        ],
        pie: [
          AyniBoton(
            'Abrir cámara',
            key: const Key('rostro-abrir-camara'),
            alPresionar: _abrirCamara,
          ),
          AyniBoton(
            'Ahora no',
            estilo: EstiloBoton.secundario,
            alPresionar: _salir,
          ),
        ],
      ),
      _Paso.camara =>
        pantallaDeEtapa(alSalir: _salir) ??
            (_fallo
                ? AyniPantalla(
                    lectura: 'No se pudo guardar el rostro.',
                    centrado: true,
                    hijos: const [
                      AyniProtagonista(
                        icono: Icono.alert,
                        titulo: 'No se pudo guardar',
                        texto:
                            'Vuelve a intentarlo. No se guardó ninguna foto.',
                      ),
                    ],
                    pie: [
                      AyniBoton('Intentar de nuevo', alPresionar: _abrirCamara),
                      AyniBoton(
                        'Volver',
                        estilo: EstiloBoton.secundario,
                        alPresionar: _salir,
                      ),
                    ],
                  )
                : _pantallaCamara()),
      _Paso.listo => AyniPantalla(
        lectura: _mio
            ? 'Tu rostro quedó guardado.'
            : 'Rostro de $nombre guardado.',
        centrado: true,
        hijos: [
          AyniProtagonista(
            key: const Key('rostro-guardado'),
            icono: Icono.checkCircle,
            titulo: _mio
                ? 'Tu rostro quedó guardado'
                : 'Rostro de $nombre guardado',
            texto:
                '$muestrasPorRostro de $muestrasPorRostro muestras. Guardado '
                'solo en este celular.',
          ),
        ],
        pie: [
          AyniBoton(
            'Listo',
            key: const Key('rostro-listo'),
            alPresionar: _salir,
          ),
          AyniEnlace(
            _mio ? 'Borrar mi rostro' : 'Borrar su rostro',
            key: const Key('rostro-borrar-recien'),
            color: AyniColor.emergencia,
            alTocar: () async {
              await borrarRostro(
                context,
                ref,
                miembroId: widget.miembroId,
                nombre: nombre,
              );
              if (!context.mounted) return;
              if ((ref.read(muestrasRostroProvider(widget.miembroId)).value ??
                      0) ==
                  0) {
                _salir();
              }
            },
          ),
        ],
      ),
    };
  }

  Widget _pantallaCamara() {
    final p = _problema;
    final hechas = _registro.cantidad;
    return AyniPantalla(
      lectura: p == null
          ? 'Cámara. Muestra ${hechas + 1} de $muestrasPorRostro. Pon la cara '
                'dentro del óvalo.'
          : '${p.titulo}. ${p.consejo}',
      hijos: [
        AyniProgreso(
          paso: (hechas + (p == null ? 1 : 0)).clamp(1, muestrasPorRostro),
          total: muestrasPorRostro,
          unidad: 'Muestra',
        ),
        recuadroCamara(
          estado:
              p?.titulo ??
              (hechas > 0 ? 'Rostro detectado' : 'Buscando el rostro…'),
          guia: 'Pon la cara dentro del óvalo',
          problema: p != null,
        ),
        if (p != null)
          Text(
            p.consejo,
            key: const Key('rostro-consejo'),
            textAlign: TextAlign.center,
            style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
          ),
      ],
      pie: [
        if (p != null)
          AyniBoton(
            'Intentar de nuevo',
            key: const Key('rostro-reintentar'),
            alPresionar: _reintentar,
          ),
        AyniBoton(
          'Cancelar',
          key: const Key('rostro-cancelar'),
          estilo: EstiloBoton.secundario,
          alPresionar: () {
            unawaited(apagar());
            _registro.reiniciar();
            setState(() {
              _paso = _Paso.antes;
              _problema = null;
            });
          },
        ),
      ],
    );
  }
}
