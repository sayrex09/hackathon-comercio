import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';

// Componentes reutilizables del rediseño «Friendly Minimalist».
// Equivalencias con los nombres del brief:
//   EncabezadoSeccion = encabezado de color de AppShell
//   TarjetaAccion     = ActionCard          TarjetaOpcion = SearchCard / opción
//   ChipCategoria     = CategoryChip        BotonPrincipal = PrimaryButton
//   EstadoVacio       = EmptyState          EsqueletoCarga = LoadingSkeleton
//   mostrarHojaConfirmacion = ConfirmationSheet
//   IndicadorPasos    = indicador de progreso del asistente de publicar
// Los indicadores de conexión/ubicación dependen de providers y viven en
// lib/shared/ui/indicadores.dart.

/// Encabezado de color de una sección (Servicios, Favores, SOS…), con
/// volver, ícono, título y un contenido opcional debajo (p. ej. buscador).
class EncabezadoSeccion extends StatelessWidget {
  const EncabezadoSeccion({
    required this.titulo,
    required this.icono,
    required this.tono,
    this.acciones = const [],
    this.debajo,
    this.alVolver,
    this.mostrarVolver = true,
    super.key,
  });

  final String titulo;
  final IconData icono;
  final TonoFuncion tono;
  final List<Widget> acciones;
  final Widget? debajo;

  /// Si es null: vuelve atrás si se puede y, si no, a Inicio.
  final VoidCallback? alVolver;

  /// false en las raíces de pestaña (Mapa, Perfil): ahí no hay a dónde
  /// volver y la barra inferior ya lleva a Inicio.
  final bool mostrarVolver;

  @override
  Widget build(BuildContext context) {
    // Servicios usa su tono oscuro de fondo: el título de 24 px en negrita
    // pasaría con el verde claro, pero los íconos y acciones no.
    final fondo = tono == AyniPaleta.servicios ? tono.texto : tono.principal;
    return Material(
      color: fondo,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
        top: true,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (!mostrarVolver) const SizedBox(width: 12),
                  if (mostrarVolver)
                    IconButton(
                      key: const Key('volver'),
                      tooltip: 'Volver',
                      color: Colors.white,
                      icon: const Icon(Icons.arrow_back),
                      onPressed:
                          alVolver ??
                          () => context.canPop()
                              ? context.pop()
                              : context.go('/'),
                    ),
                  Icon(icono, color: Colors.white, size: 28),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        titulo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  ...acciones,
                ],
              ),
              if (debajo != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 4, 0),
                  child: debajo,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Botón de acción blanco para poner en un [EncabezadoSeccion].
class AccionEncabezado extends StatelessWidget {
  const AccionEncabezado({
    required this.icono,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icono;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    color: Colors.white,
    icon: Icon(icono),
    onPressed: onPressed,
  );
}

/// Tarjeta grande de color de Inicio (ActionCard): ícono + nombre.
class TarjetaAccion extends StatelessWidget {
  const TarjetaAccion({
    required this.titulo,
    required this.icono,
    required this.tono,
    required this.onTap,
    this.descripcion,
    super.key,
  });

  final String titulo;
  final IconData icono;
  final TonoFuncion tono;
  final VoidCallback onTap;

