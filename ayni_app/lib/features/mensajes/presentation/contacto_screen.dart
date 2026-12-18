import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/tokens.dart';
import '../../../core/nearby/nearby_communication_service.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/mensajes_providers.dart';
import '../application/motor_mensajes.dart';
import '../data/camara_qr.dart';
import '../domain/cripto_mensajes.dart';
import '../domain/sobres.dart';
import 'mensajes_widgets.dart';

/// Guarda el contacto y abre la conversación con él.
Future<void> _guardar(
  BuildContext context,
  WidgetRef ref, {
  required LlavePublica llave,
  required String nombre,
  required String via,
}) async {
  final c = await ref
      .read(motorMensajesProvider)
      .agregarContacto(llave: llave, nombre: nombre, verificadoCon: via);
  if (!context.mounted) return;
  if (c == null) {
    avisarMensajes(context, 'Ese es tu propio código.');
    return;
  }
  avisarMensajes(context, '${c.nombre} es ahora tu contacto de confianza.');
  context.pushReplacement('/mensajes/${c.huella}');
}

/// Flujo 11 · 5: agregar un contacto de confianza en persona.
class ContactoScreen extends ConsumerStatefulWidget {
  const ContactoScreen({super.key});

  @override
  ConsumerState<ContactoScreen> createState() => _ContactoScreenState();
}

class _ContactoScreenState extends ConsumerState<ContactoScreen> {
  @override
  void initState() {
    super.initState();
    // Muestra la llave a los celulares conectados: el otro la ve como
    // candidato y compara los números.
    unawaited(ref.read(motorMensajesProvider).presentarme());
  }

  Future<void> _coinciden(List<CandidatoContacto> cs) async {
    if (cs.isEmpty) {
      avisarMensajes(
        context,
        'Todavía no llega el código del otro celular. Conecten sus celulares '
        'con la red cercana y abran esta pantalla en los dos.',
      );
      return;
    }
    final c = cs.length == 1
        ? cs.single
        : await mostrarAyniHoja<CandidatoContacto>(
            context,
            titulo: '¿Con quién coinciden?',
            hijos: (hoja) => [
              AyniLista(
                hijos: [
                  for (final c in cs)
                    AyniPersona(
                      nombre: c.nombre,
                      detalle: 'Su código: ${c.llave.codigo}',
                      flecha: true,
                      alTocar: () => Navigator.of(hoja).pop(c),
                    ),
                ],
              ),
            ],
          );
    if (c == null || !mounted) return;
    await _guardar(
      context,
      ref,
      llave: c.llave,
      nombre: c.nombre,
      via: 'numeros',
    );
  }

  @override
  Widget build(BuildContext context) {
    // Al conectarse otro celular, se le muestra también la llave.
    ref.listen(estadoNearbyProvider.select((e) => e.value?.conectados ?? 0), (
      antes,
      ahora,
    ) {
      if (ahora > (antes ?? 0)) {
        unawaited(ref.read(motorMensajesProvider).presentarme());
      }
    });
    final llave = ref.watch(miLlaveProvider).value;
    final nombre = ref.watch(miNombreMensajesProvider).value ?? 'Vecino';
    final candidatos = ref.watch(candidatosProvider).value ?? const [];
    final nearby =
        ref.watch(estadoNearbyProvider).value ?? const EstadoNearby();
    return AyniPantalla(
      lectura:
          'Contacto de confianza. Junten sus celulares. Escanea el código de '
          'la otra persona o comparen los números. '
          '${llave == null ? '' : 'Tu código: ${llave.codigo}'}',
      banda: const BandaNearby(),
      hijos: [
        const AyniTitular(
          titulo: 'Contacto de confianza',
          texto:
              'Junten sus celulares. Escanea el código de la otra persona o '
              'comparen los números.',
        ),
        Container(
          padding: const EdgeInsets.all(AyniEspacio.e20),
          decoration: BoxDecoration(
            color: AyniColor.superficie,
            borderRadius: BorderRadius.circular(AyniRadio.r16),
          ),
          child: Column(
            spacing: AyniEspacio.e16,
            children: [
              if (llave == null)
                const AyniCargando()
              else ...[
                Semantics(
                  label: 'Tu código QR de contacto',
                  image: true,
                  child: QrImageView(
                    key: const Key('mi-qr'),
                    data: qrDeContacto(llave, nombre),
                    size: 196,
                    padding: EdgeInsets.zero,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AyniColor.texto,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AyniColor.texto,
                    ),
                  ),
                ),
                Text(
                  'Tu código: ${llave.codigo}',
                  key: const Key('mi-codigo'),
                  textAlign: TextAlign.center,
                  style: AyniTexto.cuerpoFuerte.copyWith(
                    color: AyniColor.texto,
                  ),
                ),
              ],
            ],
          ),
        ),
        for (final c in candidatos)
          AyniPersona(
            key: Key('candidato-${c.nombre}'),
            nombre: c.nombre,
            detalle: 'Su código: ${c.llave.codigo}',
          ),
        if (candidatos.isEmpty && nearby.conectados == 0)
          const AyniNota(
            'Para comparar números, conecten sus celulares con la red '
            'cercana. Para el código QR no hace falta.',
          ),
        const AyniNota(
          'Con tus contactos de confianza puedes escribir en privado y tus '
          'mensajes llegan antes.',
        ),
      ],
      pie: [
        AyniBoton(
          'Escanear su código',
          key: const Key('escanear-codigo'),
          alPresionar: () => context.push('/mensajes/contacto/escanear'),
        ),
        AyniBoton(
          'Los números coinciden',
          key: const Key('numeros-coinciden'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => _coinciden(candidatos),
        ),
      ],
    );
  }
}

