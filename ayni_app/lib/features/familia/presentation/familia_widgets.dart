import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../application/familia_providers.dart';
import '../data/familia_database.dart';

// Mi familia NO importa Supabase, la red ni el motor de sincronización
// (test/familia/familia_aislamiento_test.dart lo comprueba). Lo único que
// puede salir del teléfono pasa por features/busqueda, con confirmación.

void avisarFamilia(BuildContext c, String t) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));

Future<bool> confirmarBorrado(
  BuildContext context,
  String titulo,
  String texto,
) async =>
    await mostrarAyniHoja<bool>(
      context,
      titulo: titulo,
      hijos: (hoja) => [
        Text(texto, style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto)),
        AyniBoton(
          'Eliminar',
          key: const Key('confirmar-borrado'),
          estilo: EstiloBoton.emergencia,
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

/// Contactos de emergencia de un familiar o, con `null`, del hogar.
class ListaContactos extends ConsumerWidget {
  const ListaContactos({required this.miembroId, super.key});

  final String? miembroId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista =
        ref.watch(contactosProvider(miembroId)).value ??
        const <ContactoEmergencia>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AyniEspacio.e12,
      children: [
        Text(
          miembroId == null ? 'Contactos del hogar' : 'Contactos de emergencia',
          style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
        ),
        if (lista.isEmpty)
          const AyniVacio('Sin contactos.', icono: Icono.phone)
        else
          AyniLista(
            hijos: [for (final c in lista) _FilaContacto(c, miembroId)],
          ),
        AyniBoton(
          'Agregar contacto',
          key: Key('agregar-contacto-${miembroId ?? 'hogar'}'),
          estilo: EstiloBoton.secundario,
          alPresionar: () => _editarContacto(context, ref, miembroId, null),
        ),
      ],
    );
  }
}

class _FilaContacto extends ConsumerWidget {
  const _FilaContacto(this.c, this.miembroId);

  final ContactoEmergencia c;
  final String? miembroId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    children: [
      Expanded(
        child: AyniPersona(
          key: Key('contacto-${c.nombre}'),
          nombre: c.nombre,
          detalle: [c.telefono, ?c.relacion].join(' · '),
          alTocar: () => _editarContacto(context, ref, miembroId, c),
        ),
      ),
      IconButton(
        key: Key('eliminar-contacto-${c.nombre}'),
        tooltip: 'Eliminar a ${c.nombre}',
        constraints: const BoxConstraints.tightFor(width: 48, height: 48),
        icon: const AyniIcono(Icono.alert, color: AyniColor.textoSec),
        onPressed: () async {
          final si = await confirmarBorrado(
            context,
            '¿Eliminar a ${c.nombre}?',
            'Se borra de este celular.',
          );
          if (!si) return;
          final repo = await ref.read(familiaRepositorioProvider.future);
          await repo.eliminarContacto(c.id);
        },
      ),
    ],
  );
}

Future<void> _editarContacto(
  BuildContext context,
  WidgetRef ref,
  String? miembroId,
  ContactoEmergencia? c,
) async {
  final repo = await ref.read(familiaRepositorioProvider.future);
  if (!context.mounted) return;
  await mostrarAyniHoja<void>(
    context,
    titulo: c == null ? 'Nuevo contacto' : 'Editar contacto',
    hijos: (_) => [
      _FormularioContacto(
        contacto: c,
        guardar: (nombre, telefono, relacion, prioridad) => c == null
            ? repo
                  .agregarContacto(
                    miembroId: miembroId,
                    nombre: nombre,
                    telefono: telefono,
                    relacion: relacion,
                    prioridad: prioridad,
                  )
                  .then((_) {})
            : repo.actualizarContacto(
                c.copyWith(
                  nombre: nombre,
                  telefono: telefono,
                  relacion: Value(
                    relacion.trim().isEmpty ? null : relacion.trim(),
                  ),
                  prioridad: prioridad,
                ),
              ),
      ),
    ],
  );
}

class _FormularioContacto extends StatefulWidget {
  const _FormularioContacto({required this.contacto, required this.guardar});

  final ContactoEmergencia? contacto;
  final Future<void> Function(String, String, String, int) guardar;

  @override
  State<_FormularioContacto> createState() => _FormularioContactoState();
}

class _FormularioContactoState extends State<_FormularioContacto> {
  late final _nombre = TextEditingController(text: widget.contacto?.nombre);
  late final _telefono = TextEditingController(text: widget.contacto?.telefono);
  late final _relacion = TextEditingController(text: widget.contacto?.relacion);
  late int _prioridad = widget.contacto?.prioridad ?? 1;
  String? _error;

  @override
  void dispose() {
    for (final c in [_nombre, _telefono, _relacion]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _guardar() async {
    try {
      await widget.guardar(
        _nombre.text,
        _telefono.text,
        _relacion.text,
        _prioridad,
      );
      if (mounted) Navigator.of(context).pop();
    } on ArgumentError catch (e) {
      setState(() => _error = '${e.message}');
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AyniEspacio.e12,
    children: [
      AyniCampo(
        etiqueta: 'Nombre',
        controlador: _nombre,
        claveCampo: const Key('c-nombre'),
      ),
      AyniCampo(
        etiqueta: 'Teléfono',
        controlador: _telefono,
        teclado: TextInputType.phone,
        claveCampo: const Key('c-telefono'),
      ),
      AyniCampo(etiqueta: 'Relación (opcional)', controlador: _relacion),
      Text(
        'Prioridad',
        style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
      ),
      AyniGrupoSegmentos<int>(
        opciones: const {1: '1', 2: '2', 3: '3'},
        valor: _prioridad,
        alCambiar: (p) => setState(() => _prioridad = p),
      ),
      if (_error != null)
        AyniAviso(
          _error!,
          key: const Key('c-error'),
          tono: TonoAviso.emergencia,
        ),
      AyniBoton(
        'Guardar',
        key: const Key('guardar-contacto'),
        alPresionar: _guardar,
      ),
    ],
  );
}
