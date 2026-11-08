package pe.ayni.vecinal;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.hardware.Sensor;
import android.hardware.SensorEvent;
import android.hardware.SensorEventListener;
import android.hardware.SensorManager;
import android.os.Build;
import android.os.IBinder;
import android.os.PowerManager;

/**
 * Vigilancia de sacudidas en SEGUNDO PLANO (servicio en primer plano con notificación fija).
 *
 * Lee el acelerómetro aunque la pantalla esté apagada o la app cerrada y corre el MISMO detector que la web
 * (DetectorSacudidas = port exacto de detector-sismo.ts). Ante una sacudida fuerte NO activa nada: pregunta
 * "¿Sentiste un sismo?" — dentro de la app si está visible, o con una notificación con botones si no.
 *
 * Batería: usa el acelerómetro "wake-up" con lotes de 1 s (el procesador duerme entre lotes). Solo si el
 * teléfono no lo tiene, cae al modo sin lotes con un WakeLock parcial (consume más).
 */
public class SismoService extends Service implements SensorEventListener {
    static final String CANAL_VIGILANCIA = "ayni_vigilancia";
    static final String CANAL_ALERTA = "ayni_sismo_alerta";
    static final int ID_FIJA = 7101;
    static final int ID_ALERTA = 7102;
    static final String ACCION_DETENER = "pe.ayni.vecinal.SISMO_DETENER";
    private static final long LOTE_US = 1_000_000L;

    private SensorManager sm;
    private PowerManager pm;
    private PowerManager.WakeLock wakeLock;
    private final DetectorSacudidas det = new DetectorSacudidas();
    private BroadcastReceiver pantalla;
    private long ultLecturaMs = 0;

    @Override
    public void onCreate() {
        super.onCreate();
        sm = (SensorManager) getSystemService(Context.SENSOR_SERVICE);
        pm = (PowerManager) getSystemService(Context.POWER_SERVICE);
        crearCanales(this);
    }

