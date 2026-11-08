import 'package:flutter/material.dart';

/// Catálogo de tipos y categorías, portado de la PWA (src/lib/tipos.ts).
/// Los valores (claves) son los que acepta el servidor.

class TipoInfo {
  const TipoInfo({
    required this.label,
    required this.corto,
    required this.emoji,
    required this.color,
    required this.descripcion,
    required this.placeholder,
    required this.categorias,
    required this.emergencia,
  });

  final String label;
  final String corto;
  final String emoji;
  final Color color;
  final String descripcion;
  final String placeholder;
  final List<String> categorias;
  final bool emergencia;
}

const tipos = <String, TipoInfo>{
  'servicio': TipoInfo(
    label: 'Ofrezco un servicio',
    corto: 'Servicio',
    emoji: '🛠️',
    color: Color(0xFF0EA5E9),
    descripcion: 'Tu oficio, para que el barrio te encuentre',
    placeholder: 'Ej. Gasfitería a domicilio – María',
    categorias: [
      'gasfiteria',
      'electricidad',
      'carpinteria',
      'cerrajeria',
      'mascotas',
      'clases',
      'limpieza',
      'comida',
      'salud',
      'otro',
    ],
    emergencia: false,
  ),
  'recomendacion': TipoInfo(
    label: 'Recomiendo un lugar o servicio',
    corto: 'Recomendación',
    emoji: '⭐',
    color: Color(0xFFF59E0B),
    descripcion: 'Una bodega, un menú, un taller que vale la pena',
    placeholder: 'Ej. Menú casero a S/ 10 en la Sra. Juana',
    categorias: ['comida', 'bodega', 'salud', 'clases', 'mascotas', 'otro'],
    emergencia: false,
  ),
  'favor_pide': TipoInfo(
    label: 'Pido un favor',
    corto: 'Pide',
    emoji: '🙏',
    color: Color(0xFFF43F5E),
    descripcion: 'Sin dinero: herramientas, ayuda, movilidad',
    placeholder: 'Ej. Necesito una escalera por 2 horas',
    categorias: [
      'herramientas',
      'materiales',
      'habilidades',
      'movilidad',
      'ayuda_temporal',
      'otro',
    ],
    emergencia: false,
  ),
  'favor_ofrece': TipoInfo(
    label: 'Ofrezco un favor',
    corto: 'Ofrece',
    emoji: '🤝',
    color: Color(0xFF10B981),
    descripcion: 'Presta, dona, enseña, lleva',
    placeholder: 'Ej. Presto taladro este fin de semana',
    categorias: [
      'herramientas',
      'materiales',
      'habilidades',
      'movilidad',
      'ayuda_temporal',
      'otro',
    ],
    emergencia: false,
  ),
  'emergencia_reporte': TipoInfo(
    label: 'Necesito ayuda',
    corto: 'Necesita ayuda',
    emoji: '🆘',
    color: Color(0xFFDC2626),
    descripcion: 'Reporta tu situación o la de un vecino',
    placeholder: 'Ej. Adulto mayor atrapado, 2.º piso',
    categorias: [
      'herido',
      'atrapado',
      'adulto_mayor',
      'sin_agua',
      'sin_alimentos',
      'derrumbe',
      'otro',
    ],
    emergencia: true,
  ),
  'emergencia_recurso': TipoInfo(
    label: 'Ofrezco un recurso',
    corto: 'Recurso',
    emoji: '📦',
    color: Color(0xFFEA580C),
    descripcion: 'Agua, techo, medicinas, movilidad',
    placeholder: 'Ej. Tengo agua y espacio para 4 personas',
    categorias: [
      'agua',
      'albergue',
      'medicinas',
      'alimentos',
      'movilidad',
      'herramientas',
      'otro',
    ],
    emergencia: true,
  ),
};

TipoInfo infoTipo(String t) => tipos[t] ?? tipos['servicio']!;

/// Categoría del aviso de persona desaparecida (misma que happyface).
const categoriaDesaparecido = 'desaparecido';

