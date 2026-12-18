import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/tokens.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../application/rostro_providers.dart';
import '../domain/vector_facial.dart';
import 'rostro_comunes.dart';

/// Perfil → «Mi rostro»: registrar, verificar o borrar el rostro propio, y
/// apagar el reconocimiento facial de todo el celular.
class MiRostroScreen extends ConsumerStatefulWidget {
  const MiRostroScreen({super.key});

  @override
  ConsumerState<MiRostroScreen> createState() => _MiRostroState();
}

class _MiRostroState extends ConsumerState<MiRostroScreen> {
  /// Resultado de la última verificación (se olvida al salir).
  bool? _coincide;

  Future<void> _verificar() async {
    setState(() => _coincide = null);
    final r = await context.push<bool>('/perfil/rostro/verificar');
    if (mounted && r != null) setState(() => _coincide = r);
  }

  @override
  Widget build(BuildContext context) {
    final activo = ref.watch(rostroActivoProvider).value ?? false;
    final muestras = ref.watch(muestrasRostroProvider(null)).value ?? 0;
    final registrado = activo && muestras > 0;
    return AyniPantalla(
      lectura: registrado
          ? 'Mi rostro. Registrado con $muestras muestras.'
          : 'Mi rostro. Aún no registras tu rostro.',
      hijos: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AyniEspacio.e12,
          children: [
            Text(
              'Mi rostro',
              style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
            ),
            const AyniEtiqueta('Experimental'),
          ],
        ),
        AyniLista(
          hijos: [
            if (registrado)
              AyniFila(
                key: const Key('mi-rostro-registrado'),
                icono: Icono.user,
                titulo: 'Registrado con $muestras muestras',
                detalle: 'Solo en este celular · funciona sin internet',
                flecha: false,
              )
            else
              const AyniFila(
                key: Key('mi-rostro-sin-registrar'),
                icono: Icono.user,
                titulo: 'Aún no registras tu rostro',
                detalle:
                    'Tomaremos $muestrasPorRostro fotos. Se guarda solo en '
                    'este celular.',
                flecha: false,
              ),
          ],
        ),
        if (registrado && _coincide != null)
          AyniAviso(
            _coincide!
                ? 'Eres tú.'
                : 'No coincide. Prueba con más luz, de frente y sin lentes '
                      'oscuros.',
            key: const Key('mi-rostro-resultado'),
            tono: _coincide! ? TonoAviso.exito : TonoAviso.aviso,
          ),
        Text(
          'Todavía no sirve para entrar a tu cuenta ni para dar vistos buenos.',
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
      ],
      pie: [
        if (registrado) ...[
          AyniBoton(
            'Verificar que soy yo',
            key: const Key('mi-rostro-verificar'),
            alPresionar: _verificar,
          ),
          AyniEnlace(
            'Borrar mi rostro',
            key: const Key('mi-rostro-borrar'),
            color: AyniColor.emergencia,
            alTocar: () async {
              await borrarRostro(context, ref, miembroId: null);
              if (mounted) setState(() => _coincide = null);
            },
          ),
        ] else
          AyniBoton(
            'Registrar mi rostro',
            key: const Key('mi-rostro-registrar'),
            alPresionar: () => context.push('/perfil/rostro/registrar'),
          ),
        if (activo)
          AyniEnlace(
            'Desactivar y borrar todos los rostros',
            key: const Key('rostro-desactivar'),
            color: AyniColor.emergencia,
            alTocar: () async {
              if (await desactivarRostro(context, ref) && mounted) {
                setState(() => _coincide = null);
              }
            },
          ),
      ],
    );
  }
}
