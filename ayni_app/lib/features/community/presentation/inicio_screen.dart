import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/tokens.dart';
import '../../../core/db/db_providers.dart';
import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/ui/indicadores.dart';
import '../../../shared/widgets/ayni_ui.dart';
import '../../auth/application/auth_providers.dart';

/// Qué muestra Inicio según el modo. El rol solo añade el panel de moderación.
enum VarianteInicio {
  normal,
  sinInternet,
  emergenciaActiva,
  emergenciaSinConfirmar,
}

/// Solo el servidor declara una emergencia: perder la red nunca crea una, y
/// sin red la última conocida pasa a «sin confirmar», nunca a rojo.
VarianteInicio varianteInicio(ModoOperacion modo) {
  if (modo.emergenciaDeclarada) {
    return modo.enLinea
        ? VarianteInicio.emergenciaActiva
        : VarianteInicio.emergenciaSinConfirmar;
  }
  return modo.offline ? VarianteInicio.sinInternet : VarianteInicio.normal;
}

/// Lo que lee «Escuchar» en Inicio.
String lecturaInicio(ModoOperacion modo, String saludo) =>
    switch (varianteInicio(modo)) {
      VarianteInicio.normal =>
        '$saludo. Puedes pedir ayuda con SOS, o entrar a Servicios, Favores, '
            'Mi familia o Buscar persona.',
      VarianteInicio.sinInternet =>
        '$saludo. No tienes internet. Ves lo guardado y lo que publiques se '
            'enviará solo. Puedes pedir ayuda con SOS.',
      VarianteInicio.emergenciaActiva =>
        '$saludo. Emergencia activa: ${modo.emergencia!.titulo}. Puedes pedir '
            'ayuda con SOS, o ver el tablero de ayuda y el directorio.',
      VarianteInicio.emergenciaSinConfirmar =>
        '$saludo. Emergencia sin confirmar: ${modo.emergencia!.titulo}. Sin '
            'internet no sabemos si sigue activa. Puedes pedir ayuda con SOS.',
    };

String _enCola(int n) => switch (n) {
  0 => 'Nada en cola',
  1 => '1 publicación en cola',
  _ => '$n publicaciones en cola',
};

class _Opcion {
  const _Opcion(
    this.clave,
    this.icono,
    this.titulo,
    this.detalle,
    this.alTocar,
  );

  final String clave;
  final Icono icono;
  final String titulo;
  final String detalle;
  final VoidCallback alTocar;
}

class _Variante {
  const _Variante({
    required this.estado,
    required this.claveSos,
    required this.tituloSos,
    required this.detalleSos,
    required this.opciones,
    this.tituloOpciones,
    this.nota,
    this.amplia = false,
  });

  final List<Widget> estado;
  final String claveSos;
  final String tituloSos;
  final String detalleSos;
  final List<_Opcion> opciones;
  final String? tituloOpciones;
  final String? nota;

  /// Agrupa zona con SOS y título con lista, como el Inicio del vecino.
  final bool amplia;
}

class _Secundario extends StatelessWidget {
  const _Secundario(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Text(
    texto,
    style: AyniTexto.secundario.copyWith(color: AyniColor.textoSec),
  );
}

class InicioScreen extends ConsumerWidget {
  const InicioScreen({super.key});

  void _elegirServiciosOFavores(BuildContext context) {
    mostrarAyniHoja<void>(
      context,
      titulo: 'Servicios y Favores',
      hijos: (hoja) {
        AyniFila fila(String clave, Icono icono, String titulo, String ruta) =>
            AyniFila(
              key: Key(clave),
              icono: icono,
              titulo: titulo,
              alTocar: () {
                Navigator.pop(hoja);
                context.push(ruta);
              },
            );
        return [
          AyniLista(
            hijos: [
              fila('ir-servicios', Icono.wrench, 'Servicios', '/servicios'),
              fila('ir-favores', Icono.heart, 'Favores', '/favores'),
            ],
          ),
        ];
      },
    );
  }

