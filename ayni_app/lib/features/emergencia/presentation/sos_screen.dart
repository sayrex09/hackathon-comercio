import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/accesibilidad/boton_oir.dart';
import '../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/ui/componentes.dart';
import '../../auth/application/auth_providers.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/domain/catalogo.dart';
import '../../community/presentation/widgets.dart';
import '../../familia/application/familia_providers.dart';
import '../application/sos_en_curso.dart';
import '../domain/numeros_oficiales.dart';
import 'cerca_screen.dart';

/// Pantalla de emergencia y SOS.
///
/// - Arriba, siempre: Ayni NO reemplaza al 105/116/106/115 (botones de
///   llamada que abren el marcador; nunca llaman solos).
/// - SOS: mantener presionado 3 s → categoría → 5 s para cancelar → se
///   guarda. Alternativa sin pulsación sostenida («No puedo mantener
///   presionado») con confirmación, para TalkBack y temblor de manos.
/// - SMS de respaldo: abre la app de mensajes con texto y contactos
///   prellenados; la persona decide si lo envía.
/// - Los estados del SOS describen solo lo comprobable: "guardado en este
///   teléfono" (SQLite) o "recibido por el servidor". Nunca "entregado" ni
///   "visto": eso no lo sabemos.
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});

  @override
  ConsumerState<SosScreen> createState() => _SosState();
}

class _SosState extends ConsumerState<SosScreen> {
  String _seccion = 'reportes';

  @override
  Widget build(BuildContext context) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final listo = ref.watch(sesionProvider).value != null;
    return Column(
      children: [
        const EncabezadoSeccion(
          titulo: 'Emergencia',
          icono: Icons.crisis_alert,
          tono: AyniPaleta.emergencia,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              // Orden: lo urgente sin scroll. El aviso oficial va justo
              // debajo de los tipos (visible al deslizar apenas).
              const _SosEnCursoCard(),
              _BotonSos(listo: listo),
              const TituloSeccion('Contactos de emergencia'),
              const AvisoServiciosOficiales(),
              const SizedBox(height: 8),
              _EstadoEmergencia(modo),
              const SizedBox(height: 8),
              const BarraUbicacion(compacta: true),
              const _MisSos(),
              OutlinedButton.icon(
                key: const Key('ir-cerca'),
                onPressed: () => context.push('/cerca'),
                icon: const Icon(Icons.wifi_tethering),
                label: const Text(
                  'Sin internet: teléfonos cercanos (prototipo)',
                ),
              ),
              const TituloSeccion('Recursos comunitarios'),
              _secciones(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _secciones() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SegmentedButton<String>(
        key: const Key('secciones-sos'),
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: 'reportes', label: Text('Piden ayuda')),
          ButtonSegment(value: 'recursos', label: Text('Recursos')),
          ButtonSegment(value: 'directorio', label: Text('Directorio')),
        ],
        selected: {_seccion},
        onSelectionChanged: (s) => setState(() => _seccion = s.first),
      ),
      const SizedBox(height: 8),
      switch (_seccion) {
        'recursos' => const _RecursosVecinos(),
        'directorio' => const _Directorio(),
        _ => const SeccionPublicaciones(
          titulo: 'Vecinos que piden ayuda',
          grupo: 'reportes',
          maximo: 50,
          vacio: 'Nadie ha pedido ayuda en tu radio (según lo descargado).',
        ),
      },
    ],
  );
}

