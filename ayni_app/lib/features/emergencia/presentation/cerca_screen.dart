import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/nearby/almacen_nearby.dart';
import '../../../core/nearby/nearby_communication_service.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../core/nearby/protocolo_nearby.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/domain/catalogo.dart';
import 'control_nearby.dart';
import 'emparejar_screen.dart';

const _avisoPrototipo = AyniAviso(
  'Prototipo. Conecta este celular directamente con otro que tenga Ayni, sin '
  'internet. Tu SOS no se reenvía a terceros; los mensajes del barrio y los '
  'sobres sellados sí pasan de celular en celular. Aún no se ha probado '
  'entre teléfonos reales.',
  tono: TonoAviso.aviso,
  key: Key('aviso-prototipo'),
);

/// Red cercana: SOS directo entre celulares, sin internet.
///
/// Toda la pantalla dice solo lo comprobable: «confirmado» significa que la
/// app Ayni de ESE celular lo guardó. Nunca «llegó ayuda» ni «entregado».
class CercaScreen extends ConsumerWidget {
  const CercaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado =
        ref.watch(estadoNearbyProvider).value ?? const EstadoNearby();
    // El código lo decide el estado, no la navegación: la petición puede
    // llegar de otro celular en cualquier momento y resolverse sola.
    final porConfirmar = estado.pares.values
        .where((p) => p.fase == FasePar.porConfirmar)
        .firstOrNull;
    if (porConfirmar != null) return VistaEmparejar(par: porConfirmar);
    return estado.activo ? _Encendida(estado) : _Apagada(estado);
  }
}

/// Lo enviado y lo recibido; no ocupa espacio si no hay nada.
List<Widget> _historial(WidgetRef ref) {
  final salientes =
      ref.watch(salientesNearbyProvider).value ?? const <SalienteConEntregas>[];
  final entrantes =
      ref.watch(entrantesNearbyProvider).value ?? const <MensajeNearbyFila>[];
  return [
    if (salientes.isNotEmpty) ...[
      const _Seccion('Mis SOS compartidos'),
      const _Nota(
        '«Confirmado por el receptor» significa que la app Ayni de ese '
        'celular lo guardó. No significa que haya llegado ayuda.',
      ),
      for (final s in salientes)
        _TarjetaSaliente(s, key: Key('saliente-${s.mensaje.id}')),
    ],
    if (entrantes.isNotEmpty) ...[
      const _Seccion('Alertas recibidas'),
      const _Nota(
        'Llegaron por conexión directa y el servidor no las ha verificado.',
      ),
      AyniLista(hijos: [for (final m in entrantes) _FilaEntrante(m)]),
    ],
  ];
}

class _Seccion extends StatelessWidget {
  const _Seccion(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) =>
      Text(texto, style: AyniTexto.seccion.copyWith(color: AyniColor.texto));
}

class _Nota extends StatelessWidget {
  const _Nota(this.texto, {super.key});
  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
  );
}

class _Apagada extends ConsumerWidget {
  const _Apagada(this.estado);
  final EstadoNearby estado;

  static const _texto =
      'Usa Bluetooth y Wi-Fi para hablar con celulares cercanos, sin internet.';
  static const _nota =
      'Solo se enciende cuando tú lo pides. Gasta batería: apágala cuando '
      'vuelva el internet.';

  void _saberMas(BuildContext context) => mostrarAyniHoja<void>(
    context,
    titulo: 'Cómo funciona',
    hijos: (_) => [
      Text(
        textoExplicacionNearby,
        style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
      ),
    ],
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historial = _historial(ref);
    final directa = ref.watch(reconexionDirectaProvider).value ?? false;
    return AyniPantalla(
      banda: const BandaNearby(enCerca: true),
      lectura: 'Red cercana. $_texto $_nota',
      centrado: historial.isEmpty,
      hijos: [
        const AyniProtagonista(
          icono: Icono.users,
          titulo: 'Red cercana',
          texto: _texto,
          nota: _nota,
        ),
        AyniEnlace('Saber más', alTocar: () => _saberMas(context)),
        if (estado.error != null)
          AyniAviso(
            estado.error!,
            tono: TonoAviso.aviso,
            key: const Key('nearby-error'),
          ),
        _avisoPrototipo,
        ...historial,
      ],
      pie: [
        AyniBoton(
          // «Reconectar» cuando es un toque; si no, hará preguntas.
          directa ? 'Reconectar' : 'Encender red cercana',
          key: const Key('nearby-encender'),
          alPresionar: () => activarNearbyDesdeUi(context, ref),
        ),
        AyniBoton(
          'Ahora no',
          estilo: EstiloBoton.secundario,
          alPresionar: () => context.pop(),
        ),
      ],
    );
  }
}

