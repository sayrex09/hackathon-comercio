import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../auth/application/auth_providers.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/comunidad_repository.dart';
import '../../community/presentation/widgets.dart';
import 'control_nearby.dart';

void abrirVasEnCamino(BuildContext context, PublicacionLocal p) =>
    context.push('/emergencia/voy/${p.id}');

/// «Voy»: pide confirmar, porque da acceso a la ubicación exacta. El servidor
/// rechaza las cuentas sin verificar (AY020), así que se les avisa antes.
Future<void> confirmarVoy(
  BuildContext context,
  WidgetRef ref,
  PublicacionLocal p,
) async {
  final estilo = AyniTexto.cuerpo.copyWith(color: AyniColor.texto);
  if (!ref.read(cuentaVerificadaProvider)) {
    await mostrarAyniHoja<void>(
      context,
      titulo: 'Verifica tu cuenta',
      hijos: (hoja) => [
        Text(
          'Para ir a ayudar necesitas una cuenta verificada: así tus vecinos '
          'saben quién va.',
          style: estilo,
        ),
        AyniBoton(
          'Verificar mi cuenta',
          key: const Key('voy-verificar'),
          alPresionar: () {
            Navigator.of(hoja).pop();
            context.push('/cuenta/verificar');
          },
        ),
        AyniBoton(
          'Ahora no',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(hoja).pop(),
        ),
      ],
    );
    return;
  }
  final si = await mostrarAyniHoja<bool>(
    context,
    titulo: '¿Puedes ir ahora?',
    hijos: (hoja) => [
      Text(
        'Al confirmar verás la ubicación exacta y su contacto, y quien pidió '
        'ayuda podrá ver que vas en camino.',
        style: estilo,
      ),
      AyniBoton(
        'Sí, voy ahora',
        key: const Key('voy-confirmar'),
        alPresionar: () => Navigator.of(hoja).pop(true),
      ),
      AyniBoton(
        'Ahora no puedo',
        estilo: EstiloBoton.secundario,
        alPresionar: () => Navigator.of(hoja).pop(false),
      ),
    ],
  );
  if (!(si ?? false) || !context.mounted) return;
  final ok = await ejecutar(
    context,
    () => ref.read(accionesProvider).responder(p, 'voy_en_camino'),
  );
  if (ok && context.mounted) abrirVasEnCamino(context, p);
}

String _cercania(int metros) {
  if (metros < 50) return 'Estás a pocos metros';
  final minutos = (metros / 80).ceil();
  final tiempo = minutos == 1 ? '1 min' : 'unos $minutos min';
  return 'A ${formatoDistancia(metros).substring(2)} de ti · $tiempo caminando';
}

/// Tras decir «Voy». La ubicación exacta solo se muestra cuando el servidor
/// la entrega; hasta entonces no se afirma que el aviso haya llegado.
class VasEnCaminoScreen extends ConsumerStatefulWidget {
  const VasEnCaminoScreen({required this.id, super.key});

  final String id;

  @override
  ConsumerState<VasEnCaminoScreen> createState() => _VasEnCaminoState();
}

class _VasEnCaminoState extends ConsumerState<VasEnCaminoScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(_actualizar);
  }

  Future<void> _actualizar() async {
    final motor = ref.read(syncEngineProvider);
    if (motor.modo.offline) return;
    await motor.sincronizar();
    if (!mounted) return;
    try {
      await ref.read(accionesProvider).refrescar(widget.id);
    } on AccionError {
      // Se queda con la copia guardada y sin afirmar nada.
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(modoProvider.select((m) => m.value?.enLinea ?? false), (a, b) {
      if (b && !(a ?? false)) _actualizar();
    });
    final p = ref.watch(publicacionProvider(widget.id)).value;
    if (p == null) {
      return const AyniPantalla(
        lectura: 'Este pedido ya no está guardado en el teléfono.',
        centrado: true,
        hijos: [AyniVacio('Este pedido ya no está guardado en el teléfono.')],
      );
    }
    final centro = ref.watch(ubicacionProvider.select((u) => u.ubicacion));
    final distancia = distanciaM(centro.lat, centro.lng, p.lat, p.lng);
    final exacta = !PublicacionVista(p, distancia).ubicacionAproximada;
    final titulo = exacta ? 'Vas en camino' : 'Aviso guardado';
    final texto = exacta
        ? 'Quien pidió ayuda ya puede ver que vas.'
        : 'Cuando haya conexión avisaremos que vas. La ubicación exacta '
              'aparecerá aquí al confirmarse.';
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: '$titulo. $texto ${p.titulo}. ${_cercania(distancia)}.',
      hijos: [
        AyniTitular(titulo: titulo, texto: texto),
        DecoratedBox(
          decoration: BoxDecoration(
            color: AyniColor.superficie,
            borderRadius: BorderRadius.circular(AyniRadio.r20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AyniEspacio.e16),
            child: AyniProtagonista(
              icono: Icono.mapPin,
              enEspera: !exacta,
              titulo: p.titulo,
              texto: exacta
                  ? _cercania(distancia)
                  : '${_cercania(distancia)} · zona aproximada',
            ),
          ),
        ),
        AyniEnlace(
          'Ver el pedido completo',
          key: const Key('voy-detalle'),
          alTocar: () => context.push('/p/${p.id}'),
        ),
        if (!exacta)
          AyniEnlace(
            'Ver pendientes de envío',
            key: const Key('voy-cola'),
            alTocar: () => context.push('/cola'),
          ),
      ],
      pie: [
        AyniBoton(
          'Ver en el mapa',
          key: const Key('voy-mapa'),
          alPresionar: () => context.go('/mapa?destino=${p.id}'),
        ),
        AyniBoton(
          'Llamar al 106 (SAMU)',
          key: const Key('voy-samu'),
          estilo: EstiloBoton.secundario,
          alPresionar: () =>
              ref.read(abrirEnlaceProvider)(Uri(scheme: 'tel', path: '106')),
        ),
      ],
    );
  }
}
