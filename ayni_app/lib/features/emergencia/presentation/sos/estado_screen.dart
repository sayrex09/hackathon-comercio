import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/tokens.dart';
import '../../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../../core/db/ayni_database.dart';
import '../../../../core/location/geo.dart';
import '../../../../core/nearby/nearby_providers.dart';
import '../../../../core/sync/sync_providers.dart';
import '../../../../shared/widgets/ayni_llamar_emergencias.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../../community/application/comunidad_providers.dart';
import '../../../community/domain/catalogo.dart';
import '../../../community/presentation/widgets.dart';
import '../../application/sos_en_curso.dart';
import '../cerca_screen.dart';

void _anunciar(BuildContext context, String texto) =>
    SemanticsService.sendAnnouncement(
      View.of(context),
      texto,
      TextDirection.ltr,
    );

/// SOS · pantalla que acompaña todo el envío. Sin [id] es la cuenta atrás; con
/// [id] sigue un SOS guardado. Solo afirma lo que el servidor confirmó.
class SosEstadoScreen extends StatelessWidget {
  const SosEstadoScreen({this.id, super.key});

  final String? id;

  @override
  Widget build(BuildContext context) =>
      id == null ? const _CuentaAtras() : _Seguimiento(id: id!);
}

class _CuentaAtras extends ConsumerStatefulWidget {
  const _CuentaAtras();

  @override
  ConsumerState<_CuentaAtras> createState() => _CuentaAtrasState();
}

class _CuentaAtrasState extends ConsumerState<_CuentaAtras> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(sosEnCursoProvider) == null) {
        context.go('/sos');
      } else {
        _anunciar(
          context,
          'Tu SOS se enviará en $segundosParaCancelar segundos. '
          'Puedes cancelarlo.',
        );
      }
    });
  }

  void _salir() => context.canPop() ? context.pop() : context.go('/sos');

  @override
  Widget build(BuildContext context) {
    ref.listen(sosEnCursoProvider, (_, ahora) {
      if (ahora == null) {
        _salir();
      } else if (ahora.fase == FaseSos.guardado && ahora.id != null) {
        _anunciar(context, 'SOS guardado en este teléfono.');
        context.pushReplacement('/sos/estado/${ahora.id}');
      }
    });
    final s = ref.watch(sosEnCursoProvider);
    if (s == null) return const Scaffold();
    final n = ref.read(sosEnCursoProvider.notifier);
    final motivo = s.motivo ?? etiquetaCategoria(s.categoria);
    final esperando = s.fase == FaseSos.esperando;
    final titulo = switch (s.fase) {
      FaseSos.esperando => 'Se enviará en ${s.segundos} s',
      FaseSos.error => 'No se pudo guardar',
      _ => 'Guardando tu SOS…',
    };
    // Volver durante la cuenta atrás es desistir: si no, el SOS saldría sin
    // que quede a la vista cómo cancelarlo.
    return PopScope(
      canPop: !esperando,
      onPopInvokedWithResult: (hecho, _) {
        if (!hecho && esperando) n.cancelar();
      },
      child: AyniPantalla(
        key: const Key('sos-en-curso'),
        alVolver: esperando ? n.cancelar : null,
        lectura: '$titulo. $motivo. Puedes cancelarlo.',
        centrado: true,
        hijos: [
          AyniProtagonista(
            key: const Key('sos-cuenta-atras'),
            icono: Icono.clock,
            titulo: titulo,
            texto: '$motivo · ${horaCorta(DateTime.now())}',
            enEspera: true,
          ),
          if (s.fase == FaseSos.error)
            AyniAviso(
              s.mensaje ?? 'Inténtalo de nuevo.',
              tono: TonoAviso.emergencia,
            )
          else
            const AyniAviso('Todavía no se ha enviado: puedes cancelarlo.'),
        ],
        pie: [
          const AyniLlamarEmergencias(),
          if (esperando) ...[
            AyniBoton(
              'Cancelar SOS',
              key: const Key('sos-cancelar'),
              estilo: EstiloBoton.secundario,
              alPresionar: n.cancelar,
            ),
            AyniEnlace(
              'Enviar ya',
              key: const Key('sos-enviar-ya'),
              alTocar: n.enviarYa,
            ),
          ],
        ],
      ),
    );
  }
}

