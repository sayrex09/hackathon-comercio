package pe.ayni.vecinal;

/**
 * Detector de sacudidas fuertes — PORT EXACTO de src/lib/detector-sismo.ts (misma lógica y umbrales).
 * Java puro, sin dependencias de Android, para poder probarlo en una JVM contra la versión TypeScript
 * (scripts/prueba-detector-java.mjs). Si cambias uno, cambia el otro.
 *
 * No predice sismos: detecta una sacudida que ya está ocurriendo, con el celular apoyado y quieto.
 * Solo PROPONE; la persona confirma en la notificación o en la app.
 */
public class DetectorSacudidas {
    // ---- configuración (igual que CONFIG en TypeScript)
    static final double BIN_S = 0.25;
    static final double REPOSO_S = 10;
    static final double REPOSO_RMS = 0.1;
    static final double SOSTENER_RMS = 0.15;
    static final double ARRANQUE_RMS = 0.25;
    static final double DURACION_MIN_S = 3;
    static final double CRUCES_MIN = 2;
    static final double CRESTA_MAX = 6;
    static final double INCLINACION_MAX = 10;
    static final double ENFRIAR_S = 300;
    static final int HUECOS_MAX = 2;
    static final double COBERTURA_MIN = 0.75;
    static final int MUESTRAS_MIN = 3;
    static final double BANDA_MUERTA = 0.04;
    static final double EJE_MIN_RMS = 0.1;

    public static final class Evento {
        public final double t, rms, pico, duracion;
        Evento(double t, double rms, double pico, double duracion) { this.t = t; this.rms = rms; this.pico = pico; this.duracion = duracion; }
    }

    private static final class Candidata {
        int bins = 1, activos = 1, huecos = 0;
        double sumRms2, pico, cruces;
        double[] gravedadPrevia;
    }

    private boolean hayBin = false;
    private double binIni;
    private int n;
    private double suma2, pico;
    private final int[] crucesEje = new int[3];
    private final double[] suma2Eje = new double[3];
    private final int[] signoEje = new int[3];
    private double[] g = null;
    private double[] gBase = null;
    private boolean hayUltT = false;
    private double ultT;
    private double base = -1;
    private boolean hayReposo = false;
    private double reposoDesde;
    private Candidata cand = null;
    private double hastaEnfriar = 0;
    private double hastaPerturbacion = 0;

    /** última lectura, para mostrar en vivo */
    public volatile double ultRms = 0, ultFondo = 0;
    public volatile boolean ultArmado = false;
    public volatile String descarte = "";

    public void perturbar(double t) {
        hayReposo = false;
        cand = null;
        hastaPerturbacion = t;
    }

    public void enfriar(double t) {
        hastaEnfriar = t + ENFRIAR_S * 1000;
        cand = null;
    }

    /** t en milisegundos (monotónico). Devuelve un evento SOLO cuando se cumplen todas las condiciones. */
    public Evento push(double t, double x, double y, double z) {
        if (Double.isNaN(t) || Double.isInfinite(t) || Double.isNaN(x) || Double.isInfinite(x)
            || Double.isNaN(y) || Double.isInfinite(y) || Double.isNaN(z) || Double.isInfinite(z)) return null;
        if (hayUltT && (t - ultT > 2000 || t < ultT)) reiniciarVentanas(t);
        double dt = hayUltT ? (t - ultT) / 1000 : 0;
        ultT = t;
        hayUltT = true;

        if (g == null) {
            g = new double[] { x, y, z };
        } else {
            double a = dt > 0 ? 1 - Math.exp(-dt / 3) : 0;
            g = new double[] { g[0] + a * (x - g[0]), g[1] + a * (y - g[1]), g[2] + a * (z - g[2]) };
        }
        double[] dd = { x - g[0], y - g[1], z - g[2] };
        double d = Math.sqrt(dd[0] * dd[0] + dd[1] * dd[1] + dd[2] * dd[2]);

        if (!hayBin) { binIni = t; hayBin = true; }
        n++;
        suma2 += d * d;
        if (d > pico) pico = d;
        for (int i = 0; i < 3; i++) {
            double v = dd[i];
            suma2Eje[i] += v * v;
            if (Math.abs(v) < BANDA_MUERTA) continue;
            int sg = v > 0 ? 1 : -1;
            if (signoEje[i] != 0 && sg != signoEje[i]) crucesEje[i]++;
            signoEje[i] = sg;
        }

        if ((t - binIni) / 1000 >= BIN_S) return cerrarVentana(t);
        return null;
    }

