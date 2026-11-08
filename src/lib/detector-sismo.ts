/**
 * Detector de sacudidas fuertes con el acelerómetro del propio celular. Lógica PURA (sin DOM).
 *
 * IMPORTANTE — qué es y qué NO es:
 *  - NO es una alerta temprana ni predice nada: detecta una sacudida que YA está ocurriendo.
 *  - Un celular solo no puede distinguir con certeza un sismo de otras vibraciones. Por eso el
 *    detector solo PROPONE ("¿sentiste un sismo?") y la persona confirma. Nunca activa nada solo.
 *  - Solo funciona con la app abierta en primer plano (el WebView se pausa en segundo plano).
 *  - Los umbrales son una estimación de ingeniería validada con señales sintéticas; no se han
 *    calibrado con sismos reales. Una sacudida débil (intensidad ≤ III) no dispara a propósito.
 *
 * Cómo reduce los falsos positivos (todas deben cumplirse):
 *  1. ARMADO: el celular lleva ≥ 10 s en reposo (apoyado). En la mano, en el bolsillo, caminando o
 *     en un vehículo la vibración de fondo es alta y el detector queda desarmado.
 *  2. DURACIÓN: la sacudida dura ≥ 3 s seguidos. Un golpe, una caída o un toque duran < 1 s.
 *  3. ORIENTACIÓN: la gravedad no cambia de dirección (< 10°). Si levantas o inclinas el celular,
 *     la dirección cambia; un sismo sacude el celular sin voltearlo.
 *  4. OSCILACIÓN: la señal oscila (≥ 2 cruces por cero por segundo) y no es un solo impulso
 *     (factor de cresta bajo).
 *  5. El que llama (la UI) además ignora el detector mientras tocas la pantalla.
 */

export interface Muestra {
  /** milisegundos (monotónico) */
  t: number;
  /** aceleración incluyendo gravedad, m/s² */
  x: number;
  y: number;
  z: number;
}

export interface EventoSacudida {
  t: number;
  /** aceleración dinámica RMS durante la sacudida (m/s²) */
  rms: number;
  /** pico (m/s²) */
  pico: number;
  /** duración (s) */
  duracion: number;
}

export const CONFIG = {
  /** tamaño de ventana de análisis (s) */
  BIN_S: 0.25,
  /** el celular debe llevar este tiempo en reposo para armarse (s) */
  REPOSO_S: 10,
  /** vibración de fondo máxima para considerarlo "en reposo" (m/s² RMS) */
  REPOSO_RMS: 0.1,
  /** una ventana cuenta como "activa" desde aquí (m/s² RMS): inicia/sostiene una candidata */
  SOSTENER_RMS: 0.15,
  /** para PROPONER, la sacudida debe tener al menos este RMS medio ≈ 0,03 g (sacudidas más débiles se ignoran) */
  ARRANQUE_RMS: 0.25,
  /** duración mínima (s) */
  DURACION_MIN_S: 3,
  /** cruces por cero por segundo mínimos */
  CRUCES_MIN: 2,
  /** pico / RMS máximo (un impulso aislado tiene cresta alta) */
  CRESTA_MAX: 6,
  /** cambio máximo de dirección de la gravedad (grados) */
  INCLINACION_MAX: 10,
  /** tras una detección o descarte, no volver a proponer durante (s) */
  ENFRIAR_S: 300,
  /** ventanas seguidas inactivas toleradas dentro de una sacudida (0,5 s) */
  HUECOS_MAX: 2,
  /** fracción mínima de ventanas activas: un zumbido intermitente (50 % sí / 50 % no) no es un sismo */
  COBERTURA_MIN: 0.75,
  /** ventanas con menos muestras que esto se ignoran (sensor lento) */
  MUESTRAS_MIN: 3,
} as const;

/** por debajo de esto (m/s²) un eje no cuenta para cruces por cero (ruido del sensor) */
const BANDA_MUERTA = 0.04;
/** un eje solo aporta cruces por cero si su propio RMS supera esto (m/s²) */
const EJE_MIN_RMS = 0.1;

interface Candidata {
  inicio: number;
  /** ventanas totales / activas / huecos seguidos */
  bins: number;
  activos: number;
  huecos: number;
  /** suma de RMS² de las ventanas activas */
  sumRms2: number;
  pico: number;
  /** suma de (cruces por segundo) de todas las ventanas */
  cruces: number;
  gravedadPrevia: [number, number, number];
}

