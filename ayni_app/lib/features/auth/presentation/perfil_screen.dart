import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../core/location/proveedor_gps.dart';
import '../../../core/location/ubicacion_providers.dart';
import '../../../core/sync/api_remota.dart';
import '../../../shared/ui/componentes.dart';
import '../../../shared/ui/indicadores.dart';
import '../../community/application/comunidad_providers.dart';
import '../application/auth_providers.dart';
import '../domain/perfil.dart';

// «Mi perfil»: lo esencial arriba (quién soy, rol, verificación) y lo
// secundario por secciones. El formulario de correo vive en su propio flujo
// (cuenta_screen.dart, ruta /perfil/cuenta). Esta pantalla NO abre la base
// de «Mi familia» (solo enlaza a /familia): sus datos siguen solo en
// familia.db cifrada y se abren al entrar en esa sección.

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    return Scaffold(
      body: Column(
        children: [
          const EncabezadoSeccion(
            titulo: 'Mi perfil',
            icono: Icons.account_circle_outlined,
            tono: AyniPaleta.marca,
            mostrarVolver: false,
          ),
          Expanded(
            child: switch (perfil) {
              AsyncValue(:final value?) => _Contenido(perfil: value),
              AsyncValue(hasError: true) => const EstadoVacio(
                'No se pudo cargar tu perfil. Revisa la conexión.',
                icono: Icons.cloud_off_outlined,
              ),
              AsyncData() => const EstadoVacio(
                'Perfil no encontrado',
                icono: Icons.person_off_outlined,
              ),
              _ => const EsqueletoCarga(),
            },
          ),
        ],
      ),
    );
  }
}

class _Contenido extends ConsumerWidget {
  const _Contenido({required this.perfil});

