/// Plantillas de publicación (RF-07, RNF-03): títulos ya escritos para
/// publicar sin teclear. Elegir tipo → categoría → plantilla → Publicar.
/// Cada título cumple las reglas del servidor (3–80 caracteres).
library;

import '../../../shared/widgets/ayni_icono.dart';
import 'catalogo.dart';
import 'oficios_v4.dart';

const _plantillas = <String, Map<String, List<String>>>{
  'servicio': {
    'gasfiteria': [
      'Gasfitería a domicilio',
      'Arreglo fugas y destapo desagües',
    ],
    'electricidad': [
      'Electricista a domicilio',
      'Instalo tomacorrientes y luminarias',
    ],
    'carpinteria': ['Carpintería y arreglo de muebles', 'Muebles a medida'],
    'cerrajeria': [
      'Cerrajería: abro puertas y cambio chapas',
      'Copia de llaves',
    ],
    'mascotas': ['Paseo y cuido mascotas', 'Baño y corte para mascotas'],
    'clases': ['Clases de refuerzo escolar', 'Clases particulares a domicilio'],
    'limpieza': ['Limpieza de casas', 'Lavado de ropa por encargo'],
    'comida': ['Menú casero del día', 'Postres y tortas por encargo'],
    'salud': ['Inyectables y toma de presión', 'Cuidado de adultos mayores'],
    'otro': ['Ofrezco mis servicios en el barrio'],
  },
  'recomendacion': {
    'comida': ['Recomiendo este menú del barrio', 'Buena comida a buen precio'],
    'bodega': ['Recomiendo esta bodega', 'Bodega con buenos precios'],
    'salud': ['Recomiendo esta botica', 'Buen consultorio en el barrio'],
    'clases': ['Recomiendo a este profesor'],
    'mascotas': ['Recomiendo esta veterinaria'],
    'otro': ['Recomiendo este lugar del barrio'],
  },
  'favor_pide': {
    'herramientas': [
      'Necesito una escalera prestada',
      'Necesito un taladro prestado',
    ],
    'materiales': ['Necesito materiales para un arreglo'],
    'habilidades': [
      'Necesito ayuda para usar el celular',
      'Necesito ayuda con un trámite',
    ],
    'movilidad': [
      'Necesito que me lleven al centro de salud',
      'Necesito ayuda para cargar algo pesado',
    ],
    'ayuda_temporal': [
      'Necesito ayuda con las compras',
      'Necesito que cuiden mi casa unas horas',
    ],
    'otro': ['Necesito una mano, vecinos'],
  },
  'favor_ofrece': {
    'herramientas': ['Presto mi escalera', 'Presto herramientas'],
    'materiales': ['Regalo materiales que me sobraron'],
    'habilidades': ['Enseño a usar el celular', 'Ayudo con trámites'],
    'movilidad': [
      'Puedo llevar a un vecino al centro de salud',
      'Ayudo a cargar cosas pesadas',
    ],
    'ayuda_temporal': [
      'Puedo hacer compras para un vecino',
      'Acompaño a un adulto mayor',
    ],
    'otro': ['Ofrezco una mano a quien la necesite'],
  },
  'emergencia_reporte': {
    'herido': ['Hay una persona herida', 'Necesito primeros auxilios'],
    'atrapado': ['Hay una persona atrapada'],
    'adulto_mayor': ['Adulto mayor solo necesita ayuda'],
    'sin_agua': ['Nos quedamos sin agua'],
    'sin_alimentos': ['Nos quedamos sin alimentos'],
    'derrumbe': ['Hay un derrumbe en la zona'],
    'otro': ['Necesitamos ayuda'],
  },
  'emergencia_recurso': {
    'agua': ['Tengo agua para compartir'],
    'albergue': ['Tengo espacio para alojar personas'],
    'medicinas': [
      'Tengo medicinas básicas',
      'Tengo botiquín de primeros auxilios',
    ],
    'alimentos': ['Tengo alimentos para compartir', 'Olla común abierta'],
    'movilidad': ['Tengo vehículo para trasladar personas'],
    'herramientas': ['Tengo herramientas para remover escombros'],
    'otro': ['Puedo ayudar con lo que tengo'],
  },
};

