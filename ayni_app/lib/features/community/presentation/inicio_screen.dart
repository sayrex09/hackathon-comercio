import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme.dart';
import '../../../app/tokens.dart';
import '../../../core/db/db_providers.dart';
import '../../../core/location/geo.dart';
import '../../../core/sync/modo.dart';
import '../../../core/sync/sync_providers.dart';
import '../../../shared/ui/componentes.dart';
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
    this.cuadricula = false,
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

  /// Inicio amigable del día a día: Servicios, Favores, SOS y Buscar persona
  /// en cuatro botones grandes de color, en lugar del mosaico y la lista.
  final bool cuadricula;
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
    _Opcion directorio(String titulo, String detalle) => _Opcion(
      'ir-directorio',
      Icono.phone,
      titulo,
      detalle,
      () => ir('/emergencia/directorio'),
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
        cuadricula: true,
        estado: [_BarraEstado(sufijo: moderador ? 'Moderación' : null)],
        claveSos: 'ir-sos',
        tituloSos: 'SOS',
        detalleSos: 'Pedir ayuda ahora',
        opciones: [
          familia('Guardado solo en tu celular'),
          if (moderador) panel,
        ],
      ),
      VarianteInicio.sinInternet => _Variante(
        cuadricula: true,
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
          _Opcion(
            'ir-mensajes',
            Icono.message,
            'Mensajes',
            'Escribe sin internet, de celular en celular',
            () => ir('/mensajes'),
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
        cuadricula: true,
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
            () => ir('/emergencia/recursos'),
          ),
          buscar,
          if (moderador) panel,
        ],
        nota: 'Servicios y Favores activos en la cuadrícula.',
      ),
      VarianteInicio.emergenciaSinConfirmar => _Variante(
        cuadricula: true,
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
    final perfil = ref.watch(miPerfilProvider).value;
    final moderador = perfil?.esModerador ?? false;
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
          _Saludo(
            nombre: primerNombre(perfil?.nombre),
            subtitulo: v.cuadricula ? 'Elige lo que necesitas' : null,
          ),
          const SizedBox(height: AyniEspacio.e16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AyniEspacio.e16,
            children: v.estado,
          ),
          SizedBox(height: cerca),
          if (v.cuadricula)
            _Cuadricula(
              alSos: () => context.push('/sos'),
              ir: (ruta) => context.push(ruta),
            )
          else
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
          if (v.cuadricula) ...[
            const SizedBox(height: AyniEspacio.e16),
            _Resumen(
              modo: modo,
              pendientes: ref.watch(pendientesProvider).value ?? 0,
              sesion: moderador ? 'Moderador' : 'Vecino',
            ),
          ],
        ],
      ),
    );
  }
}

/// Primer nombre para el saludo; sin nombre, «Vecino».
String primerNombre(String? nombre) {
  final n = nombre?.trim() ?? '';
  return n.isEmpty ? 'Vecino' : n.split(RegExp(r'\s+')).first;
}

/// Colores de los cuatro botones grandes del Inicio (diseño anterior al
/// Rediseño v4). Blanco sobre cada uno: verde 5,0:1, morado 5,7:1,
/// azul 5,2:1; el rojo es el de emergencia de v4.
abstract final class _Tonos {
  static const servicios = TonoFuncion(Color(0xFF15803D), Color(0xFFDCFCE7));
  static const favores = TonoFuncion(Color(0xFF7C3AED), Color(0xFFF3E8FF));
  static const sos = TonoFuncion(
    AyniColor.emergencia,
    AyniColor.emergenciaSuave,
  );
  static const buscar = TonoFuncion(Color(0xFF2563EB), Color(0xFFDBEAFE));
}

class _Saludo extends StatelessWidget {
  const _Saludo({required this.nombre, this.subtitulo});

  final String nombre;
  final String? subtitulo;

  @override
  Widget build(BuildContext context) {
    final sub = subtitulo;
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            'Hola, $nombre 👋',
            key: const Key('saludo-inicio'),
            textAlign: TextAlign.center,
            style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
          ),
        ),
        if (sub != null) ...[
          const SizedBox(height: AyniEspacio.e4),
          Text(
            sub,
            textAlign: TextAlign.center,
            style: AyniTexto.cuerpo.copyWith(color: AyniColor.textoSec),
          ),
        ],
      ],
    );
  }
}

/// Píldora [ Conectado · Ubicación ]. Con letra grande baja a dos líneas en
/// vez de desbordar.
class _BarraEstado extends ConsumerWidget {
  const _BarraEstado({this.sufijo});

