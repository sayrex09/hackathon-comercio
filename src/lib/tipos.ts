// Catálogo de tipos y categorías de publicación.
// Una sola entidad "publicacion" con tipo: servicios, recomendaciones,
// favores (pide/ofrece) y, en Modo Emergencia, reportes y recursos.

export type Tipo =
  | "servicio"
  | "recomendacion"
  | "favor_pide"
  | "favor_ofrece"
  | "emergencia_reporte"
  | "emergencia_recurso";

export type Estado = "activa" | "en_atencion" | "resuelta" | "cerrada";

export interface TipoInfo {
  label: string;
  corto: string;
  emoji: string;
  /** clases tailwind para el chip / pin */
  color: string;
  descripcion: string;
  /** texto de ayuda del campo título */
  placeholder: string;
  categorias: string[];
  emergencia: boolean;
}

export const TIPOS: Record<Tipo, TipoInfo> = {
  servicio: {
    label: "Ofrezco un servicio",
    corto: "Servicio",
    emoji: "🛠️",
    color: "bg-sky-100 text-sky-900 border-sky-200",
    descripcion: "Tu oficio, para que el barrio te encuentre",
    placeholder: "Ej. Gasfitería a domicilio – María",
    categorias: ["gasfiteria", "electricidad", "carpinteria", "cerrajeria", "mascotas", "clases", "limpieza", "comida", "salud", "otro"],
    emergencia: false,
  },
  recomendacion: {
    label: "Recomiendo un lugar o servicio",
    corto: "Recomendación",
    emoji: "⭐",
    color: "bg-amber-100 text-amber-900 border-amber-200",
    descripcion: "Una bodega, un menú, un taller que vale la pena",
    placeholder: "Ej. Menú casero a S/ 10 en la Sra. Juana",
    categorias: ["comida", "bodega", "salud", "clases", "mascotas", "otro"],
    emergencia: false,
  },
  favor_pide: {
    label: "Pido un favor",
    corto: "Pide",
    emoji: "🙏",
    color: "bg-rose-100 text-rose-900 border-rose-200",
    descripcion: "Sin dinero: herramientas, ayuda, movilidad",
    placeholder: "Ej. Necesito una escalera por 2 horas",
    categorias: ["herramientas", "materiales", "habilidades", "movilidad", "ayuda_temporal", "otro"],
    emergencia: false,
  },
  favor_ofrece: {
    label: "Ofrezco un favor",
    corto: "Ofrece",
    emoji: "🤝",
    color: "bg-emerald-100 text-emerald-900 border-emerald-200",
    descripcion: "Presta, dona, enseña, lleva",
    placeholder: "Ej. Presto taladro este fin de semana",
    categorias: ["herramientas", "materiales", "habilidades", "movilidad", "ayuda_temporal", "otro"],
    emergencia: false,
  },
  emergencia_reporte: {
    label: "Necesito ayuda",
    corto: "Necesita ayuda",
    emoji: "🆘",
    color: "bg-red-100 text-red-900 border-red-200",
    descripcion: "Reporta tu situación o la de un vecino",
    placeholder: "Ej. Adulto mayor atrapado, 2.º piso",
    categorias: ["desaparecido", "herido", "atrapado", "adulto_mayor", "sin_agua", "sin_alimentos", "derrumbe", "otro"],
    emergencia: true,
  },
  emergencia_recurso: {
    label: "Ofrezco un recurso",
    corto: "Recurso",
    emoji: "📦",
    color: "bg-orange-100 text-orange-900 border-orange-200",
    descripcion: "Agua, techo, medicinas, movilidad",
    placeholder: "Ej. Tengo agua y espacio para 4 personas",
    categorias: ["agua", "albergue", "medicinas", "alimentos", "movilidad", "herramientas", "otro"],
    emergencia: true,
  },
};

