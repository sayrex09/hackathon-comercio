import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/tokens.dart';
import '../../../../core/accesibilidad/voz_y_enlaces.dart';
import '../../../../shared/widgets/ayni_ui.dart';
import '../../data/familia_database.dart';
import '../../presentation/mi_familia_screen.dart';
import '../application/captura_rostro.dart';
import '../application/rostro_providers.dart';
import '../data/motor_rostro.dart';
import '../domain/analisis_rostro.dart';
import '../domain/vector_facial.dart';
import 'activar_rostro.dart';
import 'rostro_comunes.dart';

/// Una foto con la cámara frontal para comparar. Base de «¿Es de mi
/// familia?» y de «Verificar que soy yo».
abstract class _EstadoCompararUna<T extends ConsumerStatefulWidget>
    extends EstadoConCamara<T> {
  ProblemaRostro? problema;
  bool comparando = false;

  /// Recibe el análisis de la foto (ya borrada).
  Future<void> alAnalizar(AnalisisRostro a);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) encender();
    });
  }

  Future<void> comparar() async {
    final c = camara;
    if (c == null || comparando) return;
    setState(() {
      comparando = true;
      problema = null;
    });
    try {
      final a = await fotografiarYAnalizar(c, motor);
      if (mounted) await alAnalizar(a);
    } on MotorRostroNoDisponible {
      if (mounted) setState(() => etapa = EtapaCamara.noDisponible);
    } on Object {
      if (mounted) setState(() => problema = ProblemaRostro.sinVector);
    } finally {
      if (mounted) setState(() => comparando = false);
    }
  }

  void otraVez() {
    setState(() => problema = null);
    if (etapa != EtapaCamara.lista) encender();
  }

  Widget pantallaCamara({
    required String titulo,
    required String nota,
    required String boton,
  }) {
    final p = problema;
    return AyniPantalla(
      lectura: p == null ? '$titulo. $nota' : '${p.titulo}. ${p.consejo}',
      hijos: [
        Text(titulo, style: AyniTexto.titulo.copyWith(color: AyniColor.texto)),
        recuadroCamara(
          estado:
              p?.titulo ?? (comparando ? 'Comparando…' : 'Mira a la cámara'),
          guia: 'Pon la cara dentro del óvalo',
          problema: p != null,
        ),
        Text(
          p?.consejo ?? nota,
          key: const Key('rostro-consejo'),
          textAlign: TextAlign.center,
          style: AyniTexto.cuerpo.copyWith(
            color: p == null ? AyniColor.textoSec : AyniColor.texto,
          ),
        ),
      ],
      pie: [
        AyniBoton(
          p == null ? boton : 'Intentar de nuevo',
          key: const Key('rostro-comparar'),
          alPresionar: etapa == EtapaCamara.lista && !comparando
              ? (p == null ? comparar : otraVez)
              : null,
        ),
      ],
    );
  }
}

// ---- ¿Es de mi familia? -----------------------------------------------------

class ReconocerScreen extends StatelessWidget {
  const ReconocerScreen({super.key});

  @override
  Widget build(BuildContext context) => const PuertaRostro(hijo: _Reconocer());
}

class _Reconocer extends ConsumerStatefulWidget {
  const _Reconocer();

  @override
  ConsumerState<_Reconocer> createState() => _ReconocerState();
}

class _ReconocerState extends _EstadoCompararUna<_Reconocer> {
  ResultadoReconocer<Miembro>? _resultado;
  bool? _hayRostros;

  @override
  Future<void> encender() async {
    // Sin rostros guardados no hay con qué comparar: no se abre la cámara.
    if (_hayRostros == null) {
      final repo = await ref.read(rostrosRepositorioProvider.future);
      final hay = (await repo.muestrasFamilia()).isNotEmpty;
      if (!mounted) return;
      setState(() => _hayRostros = hay);
    }
    if (_hayRostros == false) return;
    await super.encender();
  }

  @override
  Future<void> alAnalizar(AnalisisRostro a) async {
    final repo = await ref.read(rostrosRepositorioProvider.future);
    final r = reconocer(a, await repo.muestrasFamilia());
    if (!mounted) return;
    if (r case FotoNoSirve(:final problema)) {
      setState(() => this.problema = problema);
      return;
    }
    // Con resultado ya no hace falta la cámara.
    await apagar();
    if (mounted) setState(() => _resultado = r);
  }

  void _deNuevo() {
    setState(() => _resultado = null);
    otraVez();
  }

  void _salir() => Navigator.of(context).maybePop();