  _Variante _variante(
    BuildContext context, {
    required ModoOperacion modo,
    required bool moderador,
    required int pendientes,
  }) {
    void ir(String ruta) => context.push(ruta);
    final panel = _Opcion(
      'ir-moderacion',
      Icono.shield,
      'Panel de moderación',
      'Declarar o cerrar una emergencia',
      () => ir('/moderacion'),
    );
    _Opcion familia(String detalle) => _Opcion(
      'ir-familia',
      Icono.users,
      'Mi familia',
      detalle,
      () => ir('/familia'),
    );
    final buscar = _Opcion(
      'ir-buscar-persona',
      Icono.search,
      'Buscar persona',
      'Buscar o reportar a alguien',
      () => ir('/buscar-persona'),
    );
    // El tablero, el directorio y los recursos tendrán destino propio en la
    // Etapa 9.
    _Opcion directorio(String titulo, String detalle) => _Opcion(
      'ir-directorio',
      Icono.phone,
      titulo,
      detalle,
      () => ir('/emergencia/tablero'),
    );
    _Opcion tablero(String detalle) => _Opcion(
      'ir-tablero',
      Icono.file,
      'Tablero de ayuda',
      detalle,
      () => ir('/emergencia/tablero'),
    );
    final confirmada = modo.emergenciaConfirmadaEn;
    final contacto = modo.ultimoContacto;
    final titulo = modo.emergencia?.titulo;

    return switch (varianteInicio(modo)) {
      VarianteInicio.normal => _Variante(
        amplia: !moderador,
        estado: [IndicadorUbicacion(sufijo: moderador ? 'Moderación' : null)],
        claveSos: 'ir-sos',
        tituloSos: 'Emergencia (SOS)',
        detalleSos: 'Pide ayuda a tus vecinos',
        tituloOpciones: '¿En qué te ayudamos hoy?',
        opciones: [
          _Opcion(
            'ir-servicios',
            Icono.wrench,
            'Servicios',
            'Gasfitero, electricista y más',
            () => ir('/servicios'),
          ),
          _Opcion(
            'ir-favores',
            Icono.heart,
            'Favores',
            'Pide o presta una mano',
            () => ir('/favores'),
          ),
          familia('Guardado solo en tu celular'),
          buscar,
          if (moderador) panel,
        ],
      ),
      VarianteInicio.sinInternet => _Variante(
        estado: const [
          _Secundario(
            'Solo falta señal. Ves lo guardado y lo que publiques se enviará '
            'solo.',
          ),
        ],
        claveSos: 'ir-sos',
        tituloSos: 'SOS',
        detalleSos: 'Se guarda y se envía por red cercana o SMS',
        tituloOpciones: 'Atajos',
        opciones: [
          directorio(
            'Directorio de emergencia',
            'Teléfonos y grupos, sin internet',
          ),
          familia('Datos y rostros en tu celular'),
          buscar,
          _Opcion(
            'ir-cola',
            Icono.clock,
            'Pendientes de envío',
            _enCola(pendientes),
            () => ir('/cola'),
          ),
          _Opcion(
            'ir-servicios-favores',
            Icono.wrench,
            'Servicios y Favores',
            contacto == null
                ? 'Copia guardada en tu celular'
                : 'Copia guardada ${haceCuanto(contacto)}',
            () => _elegirServiciosOFavores(context),
          ),
        ],
      ),
      VarianteInicio.emergenciaActiva => _Variante(
        estado: [
          AyniEstadoEmergencia('Emergencia activa: $titulo'),
          _Secundario(
            confirmada == null
                ? 'Declarada por la moderación'
                : 'Declarada por la moderación · confirmada a las '
                      '${horaCorta(confirmada)}',
          ),
        ],
        claveSos: 'acceso-sos',
        tituloSos: 'Pedir ayuda (SOS)',
        detalleSos: 'Quien te ayude verá tu ubicación exacta',
        tituloOpciones: 'Lo más importante ahora',
        opciones: [
          tablero('Vecinos que necesitan una mano'),
          directorio('Directorio y grupos', 'Funciona sin internet'),
          _Opcion(
            'ir-recursos',
            Icono.droplet,
            'Recursos',
            'Agua, atención y zonas seguras',
            () => ir('/emergencia/tablero'),
          ),
          buscar,
          // Sin esto, la moderación no podría cerrar la emergencia.
          if (moderador) panel,
        ],
        nota: 'Servicios y Favores vuelven cuando termine la emergencia.',
      ),
      VarianteInicio.emergenciaSinConfirmar => _Variante(
        estado: [
          const AyniEstadoEmergencia(
            'Emergencia sin confirmar',
            color: AyniColor.avisoTexto,
          ),
          _Secundario(
            confirmada == null
                ? 'Sin internet no sabemos si sigue activa.'
                : 'Confirmada por última vez a las ${horaCorta(confirmada)}. '
                      'Sin internet no sabemos si sigue activa.',
          ),
        ],
        claveSos: 'acceso-sos',
        tituloSos: 'Pedir ayuda (SOS)',
        detalleSos: 'Se envía por red cercana o SMS',
        opciones: [
          tablero(
            contacto == null
                ? 'Última copia guardada'
                : 'Última copia guardada · ${horaCorta(contacto)}',
          ),
          directorio('Directorio y grupos', 'Funciona sin internet'),
          buscar,
        ],
      ),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modo = ref.watch(modoProvider).value ?? const ModoOperacion();
    final sesion = ref.watch(sesionProvider);
    final moderador = ref.watch(miPerfilProvider).value?.esModerador ?? false;
    final v = _variante(
      context,
      modo: modo,
      moderador: moderador,
      pendientes: ref.watch(pendientesProvider).value ?? 0,
    );
    final cerca = v.amplia ? AyniEspacio.e12 : AyniEspacio.e16;
    final lejos = v.amplia ? AyniEspacio.e24 : AyniEspacio.e16;
    final tituloOpciones = v.tituloOpciones;
    final nota = v.nota;
    return RefreshIndicator(
      onRefresh: () => ref.read(syncEngineProvider).sincronizar(forzar: true),
      child: ListView(
        // Aunque todo quepa en pantalla, se puede tirar para sincronizar.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AyniEspacio.e16,
          0,
          AyniEspacio.e16,
          AyniEspacio.e16,
        ),
        children: [
          // Riverpod reintenta solo los providers fallidos: durante el
          // reintento el estado es "cargando" pero conserva el error.
          if (sesion.hasError && !sesion.hasValue) ...[
            const AyniAviso(
              'Sin sesión (sin conexión con el servidor). Puedes pedir ayuda '
              'y ver lo guardado.',
              tono: TonoAviso.aviso,
            ),
            const SizedBox(height: AyniEspacio.e16),
          ],
          if (ref.watch(baseReiniciadaProvider)) ...[
            const AyniAviso(
              'Se reinició el almacenamiento local: los datos anteriores de '
              'este teléfono no se podían leer.',
              tono: TonoAviso.aviso,
            ),
            const SizedBox(height: AyniEspacio.e16),
          ],
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AyniEspacio.e16,
            children: v.estado,
          ),
          SizedBox(height: cerca),
          AyniMosaicoSos(
            key: Key(v.claveSos),
            titulo: v.tituloSos,
            detalle: v.detalleSos,
            alTocar: () => context.push('/sos'),
          ),
          SizedBox(height: lejos),
          if (tituloOpciones != null) ...[
            Text(
              tituloOpciones,
              style: AyniTexto.seccion.copyWith(color: AyniColor.texto),
            ),
            SizedBox(height: cerca),
          ],
          AyniLista(
            hijos: [
              for (final o in v.opciones)
                AyniFila(
                  key: Key(o.clave),
                  icono: o.icono,
                  titulo: o.titulo,
                  detalle: o.detalle,
                  alTocar: o.alTocar,
                ),
            ],
          ),
          if (nota != null) ...[
            const SizedBox(height: AyniEspacio.e16),
            _Secundario(nota),
          ],
        ],
      ),
    );
  }
}
