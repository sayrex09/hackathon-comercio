package pe.ayni.vecinal;

import android.content.Context;
import android.content.SharedPreferences;

/** Estado compartido entre el servicio de vigilancia, el plugin Capacitor y la actividad. */
final class SismoBus {
    private SismoBus() {}

    interface Oyente {
        void sacudida(double rms, double pico, double duracion);
        void lectura(double rms, double fondo, boolean armado);
    }

    /** la app está visible → la pregunta se muestra dentro de la app; si no, como notificación */
    static volatile boolean primerPlano = false;
    static volatile Oyente oyente = null;
    /** el servicio está corriendo (para mostrarlo en la app) */
    static volatile boolean corriendo = false;
    /** último estado del detector (para la lectura en vivo y el panel) */
    static volatile double rms = 0, fondo = 0;
    static volatile boolean armado = false;
    /** la app pidió desarmar (la persona tocó la pantalla) */
    static volatile boolean perturbar = false;

    static SharedPreferences prefs(Context c) {
        return c.getSharedPreferences("ayni_sismo", Context.MODE_PRIVATE);
    }

    static boolean activado(Context c) {
        return prefs(c).getBoolean("activado", false);
    }

    static void fijarActivado(Context c, boolean v) {
        prefs(c).edit().putBoolean("activado", v).apply();
    }

    /** "si" | "pregunta" | null — lo que la persona tocó en la notificación; la app lo consume al abrirse */
    static void guardarAccion(Context c, String accion) {
        prefs(c).edit().putString("accion", accion).putLong("accion_t", System.currentTimeMillis()).apply();
    }

    static String consumirAccion(Context c) {
        SharedPreferences p = prefs(c);
        String a = p.getString("accion", null);
        long t = p.getLong("accion_t", 0);
        p.edit().remove("accion").remove("accion_t").apply();
        // una acción vieja (> 10 min) ya no es de fiar: la persona ya no está en esa situación
        if (a != null && System.currentTimeMillis() - t > 10 * 60 * 1000) return null;
        return a;
    }
}