    private void reiniciarVentanas(double t) {
        hayBin = false;
        n = 0; suma2 = 0; pico = 0;
        for (int i = 0; i < 3; i++) { crucesEje[i] = 0; suma2Eje[i] = 0; }
        cand = null;
        hayReposo = false;
        base = -1;
        g = null;
        hastaPerturbacion = t;
    }

    private Evento descartar(String motivo, boolean reiniciarReposo) {
        cand = null;
        descarte = motivo;
        if (reiniciarReposo) hayReposo = false;
        return null;
    }

    private Evento cerrarVentana(double t) {
        double dur = (t - binIni) / 1000;
        int nMuestras = n;
        double rms = nMuestras > 0 ? Math.sqrt(suma2 / nMuestras) : 0;
        double picoVentana = pico;
        double cruces = 0;
        for (int i = 0; i < 3; i++) {
            if (Math.sqrt(suma2Eje[i] / Math.max(1, nMuestras)) >= EJE_MIN_RMS) cruces = Math.max(cruces, crucesEje[i]);
        }
        for (int i = 0; i < 3; i++) { suma2Eje[i] = 0; crucesEje[i] = 0; }
        binIni = t;
        n = 0; suma2 = 0; pico = 0;
        if (dur <= 0 || nMuestras < MUESTRAS_MIN) return null;

        double[] gAct = g;
        double t0Ventana = t - dur * 1000;
        boolean activa = rms >= SOSTENER_RMS;

        boolean estabaArmado = hayReposo && (t0Ventana - reposoDesde) / 1000 >= REPOSO_S && t0Ventana >= hastaEnfriar;

        if (cand == null) {
            if (estabaArmado && activa && gBase != null) {
                Candidata c = new Candidata();
                c.sumRms2 = rms * rms;
                c.pico = picoVentana;
                c.cruces = cruces / dur;
                c.gravedadPrevia = gBase;
                cand = c;
                ultRms = rms; ultFondo = base; ultArmado = true;
                return null;
            }
            if (base < 0) base = rms;
            else base += (1 - Math.exp(-dur / 15)) * (rms - base);
            if (base <= REPOSO_RMS && !activa && t >= hastaPerturbacion) {
                if (!hayReposo) { reposoDesde = t; hayReposo = true; }
            } else if (activa || base > REPOSO_RMS) {
                hayReposo = false;
            }
            gBase = gAct.clone();
            boolean armado = hayReposo && (t - reposoDesde) / 1000 >= REPOSO_S && t >= hastaEnfriar;
            ultRms = rms; ultFondo = base; ultArmado = armado;
            return null;
        }
        ultRms = rms; ultFondo = base; ultArmado = true;

        Candidata c = cand;
        if (anguloGrados(c.gravedadPrevia, gAct) > INCLINACION_MAX) return descartar("inclinación", true);

        c.bins++;
        c.cruces += cruces / dur;
        if (activa) {
            c.activos++;
            c.huecos = 0;
            c.sumRms2 += rms * rms;
            c.pico = Math.max(c.pico, picoVentana);
        } else {
            c.huecos++;
            if (c.huecos > HUECOS_MAX) return descartar("corta", false);
        }

        double durS = c.bins * BIN_S;
        if (durS < DURACION_MIN_S) return null;

        double cobertura = (double) c.activos / c.bins;
        double rmsMedio = Math.sqrt(c.sumRms2 / Math.max(1, c.activos));
        double crucesPorS = c.cruces / c.bins;
        double cresta = rmsMedio > 0 ? c.pico / rmsMedio : Double.POSITIVE_INFINITY;
        if (cobertura < COBERTURA_MIN) return descartar("intermitente", true);
        if (rmsMedio < ARRANQUE_RMS) return descartar("débil", false);
        if (crucesPorS < CRUCES_MIN || cresta > CRESTA_MAX) return descartar("forma", true);
        cand = null;
        enfriar(t);
        hayReposo = false;
        return new Evento(t, rmsMedio, c.pico, durS);
    }

    static double anguloGrados(double[] a, double[] b) {
        double na = Math.sqrt(a[0] * a[0] + a[1] * a[1] + a[2] * a[2]);
        double nb = Math.sqrt(b[0] * b[0] + b[1] * b[1] + b[2] * b[2]);
        if (na < 1e-6 || nb < 1e-6) return 0;
        double cos = (a[0] * b[0] + a[1] * b[1] + a[2] * b[2]) / (na * nb);
        return Math.toDegrees(Math.acos(Math.max(-1, Math.min(1, cos))));
    }
}
