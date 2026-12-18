import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../shared/widgets/ayni_ui.dart' show AyniFila, AyniLista, Icono;
import '../application/familia_providers.dart';
import '../data/familia_database.dart';
import '../data/familia_repository.dart';
import '../data/selector_foto.dart';
import 'familia_comunes.dart';
import 'familia_widgets.dart' show ListaContactos;
import '../rostro/application/rostro_providers.dart';
import 'perfil_busqueda_form.dart';

// Igual que el resto de features/familia: sin Supabase, sin red y sin sync
// (test/familia/familia_aislamiento_test.dart). «Reportar como
// desaparecido» vive en features/busqueda y se abre por ruta, no por import.

/// Foto del integrante en un círculo, o un ícono si no tiene.
class AvatarFamiliar extends ConsumerWidget {
  const AvatarFamiliar({required this.miembroId, this.radio = 22, super.key});
  final String miembroId;
  final double radio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final foto = ref.watch(fotoFamiliarProvider(miembroId)).value;
    return CircleAvatar(
      radius: radio,
      backgroundColor: AyniPaleta.marca.suave,
      foregroundImage: foto == null ? null : MemoryImage(foto),
      child: Icon(Icons.person, color: AyniPaleta.marca.principal),
    );
  }
}

enum _ModoNacimiento { fecha, edad, anio }

/// «Agregar familiar» (id nulo) y «Editar familiar»: el mismo formulario.
/// Al editar también muestra la sección de emergencia, sus contactos y su
/// perfil de búsqueda (necesitan un integrante ya guardado).
class MiembroScreen extends ConsumerStatefulWidget {
  const MiembroScreen({this.id, super.key});
  final String? id;

  @override
  ConsumerState<MiembroScreen> createState() => _MiembroState();
}

class _MiembroState extends ConsumerState<MiembroScreen> {
  final _nombre = TextEditingController();
  final _fecha = TextEditingController();
  final _edad = TextEditingController();
  final _anio = TextEditingController();
  final _sangre = TextEditingController();
  final _condiciones = TextEditingController();
  final _medicacion = TextEditingController();
  final _notas = TextEditingController();
  final _desc = TextEditingController();
  final _senas = TextEditingController();
  final _telefono = TextEditingController();

  List<TextEditingController> get _controles => [
    _nombre,
    _fecha,
    _edad,
    _anio,
    _sangre,
    _condiciones,
    _medicacion,
    _notas,
    _desc,
    _senas,
    _telefono,
  ];

  String? _parentesco;
  var _modo = _ModoNacimiento.fecha;
  ContactoHogar? _contacto;
  String? _contactoMiembro;
  List<Miembro> _otros = const [];

  Uint8List? _fotoGuardada;
  Uint8List? _fotoNueva;
  var _quitarFoto = false;

  Miembro? _original;
  var _cargado = false;
  var _guardando = false;
  var _saliendo = false;
  var _firmaInicial = '';

  String? _errNombre;
  String? _errParentesco;
  String? _errNacimiento;
  String? _errTelefono;
  String? _errContacto;

  Uint8List? get _foto => _quitarFoto ? null : (_fotoNueva ?? _fotoGuardada);

  @override
  void initState() {
    super.initState();
    Future.microtask(_cargar);
  }