export const CATEGORIAS: Record<string, { label: string; emoji: string }> = {
  gasfiteria: { label: "Gasfitería", emoji: "🔧" },
  electricidad: { label: "Electricidad", emoji: "💡" },
  carpinteria: { label: "Carpintería", emoji: "🪚" },
  cerrajeria: { label: "Cerrajería", emoji: "🔑" },
  mascotas: { label: "Mascotas", emoji: "🐕" },
  clases: { label: "Clases", emoji: "📚" },
  limpieza: { label: "Limpieza", emoji: "🧹" },
  comida: { label: "Comida", emoji: "🍲" },
  bodega: { label: "Bodega", emoji: "🏪" },
  salud: { label: "Salud", emoji: "🩺" },
  herramientas: { label: "Herramientas", emoji: "🪛" },
  materiales: { label: "Materiales", emoji: "📦" },
  habilidades: { label: "Habilidades", emoji: "🎓" },
  movilidad: { label: "Movilidad", emoji: "🚗" },
  ayuda_temporal: { label: "Ayuda temporal", emoji: "⏱️" },
  desaparecido: { label: "Persona desaparecida", emoji: "🧒" },
  herido: { label: "Herido", emoji: "🩹" },
  atrapado: { label: "Atrapado", emoji: "🧱" },
  adulto_mayor: { label: "Adulto mayor", emoji: "👵" },
  sin_agua: { label: "Sin agua", emoji: "🚱" },
  sin_alimentos: { label: "Sin alimentos", emoji: "🍞" },
  derrumbe: { label: "Derrumbe", emoji: "⚠️" },
  agua: { label: "Agua", emoji: "💧" },
  albergue: { label: "Albergue", emoji: "🏠" },
  medicinas: { label: "Medicinas", emoji: "💊" },
  alimentos: { label: "Alimentos", emoji: "🥫" },
  otro: { label: "Otro", emoji: "➕" },
};

export const ESTADOS: Record<Estado, { label: string; color: string }> = {
  activa: { label: "Activa", color: "bg-emerald-100 text-emerald-800" },
  en_atencion: { label: "En atención", color: "bg-amber-100 text-amber-800" },
  resuelta: { label: "Resuelta", color: "bg-neutral-200 text-neutral-700" },
  cerrada: { label: "Cerrada", color: "bg-neutral-200 text-neutral-700" },
};

export const TIPOS_NORMALES: Tipo[] = ["servicio", "recomendacion", "favor_pide", "favor_ofrece"];
export const TIPOS_EMERGENCIA: Tipo[] = ["emergencia_reporte", "emergencia_recurso"];
export const TIPOS_SERVICIOS: Tipo[] = ["servicio", "recomendacion"];
export const TIPOS_MURO: Tipo[] = ["favor_pide", "favor_ofrece"];

export const RADIOS = [
  { m: 500, label: "500 m" },
  { m: 1000, label: "1 km" },
  { m: 3000, label: "3 km" },
  { m: 10000, label: "10 km" },
];

export const URGENCIAS = [
  { n: 1 as const, label: "Puede esperar", color: "bg-amber-100 text-amber-900" },
  { n: 2 as const, label: "Urgente", color: "bg-orange-100 text-orange-900" },
  { n: 3 as const, label: "Vida en riesgo", color: "bg-red-600 text-white" },
];

export const RECURSOS_TIPO: Record<string, { label: string; emoji: string }> = {
  bomberos: { label: "Bomberos", emoji: "🚒" },
  samu: { label: "SAMU", emoji: "🚑" },
  policia: { label: "Policía", emoji: "👮" },
  indeci: { label: "INDECI", emoji: "🛟" },
  serenazgo: { label: "Serenazgo", emoji: "🚨" },
  hospital: { label: "Hospital", emoji: "🏥" },
  albergue: { label: "Albergue", emoji: "🏠" },
  punto_encuentro: { label: "Punto de encuentro", emoji: "📍" },
  grupo_apoyo: { label: "Grupo de apoyo", emoji: "🧑‍🤝‍🧑" },
};

export const EMERGENCIA_TIPOS = [
  { v: "sismo", label: "Sismo", emoji: "🌍" },
  { v: "inundacion", label: "Inundación", emoji: "🌊" },
  { v: "incendio", label: "Incendio", emoji: "🔥" },
  { v: "huaico", label: "Huaico", emoji: "⛰️" },
  { v: "otro", label: "Otra", emoji: "⚠️" },
];
