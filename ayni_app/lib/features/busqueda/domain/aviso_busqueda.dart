import '../../../core/nearby/protocolo_nearby.dart';
import '../../familia/data/familia_database.dart';

/// Texto público de un aviso de persona desaparecida.
///
/// Portado de happyface (`src/lib/familia.ts`: `tituloDesaparecido` y la
/// descripción de `reportarDesaparecido`), con estas diferencias a
/// propósito, cubiertas por pruebas:
/// - solo usa los campos de la ficha AUTORIZADA (nunca médicos, que la
///   ficha ni siquiera admite en un aviso); el parentesco no se publica;
/// - sin nombre autorizado el título es «Desaparecido/a: persona»;
/// - la descripción cabe entera en un SOS de Nearby ([maxDescripcion]) y la
///   frase final no se corta; los teléfonos se ocultan;
/// - los recortes no parten emojis.
class AvisoBusqueda {
  const AvisoBusqueda({required this.titulo, required this.descripcion});
  final String titulo;
  final String descripcion;
}

const maxTituloAviso = 80;
const fraseUltimoLugar = 'Último lugar conocido: la ubicación de este reporte.';

/// Radio mínimo de difusión de un aviso (happyface: `max(radio, 3000)`).
const radioMinimoAvisoM = 3000;

String tituloDesaparecido({String? nombre, int? edad}) {
  final quien = (nombre == null || nombre.trim().isEmpty)
      ? 'persona'
      : nombre.trim();
  final base = 'Desaparecido/a: $quien${edad != null ? ' ($edad años)' : ''}';
  return recortarSeguro(base, maxTituloAviso);
}

AvisoBusqueda componerAviso(Map<String, Object> ficha) {
  String? txt(CampoCompartible c) {
    final v = ficha[c.name];
    if (v == null) return null;
    final s = ocultarTelefonos(v.toString()).trim();
    return s.isEmpty ? null : s;
  }

  final edad = ficha[CampoCompartible.edad.name];
  final estatura = ficha[CampoCompartible.estatura.name];
  final partes = <String>[
    ?txt(CampoCompartible.descripcionFisica),
    if (estatura != null) 'Estatura: $estatura cm',
    if (txt(CampoCompartible.senasParticulares) case final s?) 'Señas: $s',
    if (txt(CampoCompartible.ropaHabitual) case final r?) 'Ropa: $r',
    if (txt(CampoCompartible.lugaresFrecuentes) case final l?)
      'Suele estar en: $l',
  ];
  // Mismo formato que happyface: partes unidas por ". " + frase final.
  const sep = '. ';
  final variable = partes.join(sep);
  final cabe = maxDescripcion - fraseUltimoLugar.length - sep.length;
  final descripcion = variable.isEmpty
      ? fraseUltimoLugar
      : '${recortarSeguro(variable, cabe)}$sep$fraseUltimoLugar';
  return AvisoBusqueda(
    titulo: tituloDesaparecido(
      nombre: ficha[CampoCompartible.nombre.name] as String?,
      edad: edad is int ? edad : null,
    ),
    descripcion: descripcion,
  );
}
