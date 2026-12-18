import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../shared/ui/componentes.dart';
import '../../../shared/widgets/ayni_ui.dart';

/// Pantalla 5 — Buscar persona.
///
/// La privacidad manda. Hoy la app NO tiene un canal protegido para
/// difundir búsquedas ni para reportar encuentros (el servidor solo acepta
/// servicios, favores y emergencias), así que esta pantalla:
/// - no publica nombres, fotos, datos de menores ni ubicaciones exactas;
/// - ofrece lo que sí funciona: llamar a la Policía (105) o al SAMU (106),
///   pedir ayuda por SOS sin datos personales y preparar el perfil de
///   búsqueda cifrado en «Mi familia» (se guarda en el teléfono, no se
///   envía);
/// - muestra el aviso a vecinos y los reportes de encuentro como «aún no
///   disponible», sin fingir que algo se envió.
class BuscarPersonaScreen extends ConsumerStatefulWidget {
  const BuscarPersonaScreen({super.key});

  @override
  ConsumerState<BuscarPersonaScreen> createState() => _BuscarPersonaState();
}

class _BuscarPersonaState extends ConsumerState<BuscarPersonaScreen> {
  /// null = aún no eligió; true = persona buscada; false = encontrada.
  bool? _buscada;

  Future<void> _llamar(String numero) =>
      ref.read(abrirEnlaceProvider)(Uri(scheme: 'tel', path: numero));

  @override
  Widget build(BuildContext context) {
    const tono = AyniPaleta.buscar;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              const AyniTitular(titulo: 'Buscar persona'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TarjetaOpcion(
                      key: const Key('bp-buscada'),
                      titulo: 'Persona buscada',
                      subtitulo: 'Busco a alguien',
                      icono: Icons.person_search,
                      tono: tono,
                      seleccionada: _buscada == true,
                      onTap: () => setState(() => _buscada = true),
                    ),
                  ),
                  const SizedBox(width: AyniMedidas.separacion),
                  Expanded(
                    child: TarjetaOpcion(
                      key: const Key('bp-encontrada'),
                      titulo: 'Persona encontrada',
                      subtitulo: 'Encontré a alguien',
                      icono: Icons.volunteer_activism_outlined,
                      tono: tono,
                      seleccionada: _buscada == false,
                      onTap: () => setState(() => _buscada = false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const _AvisoPrivacidad(),
              if (_buscada == true) ..._pasosBuscada(context),
              if (_buscada == false) ..._pasosEncontrada(context),
              if (_buscada == null)
                const EstadoVacio(
                  'Elige una opción para ver qué hacer.',
                  icono: Icons.touch_app_outlined,
                ),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _pasosBuscada(BuildContext context) => [
    const TituloSeccion('Qué hacer ahora'),
    _Paso(
      key: const Key('bp-llamar-105'),
      numero: 1,
      titulo: 'Denuncia la desaparición',
      detalle: 'Llama a la Policía. No llama solo: abre tu marcador.',
      icono: Icons.local_police_outlined,
      accion: 'Llamar al 105',
      onTap: () => _llamar('105'),
    ),
    _Paso(
      key: const Key('bp-perfil-familia'),
      numero: 2,
      titulo: 'Ten listo su perfil de búsqueda',
      detalle:
          'Descripción, señas y ropa, cifradas en este teléfono (Mi familia). '
          'Hoy no se envían a nadie.',
      icono: Icons.family_restroom,
      accion: 'Abrir Mi familia',
      onTap: () => context.push('/familia'),
    ),
    const _Paso(
      key: Key('bp-avisar-vecinos'),
      numero: 3,
      titulo: 'Avisar a vecinos',
      detalle:
          'Aún no disponible: necesita un canal protegido que valide cada '
          'aviso y comparta solo la zona aproximada.',
      icono: Icons.campaign_outlined,
    ),
    const TituloSeccion('Estado de búsqueda'),
    const EstadoVacio(
      'No hay búsquedas enviadas desde este teléfono.',
      icono: Icons.manage_search,
    ),
  ];

  List<Widget> _pasosEncontrada(BuildContext context) => [
    const TituloSeccion('Qué hacer ahora'),
    _Paso(
      key: const Key('bp-sos'),
      numero: 1,
      titulo: '¿Está herida o en peligro?',
      detalle:
          'Pide ayuda a tus vecinos (sin datos de la persona) o llama '
          'al SAMU 106.',
      icono: Icons.crisis_alert,
      tonoAccion: AyniPaleta.emergencia,
      accion: 'Ir a SOS',
      onTap: () => context.push('/sos'),
    ),
    _Paso(
      key: const Key('bp-encontrada-105'),
      numero: 2,
      titulo: 'Quédate en un lugar seguro y visible',
      detalle:
          'Llama a la Policía para que la identifique y avise a su familia. '
          'No publiques su foto ni su nombre.',
      icono: Icons.local_police_outlined,
      accion: 'Llamar al 105',
      onTap: () => _llamar('105'),
    ),
    const _Paso(
      key: Key('bp-reportar-encuentro'),
      numero: 3,
      titulo: 'Reportar un posible encuentro',
      detalle:
          'Aún no disponible: el reporte irá por un canal protegido, con '
          'validación y confirmación antes de compartir algo.',
      icono: Icons.verified_user_outlined,
    ),
    const TituloSeccion('Reportes de posibles encuentros'),
    const EstadoVacio(
      'Sin reportes en este teléfono.',
      icono: Icons.inbox_outlined,
    ),
  ];
}

class _AvisoPrivacidad extends StatelessWidget {
  const _AvisoPrivacidad();

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('bp-privacidad'),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AyniPaleta.buscar.suave,
      borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
    ),
    child: Row(
      children: [
        Icon(Icons.lock_outline, color: AyniPaleta.buscar.texto),
        const SizedBox(width: 12),
        const Expanded(
          child: Text(
            'Aquí no se publican nombres, fotos, datos de menores ni '
            'ubicaciones exactas.',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

/// Paso numerado con una acción opcional. Sin acción = no disponible.
class _Paso extends StatelessWidget {
  const _Paso({
    required this.numero,
    required this.titulo,
    required this.detalle,
    required this.icono,
    this.accion,
    this.onTap,
    this.tonoAccion = AyniPaleta.buscar,
    super.key,
  });

  final int numero;
  final String titulo;
  final String detalle;
  final IconData icono;
  final String? accion;
  final VoidCallback? onTap;
  final TonoFuncion tonoAccion;

  @override
  Widget build(BuildContext context) {
    final disponible = onTap != null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: disponible
                        ? AyniPaleta.buscar.suave
                        : AyniPaleta.borde,
                    child: Icon(
                      icono,
                      color: disponible
                          ? AyniPaleta.buscar.texto
                          : AyniPaleta.textoSuave,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          '$numero. $titulo',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        detalle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (disponible) ...[
              const SizedBox(height: 10),
              BotonPrincipal(
                etiqueta: accion!,
                tono: tonoAccion,
                onPressed: onTap,
              ),
            ] else ...[
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  avatar: Icon(Icons.schedule, size: 18),
                  label: Text('Aún no disponible'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