class _Seguimiento extends ConsumerWidget {
  const _Seguimiento({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(misSosProvider);
    final modo = ref.watch(modoProvider).value;
    ReporteSosLocal? s;
    for (final x in lista.value ?? const <ReporteSosLocal>[]) {
      if (x.id == id) s = x;
    }
    ref.listen(misSosProvider, (antes, ahora) {
      bool enviado(AsyncValue<List<ReporteSosLocal>>? l) =>
          l?.value?.any((x) => x.id == id && x.estado == 'enviado') ?? false;
      if (!enviado(antes) && enviado(ahora)) {
        _anunciar(context, 'El servidor confirmó tu SOS.');
      }
    });
    void inicio() => context.go('/');
    if (s == null) {
      return AyniPantalla(
        alVolver: inicio,
        lectura: 'Este SOS ya no está en tu celular.',
        centrado: true,
        hijos: [
          if (lista.isLoading)
            const AyniCargando()
          else
            const AyniVacio('Este SOS ya no está en tu celular.'),
        ],
      );
    }
    final banda = (modo?.offline ?? false)
        ? const AyniBanda('Sin internet')
        : null;
    return switch (s.estado) {
      'enviado' => _Confirmado(s: s, alVolver: inicio),
      'fallido' => _NoEnviado(
        s: s,
        alVolver: inicio,
        banda: banda,
        fallo: true,
      ),
      _ when modo?.offline ?? false => _NoEnviado(
        s: s,
        alVolver: inicio,
        banda: banda,
        fallo: false,
      ),
      _ => _EnCola(s: s, alVolver: inicio),
    };
  }
}

String _motivo(ReporteSosLocal s) =>
    s.descripcion ?? etiquetaCategoria(s.categoria);

/// Retira un SOS que aún no llegó al servidor.
Future<void> _retirar(
  BuildContext context,
  WidgetRef ref,
  ReporteSosLocal s,
) async {
  final retirado = await ref.read(accionesProvider).retirarSos(s.id);
  if (!context.mounted) return;
  if (retirado) {
    avisar(context, 'SOS cancelado. No se envió a nadie.');
    context.go('/');
  } else {
    avisar(context, 'Ya se estaba enviando. Espera la confirmación.');
  }
}

/// Segundo de los cuatro estados del SOS (guardado en el celular → recibido
/// por un celular cercano → recibido por el servidor → atendido). Solo cuenta
/// celulares cuya app Ayni respondió que lo guardó (ACK), no bytes enviados,
/// y aclara que eso NO es el servidor ni una persona atendiendo.
class _AvisoCercano extends ConsumerWidget {
  const _AvisoCercano(this.sosId);

  final String sosId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final salientes = ref.watch(salientesNearbyProvider).value ?? const [];
    final propio = salientes.where((x) => x.mensaje.reporteSosId == sosId);
    if (propio.isEmpty) return const SizedBox.shrink();
    final n = propio.first.confirmados;
    return AyniAviso(
      key: const Key('sos-cercano'),
      n == 0
          ? 'Compartido con la red cercana. Aún ningún celular confirmó que '
                'lo recibió.'
          : 'Lo recibi${n == 1 ? 'ó 1 celular cercano' : 'eron $n celulares '
                          'cercanos'} con Ayni. Todavía no llegó al servidor: nadie lo '
                'está atendiendo aún.',
    );
  }
}

/// Guardado y con conexión: esperando la confirmación del servidor.
class _EnCola extends ConsumerWidget {
  const _EnCola({required this.s, required this.alVolver});

  final ReporteSosLocal s;
  final VoidCallback alVolver;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AyniPantalla(
    alVolver: alVolver,
    lectura: 'Enviando tu SOS. Está guardado en tu celular.',
    centrado: true,
    hijos: [
      AyniProtagonista(
        icono: Icono.clock,
        titulo: 'Enviando tu SOS…',
        texto: '${_motivo(s)} · ${horaCorta(s.creadoEn)}',
        enEspera: true,
      ),
      const AyniAviso(
        'Guardado en tu celular. Aquí verás cuando el servidor lo confirme.',
      ),
      _AvisoCercano(s.id),
    ],
    pie: [
      const AyniLlamarEmergencias(),
      AyniBoton(
        'Cancelar SOS',
        key: const Key('sos-retirar'),
        estilo: EstiloBoton.secundario,
        alPresionar: () => _retirar(context, ref, s),
      ),
    ],
  );
}

/// Sin internet, o rechazado: sigue en el celular y se ofrecen otras vías.
class _NoEnviado extends ConsumerWidget {
  const _NoEnviado({
    required this.s,
    required this.alVolver,
    required this.banda,
    required this.fallo,
  });