export class DetectorSismo {
  private binIni: number | null = null;
  private n = 0;
  private suma2 = 0;
  private pico = 0;
  /** cruces por cero por eje (con banda muerta); se usa el eje que más oscila */
  private crucesEje = [0, 0, 0];
  private suma2Eje = [0, 0, 0];
  private signoEje = [0, 0, 0];
  /** gravedad lenta (EMA ~3 s) */
  private g: [number, number, number] | null = null;
  /** gravedad "congelada" antes de la candidata, para medir si el celular se volteó */
  private gBase: [number, number, number] | null = null;
  private ultT: number | null = null;
  private base = -1; // fondo RMS (EMA lenta); -1 = aún sin medir
  private reposoDesde: number | null = null;
  private cand: Candidata | null = null;
  private hastaEnfriar = 0;
  private hastaPerturbacion = 0;
  /** última lectura, para mostrar en vivo */
  ultimo = { rms: 0, fondo: 0, armado: false };
  /** por qué se descartó la última candidata (diagnóstico) */
  descarte = "";

  /** La UI llama esto cuando la persona toca la pantalla / el celular se mueve por otra causa. */
  perturbar(t: number): void {
    this.reposoDesde = null;
    this.cand = null;
    this.hastaPerturbacion = t;
  }

  /** Cuando el detector propuso algo y la persona lo descartó (o se activó), esperar. */
  enfriar(t: number): void {
    this.hastaEnfriar = t + CONFIG.ENFRIAR_S * 1000;
    this.cand = null;
  }

  get armado(): boolean {
    return this.ultimo.armado;
  }

  /** Alimenta una muestra. Devuelve un evento SOLO cuando se cumplen todas las condiciones. */
  push(m: Muestra): EventoSacudida | null {
    if (![m.t, m.x, m.y, m.z].every(Number.isFinite)) return null;
    // salto de tiempo grande (app pausada): empezar de cero
    if (this.ultT !== null && (m.t - this.ultT > 2000 || m.t < this.ultT)) this.reiniciarVentanas(m.t);
    const dt = this.ultT === null ? 0 : (m.t - this.ultT) / 1000;
    this.ultT = m.t;

    // gravedad lenta
    if (this.g === null) this.g = [m.x, m.y, m.z];
    else {
      const a = dt > 0 ? 1 - Math.exp(-dt / 3) : 0;
      this.g = [this.g[0] + a * (m.x - this.g[0]), this.g[1] + a * (m.y - this.g[1]), this.g[2] + a * (m.z - this.g[2])];
    }
    // componente dinámica: muestra - gravedad estimada (con una gravedad más rápida para no incluir derivas)
    const dx = m.x - this.g[0];
    const dy = m.y - this.g[1];
    const dz = m.z - this.g[2];
    const d = Math.hypot(dx, dy, dz);

    if (this.binIni === null) this.binIni = m.t;
    this.n++;
    this.suma2 += d * d;
    if (d > this.pico) this.pico = d;
    [dx, dy, dz].forEach((v, i) => {
      this.suma2Eje[i] += v * v;
      if (Math.abs(v) < BANDA_MUERTA) return;
      const sg = Math.sign(v);
      if (this.signoEje[i] !== 0 && sg !== this.signoEje[i]) this.crucesEje[i]++;
      this.signoEje[i] = sg;
    });

    if ((m.t - this.binIni) / 1000 >= CONFIG.BIN_S) return this.cerrarVentana(m.t);
    return null;
  }

  private reiniciarVentanas(t: number): void {
    this.binIni = null;
    this.n = 0;
    this.suma2 = 0;
    this.pico = 0;
    this.crucesEje = [0, 0, 0];
    this.suma2Eje = [0, 0, 0];
    this.cand = null;
    this.reposoDesde = null;
    this.base = -1;
    this.g = null;
    this.hastaPerturbacion = t;
  }