  Future<void> _cargar() async {
    final repo = await ref.read(familiaRepositorioProvider.future);
    final todos = await repo.miembros();
    final id = widget.id;
    final m = id == null ? null : await repo.miembro(id);
    final perfil = id == null ? null : await repo.perfilBusqueda(id);
    final foto = id == null ? null : await repo.foto(id);
    if (!mounted) return;
    setState(() {
      _original = m;
      // Para «Otro familiar»: ni él mismo ni quien ya lo tiene de contacto
      // (evita referencias circulares A↔B).
      _otros = [
        for (final o in todos)
          if (o.id != id && (id == null || o.contactoMiembroId != id)) o,
      ];
      if (m != null) {
        _nombre.text = m.nombre;
        _parentesco = m.parentesco;
        final f = m.fechaNacimiento;
        if (f != null) {
          _modo = _ModoNacimiento.fecha;
          _fecha.text = _formatearFecha(f);
        } else if (m.anioNacimiento != null && m.nacimientoAproximado) {
          _modo = _ModoNacimiento.edad;
          _edad.text = '${FamiliaRepository.edadEn(m, DateTime.now())}';
        } else if (m.anioNacimiento != null) {
          // Solo el año (registros anteriores o del Rediseño v4): se
          // conserva como año, sin volverlo una edad aproximada.
          _modo = _ModoNacimiento.anio;
          _anio.text = '${m.anioNacimiento}';
        }
        _sangre.text = m.grupoSanguineo ?? '';
        _condiciones.text = m.condicionesMedicas ?? '';
        _medicacion.text = m.medicacion ?? '';
        _notas.text = m.notas ?? '';
        _desc.text = perfil?.descripcionFisica ?? '';
        _senas.text = perfil?.senasParticulares ?? '';
        _contacto = ContactoHogar.values
            .where((c) => c.name == m.contactoTipo)
            .firstOrNull;
        _telefono.text = m.contactoTelefono ?? '';
        _contactoMiembro = m.contactoMiembroId;
        if (_otros.every((o) => o.id != _contactoMiembro)) {
          _contactoMiembro = null;
        }
      }
      _fotoGuardada = foto;
      _cargado = true;
      _firmaInicial = _firma();
    });
    for (final c in _controles) {
      c.addListener(_refrescar);
    }
  }