  final String? sufijo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final enLinea = ref.watch(
      modoProvider.select((m) => m.value?.enLinea ?? false),
    );
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AyniEspacio.e16,
          vertical: AyniEspacio.e8,
        ),
        decoration: BoxDecoration(
          color: AyniColor.superficie,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AyniColor.separador),
        ),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AyniEspacio.e12,
          runSpacing: AyniEspacio.e8,
          children: [
            Semantics(
              key: const Key('indicador-conexion'),
              label: enLinea ? 'Conectado a internet' : 'Conectando',
              excludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    enLinea ? Icons.wifi : Icons.wifi_find,
                    size: 20,
                    color: enLinea ? AyniColor.primario : AyniColor.textoSec,
                  ),
                  const SizedBox(width: AyniEspacio.e4),
                  Flexible(
                    child: Text(
                      enLinea ? 'Conectado' : 'Conectando…',
                      style: AyniTexto.secundarioFuerte.copyWith(
                        color: AyniColor.texto,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AyniIcono(
                  Icono.mapPin,
                  color: AyniColor.textoSec,
                  tamano: 20,
                ),
                const SizedBox(width: AyniEspacio.e4),
                Flexible(child: IndicadorUbicacion(sufijo: sufijo)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Las cuatro tareas principales en cuadrícula 2x2.
class _Cuadricula extends StatelessWidget {
  const _Cuadricula({required this.alSos, required this.ir});

  final VoidCallback alSos;
  final void Function(String ruta) ir;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const espacio = AyniEspacio.e12;
      final ancho = (c.maxWidth - espacio) / 2;
      // Alto: lo que pide el contenido (ícono + 2 líneas de título a lo
      // sumo 1,3×) o un cuadrado algo achatado, lo que sea mayor.
      final titulo = MediaQuery.textScalerOf(context)
          .clamp(maxScaleFactor: 1.3)
          .scale(22);
      final contenido = 24 + 64 + 10 + 2 * 1.1 * titulo + 8;
      final porAncho = (ancho * 0.82).clamp(130.0, 180.0);
      final alto = porAncho > contenido ? porAncho : contenido;
      Widget tarjeta(
        String clave,
        String titulo,
        String descripcion,
        IconData icono,
        TonoFuncion tono,
        VoidCallback alTocar,
      ) => Expanded(
        child: SizedBox(
          height: alto,
          child: TarjetaAccion(
            key: Key(clave),
            titulo: titulo,
            descripcion: descripcion,
            icono: icono,
            tono: tono,
            onTap: alTocar,
          ),
        ),
      );
      return Column(
        children: [
          Row(
            children: [
              tarjeta(
                'ir-servicios',
                'Servicios',
                'Gasfitero, electricista y más',
                Icons.storefront,
                _Tonos.servicios,
                () => ir('/servicios'),
              ),
              const SizedBox(width: espacio),
              tarjeta(
                'ir-favores',
                'Favores',
                'Pide o presta una mano, sin dinero',
                Icons.volunteer_activism,
                _Tonos.favores,
                () => ir('/favores'),
              ),
            ],
          ),
          const SizedBox(height: espacio),
          Row(
            children: [
              tarjeta(
                'ir-sos',
                'SOS',
                'Pide ayuda a tus vecinos',
                Icons.crisis_alert,
                _Tonos.sos,
                alSos,
              ),
              const SizedBox(width: espacio),
              tarjeta(
                'ir-buscar-persona',
                'Buscar persona',
                'Buscar o reportar a alguien',
                Icons.person_search,
                _Tonos.buscar,
                () => ir('/buscar-persona'),
              ),
            ],
          ),
        ],
      );
    },
  );
}

/// Estado · pendientes · sesión, al pie del Inicio. Tocar «pendientes» abre
/// la cola. Con letra grande las tres celdas se apilan.
class _Resumen extends StatelessWidget {
  const _Resumen({
    required this.modo,
    required this.pendientes,
    required this.sesion,
  });

  final ModoOperacion modo;
  final int pendientes;
  final String sesion;

  @override
  Widget build(BuildContext context) {
    final apilar = MediaQuery.textScalerOf(context).scale(10) >= 15;
    final estado = modo.enLinea ? 'En línea' : 'Conectando…';
    Widget celda({
      required String clave,
      required IconData icono,
      required String arriba,
      required String abajo,
      required Color color,
      VoidCallback? alTocar,
    }) {
      final contenido = Semantics(
        key: Key(clave),
        button: alTocar != null,
        label: '$arriba $abajo',
        onTap: alTocar, // sin esto el lector no puede activarlo
        excludeSemantics: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(AyniRadio.r16),
          onTap: alTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.all(AyniEspacio.e8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icono, color: AyniColor.primario, size: 28),
                  const SizedBox(height: AyniEspacio.e4),
                  Text(
                    arriba,
                    textAlign: TextAlign.center,
                    style: AyniTexto.secundario.copyWith(
                      color: AyniColor.textoSec,
                    ),
                  ),
                  Text(
                    abajo,
                    textAlign: TextAlign.center,
                    style: AyniTexto.cuerpoFuerte.copyWith(color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      return apilar ? contenido : Expanded(child: contenido);
    }

    final celdas = [
      celda(
        clave: 'resumen-estado',
        icono: Icons.cloud_done_outlined,
        arriba: 'Estado:',
        abajo: estado,
        color: modo.enLinea ? AyniColor.primario : AyniColor.textoSec,
      ),
      celda(
        clave: 'resumen-cola',
        icono: Icons.assignment_turned_in_outlined,
        arriba: '$pendientes',
        abajo: pendientes == 1 ? 'pendiente' : 'pendientes',
        color: AyniColor.texto,
        alTocar: () => context.push('/cola'),
      ),
      celda(
        clave: 'resumen-sesion',
        icono: Icons.group_outlined,
        arriba: 'Sesión:',
        abajo: sesion,
        color: AyniColor.texto,
      ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AyniColor.superficie,
        borderRadius: BorderRadius.circular(AyniRadio.r20),
        border: Border.all(color: AyniColor.separador),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AyniEspacio.e8),
        child: apilar
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: celdas,
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: celdas,
              ),
      ),
    );
  }
}