/// Lee el código QR de la otra persona con la cámara trasera. Cada foto se
/// lee en el teléfono y se borra al instante.
class EscanearContactoScreen extends ConsumerStatefulWidget {
  const EscanearContactoScreen({super.key});

  @override
  ConsumerState<EscanearContactoScreen> createState() =>
      _EscanearContactoScreenState();
}

class _EscanearContactoScreenState
    extends ConsumerState<EscanearContactoScreen> {
  late final CamaraQr _camara = ref.read(camaraQrProvider)();
  AperturaQr? _apertura;
  bool _vivo = true;
  bool _leido = false;
  String? _aviso;

  @override
  void initState() {
    super.initState();
    unawaited(_abrir());
  }

  Future<void> _abrir() async {
    final a = await _camara.abrir();
    if (!mounted) return;
    setState(() => _apertura = a);
    if (a == AperturaQr.lista) unawaited(_buscar());
  }

  Future<void> _buscar() async {
    final pausa = ref.read(pausaQrProvider);
    final nativo = ref.read(nativoMensajesProvider);
    while (_vivo && !_leido) {
      await Future<void>.delayed(pausa);
      if (!_vivo) return;
      String? texto;
      try {
        final ruta = await _camara.tomarFoto();
        try {
          texto = await nativo.leerQr(ruta);
        } finally {
          await _camara.descartar(ruta);
        }
      } on Object {
        continue;
      }
      if (texto == null || !_vivo) continue;
      final c = leerQrContacto(texto);
      if (c == null) {
        if (mounted) {
          setState(() => _aviso = 'Ese código no es de un contacto de Ayni.');
        }
        continue;
      }
      _leido = true;
      if (mounted) await _confirmar(c);
      return;
    }
  }

  Future<void> _confirmar(ContactoLeido c) async {
    final si = await confirmarMensajes(
      context,
      titulo: '¿Agregar a ${c.nombre}?',
      texto:
          'Su código: ${c.llave.codigo}\n\nDebe ser el mismo que aparece en '
          'su celular.',
      accion: 'Agregar contacto',
      peligro: false,
    );
    if (!mounted) return;
    if (!si) {
      _leido = false;
      unawaited(_buscar());
      return;
    }
    await _guardar(context, ref, llave: c.llave, nombre: c.nombre, via: 'qr');
  }

  @override
  void dispose() {
    _vivo = false;
    unawaited(_camara.cerrar());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AyniPantalla(
    lectura:
        'Escanear su código. Apunta la cámara al código QR del otro '
        'celular.',
    hijos: [
      const AyniTitular(
        titulo: 'Escanear su código',
        texto: 'Apunta la cámara al código QR del otro celular.',
      ),
      switch (_apertura) {
        null => const AyniCargando(),
        AperturaQr.lista => ClipRRect(
          borderRadius: BorderRadius.circular(AyniRadio.r16),
          child: AspectRatio(
            aspectRatio: 1,
            child: KeyedSubtree(
              key: const Key('escaner-vista'),
              child: _camara.vista(),
            ),
          ),
        ),
        AperturaQr.sinPermiso => const AyniAviso(
          'Sin permiso de cámara no se puede leer el código. Pueden comparar '
          'los números.',
          tono: TonoAviso.aviso,
        ),
        AperturaQr.sinCamara => const AyniAviso(
          'Este celular no tiene una cámara disponible. Pueden comparar los '
          'números.',
          tono: TonoAviso.aviso,
        ),
      },
      if (_aviso != null) AyniAviso(_aviso!, tono: TonoAviso.aviso),
      const AyniNota(
        'La foto se lee en tu celular y se borra al instante. No se sube a '
        'ningún lado.',
      ),
    ],
    pie: [
      if (_apertura == AperturaQr.sinPermiso)
        AyniBoton('Abrir ajustes', alPresionar: _camara.abrirAjustes),
    ],
  );
}