  void _refrescar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final c in _controles) {
      c.dispose();
    }
    super.dispose();
  }

  /// Huella de todo lo editable, para saber si hay cambios sin guardar.
  String _firma() => [
    for (final c in _controles) c.text,
    _parentesco,
    _modo.name,
    _contacto?.name,
    _contactoMiembro,
    _fotoNueva?.length,
    _quitarFoto,
  ].join('\u0001');

  bool get _sucio => _cargado && _firma() != _firmaInicial;

  static String _formatearFecha(DateTime f) =>
      '${f.day.toString().padLeft(2, '0')}/'
      '${f.month.toString().padLeft(2, '0')}/${f.year}';

  /// «25/12/2015», «25-12-2015» o «25 12 2015». Lanza [FormatException]
  /// con un mensaje para la persona.
  static DateTime? _leerFecha(String texto) {
    final t = texto.trim();
    if (t.isEmpty) return null;
    final m = RegExp(r'^(\d{1,2})[/\-. ](\d{1,2})[/\-. ](\d{4})$')
        .firstMatch(t);
    if (m == null) {
      throw const FormatException(
        'Escribe día/mes/año, por ejemplo 25/12/2015.',
      );
    }
    final d = int.parse(m[1]!);
    final mes = int.parse(m[2]!);
    final a = int.parse(m[3]!);
    final f = DateTime(a, mes, d);
    if (f.day != d || f.month != mes) {
      throw const FormatException('Esa fecha no existe.');
    }
    return f;
  }

  /// Valida y arma los datos, o devuelve null y marca los errores.
  DatosFamiliar? _validar() {
    final hoy = DateTime.now();
    String? errNac;
    DateTime? fecha;
    int? edad;
    int? anio;
    switch (_modo) {
      case _ModoNacimiento.fecha:
        try {
          fecha = _leerFecha(_fecha.text);
        } on FormatException catch (e) {
          errNac = e.message;
        }
      case _ModoNacimiento.edad when _edad.text.trim().isNotEmpty:
        edad = int.tryParse(_edad.text.trim());
        if (edad == null) errNac = 'Escribe la edad solo con números.';
      case _ModoNacimiento.anio when _anio.text.trim().isNotEmpty:
        anio = int.tryParse(_anio.text.trim());
        if (anio == null) errNac = 'Escribe el año solo con números.';
      case _:
        break;
    }
    errNac ??= FamiliaRepository.errorNacimiento(
      fecha: fecha,
      edad: edad,
      anio: anio,
      hoy: hoy,
    );
    String? errTel;
    if (_contacto == ContactoHogar.telefono) {
      try {
        FamiliaRepository.telefonoHogar(_telefono.text);
      } on ArgumentError catch (e) {
        errTel = '${e.message}';
      }
    }
    setState(() {
      _errNombre = FamiliaRepository.errorNombre(_nombre.text);
      _errParentesco = _parentesco == null ? 'Elige el parentesco.' : null;
      _errNacimiento = errNac;
      _errTelefono = errTel;
      _errContacto =
          _contacto == ContactoHogar.familiar && _contactoMiembro == null
          ? 'Elige al familiar de contacto.'
          : null;
    });
    if ([
      _errNombre,
      _errParentesco,
      _errNacimiento,
      _errTelefono,
      _errContacto,
    ].any((e) => e != null)) {
      return null;
    }
    String? t(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    return DatosFamiliar(
      nombre: _nombre.text,
      parentesco: _parentesco,
      fechaNacimiento: fecha,
      edadAproximada: edad,
      anioNacimiento: anio,
      grupoSanguineo: t(_sangre),
      condicionesMedicas: t(_condiciones),
      medicacion: t(_medicacion),
      notas: t(_notas),
      descripcionFisica: t(_desc),
      senasParticulares: t(_senas),
      contacto: _contacto,
      contactoTelefono: t(_telefono),
      contactoMiembroId: _contactoMiembro,
      fotoNueva: _quitarFoto ? null : _fotoNueva,
      quitarFoto: _quitarFoto,
    );
  }

  /// Guarda y vuelve a la ficha o, con [registrarRostro], abre el registro
  /// del rostro en su lugar («Registrar su rostro (opcional)»): el rostro
  /// necesita un familiar ya guardado.
  Future<void> _guardarMiembro({bool registrarRostro = false}) async {
    if (_guardando) return;
    FocusScope.of(context).unfocus();
    final datos = _validar();
    if (datos == null) {
      avisarFamilia(context, 'Revisa los campos marcados en rojo.');
      return;
    }
    final repo = await ref.read(familiaRepositorioProvider.future);
    final id = _original?.id;
    final dup = await repo.posibleDuplicado(datos.nombre, excluirId: id);
    if (!mounted) return;
    if (dup != null) {
      final seguir = await confirmarFamilia(
        context,
        'Ya registraste a «${dup.nombre}»',
        '¿Es otra persona con el mismo nombre? Si es la misma, mejor '
            'edita su registro para no duplicarla.',
        confirmar: 'Guardar de todos modos',
        clave: const Key('confirmar-duplicado'),
      );
      if (!seguir || !mounted) return;
    }
    setState(() => _guardando = true);
    String? guardadoId;
    final ok = await guardarFamilia(context, () async {
      final guardado = await repo.guardarFamiliar(datos, id: id);
      // Confirma que quedó escrito antes de decir «guardado».
      if (await repo.miembro(guardado) == null) {
        throw StateError('no se encontró tras guardar');
      }
      guardadoId = guardado;
    });
    if (!mounted) return;
    setState(() => _guardando = false);
    if (ok) {
      _saliendo = true;
      avisarFamilia(context, 'Guardado en el teléfono.');
      if (registrarRostro && guardadoId != null) {
        context.pushReplacement('/familia/$guardadoId/rostro');
      } else {
        Navigator.of(context).pop();
      }
    }
  }

  Future<void> _elegirFoto(OrigenFoto origen) async {
    final elegir = ref.read(selectorFotoProvider);
    final Uint8List? bytes;
    try {
      bytes = await elegir(origen);
    } on PlatformException {
      if (mounted) {
        avisarFamilia(
          context,
          origen == OrigenFoto.camara
              ? 'No se pudo abrir la cámara.'
              : 'No se pudo abrir tus fotos.',
        );
      }
      return;
    }
    if (bytes == null || !mounted) return;
    if (bytes.length > maxBytesFoto) {
      avisarFamilia(context, 'La foto es muy pesada. Prueba con otra.');
      return;
    }
    setState(() {
      _fotoNueva = bytes;
      _quitarFoto = false;
    });
  }

  Future<void> _salirSinGuardar() async {
    final salir = await confirmarFamilia(
      context,
      '¿Salir sin guardar?',
      'Se perderán los cambios que hiciste en este formulario.',
      confirmar: 'Salir sin guardar',
      cancelar: 'Seguir editando',
      clave: const Key('confirmar-descartar'),
    );
    if (!salir || !mounted) return;
    setState(() => _saliendo = true);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final o = _original;
    final cifrada = ref.watch(familiaAbiertaProvider).value?.cifrada ?? false;
    return PopScope(
      canPop: _saliendo || !_sucio,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _salirSinGuardar();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.id == null ? 'Agregar familiar' : 'Editar familiar',
          ),
          actions: [
            if (o != null)
              IconButton(
                key: const Key('eliminar-integrante'),
                tooltip: 'Eliminar familiar',
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final si = await confirmarFamilia(
                    context,
                    '¿Eliminar a ${o.nombre}?',
                    'También se eliminan su foto, su rostro, sus contactos y '
                        'su perfil de búsqueda. No se puede deshacer.',
                  );
                  if (!si || !context.mounted) return;
                  final repo = await ref.read(
                    familiaRepositorioProvider.future,
                  );
                  await repo.eliminarMiembro(o.id);
                  _saliendo = true;
                  // La ficha de abajo ya no existe: vuelve a la lista.
                  if (context.mounted) context.go('/familia');
                },
              ),
          ],
        ),
        // El cuerpo se encoge con el teclado; la barra de botones va dentro
        // del cuerpo para quedar SIEMPRE encima del teclado.
        body: !_cargado
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      key: const Key('formulario-familiar'),
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        _Encabezado(cifrada: cifrada),
                        const SizedBox(height: 16),
                        _datosBasicos(),
                        const SizedBox(height: 16),
                        _senasYDescripcion(),
                        const SizedBox(height: 16),
                        _contactoHogar(),
                        const SizedBox(height: 16),
                        _salud(),
                        const SizedBox(height: 16),
                        _emergencia(o),
                      ],
                    ),
                  ),
                  _BarraGuardar(
                    guardando: _guardando,
                    onGuardar: _guardarMiembro,
                    onCancelar: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _datosBasicos() {
    final opciones = [
      ...opcionesParentesco,
      // Un parentesco escrito a mano en versiones anteriores se conserva.
      if (_parentesco != null && !opcionesParentesco.contains(_parentesco))
        _parentesco!,
    ];
    return _Seccion(
      icono: Icons.badge_outlined,
      titulo: 'Datos básicos',
      descripcion: 'Información principal del familiar',
      children: [
        TextField(
          key: const Key('m-nombre'),
          controller: _nombre,
          maxLength: largoMaximoNombre,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'Nombre completo *',
            errorText: _errNombre,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          key: const Key('m-parentesco'),
          initialValue: _parentesco,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: 'Parentesco *',
            errorText: _errParentesco,
          ),
          items: [
            for (final p in opciones)
              DropdownMenuItem(value: p, child: Text(p)),
          ],
          onChanged: (p) => setState(() {
            _parentesco = p;
            _errParentesco = null;
          }),
        ),
        const SizedBox(height: 16),
        Text(
          'Fecha de nacimiento o edad',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              key: const Key('modo-fecha'),
              label: const Text('Sé la fecha'),
              selected: _modo == _ModoNacimiento.fecha,
              onSelected: (_) => setState(() {
                _modo = _ModoNacimiento.fecha;
                _errNacimiento = null;
              }),
            ),
            ChoiceChip(
              key: const Key('modo-edad'),
              label: const Text('Solo sé su edad'),
              selected: _modo == _ModoNacimiento.edad,
              onSelected: (_) => setState(() {
                _modo = _ModoNacimiento.edad;
                _errNacimiento = null;
              }),
            ),
            ChoiceChip(
              key: const Key('modo-anio'),
              label: const Text('Solo sé el año'),
              selected: _modo == _ModoNacimiento.anio,
              onSelected: (_) => setState(() {
                _modo = _ModoNacimiento.anio;
                _errNacimiento = null;
              }),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (_modo == _ModoNacimiento.fecha)
          TextField(
            key: const Key('m-fecha'),
            controller: _fecha,
            keyboardType: TextInputType.datetime,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9/\-. ]')),
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              labelText: 'Fecha de nacimiento (opcional)',
              hintText: 'día/mes/año, ej. 25/12/2015',
              errorText: _errNacimiento,
              errorMaxLines: 3,
            ),
          )
        else if (_modo == _ModoNacimiento.anio)
          TextField(
            key: const Key('m-anio'),
            controller: _anio,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            decoration: InputDecoration(
              labelText: 'Año de nacimiento (opcional)',
              hintText: 'ej. 1980',
              errorText: _errNacimiento,
              errorMaxLines: 3,
            ),
          )
        else
          TextField(
            key: const Key('m-edad'),
            controller: _edad,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            decoration: InputDecoration(
              labelText: 'Edad aproximada (opcional)',
              suffixText: 'años',
              errorText: _errNacimiento,
              errorMaxLines: 3,
            ),
          ),
      ],
    );
  }

  Widget _senasYDescripcion() {
    final foto = _foto;
    return _Seccion(
      icono: Icons.visibility_outlined,
      titulo: 'Señas y descripción',
      descripcion: 'Detalles que ayudan a reconocerlo',
      children: [
        TextField(
          key: const Key('m-descripcion'),
          controller: _desc,
          maxLines: 3,
          minLines: 1,
          maxLength: 300,
          decoration: const InputDecoration(
            labelText: 'Descripción física (opcional)',
            hintText: 'Estatura, contextura, color de cabello y de ojos…',
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          key: const Key('m-senas'),
          controller: _senas,
          maxLines: 2,
          minLines: 1,
          maxLength: 200,
          decoration: const InputDecoration(
            labelText: 'Seña particular (opcional)',
            hintText: 'Cicatriz, lunar, algo que lo distinga…',
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Foto de referencia (opcional)',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        if (foto != null)
          ClipRRect(
            key: const Key('foto-vista-previa'),
            borderRadius: BorderRadius.circular(AyniMedidas.radioControl),
            child: Image.memory(
              foto,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              semanticLabel: 'Foto de referencia del familiar',
              errorBuilder: (_, _, _) => const SizedBox(
                height: 80,
                child: Center(child: Text('No se pudo mostrar la foto.')),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const Key('foto-camara'),
              onPressed: () => _elegirFoto(OrigenFoto.camara),
              icon: const Icon(Icons.photo_camera_outlined),
              label: Text(foto == null ? 'Tomar foto' : 'Tomar otra'),
            ),
            OutlinedButton.icon(
              key: const Key('foto-galeria'),
              onPressed: () => _elegirFoto(OrigenFoto.galeria),
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(foto == null ? 'Elegir de mis fotos' : 'Cambiar'),
            ),
            if (foto != null)
              TextButton.icon(
                key: const Key('foto-quitar'),
                onPressed: () => setState(() {
                  _fotoNueva = null;
                  _quitarFoto = _fotoGuardada != null;
                }),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Quitar foto'),
              ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'La foto queda solo dentro de Mi familia en este teléfono: no se '
          'guarda en tu galería, no va en los avisos y no se envía.',
          style: TextStyle(color: AyniPaleta.textoSuave),
        ),
        if (_puedeRegistrarRostro) ...[
          const SizedBox(height: 12),
          AyniLista(
            hijos: [
              AyniFila(
                key: const Key('m-registrar-rostro'),
                icono: Icono.camera,
                titulo: 'Registrar su rostro (opcional)',
                detalle: widget.id == null
                    ? 'Ayuda a reconocerlo si se pierde. Primero se guarda '
                          'el familiar.'
                    : 'Ayuda a reconocerlo si se pierde. Primero se guardan '
                          'los cambios.',
                alTocar: _guardando
                    ? null
                    : () => _guardarMiembro(registrarRostro: true),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Figma «Familia · 2»: la fila del rostro. Al editar solo aparece si aún
  /// no tiene rostro (borrarlo se hace desde la ficha).
  bool get _puedeRegistrarRostro {
    final id = widget.id;
    if (id == null) return true;
    final activo = ref.watch(rostroActivoProvider).value ?? false;
    return !activo || (ref.watch(muestrasRostroProvider(id)).value ?? 0) == 0;
  }

  Widget _contactoHogar() {
    final otros = _otros;
    return _Seccion(
      icono: Icons.call_outlined,
      titulo: 'Contacto del hogar',
      descripcion: '¿Cómo se puede contactar a alguien responsable?',
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (c, texto, icono) in const [
              (ContactoHogar.telefono, 'Teléfono', Icons.phone_outlined),
              (ContactoHogar.familiar, 'Otro familiar', Icons.people_outline),
              (ContactoHogar.ninguno, 'Sin contacto', Icons.phone_disabled),
            ])
              ChoiceChip(
                key: Key('hogar-${c.name}'),
                avatar: Icon(icono, size: 20),
                label: Text(texto),
                selected: _contacto == c,
                onSelected: (_) => setState(() {
                  _contacto = c;
                  _errTelefono = null;
                  _errContacto = null;
                }),
              ),
          ],
        ),
        if (_contacto == ContactoHogar.telefono) ...[
          const SizedBox(height: 12),
          TextField(
            key: const Key('m-contacto-tel'),
            controller: _telefono,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\- ]')),
              LengthLimitingTextInputFormatter(20),
            ],
            decoration: InputDecoration(
              labelText: 'Número de teléfono *',
              hintText: 'ej. 987 654 321',
              helperText: 'Solo para ti: no aparece en avisos públicos.',
              helperMaxLines: 2,
              errorText: _errTelefono,
            ),
          ),
        ],
        if (_contacto == ContactoHogar.familiar) ...[
          const SizedBox(height: 12),
          if (otros.isEmpty)
            const Text(
              'Aún no hay otro familiar que pueda ser su contacto. Registra '
              'primero a esa persona o elige «Teléfono».',
            )
          else
            DropdownButtonFormField<String>(
              key: const Key('m-contacto-familiar'),
              initialValue: _contactoMiembro,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Familiar responsable *',
                errorText: _errContacto,
              ),
              items: [
                for (final m in otros)
                  DropdownMenuItem(
                    value: m.id,
                    child: Text(
                      [
                        m.nombre,
                        if (m.parentesco != null) m.parentesco!,
                      ].join(' · '),
                    ),
                  ),
              ],
              onChanged: (v) => setState(() {
                _contactoMiembro = v;
                _errContacto = null;
              }),
            ),
        ],
      ],
    );
  }

  Widget _salud() => _Seccion(
    icono: Icons.medical_information_outlined,
    titulo: 'Salud y notas',
    descripcion: 'Solo para ti: nunca va en un aviso público',
    children: [
      TextField(
        controller: _sangre,
        decoration: const InputDecoration(
          labelText: 'Grupo sanguíneo (opcional)',
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('m-condiciones'),
        controller: _condiciones,
        maxLines: 2,
        minLines: 1,
        decoration: const InputDecoration(
          labelText: 'Condiciones médicas / alergias (opcional)',
        ),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _medicacion,
        decoration: const InputDecoration(labelText: 'Medicación (opcional)'),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _notas,
        maxLines: 2,
        minLines: 1,
        decoration: const InputDecoration(labelText: 'Notas (opcional)'),
      ),
    ],
  );

  Widget _emergencia(Miembro? o) => _Seccion(
    icono: Icons.health_and_safety_outlined,
    titulo: 'En caso de emergencia',
    descripcion: 'Información importante para ayudarte durante una emergencia',
    tono: AyniPaleta.emergencia,
    children: o == null
        ? const [
            Text(
              'Guarda primero al familiar. Después podrás añadir sus '
              'contactos de emergencia y, si se pierde, reportarlo como '
              'desaparecido.',
            ),
          ]
        : [
            _EstadoReporte(miembroId: o.id),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('reportar-desaparecido'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AyniPaleta.emergencia.texto,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () =>
                  GoRouter.of(context).push('/familia/${o.id}/reportar'),
              icon: const Icon(Icons.person_search),
              label: const Text('Reportar como desaparecido'),
            ),
            const SizedBox(height: 4),
            const Text(
              'Antes de publicar nada te mostraremos qué datos saldrían y '
              'te pediremos autorización.',
              style: TextStyle(color: AyniPaleta.textoSuave),
            ),
            const Divider(height: 32),
            ListaContactos(miembroId: o.id),
            const Divider(height: 32),
            PerfilBusquedaForm(miembro: o),
          ],
  );
}

/// Estado REAL del último aviso de búsqueda (lo que hay en la base).
class _EstadoReporte extends ConsumerWidget {
  const _EstadoReporte({required this.miembroId});
  final String miembroId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(ultimoReporteProvider(miembroId)).value;
    final (icono, texto) = switch (s?.estado) {
      null => (Icons.check_circle_outline, 'No tiene avisos de búsqueda.'),
      'borrador' => (Icons.schedule, 'Aviso preparado, aún sin publicar.'),
      'activa' => (Icons.campaign, 'Aviso de búsqueda publicado.'),
      'encontrada' => (Icons.verified, 'Último aviso: ya apareció.'),
      'cancelada' => (Icons.cancel_outlined, 'Último aviso: cancelado.'),
      final otro => (Icons.info_outline, 'Aviso: $otro'),
    };
    return Row(
      key: const Key('estado-reporte'),
      children: [
        Icon(icono, color: AyniPaleta.emergencia.texto),
        const SizedBox(width: 8),
        Expanded(child: Text(texto)),
      ],
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.cifrada});
  final bool cifrada;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            'assets/images/ayni_simbolo.png',
            height: 44,
            excludeFromSemantics: true,
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Registra a un familiar de tu hogar para mantener su '
              'información protegida y disponible durante emergencias.',
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Container(
        key: const Key('aviso-guardado-local'),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AyniPaleta.marca.suave,
          borderRadius: BorderRadius.circular(AyniMedidas.radioControl),
          border: Border.all(
            color: AyniPaleta.marca.principal.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              cifrada ? Icons.lock_outline : Icons.phone_android,
              color: AyniPaleta.marca.texto,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                textoPrivacidadFamilia(cifrada: cifrada),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AyniPaleta.marca.texto,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Tarjeta de sección del formulario (título como encabezado de TalkBack).
class _Seccion extends StatelessWidget {
  const _Seccion({
    required this.icono,
    required this.titulo,
    required this.descripcion,
    required this.children,
    this.tono = AyniPaleta.marca,
  });

  final IconData icono;
  final String titulo;
  final String descripcion;
  final List<Widget> children;
  final TonoFuncion tono;

  @override
  // La sombra va en un DecoratedBox SIN color y el fondo en un Material:
  // así las listas internas (contactos) muestran su efecto al tocarlas.
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
      boxShadow: AyniMedidas.sombra,
    ),
    child: Material(
      color: AyniPaleta.superficie,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
        side: const BorderSide(color: AyniPaleta.borde),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: tono.suave,
                  child: Icon(icono, color: tono.texto),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          titulo,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Text(
                        descripcion,
                        style: const TextStyle(color: AyniPaleta.textoSuave),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    ),
  );
}

class _BarraGuardar extends StatelessWidget {
  const _BarraGuardar({
    required this.guardando,
    required this.onGuardar,
    required this.onCancelar,
  });

  final bool guardando;
  final VoidCallback onGuardar;
  final VoidCallback onCancelar;

  @override
  Widget build(BuildContext context) {
    final cancelar = OutlinedButton(
      key: const Key('cancelar-integrante'),
      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      onPressed: guardando ? null : onCancelar,
      child: const Text('Cancelar', textAlign: TextAlign.center),
    );
    final guardar = FilledButton.icon(
      key: const Key('guardar-integrante'),
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      onPressed: guardando ? null : onGuardar,
      icon: guardando
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.save_outlined),
      label: const Text('Guardar familiar', textAlign: TextAlign.center),
    );
    // Con letra grande (≥ 150 %) los dos botones lado a lado partían
    // «Cancelar» letra por letra y la barra no cabía encima del teclado:
    // se apilan, «Guardar» arriba.
    final grande = MediaQuery.textScalerOf(context).scale(10) >= 15;
    return Material(
      color: AyniPaleta.superficie,
      elevation: 8,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: grande
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [guardar, const SizedBox(height: 8), cancelar],
                )
              : Row(
                  children: [
                    Expanded(child: cancelar),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: guardar),
                  ],
                ),
        ),
      ),
    );
  }
}
