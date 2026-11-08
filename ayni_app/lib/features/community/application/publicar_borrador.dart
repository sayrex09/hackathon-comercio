import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/comunidad_repository.dart';
import '../domain/plantillas.dart';

/// Dato de la publicación al que apunta un error.
enum CampoPublicar { seleccion, titulo, descripcion, precio, contacto }

/// Lo elegido y escrito en el asistente de publicar.
class BorradorPublicacion {
  const BorradorPublicacion({
    required this.tipo,
    this.tema,
    this.plantilla,
    this.titulo = '',
    this.descripcion = '',
    this.precio = '',
    this.contacto = '',
    this.cuando = 'hoy',
    this.urgencia = 3,
    this.errores = const {},
    this.enviadoId,
    this.rechazada,
  });

  final String tipo;
  final TemaPublicacion? tema;
  final String? plantilla;
  final String titulo;
  final String descripcion;
  final String precio;
  final String contacto;
  final String cuando;
  final int urgencia;
  final Map<CampoPublicar, String> errores;

  /// Con valor, este borrador ya se guardó en la cola.
  final String? enviadoId;

  /// Envío anterior que el servidor rechazó. Se descarta al corregirlo.
  final OperacionCola? rechazada;

  bool get listo => tema != null && enviadoId == null;
  bool get conRechazo =>
      rechazada != null || errores.containsKey(CampoPublicar.seleccion);
  bool get pideCuando => tipo == 'favor_pide' || tipo == 'favor_ofrece';

  /// D13: el servidor no tiene columna para «¿Cuándo?»; va en la descripción.
  String get descripcionFinal => [
    if (pideCuando) cuandoOpciones[cuando]!.$2,
    descripcion.trim(),
  ].where((s) => s.isNotEmpty).join('. ');

  BorradorPublicacion copiar({
    TemaPublicacion? tema,
    String? plantilla,
    String? titulo,
    String? descripcion,
    String? precio,
    String? contacto,
    String? cuando,
    int? urgencia,
    Map<CampoPublicar, String>? errores,
  }) => BorradorPublicacion(
    tipo: tipo,
    tema: tema ?? this.tema,
    plantilla: plantilla ?? this.plantilla,
    titulo: titulo ?? this.titulo,
    descripcion: descripcion ?? this.descripcion,
    precio: precio ?? this.precio,
    contacto: contacto ?? this.contacto,
    cuando: cuando ?? this.cuando,
    urgencia: urgencia ?? this.urgencia,
    errores: errores ?? this.errores,
    enviadoId: enviadoId,
    rechazada: rechazada,
  );
}

/// Opción de «¿Cuándo?»: etiqueta y frase que se añade a la descripción.
const cuandoOpciones = <String, (String, String)>{
  'hoy': ('Hoy', 'Para hoy'),
  'manana': ('Mañana', 'Para mañana'),
  'semana': ('Esta semana', 'Para esta semana'),
};

/// Un borrador por tipo: se conserva al ir y volver entre pantallas y tras un
/// rechazo del servidor, hasta que se publique otro del mismo tipo.
final borradorProvider =
    NotifierProvider.family<BorradorNotifier, BorradorPublicacion, String>(
      BorradorNotifier.new,
    );

class BorradorNotifier extends Notifier<BorradorPublicacion> {
  BorradorNotifier(this.tipo);

  final String tipo;

  @override
  BorradorPublicacion build() => BorradorPublicacion(tipo: tipo);

  void elegirTema(TemaPublicacion tema) {
    if (state.enviadoId != null) state = BorradorPublicacion(tipo: tipo);
    state = _conPlantilla(state.copiar(tema: tema), tema.plantillas.first);
  }

  void elegirPlantilla(String plantilla) =>
      state = _conPlantilla(state, plantilla);

  /// Pone la plantilla como título, salvo que la persona haya escrito el suyo.
  BorradorPublicacion _conPlantilla(BorradorPublicacion b, String nueva) {
    final actual = b.titulo.trim();
    final propio = actual.isNotEmpty && actual != b.plantilla;
    return b.copiar(plantilla: nueva, titulo: propio ? b.titulo : nueva);
  }

