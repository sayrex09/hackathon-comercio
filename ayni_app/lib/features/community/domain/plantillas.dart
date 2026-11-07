/// Plantillas de publicación (RF-07, RNF-03): títulos ya escritos para
/// publicar sin teclear. Elegir tipo → categoría → plantilla → Publicar.
/// Cada título cumple las reglas del servidor (3–80 caracteres).
library;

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
