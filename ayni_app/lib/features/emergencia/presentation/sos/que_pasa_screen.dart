import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/ayni_ui.dart';
import '../../../community/domain/catalogo.dart';
import '../../application/sos_en_curso.dart';

/// Opciones de Figma. D3: se traducen a categorías que acepta el servidor y
/// lo que eligió la persona viaja como motivo.
const _principales = [
  ('sos-vida', 'Vida en riesgo', Icono.heartPulse, 'otro'),
  ('sos-herido', 'Necesito médico', Icono.heart, 'herido'),
  ('sos-derrumbe', 'Mi casa se dañó', Icono.home, 'derrumbe'),
];

/// Categorías sin opción propia en Figma; están bajo «Otra urgencia».
const _otras = {
  'atrapado': Icono.alert,
  'adulto_mayor': Icono.users,
  'sin_agua': Icono.droplet,
  'sin_alimentos': Icono.store,
  'otro': Icono.plusCircle,
};

/// SOS · paso 2: elegir qué pasa inicia los 5 s para cancelar (D1).
class QuePasaScreen extends ConsumerStatefulWidget {
  const QuePasaScreen({super.key});

  @override
  ConsumerState<QuePasaScreen> createState() => _QuePasaScreenState();
}

class _QuePasaScreenState extends ConsumerState<QuePasaScreen> {
  bool _verOtras = false;

  void _elegir(String categoria, {String? motivo}) {
    ref.read(sosEnCursoProvider.notifier).programar(categoria, motivo: motivo);
    context.pushReplacement('/sos/enviando');
  }

  @override
  Widget build(BuildContext context) => AyniPantalla(
    lectura: '¿Qué pasa? Paso 2 de 2. Luego tienes 5 segundos para cancelar.',
    hijos: [
      const AyniTitular(
        titulo: '¿Qué pasa?',
        texto: 'Paso 2 de 2. Luego tienes 5 segundos para cancelar.',
      ),
      AyniLista(
        hijos: [
          for (final (clave, etiqueta, icono, categoria) in _principales)
            AyniFila(
              key: Key(clave),
              icono: icono,
              titulo: etiqueta,
              tono: TonoFila.emergencia,
              alTocar: () => _elegir(categoria, motivo: etiqueta),
            ),
          AyniFila(
            key: const Key('sos-otra-urgencia'),
            icono: Icono.alert,
            titulo: 'Otra urgencia',
            tono: TonoFila.emergencia,
            alTocar: () => setState(() => _verOtras = !_verOtras),
          ),
          if (_verOtras)
            for (final MapEntry(key: categoria, value: icono) in _otras.entries)
              AyniFila(
                key: Key('sos-$categoria'),
                icono: icono,
                titulo: etiquetaCategoria(categoria),
                tono: TonoFila.emergencia,
                alTocar: () => _elegir(categoria),
              ),
        ],
      ),
      AyniLista(
        hijos: [
          AyniFila(
            key: const Key('sos-familiar'),
            icono: Icono.users,
            titulo: 'Se perdió un familiar',
            detalle: 'Ve a Mi familia y toca «Se perdió»',
            alTocar: () => context.push('/familia'),
          ),
        ],
      ),
    ],
    pie: [
      AyniBoton(
        'Cancelar',
        estilo: EstiloBoton.secundario,
        alPresionar: () => context.pop(),
      ),
    ],
  );
}