  /// Para el lector de pantalla: qué hay detrás de la tarjeta.
  final String? descripcion;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: [titulo, ?descripcion].join('. '),
      // excludeSemantics descarta la acción del InkWell hijo: sin este
      // onTap, TalkBack anuncia «botón» pero el doble toque no hace nada.
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: tono.principal,
        borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icono, color: Colors.white, size: 40),
                ),
                const SizedBox(height: 10),
                // 22 px en negrita = texto grande: el verde de Servicios
                // (3,3:1) cumple AA para este tamaño. Con letra grande y
                // pantalla angosta (320 dp) se reduce solo lo necesario para
                // que ninguna palabra se parta («Emergen-cia»), sin bajar de
                // ~18 px y sin pasar de 1,3× (la tarjeta ya es enorme).
                LayoutBuilder(
                  builder: (context, c) {
                    final escala = MediaQuery.textScalerOf(context)
                        .clamp(maxScaleFactor: 1.3)
                        .scale(22);
                    final palabra = titulo
                        .split(RegExp(r'\s+'))
                        .fold(0, (m, p) => p.length > m ? p.length : m);
                    // Ancho medio de un carácter en negrita ≈ 0,62 em.
                    final cabe = c.maxWidth / (palabra * 0.62);
                    final tam = escala.clamp(18.0, cabe < 18 ? 18.0 : cabe);
                    return Text(
                      titulo,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: tam,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Opción de fondo suave con ícono de color (Pedir / Ofrecer, Persona
/// buscada / encontrada, opciones rápidas de SOS, módulos de Publicar).
class TarjetaOpcion extends StatelessWidget {
  const TarjetaOpcion({
    required this.titulo,
    required this.icono,
    required this.tono,
    required this.onTap,
    this.subtitulo,
    this.seleccionada = false,
    this.compacta = false,
    super.key,
  });

  final String titulo;
  final String? subtitulo;
  final IconData icono;
  final TonoFuncion tono;
  final VoidCallback? onTap;
  final bool seleccionada;

  /// Ícono y texto más pequeños (rejillas de 3–4 columnas).
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final activa = onTap != null;
    return Semantics(
      button: true,
      selected: seleccionada,
      enabled: activa,
      label: [titulo, ?subtitulo].join('. '),
      onTap: onTap, // ver TarjetaAccion
      excludeSemantics: true,
      child: Material(
        color: seleccionada ? tono.principal : tono.suave,
        borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compacta ? 6 : 12,
                vertical: compacta ? 10 : 14,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icono,
                    size: compacta ? 28 : 34,
                    color: seleccionada
                        ? Colors.white
                        : activa
                        ? tono.texto
                        : AyniPaleta.textoSuave,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    titulo,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: compacta ? 16 : 19,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      color: seleccionada ? Colors.white : tono.texto,
                    ),
                  ),
                  if (subtitulo != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitulo!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: seleccionada
                            ? Colors.white
                            : AyniPaleta.textoSuave,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Chip de categoría grande (CategoryChip). Seleccionado = color de la
/// función con texto blanco.
class ChipCategoria extends StatelessWidget {
  const ChipCategoria({
    required this.etiqueta,
    required this.seleccionado,
    required this.onTap,
    required this.tono,
    this.emoji,
    super.key,
  });

  final String etiqueta;
  final String? emoji;
  final bool seleccionado;
  final VoidCallback onTap;
  final TonoFuncion tono;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: seleccionado,
      label: etiqueta,
      onTap: onTap, // ver TarjetaAccion
      excludeSemantics: true,
      child: Material(
        color: seleccionado ? tono.texto : AyniPaleta.superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AyniMedidas.radioChip),
          side: BorderSide(color: seleccionado ? tono.texto : AyniPaleta.borde),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (emoji != null) ...[
                    Text(emoji!, style: const TextStyle(fontSize: 18)),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    etiqueta,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: seleccionado ? Colors.white : AyniPaleta.texto,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Botón principal de ancho completo (PrimaryButton), 56 px de alto.
class BotonPrincipal extends StatelessWidget {
  const BotonPrincipal({
    required this.etiqueta,
    required this.onPressed,
    this.icono,
    this.tono = AyniPaleta.marca,
    super.key,
  });

  final String etiqueta;
  final IconData? icono;
  final VoidCallback? onPressed;
  final TonoFuncion tono;

  @override
  Widget build(BuildContext context) {
    final estilo = FilledButton.styleFrom(
      backgroundColor: tono.texto,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(56),
      textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
    );
    return icono == null
        ? FilledButton(
            style: estilo,
            onPressed: onPressed,
            child: Text(etiqueta),
          )
        : FilledButton.icon(
            style: estilo,
            onPressed: onPressed,
            icon: Icon(icono),
            label: Text(etiqueta),
          );
  }
}

/// Título de sección dentro de una pantalla.
class TituloSeccion extends StatelessWidget {
  const TituloSeccion(this.texto, {this.accion, super.key});

  final String texto;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(texto, style: Theme.of(context).textTheme.titleMedium),
          ),
        ),
        ?accion,
      ],
    ),
  );
}

/// Lista vacía con explicación (EmptyState).
class EstadoVacio extends StatelessWidget {
  const EstadoVacio(
    this.texto, {
    this.icono = Icons.inbox_outlined,
    this.accion,
    super.key,
  });

  final String texto;
  final IconData icono;
  final Widget? accion;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: AyniPaleta.borde,
            shape: BoxShape.circle,
          ),
          child: Icon(icono, size: 32, color: AyniPaleta.textoSuave),
        ),
        const SizedBox(height: 10),
        Text(
          texto,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AyniPaleta.textoSuave),
        ),
        if (accion != null) ...[const SizedBox(height: 10), accion!],
      ],
    ),
  );
}

/// Marcadores de carga estáticos (LoadingSkeleton): sin brillo animado
/// continuo, para no cansar ni gastar batería.
class EsqueletoCarga extends StatelessWidget {
  const EsqueletoCarga({this.filas = 3, super.key});

  final int filas;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Cargando',
    child: Column(
      children: [
        for (var i = 0; i < filas; i++)
          Container(
            height: 84,
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: AyniPaleta.borde.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(AyniMedidas.radioTarjeta),
            ),
          ),
      ],
    ),
  );
}

/// Círculo con número para los pasos de un asistente.
class IndicadorPasos extends StatelessWidget {
  const IndicadorPasos({
    required this.numero,
    required this.titulo,
    this.completo = false,
    this.tono = AyniPaleta.marca,
    super.key,
  });

  final int numero;
  final String titulo;
  final bool completo;
  final TonoFuncion tono;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: 'Paso $numero: $titulo${completo ? ', listo' : ''}',
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: tono.texto,
            child: completo
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : Text(
                    '$numero',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(titulo, style: Theme.of(context).textTheme.titleMedium),
          ),
        ],
      ),
    ),
  );
}

/// Hoja inferior de confirmación (ConfirmationSheet). Devuelve true solo si
/// la persona toca el botón de confirmar.
Future<bool> mostrarHojaConfirmacion(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  required String confirmar,
  String cancelar = 'Cancelar',
  TonoFuncion tono = AyniPaleta.marca,
  IconData? icono,
  Key? claveConfirmar,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        // Con letra al 150-200 % el contenido puede no caber: se desplaza.
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icono != null) Icon(icono, size: 44, color: tono.texto),
              const SizedBox(height: 8),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: Theme.of(c).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(mensaje, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              BotonPrincipal(
                key: claveConfirmar,
                etiqueta: confirmar,
                tono: tono,
                onPressed: () => Navigator.pop(c, true),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(cancelar),
              ),
            ],
          ),
        ),
      ),
    ) ??
    false;
