import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../auth/application/auth_providers.dart';
import '../../community/data/api_comunidad.dart';
import '../../community/presentation/widgets.dart';
import '../application/moderacion_providers.dart';
import 'sin_permiso_screen.dart';

/// Panel de moderación. Requiere conexión. El rol sale de la RPC `mi_perfil`,
/// y `declarar_emergencia`, `cerrar_emergencia` y `resumen_emergencia` lo
/// vuelven a comprobar: ocultar el panel es solo comodidad.
class ModeracionScreen extends ConsumerWidget {
  const ModeracionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(miPerfilProvider)) {
        AsyncData(value: final p?) when p.esModerador => _Panel(p.nombre),
        AsyncData() => const SinPermisoScreen(),
        AsyncError() => const AyniPantalla(
          lectura: 'No se pudo verificar tu rol.',
          centrado: true,
          hijos: [
            AyniVacio(
              'No se pudo verificar tu rol con el servidor. La moderación '
              'requiere conexión.',
              icono: Icono.wifiOff,
            ),
          ],
        ),
        _ => const AyniPantalla(
          lectura: 'Cargando tu rol.',
          cuerpo: AyniCargando(),
        ),
      };
}

class _Panel extends ConsumerWidget {
  const _Panel(this.nombre);

  final String nombre;

  static const _nota =
      'Si se cae el internet no se declara ninguna emergencia: solo la '
      'moderación puede hacerlo.';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(emergenciasModeracionProvider);
    final activas = [...?lista.value?.where((e) => e.activa)];
    final cerradas = [...?lista.value?.where((e) => !e.activa)];
    return AyniPantalla(
      lectura: 'Panel de moderación. $_nota',
      hijos: [
        AyniTitular(
          titulo: 'Panel de moderación',
          texto: '$nombre · Moderación',
        ),
        switch (lista) {
          AsyncData() when activas.isEmpty => const AyniAviso(
            'Zona normal, sin emergencia.',
            tono: TonoAviso.exito,
          ),
          AsyncData() => AyniLista(
            hijos: [
              for (final e in activas)
                AyniFila(
                  key: Key('em-${e.id}'),
                  icono: Icono.siren,
                  tono: TonoFila.emergencia,
                  titulo: e.titulo,
                  detalle: 'Activa · desde las ${horaCorta(e.creadoEn)}',
                  alTocar: () => context.push('/moderacion/activa/${e.id}'),
                ),
            ],
          ),
          AsyncError() => const AyniAviso(
            'No se pudo cargar la lista de emergencias: requiere conexión.',
            tono: TonoAviso.aviso,
          ),
          _ => const AyniCargando(),
        },
        AyniMosaicoSos(
          key: const Key('ir-declarar'),
          titulo: 'Declarar emergencia',
          detalle: 'Toda la zona pasa a Modo Emergencia',
          alTocar: () => context.push('/moderacion/declarar'),
        ),
        Text(
          _nota,
          style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
        ),
        if (cerradas.isNotEmpty) ...[
          Text(
            'Anteriores',
            style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
          ),
          AyniLista(hijos: [for (final e in cerradas) _FilaCerrada(e)]),
        ],
      ],
    );
  }
}

class _FilaCerrada extends StatelessWidget {
  const _FilaCerrada(this.e);

  final EmergenciaResumen e;

  @override
  Widget build(BuildContext context) => AyniFila(
    key: Key('em-${e.id}'),
    icono: Icono.clock,
    titulo: e.titulo,
    detalle: 'Cerrada · ${formatoRadio(e.radioM)} · ${haceCuanto(e.creadoEn)}',
    flecha: false,
  );
}