/// Combinaciones tipo↔categoría que el servidor acepta pero que NO salen en
/// la cuadrícula genérica de publicar/SOS: solo se crean desde su flujo
/// propio (el aviso de búsqueda exige consentimiento por campo y bloquea
/// datos médicos y nombres de menores).
const categoriasDeFlujoPropio = {('emergencia_reporte', categoriaDesaparecido)};

const categorias = <String, (String, String)>{
  'gasfiteria': ('Gasfitería', '🔧'),
  'electricidad': ('Electricidad', '💡'),
  'carpinteria': ('Carpintería', '🪚'),
  'cerrajeria': ('Cerrajería', '🔑'),
  'mascotas': ('Mascotas', '🐕'),
  'clases': ('Clases', '📚'),
  'limpieza': ('Limpieza', '🧹'),
  'comida': ('Comida', '🍲'),
  'bodega': ('Bodega', '🏪'),
  'salud': ('Salud', '🩺'),
  'herramientas': ('Herramientas', '🪛'),
  'materiales': ('Materiales', '📦'),
  'habilidades': ('Habilidades', '🎓'),
  'movilidad': ('Movilidad', '🚗'),
  'ayuda_temporal': ('Ayuda temporal', '⏱️'),
  'herido': ('Herido', '🩹'),
  'atrapado': ('Atrapado', '🧱'),
  'adulto_mayor': ('Adulto mayor', '👵'),
  'sin_agua': ('Sin agua', '🚱'),
  'sin_alimentos': ('Sin alimentos', '🍞'),
  'derrumbe': ('Derrumbe', '⚠️'),
  'desaparecido': ('Persona desaparecida', '🔎'),
  'agua': ('Agua', '💧'),
  'albergue': ('Albergue', '🏠'),
  'medicinas': ('Medicinas', '💊'),
  'alimentos': ('Alimentos', '🥫'),
  'otro': ('Otro', '➕'),
};

String etiquetaCategoria(String c) => categorias[c]?.$1 ?? c;
String emojiCategoria(String c) => categorias[c]?.$2 ?? '•';

const estados = <String, String>{
  'activa': 'Activa',
  'en_atencion': 'En atención',
  'resuelta': 'Resuelta',
  'cerrada': 'Cerrada',
};

const urgencias = <int, String>{
  1: 'Puede esperar',
  2: 'Urgente',
  3: 'Vida en riesgo',
};

const tiposNormales = [
  'servicio',
  'recomendacion',
  'favor_pide',
  'favor_ofrece',
];
const tiposServicios = ['servicio', 'recomendacion'];
const tiposFavores = ['favor_pide', 'favor_ofrece'];
const tiposEmergencia = ['emergencia_reporte', 'emergencia_recurso'];

/// Tipos cuya ubicación y contacto son públicos por naturaleza
/// (privado.tipo_publico en la migración de privacidad). Para el resto, el
/// servidor entrega una ubicación desplazada 50–150 m y sin contacto, salvo
/// al autor, a moderadores y a quien ya ofreció ayuda.
const tiposPublicos = {
  'servicio',
  'recomendacion',
  'favor_ofrece',
  'emergencia_recurso',
};

const recursosTipo = <String, (String, String)>{
  'bomberos': ('Bomberos', '🚒'),
  'samu': ('SAMU', '🚑'),
  'policia': ('Policía', '👮'),
  'indeci': ('INDECI', '🛟'),
  'serenazgo': ('Serenazgo', '🚨'),
  'hospital': ('Hospital', '🏥'),
  'albergue': ('Albergue', '🏠'),
  'punto_encuentro': ('Punto de encuentro', '📍'),
  'grupo_apoyo': ('Grupo de apoyo', '🧑‍🤝‍🧑'),
};

const emergenciaTipos = <String, (String, String)>{
  'sismo': ('Sismo', '🌍'),
  'inundacion': ('Inundación', '🌊'),
  'incendio': ('Incendio', '🔥'),
  'huaico': ('Huaico', '⛰️'),
  'otro': ('Otra', '⚠️'),
};
