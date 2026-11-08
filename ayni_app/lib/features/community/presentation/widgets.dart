import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/proveedor_gps.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import '../domain/catalogo.dart';

void avisar(BuildContext context, String texto) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(texto)));

/// Ejecuta una acción y muestra su error de forma legible.
Future<bool> ejecutar(
  BuildContext context,
  Future<void> Function() accion, {
  String? ok,
}) async {
  try {
    await accion();
    if (ok != null && context.mounted) avisar(context, ok);
    return true;
  } on AccionError catch (e) {
    if (context.mounted) avisar(context, e.mensaje);
  } on ArgumentError catch (e) {
    if (context.mounted) avisar(context, '${e.message}');
  }
  return false;
}

/// Ubicación en uso + precisión + "Usar mi GPS". El permiso del sistema
/// solo se pide al tocar este botón.
class BarraUbicacion extends ConsumerWidget {
  const BarraUbicacion({super.key, this.compacta = false});

  final bool compacta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(ubicacionProvider);
    final radio = ref.watch(radioProvider);
    final (icono, color) = switch (u.nivel) {
      NivelPrecision.alta => (Icons.gps_fixed, AyniColors.verde),
      NivelPrecision.media => (Icons.gps_fixed, Colors.orange),
      NivelPrecision.baja => (Icons.gps_not_fixed, Colors.orange),
      NivelPrecision.sinGps => (Icons.location_city, Colors.grey),
    };
    final nivel = switch (u.nivel) {
      NivelPrecision.alta => 'precisión alta',
      NivelPrecision.media => 'precisión media',
      NivelPrecision.baja => 'precisión baja',
      NivelPrecision.sinGps => 'sin GPS',
    };
    final negadoSiempre =
        u.permiso == PermisoGps.denegadoSiempre ||
        u.permiso == PermisoGps.servicioApagado;
    return Card(
      key: const Key('barra-ubicacion'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        child: Row(
          children: [
            Icon(icono, color: color, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    u.descripcion,
                    key: const Key('ubicacion-descripcion'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    [
                      nivel,
                      'radio ${formatoRadio(radio)}',
                      if (u.aviso != null) u.aviso!,
                    ].join(' · '),
                    key: const Key('ubicacion-nivel'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (u.buscando)
              const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (negadoSiempre)
              TextButton(
                key: const Key('abrir-ajustes-ubicacion'),
                onPressed: () =>
                    ref.read(ubicacionProvider.notifier).abrirAjustes(),
                child: const Text('Ajustes'),
              )
            else
              TextButton.icon(
                key: const Key('usar-gps'),
                onPressed: () => ref.read(ubicacionProvider.notifier).usarGps(),
                icon: const Icon(Icons.my_location, size: 18),
                label: Text(u.esGps ? 'Actualizar' : 'Usar mi GPS'),
              ),
            if (!compacta)
              PopupMenuButton<int>(
                key: const Key('elegir-radio'),
                tooltip: 'Radio de búsqueda',
                icon: const Icon(Icons.tune),
                onSelected: (m) => ref.read(radioProvider.notifier).fijar(m),
                itemBuilder: (_) => [
                  for (final m in const [500, 1000, 2000, 5000, 10000])
                    CheckedPopupMenuItem(
                      value: m,
                      checked: m == radio,
                      child: Text(formatoRadio(m)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

String formatoRadio(int m) => m >= 1000 ? '${m ~/ 1000} km' : '$m m';

class EtiquetaTipo extends StatelessWidget {
  const EtiquetaTipo(this.tipo, {super.key});
  final String tipo;

  @override
  Widget build(BuildContext context) {
    final t = infoTipo(tipo);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: t.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '${t.emoji} ${t.corto}',
        style: TextStyle(color: t.color, fontSize: 16),
      ),
    );
  }
}

/// Tarjeta de lista. La ubicación aproximada se rotula siempre (el servidor
/// no nos ha autorizado a la exacta).
class TarjetaPublicacion extends StatelessWidget {
  const TarjetaPublicacion(this.v, {super.key});
  final PublicacionVista v;

  @override
  Widget build(BuildContext context) {
    final p = v.p;
    final urgente = p.tipo == 'emergencia_reporte' && (p.urgencia ?? 1) >= 3;
    return Card(
      key: Key('tarjeta-${p.clientId}'),
      shape: urgente
          ? RoundedRectangleBorder(
              side: const BorderSide(color: AyniColors.rojo, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.push('/p/${p.pendiente ? p.clientId : p.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EtiquetaTipo(p.tipo),
                  const SizedBox(width: 6),
                  if (p.categoria != 'otro')
                    Text(
                      '${emojiCategoria(p.categoria)} '
                      '${etiquetaCategoria(p.categoria)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  const Spacer(),
                  if (p.pendiente)
                    const Icon(Icons.schedule, size: 16, color: Colors.orange),
                  if (p.estado == 'en_atencion')
                    const Text('En atención', style: TextStyle(fontSize: 16)),
                ],
              ),
              const SizedBox(height: 6),
              Text(p.titulo, style: Theme.of(context).textTheme.titleMedium),
              if (p.descripcion != null)
                Text(
                  p.descripcion!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 6),
              Text(
                [
                  p.esMia ? 'Tú' : p.autorNombre,
                  if (p.autorVerificado) 'verificado',
                  v.ubicacionAproximada
                      ? '${formatoDistancia(v.distanciaM)} (aprox.)'
                      : formatoDistancia(v.distanciaM),
                  if (p.avales > 0) '${p.avales} avales',
                  if (p.precioRef != null) p.precioRef!,
                ].join(' · '),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Lista vacía con explicación (sin red / sin resultados).
class Vacio extends StatelessWidget {
  const Vacio(this.texto, {super.key, this.icono = Icons.inbox_outlined});
  final String texto;
  final IconData icono;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
    child: Column(
      children: [
        Icon(icono, size: 40, color: Colors.grey),
        const SizedBox(height: 8),
        Text(texto, textAlign: TextAlign.center),
      ],
    ),
  );
}

/// Bloque de publicaciones por grupo (usado en Inicio y SOS).
class SeccionPublicaciones extends ConsumerWidget {
  const SeccionPublicaciones({
    required this.titulo,
    required this.grupo,
    this.maximo = 3,
    this.verTodo,
    this.vacio = 'Nada cerca por ahora.',
    super.key,
  });

  final String titulo;
  final String grupo;
  final int maximo;
  final String? verTodo;
  final String vacio;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lista = ref.watch(
      publicacionesProvider((grupo: grupo, texto: '', categoria: null)),
    );
    final items = lista.value ?? const <PublicacionVista>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$titulo (${items.length})',
                key: Key('seccion-$grupo'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (verTodo != null && items.length > maximo)
              TextButton(
                onPressed: () => context.push(verTodo!),
                child: const Text('Ver todo'),
              ),
          ],
        ),
        if (items.isEmpty) Vacio(vacio),
        for (final v in items.take(maximo)) TarjetaPublicacion(v),
      ],
    );
  }
}
