import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/nearby/nearby_providers.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../familia/application/familia_providers.dart';
import '../../familia/rostro/application/rostro_providers.dart';
import '../../mensajes/application/mensajes_providers.dart';
import '../application/auth_providers.dart';

String _cuenta(int n, String uno, String varios) =>
    '$n ${n == 1 ? uno : varios}';

/// Cerrar sesión pide confirmación y avisa si falla (versión local previa
/// al Rediseño v4): sin la clave no se puede volver a la cuenta.
Future<void> _cerrarSesion(BuildContext context, WidgetRef ref) async {
  final si = await mostrarAyniHoja<bool>(
    context,
    titulo: '¿Cerrar sesión?',
    hijos: (hoja) => [
      Text(
        'Para volver a tu cuenta necesitarás tu correo y tu contraseña. '
        'La app seguirá funcionando sin cuenta y «Mi familia» sigue '
        'guardada en este teléfono.',
        style: AyniTexto.cuerpo.copyWith(color: AyniColor.texto),
      ),
      AyniBoton(
        'Sí, cerrar sesión',
        key: const Key('confirmar-cerrar-sesion'),
        alPresionar: () => Navigator.pop(hoja, true),
      ),
      AyniBoton(
        'Cancelar',
        estilo: EstiloBoton.secundario,
        alPresionar: () => Navigator.pop(hoja, false),
      ),
    ],
  );
  if (si != true || !context.mounted) return;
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
}

/// Pestaña Perfil. Lo que está en el teléfono sigue disponible aunque el
/// perfil no se pueda descargar.
class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfil = ref.watch(miPerfilProvider);
    final p = perfil.value;
    final familiares = ref.watch(miembrosProvider).value?.length;
    final rostroActivo = ref.watch(rostroActivoProvider).value ?? false;
    final miRostro = ref.watch(muestrasRostroProvider(null)).value ?? 0;
    final pendientes = ref.watch(pendientesProvider).value ?? 0;
    final fallidas = ref.watch(fallidasProvider).value ?? 0;
    final mias = ref.watch(misPublicacionesProvider).value ?? const [];
    final activas = mias
        .where((x) => x.estado == 'activa' || x.estado == 'en_atencion')
        .length;
    final redEncendida = ref.watch(estadoNearbyProvider).value?.activo ?? false;
    // El encabezado y la banda los pone AyniShell.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AyniEspacio.e16,
        0,
        AyniEspacio.e16,
        AyniEspacio.e16,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AyniEspacio.e16,
        children: [
          if (p != null)
            AyniLista(
              hijos: [
                AyniPersona(
                  key: const Key('perfil-nombre'),
                  nombre: p.nombre,
                  detalle:
                      '${p.esModerador ? 'Moderador' : 'Vecino'} · '
                      '${p.verificado ? 'verificado' : 'sin verificar'}',
                ),
              ],
            )
          else if (perfil.hasError)
            const AyniAviso(
              'No se pudo cargar tu perfil. Revisa la conexión.',
              tono: TonoAviso.aviso,
            )
          else if (perfil.isLoading)
            const AyniCargando()
          else
            const AyniAviso('Perfil no encontrado.', tono: TonoAviso.aviso),
          if (p != null && !p.verificado)
            AyniLista(
              hijos: [
                AyniFila(
                  key: const Key('ir-verificar'),
                  icono: Icono.lock,
                  titulo: 'Verificar mi cuenta',
                  detalle: 'Si cambias de celular perderás tus datos',
                  alTocar: () => context.push('/cuenta/verificar'),
                ),
                AyniFila(
                  key: const Key('ir-ingresar'),
                  icono: Icono.user,
                  titulo: 'Ya tengo cuenta',
                  detalle: 'Entra con tu correo y tu clave',
                  alTocar: () => context.push('/cuenta/ingresar'),
                ),
              ],
            ),
          AyniLista(
            hijos: [
              AyniFila(
                key: const Key('editar-perfil'),
                icono: Icono.pencil,
                titulo: 'Editar mis datos',
                detalle: 'Nombre y teléfono',
                alTocar: () => context.push('/perfil/datos'),
              ),
              AyniFila(
                key: const Key('perfil-familia'),
                icono: Icono.users,
                titulo: 'Mi familia',
                detalle: familiares == null
                    ? 'Solo en este celular'
                    : _cuenta(familiares, 'familiar', 'familiares'),
                alTocar: () => context.push('/familia'),
              ),
              AyniFila(
                key: const Key('perfil-rostro'),
                icono: Icono.camera,
                titulo: 'Mi rostro',
                detalle: !rostroActivo
                    ? 'Reconocimiento facial apagado'
                    : miRostro > 0
                    ? 'Registrado · solo en este celular'
                    : 'Sin registrar',
                alTocar: () => context.push('/perfil/rostro'),
              ),
              AyniFila(
                key: const Key('perfil-cerca'),
                icono: Icono.wifiOff,
                titulo: 'Red cercana',
                detalle: redEncendida ? 'Encendida' : 'Apagada',
                alTocar: () => context.push('/cerca'),
              ),
              AyniFila(
                key: const Key('perfil-mensajes'),
                icono: Icono.message,
                titulo: 'Mensajes sin internet',
                detalle: 'Contactos de confianza y canal del barrio',
                alTocar: () => context.push('/mensajes'),
              ),
              AyniFila(
                key: const Key('perfil-llevar'),
                icono: Icono.lock,
                titulo: 'Llevar mensajes de vecinos',
                detalle: (ref.watch(llevarProvider).value ?? false)
                    ? 'Activado · sobres sellados'
                    : 'Apagado',
                alTocar: () => context.push('/perfil/llevar-mensajes'),
              ),
              AyniFila(
                key: const Key('perfil-cola'),
                icono: Icono.clock,
                titulo: 'Pendientes de envío',
                detalle: [
                  if (pendientes == 0)
                    'Nada en cola'
                  else
                    '$pendientes en cola',
                  if (fallidas > 0) '$fallidas con error',
                ].join(' · '),
                alTocar: () => context.push('/cola'),
              ),
              AyniFila(
                key: const Key('perfil-publicaciones'),
                icono: Icono.file,
                titulo: 'Mis publicaciones',
                detalle: _cuenta(activas, 'activa', 'activas'),
                alTocar: () => context.push('/perfil/publicaciones'),
              ),
              AyniFila(
                key: const Key('perfil-ayuda'),
                icono: Icono.info,
                titulo: 'Ayuda',
                detalle: 'Preguntas frecuentes',
                alTocar: () => context.push('/ayuda'),
              ),
            ],
          ),
          if (p != null && p.verificado)
            AyniEnlace(
              'Cerrar sesión',
              key: const Key('cerrar-sesion'),
              alTocar: () => _cerrarSesion(context, ref),
            ),
        ],
      ),
    );
  }
}
