import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../core/errores/texto_error.dart';
import '../../../shared/widgets/letra_grande.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/proveedor_gps.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../shared/ui/componentes.dart';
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
  } on Object catch (e) {
    // Cualquier otro fallo (red, servidor, bug): aviso entendible en vez de
    // nada o de un texto técnico.
    if (context.mounted) avisar(context, textoDeError(e));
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
      NivelPrecision.alta => (Icons.gps_fixed, AyniColor.primario),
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
    final apilada = letraGrande(context);
    final textos = Column(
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
    );
    final acciones = <Widget>[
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
          onPressed: () => ref.read(ubicacionProvider.notifier).abrirAjustes(),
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
    ];
    final info = Row(
      children: [
        Icon(icono, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(child: textos),
      ],
    );
    return Card(
      key: const Key('barra-ubicacion'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
        // Letra grande: los botones van debajo del texto (ver letraGrande).
        child: apilada
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  info,
                  Wrap(alignment: WrapAlignment.end, children: acciones),
                ],
              )
            : Row(
                children: [
                  Expanded(child: info),
                  ...acciones,
                ],
              ),
      ),
    );
  }
}

String formatoRadio(int m) => m >= 1000 ? '${m ~/ 1000} km' : '$m m';

/// Color de función de cada tipo de publicación. El rojo queda solo para
/// los pedidos de ayuda (emergencia); los recursos ofrecidos van en el color
/// de marca para no alarmar.
TonoFuncion tonoDeTipo(String tipo) => switch (tipo) {
  'servicio' || 'recomendacion' => AyniPaleta.servicios,
  'favor_pide' || 'favor_ofrece' => AyniPaleta.favores,
  'emergencia_reporte' => AyniPaleta.emergencia,
  _ => AyniPaleta.marca,
};

class EtiquetaTipo extends StatelessWidget {
  const EtiquetaTipo(this.tipo, {super.key});
  final String tipo;

  @override
  Widget build(BuildContext context) {
    final t = infoTipo(tipo);
    final tono = tonoDeTipo(tipo);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: tono.suave,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '${t.emoji} ${t.corto}',
        style: TextStyle(
          color: tono.texto,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// ServiceCard / FavorCard: ícono de la categoría, título, quién lo
/// publica, distancia y avales reales. La ubicación aproximada se rotula
/// siempre (el servidor no nos ha autorizado a la exacta). Al tocarla se
/// abre el detalle, donde están el contacto protegido y las acciones.
class TarjetaPublicacion extends StatelessWidget {
  const TarjetaPublicacion(this.v, {super.key});
  final PublicacionVista v;

  @override
  Widget build(BuildContext context) {
    final p = v.p;
    final tono = tonoDeTipo(p.tipo);
    final urgente = p.tipo == 'emergencia_reporte' && (p.urgencia ?? 1) >= 3;
    final suave = Theme.of(context).textTheme.bodySmall;
    final emoji = p.categoria != 'otro'
        ? emojiCategoria(p.categoria)
        : infoTipo(p.tipo).emoji;
    return Card(
      key: Key('tarjeta-${p.clientId}'),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
        side: urgente
            ? const BorderSide(color: AyniColor.emergencia, width: 2)
            : const BorderSide(color: AyniPaleta.borde),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/p/${p.pendiente ? p.clientId : p.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tono.suave,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(emoji, style: const TextStyle(fontSize: 26)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.titulo,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (p.descripcion != null)
                      Text(
                        p.descripcion!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: suave,
                      ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        EtiquetaTipo(p.tipo),
                        if (p.categoria != 'otro')
                          Text(etiquetaCategoria(p.categoria), style: suave),
                        _Dato(
                          Icons.place_outlined,
                          v.ubicacionAproximada
                              ? '${formatoDistancia(v.distanciaM)} (aprox.)'
                              : formatoDistancia(v.distanciaM),
                        ),
                        if (p.avales > 0)
                          _Dato(
                            Icons.thumb_up_alt_outlined,
                            '${p.avales} avales',
                          ),
                        if (p.precioRef != null)
                          Text(p.precioRef!, style: suave),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        p.esMia ? 'Tú' : p.autorNombre,
                        if (p.autorVerificado) 'verificado',
                      ].join(' · '),
                      style: suave,
                    ),
                    if (p.pendiente || p.estado == 'en_atencion')
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            if (p.pendiente) ...[
                              const Icon(
                                Icons.schedule,
                                size: 18,
                                color: AyniPaleta.pendiente,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Pendiente de envío',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AyniPaleta.pendiente,
                                ),
                              ),
                            ],
                            if (p.estado == 'en_atencion')
                              const Text(
                                'En atención',
                                style: TextStyle(fontSize: 16),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(top: 14),
                child: Icon(Icons.chevron_right, color: AyniPaleta.textoSuave),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato(this.icono, this.texto);
  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icono, size: 18, color: AyniPaleta.textoSuave),
      const SizedBox(width: 2),
      Text(texto, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

/// Lista vacía con explicación (sin red / sin resultados).
class Vacio extends StatelessWidget {
  const Vacio(this.texto, {super.key, this.icono = Icons.inbox_outlined});
  final String texto;
  final IconData icono;

  @override
  Widget build(BuildContext context) => EstadoVacio(texto, icono: icono);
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