class _Encendida extends ConsumerWidget {
  const _Encendida(this.estado);
  final EstadoNearby estado;

  String get _conectados {
    final nombres = [
      for (final p in estado.pares.values)
        if (p.fase == FasePar.listo) p.alias,
    ];
    final lista = nombres.length == 1
        ? nombres.single
        : '${nombres.sublist(0, nombres.length - 1).join(', ')} y '
              '${nombres.last}';
    return 'Conectada con ${nombres.length} '
        '${nombres.length == 1 ? 'celular' : 'celulares'}: $lista.';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hay = estado.conectados > 0;
    final s = ref.read(nearbyServiceProvider);
    return AyniPantalla(
      banda: const BandaNearby(enCerca: true),
      lectura: hay ? _conectados : 'Buscando celulares cercanos.',
      hijos: [
        const AyniTitular(titulo: 'Red cercana'),
        if (hay) ...[
          AyniAviso(_conectados, tono: TonoAviso.exito),
          // D6: no hay reenvío entre celulares (ver el aviso de prototipo).
          Text(
            'Tu SOS se envía a los celulares conectados.',
            style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
          ),
        ],
        if (estado.error != null)
          AyniAviso(
            estado.error!,
            tono: TonoAviso.aviso,
            key: const Key('nearby-error'),
          ),
        if (estado.pares.isNotEmpty)
          AyniLista(hijos: [for (final p in estado.pares.values) _FilaPar(p)]),
        AyniLista(
          hijos: [
            AyniFila(
              key: const Key('cerca-mensajes'),
              icono: Icono.message,
              titulo: 'Mensajes sin internet',
              detalle: 'Escribe a tus contactos y al barrio',
              alTocar: () => context.push('/mensajes'),
            ),
          ],
        ),
        if (estado.pares.isEmpty && estado.buscando) const _Buscando(),
        if (estado.alias != null)
          _Nota(
            'Este celular aparece como «${estado.alias}».',
            key: const Key('mi-alias'),
          ),
        if (!estado.buscando) ...[
          const _Nota(
            'Para ahorrar batería ya no se buscan otros celulares, pero este '
            'sigue visible: otros pueden conectarse contigo.',
            key: Key('nearby-ahorro'),
          ),
          AyniEnlace(
            'Buscar más celulares',
            key: const Key('nearby-buscar-mas'),
            alTocar: s.buscarMas,
          ),
        ],
        _avisoPrototipo,
        ..._historial(ref),
      ],
      pie: [
        AyniBoton(
          'Apagar red cercana',
          key: const Key('nearby-apagar'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => ref.read(activacionNearbyProvider).desactivar(),
        ),
      ],
    );
  }
}

class _Buscando extends StatelessWidget {
  const _Buscando();

  @override
  Widget build(BuildContext context) => Row(
    key: const Key('buscando'),
    spacing: AyniEspacio.e12,
    children: [
      const SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      Expanded(
        child: Text(
          'Buscando celulares con Ayni…',
          style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
        ),
      ),
    ],
  );
}

class _FilaPar extends ConsumerWidget {
  const _FilaPar(this.par);
  final ParNearby par;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.read(nearbyServiceProvider);
    final id = par.endpointId;
    return KeyedSubtree(
      key: Key('par-$id'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AyniPersona(
            key: par.fase == FasePar.listo ? Key('listo-$id') : null,
            nombre: par.alias,
            iniciales: inicialesPar(par.alias),
            detalle: switch (par.fase) {
              FasePar.encontrado => 'Cerca de ti',
              FasePar.solicitando => 'Pidiendo conexión…',
              FasePar.porConfirmar => 'Compara el código',
              FasePar.aceptado =>
                'Esperando que el otro celular también acepte…',
              FasePar.conectado => 'Conectado, presentándose…',
              FasePar.listo => 'Conectado directamente',
            },
          ),
          if (par.fase == FasePar.encontrado)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AyniEspacio.e16,
                0,
                AyniEspacio.e16,
                AyniEspacio.e16,
              ),
              child: AyniBoton(
                'Conectar',
                key: Key('conectar-$id'),
                estilo: EstiloBoton.secundario,
                alPresionar: () => s.conectar(id),
              ),
            ),
          if (par.fase == FasePar.listo)
            AyniEnlace(
              'Desconectar',
              key: Key('desconectar-$id'),
              alTocar: () => s.desconectar(id),
            ),
        ],
      ),
    );
  }
}

/// Texto honesto del estado de entrega a UN celular.
String textoEntrega(String estado) => switch (estado) {
  EstadoEntrega.pendiente => 'pendiente',
  EstadoEntrega.enviado => 'enviado al dispositivo',
  EstadoEntrega.confirmado => 'confirmado por el receptor',
  EstadoEntrega.rechazado => 'rechazado por el receptor',
  _ => estado,
};

