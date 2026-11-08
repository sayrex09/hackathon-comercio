import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../shared/ui/componentes.dart';
import '../../community/application/comunidad_providers.dart';
import '../../familia/application/familia_providers.dart';
import '../../familia/data/familia_database.dart';
import '../../familia/data/familia_repository.dart';
import '../application/busqueda_providers.dart';
import '../domain/aviso_busqueda.dart';

const _etiquetas = {
  CampoCompartible.nombre: 'Nombre',
  CampoCompartible.edad: 'Edad',
  CampoCompartible.descripcionFisica: 'Descripción física',
  CampoCompartible.estatura: 'Estatura',
  CampoCompartible.senasParticulares: 'Seña particular',
  CampoCompartible.ropaHabitual: 'Ropa habitual',
  CampoCompartible.lugaresFrecuentes: 'Lugares frecuentes',
};

/// «Reportar como desaparecido»: muestra qué saldría, pide autorización
/// para ESTE aviso y lo crea con el flujo de búsqueda existente
/// ([AccionesBusqueda.publicar]: aviso local + SOS en la cola offline).
/// Nada sale sin el último toque de confirmación. La foto, la salud, el
/// parentesco y los teléfonos nunca forman parte del aviso.
class ReportarDesaparecidoScreen extends ConsumerStatefulWidget {
  const ReportarDesaparecidoScreen({required this.miembroId, super.key});
  final String miembroId;

  @override
  ConsumerState<ReportarDesaparecidoScreen> createState() => _ReportarState();
}

class _ReportarState extends ConsumerState<ReportarDesaparecidoScreen> {
  Set<CampoCompartible> _campos = {};
  Map<String, Object> _ficha = const {};
  var _autorizo = false;
  var _ocupado = false;
  var _cargado = false;
  int? _edad;

