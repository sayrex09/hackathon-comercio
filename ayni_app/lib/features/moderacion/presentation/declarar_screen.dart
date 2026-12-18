import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../community/application/comunidad_providers.dart';
import '../../community/presentation/widgets.dart';
import 'moderacion_accion.dart';

/// Tipos en el orden de Figma; Huaico se añade por D14.
const _tipos = <String, (String, Icono)>{
  'sismo': ('Sismo', Icono.alert),
  'incendio': ('Incendio', Icono.flame),
  'inundacion': ('Inundación', Icono.droplet),
  'huaico': ('Huaico', Icono.alert),
  'otro': ('Otro', Icono.info),
};

const _radios = [1000, 2000, 5000, 10000, 20000];
const _tituloMinimo = 3;
const _tituloMaximo = 120;

/// «¿Qué está pasando?». Título, indicaciones, radio y centro no salen en
/// Figma, pero el servidor los usa y el panel anterior ya los ofrecía.
class DeclararScreen extends ConsumerStatefulWidget {
  const DeclararScreen({super.key});

  @override
  ConsumerState<DeclararScreen> createState() => _DeclararScreenState();
}

class _DeclararScreenState extends ConsumerState<DeclararScreen> {
  final _titulo = TextEditingController();
  final _indicaciones = TextEditingController();
  String _tipo = 'sismo';
  int _radio = 2000;
  bool _ocupado = false;
  String? _errorTitulo;

  static const _aviso =
      'Todos los vecinos de la zona pasarán a Modo Emergencia.';

  @override
  void dispose() {
    _titulo.dispose();
    _indicaciones.dispose();
    super.dispose();
  }

  Future<void> _declarar() async {
    final escrito = _titulo.text.trim();
    if (escrito.isNotEmpty &&
        (escrito.length < _tituloMinimo || escrito.length > _tituloMaximo)) {
      setState(
        () => _errorTitulo =
            'Escribe entre $_tituloMinimo y $_tituloMaximo letras, o déjalo '
            'vacío.',
      );
      return;
    }
    setState(() {
      _errorTitulo = null;
      _ocupado = true;
    });
    final centro = ref.read(ubicacionProvider).ubicacion;
    final indicaciones = _indicaciones.text.trim();
    final api = ref.read(apiComunidadProvider);
    final id = await ejecutarModeracion(
      context,
      ref,
      () => api.declararEmergencia(
        titulo: escrito.isEmpty ? _tipos[_tipo]!.$1 : escrito,
        tipo: _tipo,
        lat: centro.lat,
        lng: centro.lng,
        radioM: _radio,
        descripcion: indicaciones.isEmpty ? null : indicaciones,
      ),
    );
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (id != null) context.pushReplacement('/moderacion/activa/$id');
  }

  @override
  Widget build(BuildContext context) => AyniPantalla(
    lectura: '¿Qué está pasando? $_aviso',
    hijos: [
      const AyniTitular(titulo: '¿Qué está pasando?'),
      AyniLista(
        hijos: [
          for (final t in _tipos.entries)
            AyniFila(
              key: Key('em-tipo-${t.key}'),
              icono: t.value.$2,
              titulo: t.value.$1,
              tono: _tipo == t.key ? TonoFila.elegida : TonoFila.marca,
              alTocar: () => setState(() => _tipo = t.key),
            ),
        ],
      ),
      Text(
        _aviso,
        style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
      ),
      AyniCampo(
        etiqueta: 'Título (opcional)',
        pista: 'Sismo 7.0 — Lima',
        controlador: _titulo,
        claveCampo: const Key('em-titulo'),
        error: _errorTitulo,
      ),
      AyniCampo(
        etiqueta: 'Indicaciones (opcional)',
        controlador: _indicaciones,
      ),
      Text(
        'Radio afectado',
        style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
      ),
      AyniGrupoSegmentos<int>(
        opciones: {for (final m in _radios) m: formatoRadio(m)},
        valor: _radio,
        alCambiar: (m) => setState(() => _radio = m),
      ),
      const BarraUbicacion(compacta: true),
    ],
    pie: [
      AyniBoton(
        'Declarar emergencia',
        key: const Key('declarar'),
        estilo: EstiloBoton.emergencia,
        alPresionar: _ocupado ? null : _declarar,
      ),
      AyniBoton(
        'Cancelar',
        estilo: EstiloBoton.secundario,
        alPresionar: _ocupado ? null : () => context.pop(),
      ),
    ],
  );
}