  final ReporteSosLocal s;
  final VoidCallback alVolver;
  final Widget? banda;
  final bool fallo;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AyniPantalla(
    alVolver: alVolver,
    banda: banda,
    lectura: fallo
        ? 'No se pudo enviar tu SOS. Envíalo por otra vía.'
        : 'Tu SOS está guardado. Se enviará cuando vuelva la señal. Envíalo '
              'ahora por otra vía.',
    hijos: [
      AyniProtagonista(
        icono: fallo ? Icono.alert : Icono.clock,
        titulo: fallo ? 'No se pudo enviar' : 'Tu SOS está guardado',
        texto: fallo
            ? 'Revisa el error y reintenta.'
            : 'Se enviará solo cuando vuelva la señal.',
        enEspera: true,
      ),
      _AvisoCercano(s.id),
      if (fallo)
        AyniEnlace(
          'Ver error',
          key: const Key('sos-ver-error'),
          alTocar: () => context.push('/cola'),
        ),
      Text(
        'Envíalo ahora por otra vía',
        style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
      ),
      AyniLista(
        hijos: [
          AyniFila(
            key: Key('compartir-cerca-${s.id}'),
            icono: Icono.users,
            titulo: 'Red cercana',
            detalle: 'A los celulares conectados cerca de ti',
            alTocar: () async {
              if (await confirmarCompartirSos(context, ref, s) &&
                  context.mounted) {
                await context.push('/cerca');
              }
            },
          ),
          AyniFila(
            key: const Key('sos-codigo-sms'),
            icono: Icono.message,
            titulo: 'Por mensaje (SMS)',
            detalle: 'Un mensaje ya escrito con tu SOS',
            alTocar: () => context.push('/sos/codigo/${s.id}'),
          ),
          AyniFila(
            key: const Key('sos-codigo-qr'),
            icono: Icono.qrCode,
            titulo: 'Mostrar código QR',
            detalle: 'Otro vecino lo escanea',
            alTocar: () => context.push('/sos/codigo/${s.id}'),
          ),
        ],
      ),
      if (!fallo)
        AyniEnlace(
          'Cancelar SOS',
          key: const Key('sos-retirar'),
          alTocar: () => _retirar(context, ref, s),
        ),
    ],
    pie: [
      AyniLista(
        hijos: [
          AyniFila(
            key: const Key('sos-llamar-105'),
            icono: Icono.phone,
            titulo: 'Llamar al 105',
            detalle: 'Policía',
            tono: TonoFila.emergencia,
            alTocar: () =>
                ref.read(abrirEnlaceProvider)(Uri(scheme: 'tel', path: '105')),
          ),
        ],
      ),
    ],
  );
}

/// El servidor lo recibió. No se dice que alguien lo vio: no lo sabemos.
class _Confirmado extends ConsumerStatefulWidget {
  const _Confirmado({required this.s, required this.alVolver});

  final ReporteSosLocal s;
  final VoidCallback alVolver;

  @override
  ConsumerState<_Confirmado> createState() => _ConfirmadoState();
}

class _ConfirmadoState extends ConsumerState<_Confirmado> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Quien responde aparece sin tener que salir y volver.
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      final publicacion = widget.s.publicacionId;
      if (publicacion != null) ref.invalidate(respuestasProvider(publicacion));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _aSalvo(String publicacion) async {
    final ok = await mostrarAyniHoja<bool>(
      context,
      titulo: '¿Ya estás a salvo?',
      hijos: (hoja) => [
        Text(
          'Tu SOS se cerrará y dejará de pedir ayuda a tus vecinos.',
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
        ),
        AyniBoton(
          'Sí, cancelar mi SOS',
          key: const Key('sos-a-salvo-confirmar'),
          alPresionar: () => Navigator.of(hoja).pop(true),
        ),
        AyniBoton(
          'Seguir pidiendo ayuda',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(hoja).pop(false),
        ),
      ],
    );
    if (ok != true || !mounted) return;
    await ref.read(accionesProvider).marcarASalvo(publicacion);
    if (!mounted) return;
    avisar(context, 'Tu SOS se cerrará en cuanto llegue al servidor.');
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final publicacion = s.publicacionId;
    final hora = horaCorta(s.enviadoEn ?? s.creadoEn);
    final cerrado = switch (ref.watch(estadosPropiosProvider).value?[s.id]) {
      'resuelta' || 'cerrada' => true,
      _ => false,
    };
    final respuestas = publicacion == null
        ? null
        : ref.watch(respuestasProvider(publicacion));
    final enCamino = [
      for (final r in respuestas?.value ?? const [])
        if (r.tipo == 'voy_en_camino') r,
    ];
    return AyniPantalla(
      key: const Key('sos-confirmado'),
      alVolver: widget.alVolver,
      lectura: 'Tu SOS fue confirmado a las $hora.',
      hijos: [
        AyniProtagonista(
          icono: Icono.checkCircle,
          titulo: 'Tus vecinos ya pueden verlo',
          texto:
              'SOS confirmado a las $hora. Tu ubicación exacta solo la ven '
              'quienes respondan y los moderadores.',
        ),
        if (cerrado)
          const AyniAviso('Este SOS ya está cerrado.', tono: TonoAviso.exito)
        else ...[
          Text(
            'Quién va en camino',
            style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
          ),
          if (enCamino.isNotEmpty)
            AyniLista(
              hijos: [
                for (final r in enCamino)
                  AyniPersona(
                    nombre: r.nombre,
                    detalle: 'Va en camino · ${haceCuanto(r.creadoEn)}',
                  ),
              ],
            )
          else if (respuestas?.hasError ?? false)
            const AyniAviso('Las respuestas se consultan con conexión.')
          else
            const AyniVacio(
              'Aún nadie ha avisado que va en camino.',
              icono: Icono.users,
            ),
        ],
      ],
      pie: [
        if (!cerrado && publicacion != null)
          AyniBoton(
            'Estoy a salvo: cancelar SOS',
            key: const Key('sos-a-salvo'),
            estilo: EstiloBoton.secundario,
            alPresionar: () => _aSalvo(publicacion),
          ),
      ],
    );
  }
}
