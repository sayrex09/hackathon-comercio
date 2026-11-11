import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/mensajes_providers.dart';
import '../domain/sobres.dart';
import 'mensajes_widgets.dart';

const _explicacionBarrio =
    'Mensajes públicos. Los ve quien esté cerca durante 6 horas. No '
    'compartas datos personales.';

/// Flujo 11 · 2: canal público del barrio por la red cercana.
class BarrioScreen extends ConsumerStatefulWidget {
  const BarrioScreen({super.key});

  @override
  ConsumerState<BarrioScreen> createState() => _BarrioScreenState();
}

class _BarrioScreenState extends ConsumerState<BarrioScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(ref.read(almacenMensajesProvider).marcarLeidos(barrio: true));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(barrioProvider, (_, _) {
      unawaited(ref.read(almacenMensajesProvider).marcarLeidos(barrio: true));
    });
    final mensajes = ref.watch(barrioProvider).value ?? const [];
    return AyniPantalla(
      lectura: 'Canal del barrio. $_explicacionBarrio',
      banda: const BandaNearby(),
      cuerpo: ListView(
        key: const Key('barrio-lista'),
        reverse: true,
        padding: const EdgeInsets.fromLTRB(
          AyniEspacio.e16,
          AyniEspacio.e8,
          AyniEspacio.e16,
          AyniEspacio.e16,
        ),
        children: [
          for (final m in mensajes.reversed)
            Padding(
              padding: const EdgeInsets.only(top: AyniEspacio.e8),
              child: _BurbujaBarrio(m),
            ),
          if (mensajes.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: AyniEspacio.e16),
              child: AyniVacio(
                'Todavía no llegan mensajes del barrio. Aparecen cuando hay '
                'celulares conectados cerca.',
                icono: Icono.users,
              ),
            ),
          const AyniTitular(
            key: Key('barrio-titulo'),
            titulo: 'Canal del barrio',
            texto: _explicacionBarrio,
          ),
        ],
      ),
      pie: [
        Redactor(
          clave: 'barrio',
          pista: 'Escribe al barrio',
          maximo: maxTextoBarrio,
          alEnviar: (t) => ref.read(motorMensajesProvider).enviarBarrio(t),
        ),
      ],
    );
  }
}

class _BurbujaBarrio extends ConsumerWidget {
  const _BurbujaBarrio(this.m);
  final MensajeChatFila m;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final propia = m.direccion == 'saliente';
    final String pie;
    if (propia) {
      final n =
          ref.watch(entregasProvider((id: m.id, rol: 'vecino'))).value ?? 0;
      pie = n == 0
          ? 'Esperando a alguien cerca · ${horaCorta(m.creadoEn)}'
          : 'Lo recibieron $n ${n == 1 ? 'celular' : 'celulares'} · '
                '${horaCorta(m.creadoEn)}';
    } else {
      pie = 'Red cercana · ${horaCorta(m.creadoEn)} · sin verificar';
    }
    return Burbuja(
      key: Key('barrio-${m.id}'),
      propia: propia,
      autor: propia ? null : m.autor,
      texto: m.texto,
      pie: Text(pie),
    );
  }
}
