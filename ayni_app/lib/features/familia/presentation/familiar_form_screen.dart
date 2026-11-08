import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../application/familia_providers.dart';
import '../data/familia_database.dart';
import '../data/familia_repository.dart';
import 'familia_widgets.dart';

const _parentescos = ['Hijo/a', 'Nieto/a', 'Papá/Mamá', 'Hermano/a'];
const _otro = 'Otro';

/// Alta (sin [id]) o edición de un familiar.
class FamiliarFormScreen extends ConsumerStatefulWidget {
  const FamiliarFormScreen({this.id, super.key});

  final String? id;

  @override
  ConsumerState<FamiliarFormScreen> createState() => _FamiliarFormState();
}

class _FamiliarFormState extends ConsumerState<FamiliarFormScreen> {
  final _nombre = TextEditingController();
  final _parentescoOtro = TextEditingController();
  final _edad = TextEditingController();
  final _senas = TextEditingController();
  final _descripcion = TextEditingController();
  final _estatura = TextEditingController();
  final _ropa = TextEditingController();
  final _lugares = TextEditingController();
  final _sangre = TextEditingController();
  final _condiciones = TextEditingController();
  final _medicacion = TextEditingController();
  final _notas = TextEditingController();
  String _parentesco = _parentescos.first;
  Miembro? _original;
  PerfilBusqueda? _perfil;
  late bool _cargado = widget.id == null;
  bool _masDatos = false;
  bool _guardando = false;
  String? _errorNombre;
  String? _errorEdad;

  List<TextEditingController> get _controladores => [
    _nombre,
    _parentescoOtro,
    _edad,
    _senas,
    _descripcion,
    _estatura,
    _ropa,
    _lugares,
    _sangre,
    _condiciones,
    _medicacion,
    _notas,
  ];

  @override
  void initState() {
    super.initState();
    if (widget.id != null) Future.microtask(_cargar);
  }

  Future<void> _cargar() async {
    final repo = await ref.read(familiaRepositorioProvider.future);
    final m = await repo.miembro(widget.id!);
    final p = await repo.perfilBusqueda(widget.id!);
    if (!mounted) return;
    setState(() {
      _original = m;
      _perfil = p;
      _cargado = true;
      if (m == null) return;
      _nombre.text = m.nombre;
      if (_parentescos.contains(m.parentesco)) {
        _parentesco = m.parentesco!;
      } else {
        _parentesco = _otro;
        _parentescoOtro.text = m.parentesco ?? '';
      }
      final anio = m.anioNacimiento;
      _edad.text = anio == null ? '' : '${DateTime.now().year - anio}';
      _sangre.text = m.grupoSanguineo ?? '';
      _condiciones.text = m.condicionesMedicas ?? '';
      _medicacion.text = m.medicacion ?? '';
      _notas.text = m.notas ?? '';
      _senas.text = p?.senasParticulares ?? '';
      _descripcion.text = p?.descripcionFisica ?? '';
      _estatura.text = p?.estaturaCm?.toString() ?? '';
      _ropa.text = p?.ropaHabitual ?? '';
      _lugares.text = p?.lugaresFrecuentes ?? '';
    });
  }

  @override
  void dispose() {
    for (final c in _controladores) {
      c.dispose();
    }
    super.dispose();
  }