  private cerrarVentana(t: number): EventoSacudida | null {
    const dur = (t - (this.binIni as number)) / 1000;
    const nMuestras = this.n;
    const rms = nMuestras > 0 ? Math.sqrt(this.suma2 / nMuestras) : 0;
    const pico = this.pico;
    // solo cuentan los ejes con señal real: en un eje con puro ruido los cruces por cero no significan nada
    const cruces = Math.max(0, ...this.crucesEje.filter((_, i) => Math.sqrt(this.suma2Eje[i] / Math.max(1, nMuestras)) >= EJE_MIN_RMS));
    this.suma2Eje = [0, 0, 0];
    this.binIni = t;
    this.n = 0;
    this.suma2 = 0;
    this.pico = 0;
    this.crucesEje = [0, 0, 0];
    if (dur <= 0 || nMuestras < CONFIG.MUESTRAS_MIN) return null;

    const g = this.g as [number, number, number];
    const t0Ventana = t - dur * 1000;
    const activa = rms >= CONFIG.SOSTENER_RMS;

    // ¿estaba armado ANTES de esta ventana? (si no, la propia sacudida lo desarmaría antes de evaluarla)
    const estabaArmado = this.reposoDesde !== null && (t0Ventana - this.reposoDesde) / 1000 >= CONFIG.REPOSO_S && t0Ventana >= this.hastaEnfriar;

    // ---- sin candidata: ¿arranca una?  ¿seguimos en reposo?
    if (!this.cand) {
      if (estabaArmado && activa && this.gBase) {
        this.cand = { inicio: t0Ventana, bins: 1, activos: 1, huecos: 0, sumRms2: rms * rms, pico, cruces: cruces / dur, gravedadPrevia: this.gBase };
        this.ultimo = { rms, fondo: this.base, armado: true };
        return null;
      }
      // la primera ventana fija el fondo (si ya arranca sacudido, el fondo es alto y queda desarmado)
      if (this.base < 0) this.base = rms;
      else this.base += (1 - Math.exp(-dur / 15)) * (rms - this.base);
      if (this.base <= CONFIG.REPOSO_RMS && !activa && t >= this.hastaPerturbacion) {
        if (this.reposoDesde === null) this.reposoDesde = t;
      } else if (activa || this.base > CONFIG.REPOSO_RMS) {
        this.reposoDesde = null;
      }
      // la gravedad de referencia solo se congela mientras está quieto
      this.gBase = [...g];
      const armado = this.reposoDesde !== null && (t - this.reposoDesde) / 1000 >= CONFIG.REPOSO_S && t >= this.hastaEnfriar;
      this.ultimo = { rms, fondo: this.base, armado };
      return null;
    }
    this.ultimo = { rms, fondo: this.base, armado: true };

    // ---- hay candidata en curso
    const c = this.cand;
    const descartar = (motivo: string, reiniciarReposo: boolean) => {
      this.cand = null;
      this.descarte = motivo;
      if (reiniciarReposo) this.reposoDesde = null;
      return null;
    };
    // ¿se volteó / inclinó el celular?
    if (anguloGrados(c.gravedadPrevia, g) > CONFIG.INCLINACION_MAX) return descartar("inclinación", true);

    c.bins++;
    c.cruces += cruces / dur;
    if (activa) {
      c.activos++;
      c.huecos = 0;
      c.sumRms2 += rms * rms;
      c.pico = Math.max(c.pico, pico);
    } else {
      c.huecos++;
      if (c.huecos > CONFIG.HUECOS_MAX) return descartar(`corta (${(c.bins * CONFIG.BIN_S).toFixed(1)} s)`, false);
    }

    const durS = c.bins * CONFIG.BIN_S;
    if (durS < CONFIG.DURACION_MIN_S) return null;

    // ---- ya dura lo suficiente: ¿tiene forma de sacudida sísmica?
    const cobertura = c.activos / c.bins;
    const rmsMedio = Math.sqrt(c.sumRms2 / Math.max(1, c.activos));
    const crucesPorS = c.cruces / c.bins;
    const cresta = rmsMedio > 0 ? c.pico / rmsMedio : Infinity;
    if (cobertura < CONFIG.COBERTURA_MIN) return descartar(`intermitente (${Math.round(cobertura * 100)} %)`, true);
    if (rmsMedio < CONFIG.ARRANQUE_RMS) return descartar(`débil (${rmsMedio.toFixed(2)} m/s²)`, false);
    if (crucesPorS < CONFIG.CRUCES_MIN || cresta > CONFIG.CRESTA_MAX) {
      return descartar(`forma (cruces ${crucesPorS.toFixed(1)}/s, cresta ${cresta.toFixed(1)})`, true);
    }
    this.cand = null;
    this.enfriar(t);
    this.reposoDesde = null;
    return { t, rms: rmsMedio, pico: c.pico, duracion: durS };
  }
}

export function anguloGrados(a: [number, number, number], b: [number, number, number]): number {
  const na = Math.hypot(...a);
  const nb = Math.hypot(...b);
  if (na < 1e-6 || nb < 1e-6) return 0;
  const cos = (a[0] * b[0] + a[1] * b[1] + a[2] * b[2]) / (na * nb);
  return (Math.acos(Math.max(-1, Math.min(1, cos))) * 180) / Math.PI;
}
