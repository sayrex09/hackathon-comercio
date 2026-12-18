import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../application/mensajes_providers.dart';

/// «Carlos M.» → «Carlos».
String primerNombreDe(String nombre) {
  final p = nombre.trim().split(RegExp(r'\s+'));
  return p.isEmpty || p.first.isEmpty ? nombre : p.first;
}

/// Estado de un mensaje propio en palabras. Dice solo lo que se sabe:
/// «Entregado» únicamente con el recibo firmado del destinatario.
String estadoMensaje(
  MensajeChatFila m, {
  int portadores = 0,
  bool subido = false,
  bool redCercana = false,
}) {
  final hora = horaCorta(m.entregadoEn ?? m.creadoEn);
  return switch (m.estado) {
    'entregado' when m.entregadoPor == 'internet' =>
      'Entregado por internet · $hora',
    'entregado' => 'Entregado · $hora',
    'caducado' => 'No llegó en 24 horas',
    'en_camino' when portadores == 1 => 'En camino · lo lleva 1 vecino',
    'en_camino' when portadores > 1 =>
      'En camino · lo llevan $portadores vecinos',
    'en_camino' when subido => 'En camino · por internet',
    'en_camino' => 'En camino',
    _ when redCercana => 'Guardado · se dará a quien pase cerca',
    _ => 'Se enviará al volver el internet',
  };
}

/// Estado de un mensaje propio que se recalcula con portadores y subida.
class EstadoMensajePropio extends ConsumerWidget {
  const EstadoMensajePropio(this.m, {this.estilo, super.key});

  final MensajeChatFila m;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final portadores =
        ref.watch(entregasProvider((id: m.id, rol: 'portador'))).value ?? 0;
    final subido = ref.watch(sobreProvider(m.id)).value?.subido ?? false;
    final red = ref.watch(cercaProvider).value?.isNotEmpty ?? false;
    return Text(
      estadoMensaje(m, portadores: portadores, subido: subido, redCercana: red),
      style: estilo ?? AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
    );
  }
}

/// Burbuja de conversación. Las propias van a la derecha, en verde suave.
class Burbuja extends StatelessWidget {
  const Burbuja({
    required this.propia,
    required this.texto,
    required this.pie,
    this.autor,
    this.alTocar,
    super.key,
  });

  final bool propia;
  final String texto;
  final Widget pie;
  final String? autor;
  final VoidCallback? alTocar;

  @override
  Widget build(BuildContext context) {
    final radio = BorderRadius.only(
      topLeft: const Radius.circular(AyniRadio.r16),
      topRight: const Radius.circular(AyniRadio.r16),
      bottomLeft: Radius.circular(propia ? AyniRadio.r16 : AyniRadio.r8 / 2),
      bottomRight: Radius.circular(propia ? AyniRadio.r8 / 2 : AyniRadio.r16),
    );
    return Align(
      alignment: propia ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.86,
        alignment: propia ? Alignment.centerRight : Alignment.centerLeft,
        child: Align(
          alignment: propia ? Alignment.centerRight : Alignment.centerLeft,
          child: Material(
            color: propia ? AyniColor.primarioSuave : AyniColor.superficie,
            borderRadius: radio,
            child: InkWell(
              borderRadius: radio,
              onTap: alTocar,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AyniEspacio.e16,
                  vertical: AyniEspacio.e12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AyniEspacio.e4,
                  children: [
                    if (autor != null)
                      Text(
                        autor!,
                        style: AyniTexto.secundarioFuerte.copyWith(
                          color: AyniColor.primario,
                        ),
                      ),
                    Text(
                      texto,
                      style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
                    ),
                    DefaultTextStyle.merge(
                      style: AyniTexto.secundario.copyWith(
                        color: AyniColor.textoSec,
                      ),
                      child: pie,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Caja para escribir y botón de enviar, al pie de una conversación.
class Redactor extends StatefulWidget {
  const Redactor({
    required this.pista,
    required this.maximo,
    required this.alEnviar,
    required this.clave,
    super.key,
  });

  final String pista;
  final int maximo;
  final Future<void> Function(String) alEnviar;

  /// Prefijo de las claves: «$clave-texto» y «$clave-enviar».
  final String clave;

  @override
  State<Redactor> createState() => _RedactorState();
}

class _RedactorState extends State<Redactor> {
  final _c = TextEditingController();
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final t = _c.text.trim();
    if (t.isEmpty || _enviando) return;
    setState(() => _enviando = true);
    try {
      await widget.alEnviar(t);
      _c.clear();
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar el mensaje.')),
        );
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.end,
    spacing: AyniEspacio.e8,
    children: [
      Expanded(
        child: TextField(
          key: Key('${widget.clave}-texto'),
          controller: _c,
          minLines: 1,
          maxLines: 4,
          maxLength: widget.maximo,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: widget.pista, counterText: ''),
          onSubmitted: (_) => _enviar(),
        ),
      ),
      SizedBox(
        width: 56,
        height: 56,
        child: IconButton.filled(
          key: Key('${widget.clave}-enviar'),
          tooltip: 'Enviar',
          onPressed: _c.text.trim().isEmpty || _enviando ? null : _enviar,
          icon: const Icon(Icons.send_rounded),
        ),
      ),
    ],
  );
}

/// Fila con interruptor (ajustes de «Llevar mensajes»).
class FilaInterruptor extends StatelessWidget {
  const FilaInterruptor({
    required this.titulo,
    required this.detalle,
    required this.valor,
    required this.alCambiar,
    super.key,
  });

  final String titulo;
  final String detalle;
  final bool valor;
  final ValueChanged<bool>? alCambiar;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: alCambiar == null ? null : () => alCambiar!(!valor),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 80),
        child: Padding(
          padding: const EdgeInsets.all(AyniEspacio.e16),
          child: Row(
            spacing: AyniEspacio.e12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      titulo,
                      style: AyniTexto.cuerpoFuerte.copyWith(
                        color: AyniColor.texto,
                      ),
                    ),
                    Text(
                      detalle,
                      style: AyniTexto.secundario.copyWith(
                        color: AyniColor.textoSec,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(value: valor, onChanged: alCambiar),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Hoja de confirmación (borrar mensaje, borrar lo que llevo).
Future<bool> confirmarMensajes(
  BuildContext context, {
  required String titulo,
  required String texto,
  required String accion,
  bool peligro = true,
}) async =>
    await mostrarAyniHoja<bool>(
      context,
      titulo: titulo,
      hijos: (hoja) => [
        Text(texto, style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto)),
        AyniBoton(
          accion,
          key: const Key('mensajes-confirmar'),
          estilo: peligro ? EstiloBoton.emergencia : EstiloBoton.principal,
          alPresionar: () => Navigator.of(hoja).pop(true),
        ),
        AyniBoton(
          'Cancelar',
          estilo: EstiloBoton.secundario,
          alPresionar: () => Navigator.of(hoja).pop(false),
        ),
      ],
    ) ??
    false;

void avisarMensajes(BuildContext context, String texto) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