/// Aviso fijo: Ayni no reemplaza a los servicios oficiales. Los números
/// están en el código (funcionan sin red y sin directorio descargado).
class AvisoServiciosOficiales extends ConsumerWidget {
  const AvisoServiciosOficiales({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lectura = [
      avisoNoReemplaza,
      for (final n in numerosOficiales)
        '${n.nombre}: ${n.numero.split('').join(' ')}, para ${n.para}.',
    ].join(' ');
    return Card(
      key: const Key('aviso-oficial'),
      color: AyniPaleta.emergencia.suave,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AyniColors.rojoOscuro, width: 1.5),
        borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              avisoNoReemplaza,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final n in numerosOficiales)
                  Semantics(
                    button: true,
                    label: 'Llamar a ${n.nombre}, ${n.numero}',
                    // Sin esto el lector no puede activar la llamada:
                    // excludeSemantics descarta la acción del botón.
                    onTap: () => ref.read(abrirEnlaceProvider)(
                      Uri(scheme: 'tel', path: n.numero),
                    ),
                    excludeSemantics: true,
                    child: FilledButton.tonal(
                      key: Key('llamar-${n.numero}'),
                      onPressed: () => ref.read(abrirEnlaceProvider)(
                        Uri(scheme: 'tel', path: n.numero),
                      ),
                      child: Text('${n.emoji} ${n.nombre} ${n.numero}'),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: BotonOir(
                key: const Key('oir-aviso'),
                texto: lectura,
                etiqueta: 'Oír este aviso',
              ),
            ),
          ],
        ),
      ),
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
      return Card(
        key: const Key('sin-emergencia'),
        child: ListTile(
          leading: const Icon(Icons.shield_outlined),
          title: const Text('No hay emergencia declarada'),
          subtitle: Text(
            modo.enLinea
                ? 'Confirmado por el servidor. Puedes pedir ayuda igual.'
                : 'Sin conexión: no se puede confirmar. Puedes pedir ayuda '
                      'igual; se enviará al reconectar.',
          ),
        ),
      );
    }
    final (nombre, emoji) = emergenciaTipos[e.tipo] ?? ('Emergencia', '⚠️');
    final confirmada = modo.emergenciaConfirmadaEn;
    return Card(
      key: const Key('emergencia-activa'),
      color: AyniColors.rojo,
      child: ListTile(
        leading: Text(emoji, style: const TextStyle(fontSize: 28)),
        title: Text(
          '$nombre: ${e.titulo}',
          style: const TextStyle(color: Colors.white),
        ),
        subtitle: Text(
          modo.emergenciaSinConfirmar
              ? 'Sin conexión · última confirmación '
                    '${confirmada == null ? '—' : '${horaCorta(confirmada)} (${haceCuanto(confirmada)})'}'
              : 'Confirmada ahora por el servidor · radio '
                    '${formatoRadio(e.radioM)}',
          key: const Key('emergencia-confirmacion'),
          style: const TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}

/// Botón SOS de pulsación sostenida (3 s) con progreso visible, más la
/// alternativa accesible y el SMS de respaldo.
class _BotonSos extends ConsumerStatefulWidget {
  const _BotonSos({required this.listo});
  final bool listo;

  @override
  ConsumerState<_BotonSos> createState() => _BotonSosState();
}

class _BotonSosState extends ConsumerState<_BotonSos>
    with SingleTickerProviderStateMixin {
  late final AnimationController _carga = AnimationController(
    vsync: this,
    duration: const Duration(seconds: segundosPulsacionSos),
  )..addStatusListener(_alCompletar);

  @override
  void dispose() {
    _carga.dispose();
    super.dispose();
  }

  void _alCompletar(AnimationStatus s) {
    if (s != AnimationStatus.completed) return;
    _carga.value = 0;
    _abrirCategorias();
  }

  bool _puede() {
    if (widget.listo) return true;
    avisar(context, mensajeSinSesion);
    return false;
  }

  void _abrirCategorias() {
    if (!mounted || !_puede()) return;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => const _ElegirCategoria(),
    );
  }

  Future<void> _sinMantener() async {
    if (!_puede()) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Pedir ayuda a tus vecinos?'),
        content: const Text(
          'Después eliges qué pasa y tienes 5 segundos para cancelar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('No'),
          ),
          FilledButton(
            key: const Key('sos-confirmar-sin-mantener'),
            style: FilledButton.styleFrom(backgroundColor: AyniColors.rojo),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Sí, pedir ayuda'),
          ),
        ],
      ),
    );
    if (ok == true) _abrirCategorias();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          label: 'Pedir ayuda. Mantén presionado 3 segundos',
          // TalkBack: doble toque largo = acción directa (no hay que
          // contar 3 s con el lector activo).
          onLongPress: _abrirCategorias,
          excludeSemantics: true,
          child: GestureDetector(
            key: const Key('boton-sos'),
            behavior: HitTestBehavior.opaque,
            onTapDown: (_) => _carga.forward(from: 0),
            onTapUp: (_) {
              if (_carga.value < 1) {
                _carga.reverse();
                avisar(
                  context,
                  'Mantén presionado el botón 3 segundos para pedir ayuda.',
                );
              }
            },
            onTapCancel: () => _carga.reverse(),
            child: AnimatedBuilder(
              animation: _carga,
              builder: (context, _) => ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      constraints: const BoxConstraints(minHeight: 132),
                      color: AyniColors.rojoOscuro,
                    ),
                    Positioned.fill(
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: 1 - _carga.value,
                        child: Container(color: AyniColors.rojo),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'SOS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 44,
                            height: 1.1,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 2,
                          ),
                        ),
                        const Text(
                          'Pedir ayuda ahora',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _carga.value == 0
                              ? 'Mantén presionado 3 segundos'
                              : 'Sigue presionando… '
                                    '${(segundosPulsacionSos * (1 - _carga.value)).ceil()}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          key: const Key('sos-sin-mantener'),
          onPressed: _sinMantener,
          child: const Text('No puedo mantener presionado'),
        ),
        const TituloSeccion('¿Qué pasa?'),
        _tiposRapidos(),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('sms-respaldo'),
          onPressed: () => abrirSmsRespaldo(context, ref),
          icon: const Icon(Icons.sms_outlined),
          label: const Text('Avisar por SMS a mi familia'),
        ),
        TextButton(
          key: const Key('sos-detallado'),
          onPressed: () => context.push('/nueva?tipo=emergencia_reporte'),
          child: const Text('Reporte con detalle y urgencia'),
        ),
      ],
    );
  }

  /// Accesos por tipo (2.º toque desde Inicio). Solo usan las categorías
  /// que el servidor acepta: incendio y seguridad abren el marcador con el
  /// número oficial (Ayni no los reemplaza; nunca llama solo).
  Widget _tiposRapidos() {
    Future<void> llamar(String numero) =>
        ref.read(abrirEnlaceProvider)(Uri(scheme: 'tel', path: numero));
    Future<void> medica() async {
      if (!_puede()) return;
      final ok = await mostrarHojaConfirmacion(
        context,
        titulo: '¿Pedir ayuda por una emergencia médica?',
        mensaje:
            'Tus vecinos verán «🩹 Herido» y tu ubicación aproximada. '
            'Tienes 5 segundos para cancelar. Para una ambulancia, '
            'llama también al SAMU 106.',
        confirmar: 'Sí, pedir ayuda',
        tono: AyniPaleta.emergencia,
        icono: Icons.medical_services_outlined,
        claveConfirmar: const Key('sos-medica-confirmar'),
      );
      if (ok) ref.read(sosEnCursoProvider.notifier).programar('herido');
    }

    final opciones = [
      (
        'sos-tipo-medica',
        'Emergencia médica',
        'Avisar a vecinos',
        Icons.medical_services_outlined,
        medica,
      ),
      (
        'sos-tipo-incendio',
        'Incendio',
        'Bomberos 116',
        Icons.local_fire_department_outlined,
        () => llamar('116'),
      ),
      (
        'sos-tipo-seguridad',
        'Seguridad',
        'Policía 105',
        Icons.local_police_outlined,
        () => llamar('105'),
      ),
      (
        'sos-tipo-otros',
        'Otros incidentes',
        'Atrapado, derrumbe…',
        Icons.more_horiz,
        _abrirCategorias,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final ancho = (c.maxWidth - AyniMedidas.separacion) / 2;
        return Wrap(
          spacing: AyniMedidas.separacion,
          runSpacing: AyniMedidas.separacion,
          children: [
            for (final (clave, titulo, sub, icono, accion) in opciones)
              SizedBox(
                width: ancho,
                child: TarjetaOpcion(
                  key: Key(clave),
                  titulo: titulo,
                  subtitulo: sub,
                  icono: icono,
                  tono: AyniPaleta.emergencia,
                  compacta: true,
                  onTap: accion,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Abre la app de mensajes con el texto de SOS y los contactos de
/// emergencia de "Mi familia". NO envía: la persona revisa y toca enviar.
/// Funciona sin datos móviles (SMS va por la red celular).
Future<void> abrirSmsRespaldo(
  BuildContext context,
  WidgetRef ref, {
  String? categoria,
}) async {
  var telefonos = const <String>[];
  try {
    final repo = await ref.read(familiaRepositorioProvider.future);
    telefonos = [for (final c in await repo.contactos()) c.telefono];
  } on Object {
    // "Mi familia" no se pudo abrir: el SMS sale sin destinatarios y la
    // persona los elige en su app de mensajes.
  }
  final u = ref.read(ubicacionProvider);
  final uri = uriSms(
    telefonos,
    textoSmsSos(
      categoria: categoria,
      ubicacion: u.ubicacion,
      esGps: u.fuente != FuenteUbicacion.referencia,
    ),
  );
  final abierta = await ref.read(abrirEnlaceProvider)(uri);
  if (!context.mounted) return;
  avisar(
    context,
    !abierta
        ? 'No se pudo abrir la app de mensajes.'
        : telefonos.isEmpty
        ? 'Elige a quién enviarlo. Tip: agrega contactos en Mi familia.'
        : 'Revisa el mensaje y toca Enviar en tu app de mensajes.',
  );
}

/// Elegir categoría: programa el SOS con 5 s para cancelar.
class _ElegirCategoria extends ConsumerWidget {
  const _ElegirCategoria();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cats = infoTipo('emergencia_reporte').categorias;
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '¿Qué pasa? Luego tienes 5 segundos para cancelar',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.6,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (final c in cats)
                    OutlinedButton(
                      key: Key('sos-$c'),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AyniColors.rojo),
                        padding: const EdgeInsets.all(4),
                      ),
                      onPressed: () {
                        ref.read(sosEnCursoProvider.notifier).programar(c);
                        Navigator.of(context).pop();
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            emojiCategoria(c),
                            style: const TextStyle(fontSize: 26),
                          ),
                          Text(
                            etiquetaCategoria(c),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cuenta atrás de 5 s con CANCELAR grande, y resultado del SOS.
class _SosEnCursoCard extends ConsumerWidget {
  const _SosEnCursoCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sosEnCursoProvider, (antes, ahora) {
      if (ahora == null) return;
      final cambio = antes?.fase != ahora.fase;
      final texto = switch (ahora.fase) {
        FaseSos.esperando when cambio =>
          'Tu SOS se enviará en $segundosParaCancelar segundos. '
              'Puedes cancelarlo.',
        FaseSos.guardado when cambio => 'SOS guardado en este teléfono.',
        _ => null,
      };
      if (texto != null) {
        SemanticsService.sendAnnouncement(
          View.of(context),
          texto,
          TextDirection.ltr,
        );
      }
    });
    final s = ref.watch(sosEnCursoProvider);
    if (s == null) return const SizedBox.shrink();
    final n = ref.read(sosEnCursoProvider.notifier);
    final cat =
        '${emojiCategoria(s.categoria)} '
        '${etiquetaCategoria(s.categoria)}';
    return Card(
      key: const Key('sos-en-curso'),
      color: s.fase == FaseSos.esperando ? AyniColors.rojoOscuro : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            switch (s.fase) {
              FaseSos.esperando => Text(
                'SOS ($cat) se enviará en ${s.segundos} s',
                key: const Key('sos-cuenta-atras'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              FaseSos.guardando => const Text('Guardando tu SOS…'),
              FaseSos.guardado => const Text(
                'SOS guardado en este teléfono. Se envía al servidor en '
                'cuanto haya conexión; su estado aparece abajo en «Mis SOS».',
              ),
              FaseSos.error => Text(s.mensaje ?? 'No se pudo guardar.'),
            },
            const SizedBox(height: 8),
            if (s.fase == FaseSos.esperando) ...[
              FilledButton(
                key: const Key('sos-cancelar'),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AyniColors.rojoOscuro,
                  minimumSize: const Size.fromHeight(64),
                  textStyle: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: n.cancelar,
                child: const Text('CANCELAR'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                key: const Key('sos-enviar-ya'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white),
                ),
                onPressed: n.enviarYa,
                child: const Text('Enviar ya'),
              ),
            ] else if (s.fase != FaseSos.guardando) ...[
              OutlinedButton.icon(
                key: const Key('sms-tras-sos'),
                onPressed: () =>
                    abrirSmsRespaldo(context, ref, categoria: s.categoria),
                icon: const Icon(Icons.sms_outlined),
                label: const Text('Avisar también por SMS'),
              ),
              TextButton(
                key: const Key('sos-cerrar-aviso'),
                onPressed: n.cerrar,
                child: const Text('Cerrar este aviso'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Estado de mis SOS: solo lo comprobable.
class _MisSos extends ConsumerWidget {
  const _MisSos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(misSosProvider).value ?? const <ReporteSosLocal>[];
    if (lista.isEmpty) return const SizedBox.shrink();
    final servidor = ref.watch(estadosPropiosProvider).value ?? const {};
    return Card(
      key: const Key('mis-sos'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            title: const Text('Mis SOS'),
            trailing: IconButton(
              key: const Key('actualizar-mis-sos'),
              tooltip: 'Consultar estado en el servidor',
              icon: const Icon(Icons.refresh),
              onPressed: () => ejecutar(context, () async {
                await ref.read(syncEngineProvider).sincronizar(forzar: true);
                await ref.read(accionesProvider).refrescarPropias();
              }, ok: 'Estados actualizados.'),
            ),
          ),
          for (final s in lista.take(5))
            ListTile(
              key: Key('sos-item-${s.id}'),
              leading: Text(
                emojiCategoria(s.categoria),
                style: const TextStyle(fontSize: 20),
              ),
              title: Text(
                '${etiquetaCategoria(s.categoria)} · ${haceCuanto(s.creadoEn)}',
              ),
              subtitle: Text(
                textoEstadoSos(s, servidor[s.id]),
                key: Key('sos-estado-${s.id}'),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  switch (s.estado) {
                    'fallido' => TextButton(
                      onPressed: () => context.push('/cola'),
                      child: const Text('Ver error'),
                    ),
                    'pendiente' => const Icon(
                      Icons.schedule,
                      color: Colors.orange,
                    ),
                    _ => const Icon(Icons.cloud_done, color: AyniColors.verde),
                  },
                  IconButton(
                    key: Key('compartir-cerca-${s.id}'),
                    tooltip: 'Compartir con teléfonos cercanos',
                    icon: const Icon(Icons.share_location),
                    onPressed: () async {
                      if (await confirmarCompartirSos(context, ref, s) &&
                          context.mounted) {
                        await context.push('/cerca');
                      }
                    },
                  ),
                ],
              ),
              onTap: s.publicacionId == null
                  ? null
                  : () => context.push('/p/${s.publicacionId}'),
            ),
        ],
      ),
    );
  }
}

/// Texto del estado de un SOS propio. Nunca afirma entrega a una persona.
String textoEstadoSos(ReporteSosLocal s, String? estadoServidor) =>
    switch (s.estado) {
      'pendiente' =>
        'Guardado solo en este teléfono · aún NO enviado. Se enviará al '
            'recuperar la conexión.',
      'fallido' => 'No se pudo enviar · revisa el error y reintenta.',
      _ => [
        'Recibido por el servidor'
            '${s.enviadoEn == null ? '' : ' a las ${horaCorta(s.enviadoEn!)}'}',
        if (estadoServidor != null) estados[estadoServidor] ?? estadoServidor,
      ].join(' · '),
    };

class _RecursosVecinos extends StatelessWidget {
  const _RecursosVecinos();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      OutlinedButton.icon(
        key: const Key('ofrecer-recurso'),
        onPressed: () => context.push('/nueva?tipo=emergencia_recurso'),
        icon: const Icon(Icons.volunteer_activism),
        label: const Text('Ofrecer agua, albergue, movilidad…'),
      ),
      const SeccionPublicaciones(
        titulo: 'Recursos de vecinos',
        grupo: 'recursos',
        maximo: 50,
        vacio: 'Aún nadie ofrece recursos.',
      ),
    ],
  );
}

/// Directorio descargado (bomberos, SAMU, albergues…): disponible sin red.
class _Directorio extends ConsumerWidget {
  const _Directorio();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = ref.watch(recursosProvider).value ?? const <RecursoLocal>[];
    if (r.isEmpty) {
      return const Vacio(
        'El directorio se descarga la primera vez que hay conexión.',
      );
    }
    return Column(
      key: const Key('directorio'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Guardado en el teléfono · actualizado '
          '${haceCuanto(r.map((x) => x.actualizadoEn).reduce((a, b) => a.isAfter(b) ? a : b))}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        for (final x in r)
          ListTile(
            leading: Text(
              recursosTipo[x.tipo]?.$2 ?? '📍',
              style: const TextStyle(fontSize: 22),
            ),
            title: Text(x.nombre),
            subtitle: Text(
              [
                recursosTipo[x.tipo]?.$1 ?? x.tipo,
                if (x.direccion != null) x.direccion!,
                if (x.zona != null) x.zona!,
              ].join(' · '),
            ),
            trailing: x.telefono == null
                ? null
                : IconButton(
                    icon: const Icon(Icons.call),
                    tooltip: 'Llamar ${x.telefono}',
                    onPressed: () => ref.read(abrirEnlaceProvider)(
                      Uri(scheme: 'tel', path: x.telefono),
                    ),
                  ),
          ),
      ],
    );
  }
}
