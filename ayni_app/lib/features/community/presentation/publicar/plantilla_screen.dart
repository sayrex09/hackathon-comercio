import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../application/publicar_borrador.dart';
import '../../domain/catalogo.dart';
import 'campos_publicar.dart';
import 'categoria_screen.dart';

/// Publicar · paso 3: elegir una frase ya escrita.
class PlantillaScreen extends ConsumerWidget {
  const PlantillaScreen({required this.tipo, super.key});

  final String tipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proveedor = borradorProvider(tipo);
    final b = ref.watch(proveedor);
    if (!b.listo) return CategoriaScreen(tipo: tipo);
    final n = ref.read(proveedor.notifier);
    final seccion = AyniTexto.seccion.copyWith(color: AyniColor.texto);
    return AyniPantalla(
      lectura: 'Paso 3 de 3. Elige una frase.',
      hijos: [
        const AyniProgreso(paso: 3),
        Text('Elige una frase', style: seccion),
        if (b.conRechazo) AvisoRechazo(tipo: tipo),
        AyniLista(
          hijos: [
            for (final (i, frase) in b.tema!.plantillas.indexed)
              AyniFila(
                key: Key('plantilla-$i'),
                icono: Icono.message,
                titulo: frase,
                tono: frase == b.plantilla ? TonoFila.elegida : TonoFila.marca,
                alTocar: () => n.elegirPlantilla(frase),
              ),
          ],
        ),
        if (b.pideCuando) ...[
          Text('¿Cuándo?', style: seccion),
          AyniGrupoSegmentos<String>(
            opciones: {
              for (final e in cuandoOpciones.entries) e.key: e.value.$1,
            },
            valor: b.cuando,
            alCambiar: n.elegirCuando,
          ),
        ],
        if (tipo == 'emergencia_reporte') ...[
          Text('¿Qué tan urgente es?', style: seccion),
          AyniGrupoSegmentos<int>(
            key: const Key('urgencia'),
            opciones: urgencias,
            valor: b.urgencia,
            alCambiar: n.elegirUrgencia,
          ),
        ],
        Text(
          notaUbicacion(tipo),
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
        CamposPropios(tipo: tipo),
      ],
      pie: [BotonPublicar(tipo: tipo)],
    );
  }
}