/// Títulos sugeridos para un tipo y categoría (nunca vacío: si faltara la
/// combinación, se usa la de "otro" del tipo o una genérica).
List<String> plantillasDe(String tipo, String categoria) {
  final porTipo = _plantillas[tipo];
  return porTipo?[categoria] ??
      porTipo?['otro'] ??
      const ['Publicación del barrio'];
}

/// Para pruebas: todas las combinaciones con plantilla propia.
Iterable<(String, String)> combinacionesConPlantilla() sync* {
  for (final t in _plantillas.entries) {
    for (final c in t.value.keys) {
      yield (t.key, c);
    }
  }
}

/// Opción del paso «¿De qué se trata?».
///
/// D3: varias opciones de Figma pueden compartir una categoría del servidor;
/// lo que cambia son las frases que se ofrecen.
class TemaPublicacion {
  const TemaPublicacion(
    this.id,
    this.etiqueta,
    this.detalle,
    this.icono, {
    required this.categoria,
    required this.plantillas,
  });

  final String id;
  final String etiqueta;
  final String? detalle;
  final Icono icono;
  final String categoria;
  final List<String> plantillas;
}

const _plantillasCostura = [
  'Costura y arreglos de ropa',
  'Costura a medida: vestidos y uniformes',
];

const _favoresPide = [
  TemaPublicacion(
    'compras',
    'Compras y mandados',
    'Mercado, farmacia, recibos',
    Icono.store,
    categoria: 'ayuda_temporal',
    plantillas: [
      'Necesito ayuda con las compras del mercado',
      'Necesito que me traigan algo de la farmacia',
      'Necesito que alguien pague un recibo por mí',
    ],
  ),
  TemaPublicacion(
    'arreglos',
    'Arreglos en casa',
    'Agua, luz, puertas',
    Icono.wrench,
    categoria: 'habilidades',
    plantillas: [
      'Necesito ayuda para arreglar una fuga de agua',
      'Necesito ayuda con un enchufe o la luz',
      'Necesito ayuda para arreglar una puerta',
    ],
  ),
  TemaPublicacion(
    'salud',
    'Salud y compañía',
    'Acompañar, cuidar',
    Icono.heartPulse,
    categoria: 'ayuda_temporal',
    plantillas: [
      'Necesito que me acompañen al centro de salud',
      'Necesito que cuiden a un adulto mayor unas horas',
    ],
  ),
  TemaPublicacion(
    'cargar',
    'Cargar o mover cosas',
    'Bolsas, muebles',
    Icono.home,
    categoria: 'movilidad',
    plantillas: [
      'Necesito ayuda para cargar algo pesado',
      'Necesito ayuda para mover un mueble',
    ],
  ),
  TemaPublicacion(
    'mascotas',
    'Mascotas',
    'Pasear, cuidar',
    Icono.paw,
    categoria: 'ayuda_temporal',
    plantillas: [
      'Necesito que paseen a mi perro',
      'Necesito que cuiden a mi mascota unas horas',
    ],
  ),
  TemaPublicacion(
    'herramientas',
    'Herramientas',
    'Escalera, taladro',
    Icono.hammer,
    categoria: 'herramientas',
    plantillas: [
      'Necesito una escalera prestada',
      'Necesito un taladro prestado',
    ],
  ),
  TemaPublicacion(
    'materiales',
    'Materiales',
    'Para un arreglo',
    Icono.file,
    categoria: 'materiales',
    plantillas: ['Necesito materiales para un arreglo'],
  ),
  TemaPublicacion(
    'tramites',
    'Celular y trámites',
    'Usar el celular, papeles',
    Icono.book,
    categoria: 'habilidades',
    plantillas: [
      'Necesito ayuda para usar el celular',
      'Necesito ayuda con un trámite',
    ],
  ),
  TemaPublicacion(
    'otro',
    'Otra cosa',
    null,
    Icono.plusCircle,
    categoria: 'otro',
    plantillas: ['Necesito una mano, vecinos'],
  ),
];