class _TarjetaSaliente extends ConsumerWidget {
  const _TarjetaSaliente(this.s, {super.key});
  final SalienteConEntregas s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = DatosSos.deJson(
      (jsonDecode(s.mensaje.datos) as Map).cast<String, Object?>(),
    );
    final vigente = s.mensaje.expiraEn.isAfter(DateTime.now());
    final estilo = AyniTexto.cuerpo.copyWith(color: AyniColor.texto);
    return AyniLista(
      hijos: [
        AyniFila(
          icono: Icono.siren,
          titulo: etiquetaCategoria(d?.categoria ?? 'otro'),
          detalle: vigente
              ? 'Se ofrece hasta las '
                    '${horaCorta(s.mensaje.expiraEn.toLocal())}'
              : 'Caducado',
          flecha: false,
        ),
        Padding(
          padding: const EdgeInsets.all(AyniEspacio.e16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AyniEspacio.e8,
            children: [
              if (s.entregas.isEmpty)
                Text(
                  'Pendiente: aún no hay ningún celular conectado.',
                  key: const Key('sin-entregas'),
                  style: estilo,
                ),
              for (final e in s.entregas)
                Text(
                  'Ayni-${e.dispositivo.substring(0, 4).toUpperCase()}: '
                  '${textoEntrega(e.estado)}',
                  key: Key('entrega-${e.dispositivo}'),
                  style: estilo,
                ),
              AyniEnlace(
                'Dejar de compartir',
                key: Key('retirar-${s.mensaje.id}'),
                alTocar: () => ref
                    .read(nearbyServiceProvider)
                    .dejarDeCompartir(s.mensaje.id),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilaEntrante extends StatelessWidget {
  const _FilaEntrante(this.m);
  final MensajeNearbyFila m;

  @override
  Widget build(BuildContext context) {
    final d = DatosSos.deJson(
      (jsonDecode(m.datos) as Map).cast<String, Object?>(),
    );
    if (d == null) return const SizedBox.shrink();
    return AyniFila(
      key: Key('entrante-${m.id}'),
      icono: Icono.alert,
      titulo: etiquetaCategoria(d.categoria),
      detalle: [
        'Sin verificar',
        if (m.recibidoEn != null) haceCuanto(m.recibidoEn!),
      ].join(' · '),
      alTocar: () => context.push('/cerca/recibido/${m.id}'),
    );
  }
}

/// Confirmación explícita antes de compartir un SOS por Nearby: muestra
/// exactamente qué viaja. Devuelve `true` si se autorizó.
Future<bool> confirmarCompartirSos(
  BuildContext context,
  WidgetRef ref,
  ReporteSosLocal sos,
) async {
  final nota = await showDialog<String>(
    context: context,
    builder: (_) => _DialogoCompartir(sos),
  );
  if (nota == null) return false;
  await ref.read(nearbyServiceProvider).compartirSos(sos, descripcion: nota);
  return true;
}

/// Devuelve la nota (posiblemente vacía) al compartir, o `null` al cancelar.
/// Es dueño de su controlador: se libera al desmontarse, no antes de que
/// termine la animación de cierre.
class _DialogoCompartir extends StatefulWidget {
  const _DialogoCompartir(this.sos);
  final ReporteSosLocal sos;

  @override
  State<_DialogoCompartir> createState() => _DialogoCompartirState();
}

class _DialogoCompartirState extends State<_DialogoCompartir> {
  final _nota = TextEditingController();

  @override
  void dispose() {
    _nota.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sos = widget.sos;
    return AlertDialog(
      title: const Text('¿Compartir con teléfonos cercanos?'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Se enviará SOLO esto a cada teléfono que conectes:'),
            const SizedBox(height: 8),
            Text(
              '• ${etiquetaCategoria(sos.categoria)}, urgencia ${sos.urgencia}\n'
              '• Zona aproximada (~1 km): '
              '${redondearZona(sos.lat).toStringAsFixed(2)}, '
              '${redondearZona(sos.lng).toStringAsFixed(2)}',
            ),
            const SizedBox(height: 8),
            const Text(
              'No se envían tu nombre, teléfono, fotos ni tu ubicación '
              'exacta. Caduca en 6 horas.',
              style: TextStyle(fontSize: 16),
            ),
            TextField(
              key: const Key('nearby-descripcion'),
              controller: _nota,
              maxLength: maxDescripcion,
              decoration: const InputDecoration(
                labelText: 'Nota corta (opcional, sin teléfonos)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('confirmar-compartir'),
          onPressed: () => Navigator.pop(context, _nota.text),
          child: const Text('Compartir'),
        ),
      ],
    );
  }
}
