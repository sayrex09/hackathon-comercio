import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/location/geo.dart';
import '../core/sync/modo.dart';
import '../core/sync/sync_providers.dart';
import '../features/emergencia/presentation/control_nearby.dart';
import '../shared/widgets/ayni_ui.dart';
import 'tokens.dart';

/// Bandas independientes sobre el encabezado: emergencia (la declara el
/// servidor), conectividad y Nearby.
class AyniBandasEstado extends ConsumerWidget {
  const AyniBandasEstado({this.enlazarSos = true, super.key});

  /// Falso en la propia pantalla de SOS, donde la banda ya no lleva a ninguna
  /// parte.
  final bool enlazarSos;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final emergencia = modo.emergencia;
    final estilo = AyniTexto.secundarioFuerte.copyWith(
      color: AyniColor.sobreColor,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (emergencia != null)
          Material(
            key: const Key('banda-emergencia'),
            color: AyniColor.emergencia,
            child: InkWell(
              onTap: enlazarSos ? () => context.push('/sos') : null,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AyniEspacio.e24,
                  AyniEspacio.e16,
                  AyniEspacio.e24,
                  AyniEspacio.e8,
                ),
                child: Row(
                  spacing: AyniEspacio.e8,
                  children: [
                    const AyniIcono(Icono.alert, color: AyniColor.sobreColor),
                    Expanded(
                      child: Text(
                        'EMERGENCIA: ${emergencia.titulo}',
                        style: estilo,
                      ),
                    ),
                    if (enlazarSos) Text('SOS ›', style: estilo),
                  ],
                ),
              ),
            ),
          ),
        if (modo.offline)
          AyniBanda(
            key: const Key('banda-offline'),
            'Sin conexión · lo que hagas se guarda cifrado en el teléfono'
            '${modo.ultimoContacto == null ? '' : ' · último contacto ${haceCuanto(modo.ultimoContacto!)}'}',
          ),
        // Nearby: invitación sin internet / en emergencia, y estado mientras
        // esté encendido. Debajo de la banda de emergencia: el SOS va primero.
        const BandaNearby(),
      ],
    );
  }
}