    @Override
    public int onStartCommand(Intent intent, int flags, int startId) {
        if (intent != null && ACCION_DETENER.equals(intent.getAction())) {
            SismoBus.fijarActivado(this, false);
            stopSelf();
            return START_NOT_STICKY;
        }
        Notification n = notificacionFija();
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(ID_FIJA, n, android.content.pm.ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE);
        } else {
            startForeground(ID_FIJA, n);
        }
        iniciarSensor();
        SismoBus.corriendo = true;
        return START_STICKY;
    }

    private void iniciarSensor() {
        detenerSensor();
        if (sm == null) return;
        // 1) acelerómetro wake-up + lotes: el CPU duerme entre lotes
        Sensor s = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER, true);
        int lote = (int) LOTE_US;
        if (s == null) {
            // 2) sin wake-up: sin lotes y con WakeLock parcial (más batería)
            s = sm.getDefaultSensor(Sensor.TYPE_ACCELEROMETER);
            lote = 0;
            if (pm != null) {
                wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "ayni:sismo");
                wakeLock.setReferenceCounted(false);
                wakeLock.acquire();
            }
        }
        if (s == null) {
            stopSelf(); // el teléfono no tiene acelerómetro
            return;
        }
        sm.registerListener(this, s, SensorManager.SENSOR_DELAY_GAME, lote);
        // encender la pantalla / desbloquear = la persona usa el teléfono: desarmar
        pantalla = new BroadcastReceiver() {
            @Override public void onReceive(Context c, Intent i) { SismoBus.perturbar = true; }
        };
        IntentFilter f = new IntentFilter();
        f.addAction(Intent.ACTION_SCREEN_ON);
        f.addAction(Intent.ACTION_USER_PRESENT);
        f.addAction(Intent.ACTION_SCREEN_OFF);
        registerReceiver(pantalla, f);
        SismoBus.perturbar = true;
    }

    private void detenerSensor() {
        if (sm != null) sm.unregisterListener(this);
        if (pantalla != null) {
            try { unregisterReceiver(pantalla); } catch (Exception ignorada) { }
            pantalla = null;
        }
        if (wakeLock != null && wakeLock.isHeld()) wakeLock.release();
        wakeLock = null;
    }

    @Override
    public void onSensorChanged(SensorEvent e) {
        if (e.sensor.getType() != Sensor.TYPE_ACCELEROMETER || e.values.length < 3) return;
        double t = e.timestamp / 1_000_000.0; // ms, base monotónica del sensor (válida también con lotes)
        // Con la pantalla encendida y la app NO visible no podemos ver los toques → el teléfono se está usando: no armar.
        if (SismoBus.perturbar || (!SismoBus.primerPlano && pm != null && pm.isInteractive())) {
            SismoBus.perturbar = false;
            det.perturbar(t);
        }
        DetectorSacudidas.Evento ev = det.push(t, e.values[0], e.values[1], e.values[2]);
        SismoBus.rms = det.ultRms;
        SismoBus.fondo = det.ultFondo;
        SismoBus.armado = det.ultArmado;
        long ahora = System.currentTimeMillis();
        SismoBus.Oyente o = SismoBus.oyente;
        if (SismoBus.primerPlano && o != null && ahora - ultLecturaMs > 400) {
            ultLecturaMs = ahora;
            o.lectura(det.ultRms, det.ultFondo, det.ultArmado);
        }
        if (ev != null) {
            det.enfriar(t); // no insistir durante 5 min, la persona responda o no
            proponer(ev);
        }
    }

    private void proponer(DetectorSacudidas.Evento ev) {
        SismoBus.Oyente o = SismoBus.oyente;
        if (SismoBus.primerPlano && o != null) {
            o.sacudida(ev.rms, ev.pico, ev.duracion); // la app muestra el diálogo
        } else {
            notificarPregunta(this);
        }
    }

    @Override public void onAccuracyChanged(Sensor s, int accuracy) { }

    @Override
    public void onDestroy() {
        detenerSensor();
        SismoBus.corriendo = false;
        super.onDestroy();
    }

    @Override public IBinder onBind(Intent intent) { return null; }

    // ------------------------------------------------------------------ notificaciones

    static void crearCanales(Context c) {
        if (Build.VERSION.SDK_INT < 26) return;
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        NotificationChannel fija = new NotificationChannel(CANAL_VIGILANCIA, "Vigilancia de sacudidas", NotificationManager.IMPORTANCE_LOW);
        fija.setDescription("Aviso fijo mientras Ayni vigila sacudidas fuertes en segundo plano");
        fija.setShowBadge(false);
        nm.createNotificationChannel(fija);
        NotificationChannel alerta = new NotificationChannel(CANAL_ALERTA, "¿Sentiste un sismo?", NotificationManager.IMPORTANCE_HIGH);
        alerta.setDescription("Pregunta cuando el celular detecta una sacudida fuerte");
        alerta.enableVibration(true);
        alerta.setLockscreenVisibility(Notification.VISIBILITY_PUBLIC);
        nm.createNotificationChannel(alerta);
    }

    private Notification notificacionFija() {
        Intent abrir = new Intent(this, MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP);
        PendingIntent pi = PendingIntent.getActivity(this, 1, abrir, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        Intent detener = new Intent(this, SismoService.class).setAction(ACCION_DETENER);
        PendingIntent pd = PendingIntent.getService(this, 2, detener, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        Notification.Builder b = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(this, CANAL_VIGILANCIA) : new Notification.Builder(this);
        return b.setSmallIcon(android.R.drawable.stat_sys_warning)
            .setContentTitle("Ayni vigila sacudidas fuertes")
            .setContentText("Si el celular, quieto, siente una sacudida fuerte, te preguntará si es un sismo.")
            .setContentIntent(pi)
            .addAction(new Notification.Action.Builder(null, "Desactivar", pd).build())
            .setOngoing(true)
            .build();
    }

    /** "¿Sentiste un sismo?" con botones; se muestra aunque la pantalla esté bloqueada. */
    static void notificarPregunta(Context c) {
        crearCanales(c);
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        PendingIntent pregunta = pendienteActividad(c, "pregunta", 11);
        PendingIntent si = pendienteActividad(c, "si", 12);
        Intent noI = new Intent(c, SismoAccionReceiver.class).setAction(SismoAccionReceiver.ACCION_NO);
        PendingIntent no = PendingIntent.getBroadcast(c, 13, noI, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
        Notification.Builder b = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(c, CANAL_ALERTA) : new Notification.Builder(c).setPriority(Notification.PRIORITY_MAX).setDefaults(Notification.DEFAULT_ALL);
        Notification n = b.setSmallIcon(android.R.drawable.stat_sys_warning)
            .setContentTitle("¿Sentiste un sismo?")
            .setContentText("Este celular detectó una sacudida fuerte. Si confirmas, se activa el modo emergencia en este celular.")
            .setStyle(new Notification.BigTextStyle().bigText("Este celular detectó una sacudida fuerte y sostenida mientras estaba quieto. Puede ser un sismo u otra vibración. Si confirmas, se activa el modo emergencia solo en este celular."))
            .setCategory(Notification.CATEGORY_ALARM)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setContentIntent(pregunta)
            .addAction(new Notification.Action.Builder(null, "Sí, sentí un sismo", si).build())
            .addAction(new Notification.Action.Builder(null, "No fue un sismo", no).build())
            .setAutoCancel(true)
            .setTimeoutAfter(120_000)
            .build();
        nm.notify(ID_ALERTA, n);
    }

    private static PendingIntent pendienteActividad(Context c, String accion, int codigo) {
        Intent i = new Intent(c, MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP).putExtra("ayni_sismo", accion);
        return PendingIntent.getActivity(c, codigo, i, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
    }

    static void arrancar(Context c) {
        Intent i = new Intent(c, SismoService.class);
        if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i); else c.startService(i);
    }

    static void parar(Context c) {
        c.stopService(new Intent(c, SismoService.class));
    }
}
