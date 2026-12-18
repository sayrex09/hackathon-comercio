import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../application/publicar_borrador.dart';
import 'campos_publicar.dart';
import 'categoria_screen.dart';

/// Publicar · paso 3 de un servicio: frase, precio y teléfono.
class ServicioDatosScreen extends ConsumerWidget {
  const ServicioDatosScreen({required this.tipo, super.key});

  final String tipo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final proveedor = borradorProvider(tipo);
    final b = ref.watch(proveedor);
    if (!b.listo) return CategoriaScreen(tipo: tipo);
    final tema = b.tema!;
    return AyniPantalla(
      lectura: 'Paso 3 de 3. Tu servicio.',
      hijos: [
        const AyniProgreso(paso: 3),
        Text(
          'Tu servicio',
          style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
        ),
        AyniLista(
          hijos: [
            for (final (i, frase) in tema.plantillas.indexed)
              AyniFila(
                key: Key('plantilla-$i'),
                icono: tema.icono,
                titulo: tema.etiqueta,
                detalle: frase,
                tono: frase == b.plantilla ? TonoFila.elegida : TonoFila.marca,
                alTocar: () =>
                    ref.read(proveedor.notifier).elegirPlantilla(frase),
              ),
          ],
        ),
        CampoBorrador(
          tipo: tipo,
          campo: CampoPublicar.precio,
          etiqueta: 'Precio (opcional)',
          pista: 'S/ 30 por visita',
          claveCampo: const Key('publicar-precio'),
        ),
        CampoBorrador(
          tipo: tipo,
          campo: CampoPublicar.contacto,
          etiqueta: 'Teléfono de contacto (opcional)',
          pista: '987 654 321',
          ayuda: 'Lo verán tus vecinos, para llamarte.',
          teclado: TextInputType.phone,
          claveCampo: const Key('publicar-contacto'),
        ),
        if (b.conRechazo) AvisoRechazo(tipo: tipo),
        CamposPropios(tipo: tipo, conContacto: false),
      ],
      pie: [BotonPublicar(tipo: tipo)],
    );
  }
}
