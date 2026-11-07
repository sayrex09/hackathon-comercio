// Matemática pura de vectores faciales (sin dependencias: se prueba en masa desde Node).

/** Distancia euclidiana: < 0.6 suele ser la misma persona (recomendado por face-api/dlib). */
export const UMBRAL = 0.6;

export function distancia(a: ArrayLike<number>, b: ArrayLike<number>): number {
  let s = 0;
  for (let i = 0; i < a.length; i++) s += (a[i] - b[i]) ** 2;
  return Math.sqrt(s);
}

export function similitudCoseno(a: ArrayLike<number>, b: ArrayLike<number>): number {
  let d = 0, na = 0, nb = 0;
  for (let i = 0; i < a.length; i++) {
    d += a[i] * b[i];
    na += a[i] ** 2;
    nb += b[i] ** 2;
  }
  return d / (Math.sqrt(na) * Math.sqrt(nb));
}

export interface ConVectores {
  vectores: number[][];
}

/** El elemento más parecido al vector dado (distancia < umbral), o null. */
export function mejorCoincidencia<T extends ConVectores>(v: number[], familia: T[], umbral = UMBRAL): { familiar: T; dist: number } | null {
  let mejor: { familiar: T; dist: number } | null = null;
  for (const f of familia) {
    for (const g of f.vectores) {
      const d = distancia(g, v);
      if (d < umbral && (!mejor || d < mejor.dist)) mejor = { familiar: f, dist: d };
    }
  }
  return mejor;
}
