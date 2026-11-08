import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../application/comunidad_providers.dart';
import '../../application/publicar_borrador.dart';
import '../../domain/catalogo.dart';
import '../widgets.dart';

/// Campo de texto enlazado a un dato del borrador.
class CampoBorrador extends ConsumerStatefulWidget {
  const CampoBorrador({
    required this.tipo,
    required this.campo,
    required this.etiqueta,
    this.pista,
    this.ayuda,
    this.claveCampo,
    this.teclado,
    this.lineas = 1,
    super.key,
  });

  final String tipo;
  final CampoPublicar campo;
  final String etiqueta;
  final String? pista;
  final String? ayuda;
  final Key? claveCampo;
  final TextInputType? teclado;
  final int lineas;

  @override
  ConsumerState<CampoBorrador> createState() => _CampoBorradorState();
}

class _CampoBorradorState extends ConsumerState<CampoBorrador> {
  late final _controlador = TextEditingController(
    text: _valor(ref.read(borradorProvider(widget.tipo))),
  );

  String _valor(BorradorPublicacion b) => switch (widget.campo) {
    CampoPublicar.titulo => b.titulo,
    CampoPublicar.descripcion => b.descripcion,
    CampoPublicar.precio => b.precio,
    CampoPublicar.contacto => b.contacto,
    CampoPublicar.seleccion => '',
  };

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final proveedor = borradorProvider(widget.tipo);
    // Elegir otra frase cambia el título sin pasar por el teclado.
    ref.listen(proveedor.select(_valor), (_, valor) {
      if (_controlador.text != valor) _controlador.text = valor;
    });
    return AyniCampo(
      etiqueta: widget.etiqueta,
      controlador: _controlador,
      pista: widget.pista,
      ayuda: widget.ayuda,
      teclado: widget.teclado,
      lineas: widget.lineas,
      claveCampo: widget.claveCampo,
      error: ref.watch(proveedor.select((b) => b.errores[widget.campo])),
      alCambiar: (t) => ref.read(proveedor.notifier).escribir(widget.campo, t),
    );
  }
}

/// Título, detalle y teléfono propios. Publicar no exige escribir nada, así
/// que quedan plegados salvo que alguno tenga un error.
class CamposPropios extends ConsumerStatefulWidget {
  const CamposPropios({required this.tipo, this.conContacto = true, super.key});

  final String tipo;

  /// `false` en servicios, donde el teléfono ya está a la vista.
  final bool conContacto;

  @override
  ConsumerState<CamposPropios> createState() => _CamposPropiosState();
}

class _CamposPropiosState extends ConsumerState<CamposPropios> {
  bool _abierto = false;

  @override
  Widget build(BuildContext context) {
    final errores = ref.watch(
      borradorProvider(widget.tipo).select((b) => b.errores),
    );
    final abierto =
        _abierto ||
        errores.containsKey(CampoPublicar.titulo) ||
        errores.containsKey(CampoPublicar.descripcion) ||
        (widget.conContacto && errores.containsKey(CampoPublicar.contacto));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AyniEspacio.e12,
      children: [
        AyniEnlace(
          abierto ? 'Ocultar mi texto' : 'Cambiar o agregar texto',
          key: const Key('publicar-escribir'),
          alTocar: () => setState(() => _abierto = !abierto),
        ),
        if (abierto) ...[
          CampoBorrador(
            tipo: widget.tipo,
            campo: CampoPublicar.titulo,
            etiqueta: 'Título',
            pista: infoTipo(widget.tipo).placeholder,
            claveCampo: const Key('publicar-titulo'),
          ),
          CampoBorrador(
            tipo: widget.tipo,
            campo: CampoPublicar.descripcion,
            etiqueta: 'Detalle (opcional)',
            lineas: 3,
            claveCampo: const Key('publicar-descripcion'),
          ),
          if (widget.conContacto)
            CampoBorrador(
              tipo: widget.tipo,
              campo: CampoPublicar.contacto,
              etiqueta: 'Teléfono o WhatsApp (opcional)',
              teclado: TextInputType.phone,
              ayuda: tiposPublicos.contains(widget.tipo)
                  ? 'Lo verán tus vecinos.'
                  : 'Solo lo verán quienes ofrezcan ayuda y los moderadores.',
              claveCampo: const Key('publicar-contacto'),
            ),
          const BarraUbicacion(compacta: true),
        ],
      ],
    );
  }
}

/// Aviso cuando el servidor rechazó el envío anterior.
class AvisoRechazo extends ConsumerWidget {
  const AvisoRechazo({required this.tipo, super.key});

  final String tipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AyniEspacio.e8,
    children: [
      AyniAviso(
        ref.watch(
              borradorProvider(tipo)
                  .select((b) => b.errores[CampoPublicar.seleccion]),
            ) ??
            'No pudimos publicar: corrige el dato en rojo. Lo demás se guardó.',
        key: const Key('publicar-rechazo'),
        tono: TonoAviso.emergencia,
      ),
      AyniEnlace(
        'Pedir ayuda',
        key: const Key('publicar-pedir-ayuda'),
        alTocar: () => context.push('/ayuda'),
      ),
    ],
  );
}

/// Lo que verán los vecinos, según el tipo. Los tipos públicos no ocultan
/// nada, y en los demás quien ofrece ayuda sí ve la ubicación exacta.
String notaUbicacion(String tipo) => tiposPublicos.contains(tipo)
    ? 'Tus vecinos verán la ubicación de esta publicación.'
    : 'Tus vecinos verán tu ubicación aproximada. La exacta solo la ve quien '
          'te ofrezca ayuda.';

/// «Publicar ahora»: valida, guarda en la cola y abre el resultado.
class BotonPublicar extends ConsumerStatefulWidget {
  const BotonPublicar({required this.tipo, super.key});

  final String tipo;

  @override
  ConsumerState<BotonPublicar> createState() => _BotonPublicarState();
}

class _BotonPublicarState extends ConsumerState<BotonPublicar> {
  bool _enviando = false;

  Future<void> _enviar() async {
    final notificador = ref.read(borradorProvider(widget.tipo).notifier);
    final b = ref.read(borradorProvider(widget.tipo));
    final errores = validarBorrador(b);
    if (errores.isNotEmpty) {
      notificador.marcarErrores(errores);
      return;
    }
    setState(() => _enviando = true);
    final acciones = ref.read(accionesProvider);
    String? id;
    final ok = await ejecutar(context, () async {
      id = b.tipo == 'emergencia_reporte'
          ? await acciones.sos(
              categoria: b.tema!.categoria,
              descripcion: [
                b.titulo.trim(),
                b.descripcionFinal,
              ].where((s) => s.isNotEmpty).join('. '),
              urgencia: b.urgencia,
            )
          : await acciones.publicar(
              tipo: b.tipo,
              titulo: b.titulo,
              categoria: b.tema!.categoria,
              descripcion: b.descripcionFinal,
              precioRef: b.tipo == 'servicio' ? b.precio : null,
              contacto: normalizarTelefono(b.contacto),
            );
      // Se descarta después de guardar el nuevo, para no perder ninguno.
      if (b.rechazada case final op?) {
        await ref.read(comunidadRepositorioProvider).descartar(op);
      }
    });
    if (!mounted) return;
    setState(() => _enviando = false);
    if (!ok) return;
    notificador.marcarEnviado(id!);
    context.pushReplacement('/publicar/listo/$id?tipo=${widget.tipo}');
  }

  @override
  Widget build(BuildContext context) => AyniBoton(
    'Publicar ahora',
    key: const Key('publicar-enviar'),
    alPresionar: _enviando ? null : _enviar,
  );
}
