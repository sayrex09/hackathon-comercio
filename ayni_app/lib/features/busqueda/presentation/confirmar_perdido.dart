import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/data/api_comunidad.dart';
import '../../community/presentation/widgets.dart';
import '../../familia/application/familia_providers.dart';
import '../../familia/data/familia_database.dart';
import '../application/busqueda_providers.dart';

/// Hoja «Se perdió». Lo que queda marcado es lo único que se publica.
Future<void> confirmarPerdido(
  BuildContext context,
  WidgetRef ref,
  Miembro m,
) async {
  final repo = await ref.read(familiaRepositorioProvider.future);
  final ficha = await repo.fichaPublicable(m.id);
  if (!context.mounted) return;
  final menor = (repo.edadDe(m) ?? 18) < 18;
  await mostrarAyniHoja<void>(
    context,
    titulo: '¿Publicar que ${m.nombre.split(' ').first} se perdió?',
    hijos: (_) => [_Contenido(miembro: m, ficha: ficha, menor: menor)],
  );
}

String _texto(CampoCompartible c, Object v) => switch (c) {
  CampoCompartible.edad => '$v años',
  CampoCompartible.estatura => 'Estatura: $v cm',
  CampoCompartible.senasParticulares => 'Señas: $v',
  CampoCompartible.ropaHabitual => 'Ropa: $v',
  CampoCompartible.lugaresFrecuentes => 'Suele estar en: $v',
  _ => '$v',
};

class _Contenido extends ConsumerStatefulWidget {
  const _Contenido({
    required this.miembro,
    required this.ficha,
    required this.menor,
  });

  final Miembro miembro;
  final Map<String, Object> ficha;
  final bool menor;

  @override
  ConsumerState<_Contenido> createState() => _ContenidoState();
}

class _ContenidoState extends ConsumerState<_Contenido> {
  late final _disponibles = [
    for (final c in CampoCompartible.values)
      if (widget.ficha[c.name] != null) c,
  ];
  // Privacidad por defecto: nada sale si la familia no lo marca (opt-in).
  final _marcados = <CampoCompartible>{};
  bool _enviando = false;

  Future<void> _publicar() async {
    setState(() => _enviando = true);
    final id = widget.miembro.id;
    final navegador = GoRouter.of(context);
    final hoja = Navigator.of(context);
    final ok = await ejecutar(
      context,
      () => ref
          .read(accionesBusquedaProvider)
          .publicar(miembroId: id, campos: _marcados),
    );
    if (!mounted) return;
    setState(() => _enviando = false);
    if (!ok) return;
    hoja.pop();
    navegador.push('/familia/$id/sos');
  }

  @override
  Widget build(BuildContext context) {
    final suave = AyniTexto.secundario.copyWith(color: AyniColor.textoSec);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AyniEspacio.e12,
      children: [
        Text('Marca lo que quieres que vean los vecinos:', style: suave),
        if (_disponibles.isEmpty)
          const AyniAviso(
            'Aún no hay datos que publicar. Agrega sus señas en Editar datos.',
            tono: TonoAviso.aviso,
          ),
        for (final c in _disponibles)
          AyniCasilla(
            _texto(c, widget.ficha[c.name]!),
            key: Key('perdido-${c.name}'),
            marcada: _marcados.contains(c),
            alCambiar: (s) => setState(() {
              s ? _marcados.add(c) : _marcados.remove(c);
            }),
          ),
        if (widget.menor)
          Text(
            'Su nombre no se publica porque es menor de edad.',
            style: suave,
          ),
        Text(
          'Los vecinos verán la zona aproximada; quienes respondan que ayudan '
          'y los moderadores, tu ubicación exacta. No se envía su foto, sus '
          'datos médicos ni tu teléfono.',
          style: suave,
        ),
        AyniBoton(
          'Sí, publicar SOS',
          key: const Key('perdido-confirmar'),
          estilo: EstiloBoton.emergencia,
          alPresionar: _marcados.isEmpty || _enviando ? null : _publicar,
        ),
        AyniBoton(
          'Cancelar',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

/// Texto de una respuesta en «Quién ayuda a buscar».
String detalleAyuda(Respuesta r) =>
    r.tipo == 'voy_en_camino' ? 'Va en camino' : 'Puede ayudar';
