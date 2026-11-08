import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_llamar_emergencias.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../auth/application/auth_providers.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/data/comunidad_repository.dart';
import '../../community/domain/catalogo.dart';
import '../../community/presentation/caso_publicacion.dart';
import 'control_nearby.dart';
import 'voy_en_camino.dart';

enum OrdenTablero { urgentes, recientes }

/// «Más urgentes» es el orden de la caché. «Más recientes» se calcula aquí
/// para que funcione sin red.
List<PublicacionVista> ordenarTablero(
  List<PublicacionVista> lista,
  OrdenTablero orden,
) => orden == OrdenTablero.urgentes
    ? lista
    : ([...lista]..sort((a, b) => b.p.creadoEn.compareTo(a.p.creadoEn)));

(String, TonoEtiqueta) _etiqueta(PublicacionLocal p) {
  if (p.categoria == 'desaparecido') {
    return ('Persona desaparecida', TonoEtiqueta.emergencia);
  }
  if (p.urgencia == 3) return ('Vida en riesgo', TonoEtiqueta.emergencia);
  if (!p.autorVerificado) return ('Sin verificar', TonoEtiqueta.aviso);
  return (etiquetaCategoria(p.categoria), TonoEtiqueta.neutral);
}

/// Tablero de ayuda: lo que piden los vecinos, guardado en el teléfono.
class TableroScreen extends ConsumerStatefulWidget {
  const TableroScreen({super.key});

  @override
  ConsumerState<TableroScreen> createState() => _TableroState();
}

class _TableroState extends ConsumerState<TableroScreen> {
  OrdenTablero _orden = OrdenTablero.urgentes;

  @override
  Widget build(BuildContext context) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final lista = ref.watch(
      publicacionesProvider((grupo: 'reportes', texto: '', categoria: null)),
    );
    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: 'Tablero de ayuda.',
      hijos: [
        const AyniTitular(titulo: 'Tablero de ayuda'),
        _EstadoEmergencia(modo),
        AyniGrupoSegmentos<OrdenTablero>(
          opciones: const {
            OrdenTablero.urgentes: 'Más urgentes',
            OrdenTablero.recientes: 'Más recientes',
          },
          valor: _orden,
          alCambiar: (o) => setState(() => _orden = o),
        ),
        ...switch (lista) {
          AsyncData(:final value) when value.isEmpty => const [
            AyniVacio(
              'Nadie ha pedido ayuda en tu radio, según lo descargado.',
            ),
          ],
          AsyncData(:final value) => [
            for (final v in ordenarTablero(value, _orden)) _Caso(v),
          ],
          AsyncError() => const [
            AyniAviso(
              'No se pudieron leer los datos guardados.',
              tono: TonoAviso.aviso,
            ),
          ],
          _ => const [AyniCargando()],
        },
      ],
      pie: const [AyniLlamarEmergencias()],
    );
  }
}

class _EstadoEmergencia extends StatelessWidget {
  const _EstadoEmergencia(this.modo);

  final ModoOperacion modo;

  @override
  Widget build(BuildContext context) {
    final e = modo.emergencia;
    if (e == null) {
      return Text(
        modo.enLinea
            ? 'No hay emergencia declarada.'
            : 'Sin conexión: no se puede confirmar si hay una emergencia.',
        key: const Key('sin-emergencia'),
        style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
      );
    }
    // Sin red no se puede confirmar: nunca en rojo.
    return AyniEstadoEmergencia(
      modo.emergenciaSinConfirmar
          ? 'Emergencia sin confirmar: ${e.titulo}'
          : 'Emergencia activa: ${e.titulo}',
      key: const Key('emergencia-activa'),
      color: modo.emergenciaSinConfirmar
          ? AyniColor.textoSec
          : AyniColor.emergencia,
    );
  }
}

class _Caso extends ConsumerWidget {
  const _Caso(this.v);

  final PublicacionVista v;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = v.p;
    final (etiqueta, tono) = _etiqueta(p);
    final moderador = ref.watch(miPerfilProvider).value?.esModerador ?? false;
    final puedeIr = !p.esMia && !p.pendiente;
    // El servidor solo entrega el contacto a quien ya respondió.
    final yaVa = puedeIr && !moderador && p.contacto != null;
    return AyniCaso(
      key: Key('caso-${p.clientId}'),
      etiqueta: etiqueta,
      tonoEtiqueta: tono,
      titulo: p.titulo,
      detalle: p.descripcion,
      pie: [
        distanciaAprox(v.distanciaM),
        haceCuanto(p.creadoEn),
        if (p.pendiente) 'Pendiente de envío',
      ].join(' · '),
      textoBoton: !puedeIr ? null : (yaVa ? 'Ver' : 'Voy'),
      alBoton: !puedeIr
          ? null
          : () => yaVa
                ? abrirVasEnCamino(context, p)
                : confirmarVoy(context, ref, p),
      alTocar: () => abrirPublicacion(context, v),
    );
  }
}