  final Perfil perfil;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Solo una cuenta con correo puede salir y volver a entrar; cerrar una
    // sesión anónima la perdería para siempre, por eso no se ofrece.
    final conCuenta = ref.watch(sesionProvider).value?.anonima == false;
    return ListView(
      key: const Key('perfil-lista'),
      padding: const EdgeInsets.fromLTRB(
        AyniMedidas.margen,
        AyniMedidas.margen,
        AyniMedidas.margen,
        32,
      ),
      children: [
        _CabeceraPerfil(perfil: perfil),
        if (!perfil.verificado) ...[
          const SizedBox(height: AyniMedidas.separacion),
          const _ProtegeTuCuenta(),
        ],
        const TituloSeccion('Mi cuenta'),
        _Grupo(
          children: [
            _DatosEditables(perfil: perfil),
            const Divider(height: 1),
            _Opcion(
              key: const Key('perfil-familia'),
              icono: Icons.family_restroom,
              titulo: 'Mi familia',
              subtitulo:
                  'Integrantes y contactos. Se guardan solo en este '
                  'teléfono, cifrados.',
              onTap: () => context.push('/familia'),
            ),
            if (perfil.esModerador) ...[
              const Divider(height: 1),
              _Opcion(
                key: const Key('perfil-moderacion'),
                icono: Icons.admin_panel_settings_outlined,
                titulo: 'Moderación',
                subtitulo: 'Revisar reportes del barrio',
                onTap: () => context.push('/moderacion'),
              ),
            ],
          ],
        ),
        const TituloSeccion('Ubicación y privacidad'),
        const _Grupo(
          children: [_Privacidad(), Divider(height: 1), _EstadoGps()],
        ),
        const SizedBox(height: AyniMedidas.separacion),
        const _Grupo(children: [_RadioBusqueda()]),
        if (conCuenta) ...[
          const TituloSeccion('Sesión'),
          const _Grupo(children: [_CerrarSesion()]),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Cabecera: avatar, nombre, rol real y estado de verificación.

class _CabeceraPerfil extends StatelessWidget {
  const _CabeceraPerfil({required this.perfil});

  final Perfil perfil;

  static String _rol(String rol) => switch (rol) {
    'vecino' || '' => 'Vecino',
    'moderador' => 'Moderador',
    _ => '${rol[0].toUpperCase()}${rol.substring(1)}',
  };

  static String _iniciales(String nombre) {
    final partes = nombre.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    if (partes.isEmpty) return '?';
    final a = partes.first.characters.first;
    final b = partes.length > 1 ? partes[1].characters.first : '';
    return (a + b).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    // Con letra grande el avatar va arriba para dejarle todo el ancho al
    // nombre (sin cortar palabras ni desbordar).
    final apilar = MediaQuery.textScalerOf(context).scale(10) > 13;
    final avatar = ExcludeSemantics(
      child: CircleAvatar(
        radius: 32,
        backgroundColor: AyniPaleta.marca.principal,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: FittedBox(
            child: Text(
              _iniciales(perfil.nombre),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
    final datos = Column(
      crossAxisAlignment: apilar
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          perfil.nombre,
          key: const Key('perfil-nombre'),
          textAlign: apilar ? TextAlign.center : TextAlign.start,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          alignment: apilar ? WrapAlignment.center : WrapAlignment.start,
          children: [
            _Etiqueta(
              key: const Key('perfil-rol'),
              icono: perfil.esModerador
                  ? Icons.shield_moon_outlined
                  : Icons.home_outlined,
              texto: _rol(perfil.rol),
              color: AyniPaleta.textoSuave,
            ),
            _Etiqueta(
              key: const Key('perfil-estado'),
              icono: perfil.verificado
                  ? Icons.verified_outlined
                  : Icons.error_outline,
              texto: perfil.verificado
                  ? 'Cuenta verificada'
                  : 'Cuenta sin verificar',
              color: perfil.verificado
                  ? AyniColors.verde
                  : AyniPaleta.pendiente,
            ),
          ],
        ),
      ],
    );
    return Container(
      key: const Key('perfil-cabecera'),
      padding: const EdgeInsets.all(AyniMedidas.margen),
      decoration: BoxDecoration(
        color: AyniPaleta.superficie,
        borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
        boxShadow: AyniMedidas.sombra,
      ),
      child: apilar
          ? Column(children: [avatar, const SizedBox(height: 12), datos])
          : Row(
              children: [
                avatar,
                const SizedBox(width: 16),
                Expanded(child: datos),
              ],
            ),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({
    required this.icono,
    required this.texto,
    required this.color,
    super.key,
  });

  final IconData icono;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AyniMedidas.radioChip),
      border: Border.all(color: color),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 18, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            texto,
            style: TextStyle(
              fontSize: AyniA11y.letraMinima,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// «Protege tu cuenta»: solo con la cuenta sin verificar.

class _ProtegeTuCuenta extends StatelessWidget {
  const _ProtegeTuCuenta();

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('tarjeta-proteger'),
    padding: const EdgeInsets.all(AyniMedidas.margen),
    decoration: BoxDecoration(
      color: AyniPaleta.marca.suave,
      borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
      border: Border.all(color: AyniPaleta.marca.principal),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.shield_outlined, color: AyniPaleta.marca.texto),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  'Protege tu cuenta',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Agrega un correo y una contraseña para no perder tu cuenta y '
          'poder avalar a tus vecinos.',
        ),
        const SizedBox(height: 12),
        BotonPrincipal(
          key: const Key('abrir-verificar'),
          etiqueta: 'Proteger mi cuenta',
          icono: Icons.shield_outlined,
          onPressed: () => context.push('/perfil/cuenta?modo=verificar'),
        ),
        const SizedBox(height: 4),
        TextButton(
          key: const Key('abrir-ingresar'),
          onPressed: () => context.push('/perfil/cuenta?modo=ingresar'),
          child: const Text(
            'Ya tengo una cuenta: entrar',
            textAlign: TextAlign.center,
          ),
        ),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Bloques de sección.

class _Grupo extends StatelessWidget {
  const _Grupo({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: AyniPaleta.superficie,
    borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
    clipBehavior: Clip.antiAlias,
    child: Column(children: children),
  );
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.icono,
    required this.titulo,
    required this.onTap,
    this.subtitulo,
    super.key,
  });

  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: Icon(icono, color: AyniPaleta.marca.texto),
    title: Text(titulo, style: Theme.of(context).textTheme.titleSmall),
    subtitle: subtitulo == null ? null : Text(subtitulo!),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

// ---------------------------------------------------------------------------
// Mis datos: nombre y teléfono (columnas con `grant update` en el servidor).
// Requiere conexión; el teléfono solo lo leen tú (`mi_perfil`) y quien el
// servidor autorice.

class _DatosEditables extends ConsumerStatefulWidget {
  const _DatosEditables({required this.perfil});
  final Perfil perfil;
  @override
  ConsumerState<_DatosEditables> createState() => _DatosEditablesState();
}

class _DatosEditablesState extends ConsumerState<_DatosEditables> {
  late final _nombre = TextEditingController(text: widget.perfil.nombre);
  late final _tel = TextEditingController(text: widget.perfil.telefono ?? '');
  bool _ocupado = false;

  @override
  void dispose() {
    _nombre.dispose();
    _tel.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombre.text.trim();
    final tel = _tel.text.replaceAll(RegExp(r'[\s-]'), '');
    final m = ScaffoldMessenger.of(context);
    if (nombre.length < 2 || nombre.length > 60) {
      m.showSnackBar(const SnackBar(content: Text('Nombre: 2 a 60 letras.')));
      return;
    }
    if (tel.isNotEmpty && !RegExp(r'^\+?\d{6,15}$').hasMatch(tel)) {
      m.showSnackBar(const SnackBar(content: Text('Teléfono inválido.')));
      return;
    }
    setState(() => _ocupado = true);
    try {
      await ref
          .read(apiComunidadProvider)
          .actualizarPerfil(nombre: nombre, telefono: tel.isEmpty ? null : tel);
      ref.invalidate(miPerfilProvider);
      m.showSnackBar(const SnackBar(content: Text('Perfil actualizado.')));
    } on ErrorRemoto catch (e) {
      m.showSnackBar(
        SnackBar(
          content: Text(
            e.clase == ClaseError.red
                ? 'Sin conexión: el perfil se edita con conexión.'
                : e.mensaje,
          ),
        ),
      );
    }
    if (mounted) setState(() => _ocupado = false);
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      key: const Key('editar-perfil'),
      leading: Icon(Icons.badge_outlined, color: AyniPaleta.marca.texto),
      title: Text('Mis datos', style: Theme.of(context).textTheme.titleSmall),
      subtitle: const Text('Nombre y teléfono'),
      shape: const Border(),
      collapsedShape: const Border(),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        TextField(
          key: const Key('perfil-editar-nombre'),
          controller: _nombre,
          maxLength: 60,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Nombre visible'),
        ),
        TextField(
          key: const Key('perfil-editar-telefono'),
          controller: _tel,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
            labelText: 'Teléfono (opcional, privado)',
          ),
        ),
        const SizedBox(height: 12),
        BotonPrincipal(
          key: const Key('perfil-guardar'),
          etiqueta: 'Guardar',
          onPressed: _ocupado ? null : _guardar,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Ubicación y privacidad.

class _Privacidad extends StatelessWidget {
  const _Privacidad();

  @override
  Widget build(BuildContext context) => ListTile(
    key: const Key('perfil-privacidad'),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: Icon(Icons.privacy_tip_outlined, color: AyniPaleta.marca.texto),
    title: Text(
      'Tu ubicación no se guarda en tu perfil',
      style: Theme.of(context).textTheme.titleSmall,
    ),
    subtitle: const Text(
      'Se usa en el teléfono para mostrarte lo cercano y ubicar lo que '
      'publicas. Otros vecinos ven solo un punto aproximado.',
    ),
  );
}

/// Estado real del GPS (mismo criterio que [IndicadorUbicacion]: «GPS
/// activo» solo con lectura de esta sesión y permiso concedido) y el único
/// control que corresponde. El diálogo de permiso solo aparece al tocar
/// «Usar mi GPS».
class _EstadoGps extends ConsumerWidget {
  const _EstadoGps();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final u = ref.watch(ubicacionProvider);
    final (icono, texto, lector) = textoIndicadorUbicacion(u);
    final actual =
        u.fuente == FuenteUbicacion.gps && u.permiso == PermisoGps.concedido;
    final explicacion = actual
        ? 'El teléfono usa tu ubicación de ahora.'
        : u.esGps
        ? 'Es la última vez que el teléfono la registró. No es la de ahora.'
        : 'Se usa una zona de referencia para mostrarte lo cercano.';
    final bloqueado =
        u.permiso == PermisoGps.denegadoSiempre ||
        u.permiso == PermisoGps.servicioApagado;
    final ctrl = ref.read(ubicacionProvider.notifier);
    final estiloBoton = OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(AyniA11y.toqueMinimo),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            key: const Key('perfil-ubicacion-estado'),
            label: '$lector. $explicacion',
            excludeSemantics: true,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icono, color: AyniPaleta.textoSuave),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        texto,
                        key: const Key('perfil-ubicacion-texto'),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        explicacion,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (u.aviso != null && u.aviso!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              u.aviso!,
              key: const Key('perfil-ubicacion-aviso'),
              style: const TextStyle(color: AyniPaleta.pendiente),
            ),
          ],
          const SizedBox(height: 12),
          if (u.buscando)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(8),
                child: CircularProgressIndicator(),
              ),
            )
          else if (bloqueado)
            OutlinedButton.icon(
              key: const Key('perfil-abrir-ajustes'),
              style: estiloBoton,
              onPressed: ctrl.abrirAjustes,
              icon: const Icon(Icons.settings_outlined),
              label: Text(
                u.permiso == PermisoGps.servicioApagado
                    ? 'Encender el GPS en Ajustes'
                    : 'Dar permiso en Ajustes',
                textAlign: TextAlign.center,
              ),
            )
          else
            OutlinedButton.icon(
              key: const Key('perfil-usar-gps'),
              style: estiloBoton,
              onPressed: ctrl.usarGps,
              icon: const Icon(Icons.my_location),
              label: Text(
                actual ? 'Actualizar mi ubicación' : 'Usar mi GPS',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

/// Ajuste existente: radio de búsqueda (se guarda en la base local).
class _RadioBusqueda extends ConsumerWidget {
  const _RadioBusqueda();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radio = ref.watch(radioProvider);
    return _Opcion(
      key: const Key('perfil-radio'),
      icono: Icons.radar,
      titulo: 'Distancia para buscar cerca',
      subtitulo: 'Hasta ${etiquetaRadio(radio)}',
      onTap: () async {
        final elegido = await showDialog<int>(
          context: context,
          builder: (d) => SimpleDialog(
            title: const Text('Buscar cerca hasta'),
            children: [
              for (final m in radiosBusqueda)
                ListTile(
                  key: Key('radio-$m'),
                  title: Text(etiquetaRadio(m)),
                  leading: Icon(
                    m == radio
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: AyniPaleta.marca.texto,
                  ),
                  selected: m == radio,
                  onTap: () => Navigator.pop(d, m),
                ),
            ],
          ),
        );
        if (elegido != null) {
          await ref.read(radioProvider.notifier).fijar(elegido);
        }
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Sesión: solo con cuenta de correo y siempre con confirmación.

class _CerrarSesion extends ConsumerWidget {
  const _CerrarSesion();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListTile(
    key: const Key('cerrar-sesion'),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    leading: Icon(Icons.logout, color: AyniPaleta.marca.texto),
    title: Text('Cerrar sesión', style: Theme.of(context).textTheme.titleSmall),
    subtitle: const Text('Para volver necesitarás tu correo y contraseña.'),
    onTap: () async {
      final si = await mostrarHojaConfirmacion(
        context,
        titulo: '¿Cerrar sesión?',
        mensaje:
            'Para volver a tu cuenta necesitarás tu correo y tu contraseña. '
            'La app seguirá funcionando sin cuenta y «Mi familia» sigue '
            'guardada en este teléfono.',
        confirmar: 'Sí, cerrar sesión',
        icono: Icons.logout,
        claveConfirmar: const Key('confirmar-cerrar-sesion'),
      );
      if (!si || !context.mounted) return;
      final m = ScaffoldMessenger.of(context);
      try {
        await ref.read(sesionProvider.notifier).cerrarSesion();
      } on Object {
        m.showSnackBar(
          const SnackBar(
            content: Text('No se pudo cerrar sesión. Revisa la conexión.'),
          ),
        );
      }
    },
  );
}
