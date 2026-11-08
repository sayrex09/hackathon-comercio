import '../../../shared/widgets/ayni_icono.dart';

/// Oficio de la cuadrícula de Servicios.
///
/// D3: las tarjetas de Figma se traducen a las categorías que acepta el
/// servidor, sin migración. Costura no tiene categoría propia: es `otro` y
/// se busca por texto.
class Oficio {
  const Oficio(
    this.id,
    this.etiqueta,
    this.icono, {
    required this.categoria,
    this.texto = '',
  });

  final String id;
  final String etiqueta;
  final Icono icono;
  final String categoria;

  /// Texto que debe contener la publicación, además de la categoría.
  final String texto;
}

/// Primero los seis de Figma; después el resto de categorías del servidor.
const oficios = [
  Oficio('gasfiteria', 'Gasfitería', Icono.wrench, categoria: 'gasfiteria'),
  Oficio('electricidad', 'Electricidad', Icono.zap, categoria: 'electricidad'),
  Oficio('clases', 'Clases', Icono.book, categoria: 'clases'),
  Oficio(
    'costura',
    'Costura',
    Icono.scissors,
    categoria: 'otro',
    texto: 'costura',
  ),
  Oficio('carpinteria', 'Carpintería', Icono.hammer, categoria: 'carpinteria'),
  Oficio('cuidados', 'Cuidados', Icono.heart, categoria: 'salud'),
  Oficio('cerrajeria', 'Cerrajería', Icono.lock, categoria: 'cerrajeria'),
  Oficio('mascotas', 'Mascotas', Icono.paw, categoria: 'mascotas'),
  Oficio('limpieza', 'Limpieza', Icono.droplet, categoria: 'limpieza'),
  Oficio('comida', 'Comida', Icono.flame, categoria: 'comida'),
  Oficio('bodega', 'Bodega', Icono.store, categoria: 'bodega'),
  Oficio('otro', 'Otros', Icono.plusCircle, categoria: 'otro'),
];

Oficio? oficioPorId(String id) {
  for (final o in oficios) {
    if (o.id == id) return o;
  }
  return null;
}
