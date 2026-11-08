import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/comunidad_providers.dart';
import '../domain/oficios_v4.dart';
import 'caso_publicacion.dart';

/// Servicios: un oficio por tarjeta o búsqueda libre. Todo sobre la caché
/// local cifrada, así que funciona sin conexión.
class ServiciosScreen extends ConsumerStatefulWidget {
  const ServiciosScreen({super.key});

  @override
  ConsumerState<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends ConsumerState<ServiciosScreen> {
  final _buscar = TextEditingController();
  String _texto = '';

  @override
  void dispose() {
    _buscar.dispose();
    super.dispose();
  }

  List<Widget> _resultados() {
    final lista = ref.watch(
      publicacionesProvider((
        grupo: 'servicios',
        texto: _texto,
        categoria: null,
      )),
    );
    return switch (lista) {
      AsyncData(:final value) when value.isEmpty => const [
        AyniVacio('Sin resultados con esa búsqueda.'),
      ],
      AsyncData(:final value) => [for (final v in value) CasoServicio(v)],
      AsyncError() => const [
        AyniAviso(
          'No se pudieron leer los datos guardados.',
          tono: TonoAviso.aviso,
        ),
      ],
      _ => const [AyniCargando()],
    };
  }

  @override
  Widget build(BuildContext context) {
    final buscando = _texto.trim().isNotEmpty;
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: 'Servicios de tus vecinos. Toca lo que necesitas.',
      hijos: [
        const AyniTitular(titulo: 'Servicios'),
        AyniCampo(
          etiqueta: 'Buscar',
          pista: 'Ej. gasfitero',
          controlador: _buscar,
          claveCampo: const Key('buscar'),
          alCambiar: (s) => setState(() => _texto = s),
        ),
        if (buscando)
          ..._resultados()
        else ...[
          Text(
            'Toca lo que necesitas',
            style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
          ),
          const _Cuadricula(),
        ],
        AyniEnlace(
          'Ofrecer mi servicio',
          key: const Key('publicar-servicios'),
          alTocar: () => context.push('/publicar/nuevo?tipo=servicio'),
        ),
        AyniEnlace(
          'Ver en el mapa',
          key: const Key('ir-mapa'),
          alTocar: () => context.go('/mapa'),
        ),
      ],
    );
  }
}

class _Cuadricula extends StatelessWidget {
  const _Cuadricula();

  @override
  Widget build(BuildContext context) => Column(
    spacing: AyniEspacio.e12,
    children: [
      for (var i = 0; i < oficios.length; i += 2)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AyniEspacio.e12,
            children: [
              Expanded(child: _TarjetaOficio(oficios[i])),
              Expanded(
                child: i + 1 < oficios.length
                    ? _TarjetaOficio(oficios[i + 1])
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
    ],
  );
}

class _TarjetaOficio extends StatelessWidget {
  const _TarjetaOficio(this.oficio);

  final Oficio oficio;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.circular(AyniRadio.r16);
    return Semantics(
      button: true,
      child: Material(
        color: AyniColor.superficie,
        borderRadius: radio,
        child: InkWell(
          key: Key('oficio-${oficio.id}'),
          borderRadius: radio,
          onTap: () => context.push('/servicios/${oficio.id}'),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 98),
            child: Padding(
              padding: const EdgeInsets.all(AyniEspacio.e12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AyniEspacio.e8,
                children: [
                  AyniIcono(oficio.icono, color: AyniColor.primario),
                  Text(
                    oficio.etiqueta,
                    textAlign: TextAlign.center,
                    style: AyniTexto.cuerpoFuerte.copyWith(
                      color: AyniColor.texto,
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
