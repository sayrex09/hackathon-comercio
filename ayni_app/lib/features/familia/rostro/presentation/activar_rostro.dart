import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/ayni_ui.dart';
import '../application/rostro_providers.dart';

/// Muestra [hijo] solo si el reconocimiento facial está activado; si no,
/// pide el consentimiento primero («Rostro · 0 Activar»).
class PuertaRostro extends ConsumerWidget {
  const PuertaRostro({required this.hijo, super.key});

  final Widget hijo;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(rostroActivoProvider)) {
        AsyncData(value: true) => hijo,
        AsyncData() => const ActivarRostroScreen(),
        AsyncError() => const AyniPantalla(
          lectura: 'No se pudieron abrir los datos de tu familia.',
          hijos: [
            AyniAviso(
              'No se pudieron abrir los datos de tu familia. Cierra Ayni y '
              'vuelve a abrirla.',
              tono: TonoAviso.emergencia,
            ),
          ],
        ),
        _ => const AyniPantalla(lectura: 'Cargando.', hijos: [AyniCargando()]),
      };
}

class ActivarRostroScreen extends ConsumerStatefulWidget {
  const ActivarRostroScreen({super.key});

  @override
  ConsumerState<ActivarRostroScreen> createState() => _ActivarState();
}

class _ActivarState extends ConsumerState<ActivarRostroScreen> {
  bool _acepto = false;
  bool _activando = false;

  Future<void> _activar() async {
    setState(() => _activando = true);
    try {
      final repo = await ref.read(rostrosRepositorioProvider.future);
      await repo.activar();
      // PuertaRostro cambia sola a la pantalla pedida.
    } finally {
      if (mounted) setState(() => _activando = false);
    }
  }

  @override
  Widget build(BuildContext context) => AyniPantalla(
    lectura:
        'Reconocimiento facial. Sirve para registrar el rostro de tu familia y '
        'para preguntar si alguien es de tu familia. Viene apagado.',
    hijos: [
      const AyniProtagonista(
        key: Key('rostro-activar'),
        icono: Icono.shield,
        titulo: 'Reconocimiento facial',
        texto:
            'Sirve para registrar el rostro de tu familia y para preguntar '
            '«¿Es de mi familia?». Viene apagado.',
        nota:
            'Guarda 128 números por rostro, no la foto. No se sube a internet '
            'ni sale por Red cercana.',
      ),
      const AyniAviso(
        'Experimental: puede equivocarse y no distingue una foto de una '
        'persona.',
        tono: TonoAviso.aviso,
      ),
      AyniCasilla(
        'Acepto guardar rostros en este celular. Si registro a un menor, soy '
        'su madre, padre o tutor.',
        key: const Key('rostro-acepto'),
        marcada: _acepto,
        alCambiar: (v) => setState(() => _acepto = v),
      ),
    ],
    pie: [
      if (!_acepto) const AyniNota('Marca la casilla para continuar.'),
      AyniBoton(
        'Activar',
        key: const Key('rostro-activar-boton'),
        alPresionar: _acepto && !_activando ? _activar : null,
      ),
      AyniBoton(
        'Ahora no',
        estilo: EstiloBoton.secundario,
        alPresionar: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}
