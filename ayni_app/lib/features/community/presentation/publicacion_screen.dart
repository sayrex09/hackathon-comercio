import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/db/ayni_database.dart';
import '../../../core/location/geo.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../auth/application/auth_providers.dart';
import '../../emergencia/presentation/control_nearby.dart';
import '../application/comunidad_providers.dart';
import '../data/comunidad_repository.dart';
import '../domain/catalogo.dart';
import 'caso_publicacion.dart';
import 'mi_favor_screen.dart';
import 'seccion_respuestas.dart';
import 'widgets.dart';

/// Detalle de una publicación (port de `p/[id]`). Lo que se ve es la copia
/// local; al abrirla, si hay conexión, se pide al servidor la versión que
/// nos corresponde ver (ubicación exacta y contacto SOLO si las políticas
/// del servidor lo autorizan) y se guarda para consultarla sin red.
class PublicacionScreen extends ConsumerStatefulWidget {
  const PublicacionScreen({required this.id, super.key});
  final String id;

  @override
  ConsumerState<PublicacionScreen> createState() => _PublicacionState();
}

class _PublicacionState extends ConsumerState<PublicacionScreen> {
  String? _aviso;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(_refrescar);
  }

  Future<void> _refrescar() async {
    // El detalle local debe seguir siendo navegable sin red. No iniciamos una
    // lectura remota cuando el motor ya sabe que Supabase no es alcanzable:
    // evitamos dejar una petición pendiente y dejamos claro que mostramos la
    // última copia disponible.
    if (ref.read(syncEngineProvider).modo.offline) {
      if (mounted) {
        setState(
          () => _aviso = 'Sin conexión: se muestra la última copia guardada.',
        );
      }
      return;
    }
    final p = await ref.read(publicacionProvider(widget.id).future);
    if (!mounted) return;
    if (p != null && p.pendiente) return; // aún no existe en el servidor
    // La ruta puede traer el id local (client_id); al servidor va su id.
    final id = p?.id ?? widget.id;
    try {
      final existe = await ref.read(accionesProvider).refrescar(id);
      if (!mounted) return;
      setState(() => _aviso = existe ? null : 'Ya no está disponible.');
    } on AccionError catch (e) {
      if (mounted) setState(() => _aviso = e.mensaje);
    }
    if (!mounted) return;
    ref.invalidate(respuestasProvider(id));
  }

  Future<void> _accion(Future<void> Function() f, String ok) async {
    setState(() => _ocupado = true);
    final hecho = await ejecutar(context, f, ok: ok);
    if (!mounted) return;
    if (hecho) {
      // Si hay red se envía ya y se vuelve a pedir el detalle (p. ej. tras
      // ofrecer ayuda el servidor nos autoriza el contacto).
      await ref.read(syncEngineProvider).sincronizar();
      if (!mounted) return;
      await _refrescar();
    }
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    final asincrono = ref.watch(publicacionProvider(widget.id));
    final centro = ref.watch(ubicacionProvider.select((u) => u.ubicacion));
    return switch (asincrono) {
      AsyncData(value: null) => AyniPantalla(
        lectura: 'Publicación no disponible.',
        centrado: true,
        hijos: [
          AyniVacio(
            _aviso ?? 'Esta publicación no está guardada en el teléfono.',
          ),
        ],
      ),
      AsyncData(value: final p?)
          when p.esMia &&
              p.tipo == 'favor_pide' &&
              !p.pendiente &&
              _abierta(p) =>
        VistaMiFavor(
          p: p,
          ocupado: _ocupado,
          aviso: _aviso,
          alComentar: _accion,
          alCambiarEstado: (e) => _accion(
            () => ref.read(accionesProvider).cambiarEstado(p, e),
            'Cambio guardado.',
          ),
        ),
      AsyncData(value: final p?) => _cuerpo(
        context,
        PublicacionVista(p, distanciaM(centro.lat, centro.lng, p.lat, p.lng)),
      ),
      AsyncError() => const AyniPantalla(
        lectura: 'No se pudo abrir la publicación.',
        centrado: true,
        hijos: [AyniVacio('No se pudo abrir la publicación.')],
      ),
      _ => const AyniPantalla(lectura: 'Cargando.', cuerpo: AyniCargando()),
    };
  }

  static bool _abierta(PublicacionLocal p) =>
      p.estado != 'resuelta' && p.estado != 'cerrada';

  /// El servidor rechazó el visto bueno por distancia (AY004).
  bool _rechazadoPorLejos(PublicacionLocal p) =>
      ref
          .watch(colaProvider)
          .value
          ?.any(
            (o) =>
                o.fallida &&
                o.tipo == 'aval' &&
                o.ref == p.id &&
                (o.ultimoError?.contains('3 km') ?? false),
          ) ??
      false;

  Widget _cuerpo(BuildContext context, PublicacionVista v) {
    final p = v.p;
    final abierta = _abierta(p);
    final esPedido = p.tipo == 'favor_pide' || p.tipo == 'emergencia_reporte';
    final publico = tiposPublicos.contains(p.tipo);
    final esServicio = p.tipo == 'servicio' || p.tipo == 'recomendacion';
    final acciones = ref.read(accionesProvider);
    final perfil = ref.watch(miPerfilProvider).value;
    final puedeAvalar =
        !p.esMia && !p.pendiente && !p.avaladoPorMi && esServicio;
    final sinVerificar = perfil != null && !perfil.verificado;
    final contacto = p.contacto;
    final verificada = ref.watch(cuentaVerificadaProvider);

    final responder = <Widget>[
      if (!p.esMia && !p.pendiente && esPedido && abierta && !verificada) ...[
        const AyniAviso(
          'Para avisar que vas a ayudar, verifica tu cuenta. Así tus vecinos '
          'saben quién responde.',
          key: Key('ayudar-sin-verificar'),
          tono: TonoAviso.aviso,
        ),
        AyniBoton(
          'Verificar mi cuenta',
          key: const Key('ir-verificar-ayuda'),
          alPresionar: () => context.push('/cuenta/verificar'),
        ),
      ],
      if (!p.esMia && !p.pendiente && esPedido && abierta && verificada) ...[
        if (p.tipo == 'emergencia_reporte')
          AyniBoton(
            'Voy en camino',
            key: const Key('voy-en-camino'),
            estilo: EstiloBoton.emergencia,
            alPresionar: _ocupado
                ? null
                : () => _accion(
                    () => acciones.responder(p, 'voy_en_camino'),
                    'Avisaremos que vas en camino.',
                  ),
          ),
        AyniBoton(
          'Puedo ayudar',
          key: const Key('ofrezco-ayuda'),
          estilo: p.tipo == 'emergencia_reporte'
              ? EstiloBoton.secundario
              : EstiloBoton.principal,
          alPresionar: _ocupado
              ? null
              : () => _accion(
                  () => acciones.responder(p, 'ofrezco_ayuda'),
                  'Ofrecimiento guardado.',
                ),
        ),
      ],
    ];
    final contactar = contacto == null
        ? const <Widget>[]
        : [
            Column(
              key: const Key('contacto-visible'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AyniEspacio.e8,
              children: [
                AyniBoton(
                  'Llamar a ${p.esMia ? 'este número' : p.autorNombre}',
                  alPresionar: () => llamarA(contacto),
                ),
                AyniBoton(
                  'Escribir por WhatsApp',
                  estilo: EstiloBoton.secundario,
                  alPresionar: () => escribirPorWhatsApp(contacto),
                ),
              ],
            ),
          ];

    return AyniPantalla(
      banda: const BandaNearby(),
      lectura: [p.titulo, if (p.descripcion != null) p.descripcion!].join('. '),
      hijos: [
        if (_aviso != null)
          AyniAviso(
            p.sincronizadoEn == null
                ? _aviso!
                : '$_aviso Copia guardada ${haceCuanto(p.sincronizadoEn!)}.',
            key: const Key('aviso-detalle'),
          ),
        AyniLista(
          hijos: [
            AyniPersona(
              nombre: p.esMia ? 'Tú' : p.autorNombre,
              detalle: [
                p.categoria != 'otro'
                    ? etiquetaCategoria(p.categoria)
                    : infoTipo(p.tipo).corto,
                if (p.autorVerificado) 'verificado',
              ].join(' · '),
            ),
          ],
        ),
        Text(
          p.titulo,
          style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
        ),
        if (p.pendiente || p.estado != 'activa')
          Align(
            alignment: Alignment.centerLeft,
            child: AyniEtiqueta(
              p.pendiente
                  ? 'Guardada en el teléfono'
                  : estados[p.estado] ?? p.estado,
              key: const Key('estado-publicacion'),
              tono: TonoEtiqueta.neutral,
            ),
          ),
        if (p.tipo == 'emergencia_reporte' && p.urgencia != null)
          AyniEstadoEmergencia(urgencias[p.urgencia] ?? ''),
        AyniLista(
          hijos: [
            AyniFila(
              key: const Key('ubicacion-publicacion'),
              icono: Icono.mapPin,
              titulo: v.ubicacionAproximada
                  ? 'Ubicación aproximada · ${distanciaAprox(v.distanciaM)}'
                  : 'A ${formatoDistancia(v.distanciaM).replaceFirst('a ', '')}',
              detalle: v.ubicacionAproximada
                  ? 'Por privacidad se muestra un punto cercano, no el exacto.'
                  : null,
              flecha: false,
            ),
            if (esServicio)
              AyniFila(
                icono: Icono.thumbsUp,
                titulo:
                    '${p.avales} ${p.avales == 1 ? 'vecino le dio' : 'vecinos le dieron'} '
                    'su visto bueno',
                flecha: false,
              ),
            if (p.precioRef != null)
              AyniFila(
                icono: Icono.info,
                titulo: 'Precio ref.: ${p.precioRef}',
                flecha: false,
              ),
          ],
        ),
        if (p.descripcion != null)
          Text(
            esServicio ? '“${p.descripcion}”' : p.descripcion!,
            style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
          ),
        if (p.avaladoPorMi)
          const AyniAviso('Ya le diste tu visto bueno.', tono: TonoAviso.exito),
        if (_rechazadoPorLejos(p))
          const AyniAviso(
            'Solo puedes dar visto bueno si estás a menos de 3 km.',
            tono: TonoAviso.aviso,
            key: Key('aval-lejos'),
          ),
        if (contacto == null && !p.esMia && !publico)
          const AyniAviso(
            'Contacto protegido: se mostrará cuando ofrezcas ayuda y el '
            'servidor lo autorice.',
            key: Key('contacto-oculto'),
          ),
        if (puedeAvalar && sinVerificar) ...[
          const AyniAviso('Para dar tu visto bueno, verifica tu cuenta.'),
          AyniEnlace(
            'Verificar mi cuenta',
            key: const Key('ir-verificar-aval'),
            alTocar: () => context.push('/cuenta/verificar'),
          ),
        ],
        if (puedeAvalar && !sinVerificar)
          AyniEnlace(
            'Dar mi visto bueno',
            key: const Key('avalar'),
            alTocar: _ocupado
                ? null
                : () => _accion(
                    () => acciones.avalar(p),
                    'Visto bueno guardado.',
                  ),
          ),
        if (p.esMia && !p.pendiente && abierta)
          for (final e in const ['en_atencion', 'resuelta', 'cerrada'])
            if (e != p.estado)
              AyniEnlace(
                'Marcar: ${estados[e]}',
                key: Key('estado-$e'),
                alTocar: _ocupado
                    ? null
                    : () => _accion(
                        () => acciones.cambiarEstado(p, e),
                        'Cambio guardado.',
                      ),
              ),
        if (p.pendiente)
          Text(
            'Aún no se ha enviado al servidor: nadie más la ve todavía.',
            key: const Key('aviso-pendiente'),
            style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
          ),
        if (_aviso != null)
          AyniEnlace(
            'Actualizar',
            key: const Key('refrescar-detalle'),
            alTocar: _refrescar,
          ),
        // Con contacto visible, responder deja el pie a Llamar y WhatsApp.
        if (contacto != null) ...responder,
        if (!p.pendiente)
          SeccionRespuestas(publicacion: p, alComentar: _accion),
      ],
      pie: contacto != null ? contactar : responder,
    );
  }
}