  bool get _menor => _edad != null && _edad! < 18;

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final repo = await ref.read(familiaRepositorioProvider.future);
      final m = await repo.miembro(widget.miembroId);
      final p = await repo.perfilBusqueda(widget.miembroId);
      if (!mounted || m == null) return;
      _edad = FamiliaRepository.edadEn(m, DateTime.now());
      // Punto de partida: lo que marcó en su perfil de búsqueda, sin lo
      // que nunca puede salir.
      _campos = FamiliaRepository.camposDe(p?.camposAutorizados ?? 'nombre')
        ..remove(CampoCompartible.condicionesMedicas);
      if (_menor) _campos.remove(CampoCompartible.nombre);
      await _vistaPrevia();
      if (mounted) setState(() => _cargado = true);
    });
  }

  Future<void> _vistaPrevia() async {
    final repo = await ref.read(familiaRepositorioProvider.future);
    final f = await repo.fichaCon(widget.miembroId, _campos);
    if (mounted) setState(() => _ficha = f);
  }

  Future<void> _ejecutar(Future<void> Function() f, String ok) async {
    setState(() => _ocupado = true);
    try {
      await f();
      if (mounted) _avisar(ok);
    } on AccionError catch (e) {
      if (mounted) _avisar(e.mensaje);
    } on ArgumentError catch (e) {
      if (mounted) _avisar('${e.message}');
    } on StateError catch (e) {
      if (mounted) _avisar(e.message);
    } on Object {
      if (mounted) _avisar('No se pudo completar. Reintenta.');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  void _avisar(String t) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t)));

  Future<void> _publicar(Miembro m) async {
    final si = await mostrarHojaConfirmacion(
      context,
      titulo: '¿Publicar el aviso?',
      mensaje:
          'Se creará un aviso de persona desaparecida en Ayni con los datos '
          'que elegiste y tu ubicación actual. Se envía en cuanto haya '
          'conexión. Puedes cerrarlo cuando aparezca.',
      confirmar: 'Sí, publicar aviso',
      tono: AyniPaleta.emergencia,
      icono: Icons.campaign,
      claveConfirmar: const Key('confirmar-publicar-aviso'),
    );
    if (!si || !mounted) return;
    await _ejecutar(
      () => ref
          .read(accionesBusquedaProvider)
          .publicar(miembroId: m.id, campos: _campos),
      'Aviso guardado. Se enviará cuando haya conexión.',
    );
    if (mounted) setState(() => _autorizo = false);
  }

  Future<void> _cerrar(SolicitudBusqueda s, {required bool encontrada}) async {
    final si = await mostrarHojaConfirmacion(
      context,
      titulo: encontrada ? '¿Ya apareció?' : '¿Cancelar el aviso?',
      mensaje:
          'El aviso se cierra y se revoca tu autorización para compartir '
          'esos datos.',
      confirmar: encontrada ? 'Sí, ya apareció' : 'Sí, cancelar aviso',
      claveConfirmar: const Key('confirmar-cerrar-aviso'),
    );
    if (!si || !mounted) return;
    await _ejecutar(
      () =>
          ref.read(accionesBusquedaProvider).cerrar(s, encontrada: encontrada),
      'Aviso cerrado.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final m = ref.watch(miembroProvider(widget.miembroId)).value;
    final abierto = ref.watch(avisoAbiertoProvider(widget.miembroId));
    return Scaffold(
      appBar: AppBar(title: const Text('Reportar desaparecido')),
      body: m == null || !_cargado || abierto.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              key: const Key('formulario-reporte'),
              padding: const EdgeInsets.all(16),
              children: switch (abierto.value) {
                final s? => _vistaAbierto(m, s),
                null => _vistaNuevo(m),
              },
            ),
    );
  }

  List<Widget> _vistaAbierto(Miembro m, SolicitudBusqueda s) {
    final aviso = componerAviso(FamiliaRepository.fichaDe(s));
    return [
      Text(
        s.estado == 'activa'
            ? 'Aviso de búsqueda de ${m.nombre} publicado.'
            : 'Aviso de ${m.nombre} preparado, aún sin publicar.',
        key: const Key('aviso-estado'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 12),
      _TarjetaAviso(aviso: aviso),
      const SizedBox(height: 16),
      BotonPrincipal(
        key: const Key('aviso-encontrado'),
        etiqueta: 'Ya apareció',
        icono: Icons.verified,
        onPressed: _ocupado ? null : () => _cerrar(s, encontrada: true),
      ),
      const SizedBox(height: 8),
      OutlinedButton(
        key: const Key('aviso-cancelar'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        onPressed: _ocupado ? null : () => _cerrar(s, encontrada: false),
        child: const Text('Cancelar aviso'),
      ),
    ];
  }

  List<Widget> _vistaNuevo(Miembro m) {
    final aviso = componerAviso(_ficha);
    return [
      _Explicacion(
        texto:
            'Esto crea un aviso público en Ayni para que vecinos cercanos '
            'ayuden a buscar a ${m.nombre}. Solo saldrán los datos que '
            'marques abajo y la ubicación de este reporte. Nunca salen su '
            'foto, su salud, su parentesco ni teléfonos.',
      ),
      const SizedBox(height: 16),
      Semantics(
        header: true,
        child: Text(
          '1. ¿Qué datos se pueden compartir?',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final c in _etiquetas.keys)
            FilterChip(
              key: Key('aviso-campo-${c.name}'),
              label: Text(_etiquetas[c]!),
              selected: _campos.contains(c),
              onSelected: c == CampoCompartible.nombre && _menor
                  ? null
                  : (s) {
                      setState(() {
                        s ? _campos.add(c) : _campos.remove(c);
                        _autorizo = false;
                      });
                      _vistaPrevia();
                    },
            ),
        ],
      ),
      if (_menor)
        const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text(
            'Es menor de edad: su nombre no se publica. Avisa también a la '
            'Policía (105).',
          ),
        ),
      const SizedBox(height: 16),
      Semantics(
        header: true,
        child: Text(
          '2. Así se vería el aviso',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
      const SizedBox(height: 8),
      _TarjetaAviso(aviso: aviso),
      const SizedBox(height: 16),
      CheckboxListTile(
        key: const Key('autorizo-aviso'),
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _autorizo,
        onChanged: _ficha.isEmpty
            ? null
            : (v) => setState(() => _autorizo = v ?? false),
        title: Text(
          'Autorizo publicar SOLO estos datos de ${m.nombre} en este aviso.',
        ),
        subtitle: const Text('Al cerrar el aviso, la autorización se revoca.'),
      ),
      const SizedBox(height: 8),
      BotonPrincipal(
        key: const Key('publicar-aviso'),
        etiqueta: 'Publicar aviso de búsqueda',
        icono: Icons.campaign,
        tono: AyniPaleta.emergencia,
        onPressed: _autorizo && !_ocupado && _ficha.isNotEmpty
            ? () => _publicar(m)
            : null,
      ),
    ];
  }
}

class _Explicacion extends StatelessWidget {
  const _Explicacion({required this.texto});
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AyniPaleta.emergencia.suave,
      borderRadius: BorderRadius.circular(AyniMedidas.radioControl),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.info_outline, color: AyniPaleta.emergencia.texto),
        const SizedBox(width: 8),
        Expanded(child: Text(texto)),
      ],
    ),
  );
}

class _TarjetaAviso extends StatelessWidget {
  const _TarjetaAviso({required this.aviso});
  final AvisoBusqueda aviso;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    key: const Key('vista-previa-aviso'),
    decoration: BoxDecoration(
      color: AyniPaleta.superficie,
      borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
      border: Border.all(color: AyniPaleta.borde),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(aviso.titulo, style: Theme.of(context).textTheme.titleSmall),
          if (aviso.descripcion.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(aviso.descripcion),
          ],
        ],
      ),
    ),
  );
}