const _favoresOfrece = [
  TemaPublicacion(
    'compras',
    'Compras y mandados',
    'Mercado, farmacia, recibos',
    Icono.store,
    categoria: 'ayuda_temporal',
    plantillas: [
      'Puedo hacer compras para un vecino',
      'Puedo traer algo de la farmacia',
      'Puedo pagar un recibo por un vecino',
    ],
  ),
  TemaPublicacion(
    'arreglos',
    'Arreglos en casa',
    'Agua, luz, puertas',
    Icono.wrench,
    categoria: 'habilidades',
    plantillas: [
      'Ayudo con arreglos sencillos de agua',
      'Ayudo con arreglos sencillos de luz',
      'Ayudo a arreglar puertas y chapas',
    ],
  ),
  TemaPublicacion(
    'salud',
    'Salud y compañía',
    'Acompañar, cuidar',
    Icono.heartPulse,
    categoria: 'ayuda_temporal',
    plantillas: [
      'Acompaño a un adulto mayor',
      'Puedo acompañar a un vecino al centro de salud',
    ],
  ),
  TemaPublicacion(
    'cargar',
    'Cargar o mover cosas',
    'Bolsas, muebles',
    Icono.home,
    categoria: 'movilidad',
    plantillas: [
      'Ayudo a cargar cosas pesadas',
      'Ayudo a mover muebles',
      'Puedo llevar a un vecino al centro de salud',
    ],
  ),
  TemaPublicacion(
    'mascotas',
    'Mascotas',
    'Pasear, cuidar',
    Icono.paw,
    categoria: 'ayuda_temporal',
    plantillas: [
      'Puedo pasear a tu perro',
      'Puedo cuidar a tu mascota unas horas',
    ],
  ),
  TemaPublicacion(
    'herramientas',
    'Herramientas',
    'Escalera, taladro',
    Icono.hammer,
    categoria: 'herramientas',
    plantillas: ['Presto mi escalera', 'Presto herramientas'],
  ),
  TemaPublicacion(
    'materiales',
    'Materiales',
    'Lo que te sobró',
    Icono.file,
    categoria: 'materiales',
    plantillas: ['Regalo materiales que me sobraron'],
  ),
  TemaPublicacion(
    'tramites',
    'Celular y trámites',
    'Usar el celular, papeles',
    Icono.book,
    categoria: 'habilidades',
    plantillas: ['Enseño a usar el celular', 'Ayudo con trámites'],
  ),
  TemaPublicacion(
    'otro',
    'Otra cosa',
    null,
    Icono.plusCircle,
    categoria: 'otro',
    plantillas: ['Ofrezco una mano a quien la necesite'],
  ),
];

const _iconosCategoria = <String, Icono>{
  'comida': Icono.flame,
  'bodega': Icono.store,
  'salud': Icono.heartPulse,
  'clases': Icono.book,
  'mascotas': Icono.paw,
  'herido': Icono.heartPulse,
  'atrapado': Icono.alert,
  'adulto_mayor': Icono.users,
  'sin_agua': Icono.droplet,
  'sin_alimentos': Icono.store,
  'derrumbe': Icono.home,
  'agua': Icono.droplet,
  'albergue': Icono.home,
  'medicinas': Icono.heartPulse,
  'alimentos': Icono.store,
  'movilidad': Icono.navigation,
  'herramientas': Icono.hammer,
};

List<TemaPublicacion> _temasDeServicio() => [
  for (final o in oficios)
    if (infoTipo('servicio').categorias.contains(o.categoria))
      () {
        final frases = o.texto.isNotEmpty
            ? _plantillasCostura
            : plantillasDe('servicio', o.categoria);
        return TemaPublicacion(
          o.id,
          o.etiqueta,
          frases.first,
          o.icono,
          categoria: o.categoria,
          plantillas: frases,
        );
      }(),
];

/// Opciones del paso 2 para un tipo de publicación.
List<TemaPublicacion> temasDe(String tipo) => switch (tipo) {
  'favor_pide' => _favoresPide,
  'favor_ofrece' => _favoresOfrece,
  'servicio' => _temasDeServicio(),
  _ => [
    for (final c in infoTipo(tipo).categorias)
      TemaPublicacion(
        c,
        etiquetaCategoria(c),
        null,
        _iconosCategoria[c] ?? Icono.plusCircle,
        categoria: c,
        plantillas: plantillasDe(tipo, c),
      ),
  ],
};