  @override
  Widget build(BuildContext context) {
    if (_hayRostros == false) {
      return AyniPantalla(
        lectura: 'Nadie de tu familia tiene rostro registrado.',
        centrado: true,
        hijos: const [
          AyniProtagonista(
            key: Key('rostro-nadie-registrado'),
            icono: Icono.users,
            titulo: 'Nadie de tu familia tiene rostro registrado',
            texto:
                'Para comparar, primero registra el rostro de al menos un '
                'familiar desde su ficha.',
          ),
        ],
        pie: [
          AyniBoton(
            'Ir a Mi familia',
            alPresionar: () => context.go('/familia'),
          ),
          AyniBoton(
            'Volver',
            estilo: EstiloBoton.secundario,
            alPresionar: _salir,
          ),
        ],
      );
    }
    return switch (_resultado) {
      SeParece(quien: final m, :final parecido, :final distancia) => _SeParece(
        miembro: m,
        parecido: parecido,
        distancia: distancia,
        alConfirmar: () => context.pushReplacement('/familia/${m.id}'),
        alRechazar: _deNuevo,
      ),
      NoSeParece() => AyniPantalla(
        lectura: 'No se parece a nadie de tu familia.',
        centrado: true,
        hijos: const [
          AyniProtagonista(
            key: Key('rostro-no-se-parece'),
            icono: Icono.search,
            titulo: 'No se parece a nadie de tu familia',
            texto:
                'Prueba con más luz y de frente. Si es una persona perdida, '
                'llama al 105.',
          ),
        ],
        pie: [
          AyniBoton(
            'Intentar de nuevo',
            key: const Key('rostro-de-nuevo'),
            alPresionar: _deNuevo,
          ),
          AyniBoton(
            'Llamar al 105',
            estilo: EstiloBoton.secundario,
            alPresionar: () =>
                ref.read(abrirEnlaceProvider)(Uri(scheme: 'tel', path: '105')),
          ),
        ],
      ),
      _ =>
        pantallaDeEtapa(alSalir: _salir) ??
            pantallaCamara(
              titulo: '¿Es de mi familia?',
              nota:
                  'Compara solo con los rostros guardados en este celular. '
                  'Funciona sin internet.',
              boton: 'Comparar',
            ),
    };
  }
}

class _SeParece extends StatelessWidget {
  const _SeParece({
    required this.miembro,
    required this.parecido,
    required this.distancia,
    required this.alConfirmar,
    required this.alRechazar,
  });

  final Miembro miembro;
  final Parecido parecido;
  final double distancia;
  final VoidCallback alConfirmar;
  final VoidCallback alRechazar;

  @override
  Widget build(BuildContext context) {
    final nombre = primerNombre(miembro.nombre);
    final nivel = parecido == Parecido.alto ? 'alto' : 'medio';
    return AyniPantalla(
      lectura:
          'Se parece a $nombre. Parecido $nivel. Es una ayuda, no una prueba.',
      hijos: [
        Text(
          'Se parece a $nombre',
          key: const Key('rostro-se-parece'),
          style: AyniTexto.titulo.copyWith(color: AyniColor.texto),
        ),
        AyniLista(
          hijos: [
            AyniPersona(
              nombre: miembro.nombre,
              detalle: detalleFamiliar(miembro),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AyniEspacio.e8,
          children: [
            Text(
              'Parecido: $nivel',
              key: const Key('rostro-parecido'),
              style: AyniTexto.cuerpoFuerte.copyWith(color: AyniColor.texto),
            ),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AyniRadio.completo),
                child: LinearProgressIndicator(
                  value: barraParecido(distancia),
                  minHeight: 8,
                  color: parecido == Parecido.alto
                      ? AyniColor.primario
                      : AyniColor.avisoTexto,
                  backgroundColor: AyniColor.separador,
                ),
              ),
            ),
          ],
        ),
        const AyniAviso(
          'Es una ayuda, no una prueba. Confirma con preguntas o con su '
          'familia. No distingue una foto de una persona real.',
          tono: TonoAviso.aviso,
        ),
      ],
      pie: [
        AyniBoton(
          'Sí, es $nombre',
          key: const Key('rostro-es-el'),
          alPresionar: alConfirmar,
        ),
        AyniBoton(
          'No es esa persona',
          key: const Key('rostro-no-es'),
          estilo: EstiloBoton.secundario,
          alPresionar: alRechazar,
        ),
      ],
    );
  }
}

// ---- Verificar que soy yo ----------------------------------------------------

/// Devuelve (con `pop`) `true` si coincide con «Mi rostro», `false` si no.
class VerificarRostroScreen extends StatelessWidget {
  const VerificarRostroScreen({super.key});

  @override
  Widget build(BuildContext context) => const PuertaRostro(hijo: _Verificar());
}

class _Verificar extends ConsumerStatefulWidget {
  const _Verificar();

  @override
  ConsumerState<_Verificar> createState() => _VerificarState();
}

class _VerificarState extends _EstadoCompararUna<_Verificar> {
  @override
  Future<void> alAnalizar(AnalisisRostro a) async {
    final p = problemaDe(a, unaSola: true);
    if (p != null) {
      setState(() => problema = p);
      return;
    }
    final repo = await ref.read(rostrosRepositorioProvider.future);
    final mias = await repo.muestras(null);
    final coincide =
        mias.isNotEmpty && distanciaMinima(a.vector!, mias) < umbralRostro;
    await apagar();
    if (mounted) Navigator.of(context).pop(coincide);
  }

  @override
  Widget build(BuildContext context) =>
      pantallaDeEtapa(alSalir: () => Navigator.of(context).maybePop()) ??
      pantallaCamara(
        titulo: 'Verificar que soy yo',
        nota: 'Compara con tu rostro guardado en este celular.',
        boton: 'Verificar',
      );
}