  void elegirCuando(String cuando) => state = state.copiar(cuando: cuando);

  void elegirUrgencia(int urgencia) => state = state.copiar(urgencia: urgencia);

  void escribir(CampoPublicar campo, String texto) {
    final errores = {...state.errores}..remove(campo);
    state = switch (campo) {
      CampoPublicar.titulo => state.copiar(titulo: texto, errores: errores),
      CampoPublicar.descripcion => state.copiar(
        descripcion: texto,
        errores: errores,
      ),
      CampoPublicar.precio => state.copiar(precio: texto, errores: errores),
      CampoPublicar.contacto => state.copiar(contacto: texto, errores: errores),
      CampoPublicar.seleccion => state,
    };
  }

  void marcarErrores(Map<CampoPublicar, String> errores) =>
      state = state.copiar(errores: errores);

  void marcarEnviado(String id) => state = BorradorPublicacion(
    tipo: tipo,
    tema: state.tema,
    plantilla: state.plantilla,
    titulo: state.titulo,
    descripcion: state.descripcion,
    precio: state.precio,
    contacto: state.contacto,
    cuando: state.cuando,
    urgencia: state.urgencia,
    enviadoId: id,
  );

  void marcarRechazada(OperacionCola op) => state = BorradorPublicacion(
    tipo: tipo,
    tema: state.tema,
    plantilla: state.plantilla,
    titulo: state.titulo,
    descripcion: state.descripcion,
    precio: state.precio,
    contacto: state.contacto,
    cuando: state.cuando,
    urgencia: state.urgencia,
    errores: {
      campoDeRechazo(op.ultimoError):
          op.ultimoError ?? 'El servidor no aceptó esta publicación.',
    },
    rechazada: op,
  );
}

/// Quita lo que el servidor también ignora: «987 654-321» → «987654321».
String normalizarTelefono(String texto) =>
    texto.replaceAll(RegExp(r'[\s().\-]'), '');

/// Figma pide celular solo en los servicios, porque ahí se ofrece «Llamar» y
/// WhatsApp. En lo demás rige la regla del servidor (AY012), que admite fijos.
String? errorTelefono(String tipo, String texto) {
  final t = normalizarTelefono(texto);
  if (t.isEmpty) return null;
  if (tipo == 'servicio') {
    return RegExp(r'^(\+?51)?9[0-9]{8}$').hasMatch(t)
        ? null
        : 'Debe tener 9 números y empezar con 9.';
  }
  return RegExp(r'^\+?[0-9]{7,15}$').hasMatch(t)
      ? null
      : 'El teléfono debe tener entre 7 y 15 números.';
}

/// Lo mismo que valida el servidor, para marcar el campo sin gastar un envío.
Map<CampoPublicar, String> validarBorrador(BorradorPublicacion b) {
  final titulo = b.titulo.trim().length;
  final telefono = errorTelefono(b.tipo, b.contacto);
  return {
    if (titulo < 3 || titulo > 80)
      CampoPublicar.titulo:
          'Elige una frase o escribe un título de 3 a 80 letras.',
    if (b.descripcionFinal.length > 1000)
      CampoPublicar.descripcion: 'El detalle admite hasta 1000 letras.',
    if (b.precio.trim().length > 40)
      CampoPublicar.precio: 'El precio admite hasta 40 letras.',
    CampoPublicar.contacto: ?telefono,
  };
}

/// Traduce un rechazo del servidor (AY010–AY015) al campo que lo causó.
///
/// La cola solo guarda el mensaje, sin el código. Una prueba compara estos
/// textos con los de la migración para que no se desalineen.
CampoPublicar campoDeRechazo(String? mensaje) {
  final m = (mensaje ?? '').toLowerCase();
  if (m.contains('teléfono')) return CampoPublicar.contacto;
  if (m.contains('precio')) return CampoPublicar.precio;
  if (m.contains('detalle')) return CampoPublicar.descripcion;
  if (m.contains('título')) return CampoPublicar.titulo;
  return CampoPublicar.seleccion;
}