  String? _t(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  String? get _parentescoFinal =>
      _parentesco == _otro ? _t(_parentescoOtro) : _parentesco;

  /// Año de nacimiento a partir de la edad. Si la edad no cambió se conserva
  /// el año registrado, para no desplazarlo al pasar de un año a otro.
  int? _anio(int? edad) {
    final o = _original?.anioNacimiento;
    if (edad == null) return null;
    final hoy = DateTime.now().year;
    return o != null && hoy - o == edad ? o : hoy - edad;
  }

  Future<void> _guardar() async {
    final textoEdad = _edad.text.trim();
    final edad = int.tryParse(textoEdad);
    final nombreVacio = _nombre.text.trim().isEmpty;
    final edadMala =
        textoEdad.isNotEmpty && (edad == null || edad < 0 || edad > 120);
    setState(() {
      _errorNombre = nombreVacio ? 'Escribe su nombre.' : null;
      _errorEdad = edadMala ? 'Escribe la edad en años.' : null;
    });
    if (nombreVacio || edadMala) return;
    setState(() => _guardando = true);
    final repo = await ref.read(familiaRepositorioProvider.future);
    try {
      final o = _original;
      final String id;
      if (o == null) {
        id = await repo.agregarMiembro(
          nombre: _nombre.text,
          parentesco: _parentescoFinal,
          anioNacimiento: _anio(edad),
          grupoSanguineo: _t(_sangre),
          condicionesMedicas: _t(_condiciones),
          medicacion: _t(_medicacion),
          notas: _t(_notas),
        );
      } else {
        id = o.id;
        await repo.actualizarMiembro(
          o.copyWith(
            nombre: _nombre.text,
            parentesco: Value(_parentescoFinal),
            anioNacimiento: Value(_anio(edad)),
            grupoSanguineo: Value(_t(_sangre)),
            condicionesMedicas: Value(_t(_condiciones)),
            medicacion: Value(_t(_medicacion)),
            notas: Value(_t(_notas)),
          ),
        );
      }
      await repo.guardarPerfilBusqueda(
        miembroId: id,
        descripcionFisica: _t(_descripcion),
        estaturaCm: int.tryParse(_estatura.text.trim()),
        senasParticulares: _t(_senas),
        ropaHabitual: _t(_ropa),
        lugaresFrecuentes: _t(_lugares),
        autorizados: FamiliaRepository.camposDe(
          _perfil?.camposAutorizados ?? 'nombre',
        ),
      );
      if (!mounted) return;
      avisarFamilia(context, 'Guardado en este celular.');
      context.pop();
    } on ArgumentError catch (e) {
      if (mounted) avisarFamilia(context, '${e.message}');
    } on Object catch (e) {
      if (mounted) avisarFamilia(context, 'No se pudo guardar: $e');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _eliminar(Miembro o) async {
    final si = await confirmarBorrado(
      context,
      '¿Eliminar a ${o.nombre}?',
      'También se eliminan sus contactos y sus datos de búsqueda.',
    );
    if (!si || !mounted) return;
    final repo = await ref.read(familiaRepositorioProvider.future);
    await repo.eliminarMiembro(o.id);
    if (mounted) context.go('/familia');
  }

  @override
  Widget build(BuildContext context) {
    final o = _original;
    final titulo = widget.id == null ? 'Nuevo familiar' : 'Editar datos';
    return AyniPantalla(
      lectura: '$titulo. Se guarda solo en este celular.',
      hijos: !_cargado
          ? const [AyniCargando()]
          : [
              AyniTitular(titulo: titulo),
              AyniCampo(
                etiqueta: 'Nombre',
                controlador: _nombre,
                error: _errorNombre,
                claveCampo: const Key('m-nombre'),
              ),
              Text(
                'Parentesco',
                style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
              ),
              AyniGrupoSegmentos<String>(
                opciones: {
                  for (final p in [..._parentescos, _otro]) p: p,
                },
                valor: _parentesco,
                alCambiar: (p) => setState(() => _parentesco = p),
              ),
              if (_parentesco == _otro)
                AyniCampo(
                  etiqueta: '¿Qué es tuyo?',
                  pista: 'Abuela, tío, vecina…',
                  controlador: _parentescoOtro,
                  claveCampo: const Key('m-parentesco'),
                ),
              AyniCampo(
                etiqueta: 'Edad',
                controlador: _edad,
                error: _errorEdad,
                teclado: TextInputType.number,
                claveCampo: const Key('m-edad'),
              ),
              AyniCampo(
                etiqueta: 'Señas para reconocerlo',
                pista: 'Polo rojo, lunar en la mejilla',
                ayuda: 'Se comparte solo si publicas que se perdió.',
                controlador: _senas,
                claveCampo: const Key('pb-senas'),
              ),
              AyniEnlace(
                _masDatos ? 'Ocultar más datos' : 'Agregar más datos',
                key: const Key('familiar-mas-datos'),
                alTocar: () => setState(() => _masDatos = !_masDatos),
              ),
              if (_masDatos) ..._camposExtra(),
              if (o != null) ...[
                ListaContactos(miembroId: o.id),
                AyniEnlace(
                  'Eliminar a ${o.nombre}',
                  key: const Key('eliminar-integrante'),
                  color: AyniColor.emergencia,
                  alTocar: () => _eliminar(o),
                ),
              ],
            ],
      pie: [
        AyniBoton(
          'Guardar',
          key: const Key('guardar-integrante'),
          alPresionar: !_cargado || _guardando ? null : _guardar,
        ),
      ],
    );
  }

  List<Widget> _camposExtra() => [
    AyniCampo(
      etiqueta: 'Cómo es',
      pista: 'Cabello blanco, usa bastón',
      lineas: 2,
      controlador: _descripcion,
      claveCampo: const Key('pb-descripcion'),
    ),
    AyniCampo(
      etiqueta: 'Estatura (cm)',
      teclado: TextInputType.number,
      controlador: _estatura,
    ),
    AyniCampo(etiqueta: 'Ropa habitual', controlador: _ropa),
    AyniCampo(etiqueta: 'Lugares frecuentes', controlador: _lugares),
    AyniCampo(
      etiqueta: 'Condiciones médicas o alergias',
      ayuda: 'Nunca se publica.',
      lineas: 2,
      controlador: _condiciones,
      claveCampo: const Key('m-condiciones'),
    ),
    AyniCampo(
      etiqueta: 'Medicación',
      ayuda: 'Nunca se publica.',
      controlador: _medicacion,
    ),
    AyniCampo(
      etiqueta: 'Grupo sanguíneo',
      ayuda: 'Nunca se publica.',
      controlador: _sangre,
    ),
    AyniCampo(
      etiqueta: 'Notas',
      ayuda: 'Nunca se publica.',
      lineas: 2,
      controlador: _notas,
    ),
  ];
}
