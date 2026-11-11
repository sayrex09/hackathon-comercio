import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/errores/texto_error.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../application/familia_providers.dart';
import '../data/familia_database.dart';
import '../rostro/application/rostro_providers.dart';
import 'familia_widgets.dart';

/// «Hijo · 8 años», con lo que se haya registrado.
String detalleFamiliar(Miembro m) => [
  ?m.parentesco,
  if (m.anioNacimiento != null)
    '${DateTime.now().year - m.anioNacimiento!} años',
].join(' · ');

class MiFamiliaScreen extends ConsumerWidget {
  const MiFamiliaScreen({super.key});

  Future<void> _borrarTodo(BuildContext context, WidgetRef ref) async {
    final si = await confirmarBorrado(
      context,
      '¿Borrar todo Mi familia?',
      'Se eliminan familiares, contactos, datos de búsqueda y rostros, y se '
          'destruye su clave de cifrado. No se puede deshacer.',
    );
    if (!si || !context.mounted) return;
    try {
      await borrarTodaLaFamilia(ref);
    } on Object catch (e) {
      if (context.mounted) {
        final motivo = textoDeError(e, generico: 'Vuelve a intentarlo.');
        avisarFamilia(context, 'No se pudo borrar. $motivo');
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final abierta = ref.watch(familiaAbiertaProvider);
    final miembros = ref.watch(miembrosProvider).value ?? const <Miembro>[];
    final rostroActivo = ref.watch(rostroActivoProvider).value ?? false;
    final conRostro =
        ref.watch(rostrosFamiliaProvider).value ?? const <String, int>{};
    return AyniPantalla(
      lectura: 'Mi familia. Guardado solo en este celular.',
      hijos: [
        const AyniTitular(
          key: Key('aviso-privacidad-familia'),
          titulo: 'Mi familia',
          texto: 'Guardado solo en este celular.',
        ),
        ...switch (abierta) {
          AsyncError(:final error) => [
            AyniAviso(
              'No se pudieron abrir los datos de tu familia. '
              '${textoDeError(error, generico: 'Cierra Ayni y vuelve a abrirla.')}',
              tono: TonoAviso.emergencia,
            ),
          ],
          AsyncData(:final value) => [
            if (value.reiniciada)
              const AyniAviso(
                'La clave de Mi familia no estaba disponible: se creó una base '
                'nueva y vacía.',
                tono: TonoAviso.aviso,
              ),
            if (miembros.isEmpty)
              const AyniVacio(
                'Registra a las personas de tu hogar, para encontrarlas si se '
                'pierden.',
                icono: Icono.users,
              )
            else
              AyniLista(
                hijos: [
                  for (final m in miembros)
                    AyniPersona(
                      key: Key('miembro-${m.nombre}'),
                      nombre: m.nombre,
                      detalle: [
                        detalleFamiliar(m),
                        if (rostroActivo)
                          conRostro.containsKey(m.id)
                              ? 'con rostro'
                              : 'sin rostro',
                      ].where((t) => t.isNotEmpty).join(' · '),
                      flecha: true,
                      alTocar: () => context.push('/familia/${m.id}'),
                    ),
                ],
              ),
            AyniLista(
              hijos: [
                if (miembros.isNotEmpty)
                  AyniFila(
                    key: const Key('ir-reconocer'),
                    icono: Icono.search,
                    titulo: '¿Es de mi familia?',
                    detalle: 'Compara la cara de alguien con tu familia',
                    alTocar: () => context.push('/familia/reconocer'),
                  ),
                AyniFila(
                  key: const Key('ir-contactos-hogar'),
                  icono: Icono.phone,
                  titulo: 'Contactos del hogar',
                  detalle: 'A quién avisar por SMS en una emergencia',
                  alTocar: () => context.push('/familia/contactos'),
                ),
              ],
            ),
            AyniEnlace(
              'Borrar todo',
              key: const Key('menu-familia'),
              color: AyniColor.emergencia,
              alTocar: () => _borrarTodo(context, ref),
            ),
          ],
          _ => const [AyniCargando()],
        },
      ],
      pie: [
        AyniBoton(
          'Agregar familiar',
          key: const Key('agregar-integrante'),
          alPresionar: () => context.push('/familia/nuevo'),
        ),
      ],
    );
  }
}

/// Contactos del hogar, a los que se dirige el SMS de respaldo del SOS.
class ContactosHogarScreen extends StatelessWidget {
  const ContactosHogarScreen({super.key});

  @override
  Widget build(BuildContext context) => const AyniPantalla(
    lectura: 'Contactos del hogar.',
    hijos: [ListaContactos(miembroId: null)],
  );
}
