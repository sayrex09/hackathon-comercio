import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/mensajes_providers.dart';
import '../domain/sobres.dart';
import 'mensajes_widgets.dart';

/// Flujo 11 · 3: conversación privada con un contacto de confianza.
class ConversacionScreen extends ConsumerStatefulWidget {
  const ConversacionScreen({required this.huella, super.key});

  final String huella;

  @override
  ConsumerState<ConversacionScreen> createState() => _ConversacionScreenState();
}

class _ConversacionScreenState extends ConsumerState<ConversacionScreen> {
  void _leidos() => unawaited(
    ref.read(almacenMensajesProvider).marcarLeidos(huella: widget.huella),
  );

  @override
  void initState() {
    super.initState();
    _leidos();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(conversacionProvider(widget.huella), (_, _) => _leidos());
    final contacto = ref.watch(contactoProvider(widget.huella));
    final c = contacto.value;
    if (c == null) {
      return AyniPantalla(
        lectura: 'Conversación',
        hijos: [
          if (contacto.isLoading)
            const AyniCargando()
          else
            const AyniVacio(
              'Este contacto ya no está en tus contactos de confianza.',
              icono: Icono.lock,
            ),
        ],
      );
    }
    final nombre = primerNombreDe(c.nombre);
    final cerca = ref.watch(cercaProvider).value?.contains(c.etiqueta) ?? false;
    final mensajes =
        ref.watch(conversacionProvider(widget.huella)).value ?? const [];
    final cifrado =
        'Cifrado: solo $nombre puede leerlo, ni los vecinos que lo llevan.';
    return AyniPantalla(
      lectura: 'Conversación con ${c.nombre}. $cifrado',
      banda: const BandaNearby(),
      cuerpo: ListView(
        key: const Key('conversacion-lista'),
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
              child: _BurbujaPrivada(m),
            ),
          Padding(
            padding: const EdgeInsets.only(top: AyniEspacio.e8),
            child: AyniAviso(cifrado),
          ),
          AyniPersona(
            key: const Key('conversacion-contacto'),
            nombre: c.nombre,
            detalle: cerca
                ? 'Contacto de confianza · cerca de ti'
                : 'Contacto de confianza',
          ),
        ],
      ),
      pie: [
        Redactor(
          clave: 'privado',
          pista: 'Escribe a $nombre',
          maximo: maxTextoPrivado,
          alEnviar: (t) =>
              ref.read(motorMensajesProvider).enviarPrivado(widget.huella, t),
        ),
      ],
    );
  }
}

class _BurbujaPrivada extends StatelessWidget {
  const _BurbujaPrivada(this.m);
  final MensajeChatFila m;

  @override
  Widget build(BuildContext context) {
    final propia = m.direccion == 'saliente';
    return Burbuja(
      key: Key('burbuja-${m.id}'),
      propia: propia,
      texto: m.texto,
      pie: propia ? EstadoMensajePropio(m) : Text(horaCorta(m.creadoEn)),
      alTocar: propia ? () => context.push('/mensajes/${m.id}/camino') : null,
    );
  }
}
