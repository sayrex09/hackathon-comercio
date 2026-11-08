package pe.ayni.vecinal;

import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import androidx.core.app.NotificationManagerCompat;
import androidx.core.content.ContextCompat;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;
import com.getcapacitor.annotation.Permission;
import com.getcapacitor.annotation.PermissionCallback;

/**
 * Puente Capacitor → vigilancia de sacudidas en segundo plano (SismoService).
 * Métodos JS: iniciar(), detener(), estado(), perturbar(), consumirAccion(), ajustesBateria().
 * Eventos JS: "sacudida" {rms, pico, duracion} (app visible), "lectura" {rms, fondo, armado}.
 */
@CapacitorPlugin(
    name = "AyniSismo",
    permissions = { @Permission(alias = "notificaciones", strings = { Manifest.permission.POST_NOTIFICATIONS }) }
)
public class AyniSismoPlugin extends Plugin implements SismoBus.Oyente {

    @Override
    public void load() {
        SismoBus.oyente = this;
    }

    @Override
    protected void handleOnResume() {
        SismoBus.primerPlano = true;
        SismoBus.perturbar = true; // la persona acaba de abrir la app
    }

    @Override
    protected void handleOnPause() {
        SismoBus.primerPlano = false;
    }

    @Override
    protected void handleOnDestroy() {
        if (SismoBus.oyente == this) SismoBus.oyente = null;
        SismoBus.primerPlano = false;
    }

    private boolean permisoNotificaciones() {
        if (Build.VERSION.SDK_INT < 33) return NotificationManagerCompat.from(getContext()).areNotificationsEnabled();
        return ContextCompat.checkSelfPermission(getContext(), Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
            && NotificationManagerCompat.from(getContext()).areNotificationsEnabled();
    }

    private JSObject estadoJS() {
        JSObject o = new JSObject();
        o.put("activo", SismoBus.corriendo);
        o.put("activado", SismoBus.activado(getContext()));
        o.put("notificaciones", permisoNotificaciones());
        o.put("armado", SismoBus.armado);
        o.put("rms", SismoBus.rms);
        o.put("fondo", SismoBus.fondo);
        return o;
    }

    @PluginMethod
    public void iniciar(PluginCall call) {
        SismoBus.fijarActivado(getContext(), true);
        if (Build.VERSION.SDK_INT >= 33 && ContextCompat.checkSelfPermission(getContext(), Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
            requestPermissionForAlias("notificaciones", call, "permisoRespondido");
            return;
        }
        arrancar(call);
    }

    @PermissionCallback
    private void permisoRespondido(PluginCall call) {
        // la vigilancia funciona sin el permiso, pero sin notificaciones no puede preguntar en segundo plano: se informa en el estado
        arrancar(call);
    }

    private void arrancar(PluginCall call) {
        try {
            SismoService.arrancar(getContext());
            call.resolve(estadoJS());
        } catch (Exception e) {
            call.reject("No se pudo iniciar la vigilancia: " + e.getMessage());
        }
    }

    @PluginMethod
    public void detener(PluginCall call) {
        SismoBus.fijarActivado(getContext(), false);
        SismoService.parar(getContext());
        SismoBus.corriendo = false;
        call.resolve(estadoJS());
    }

    @PluginMethod
    public void estado(PluginCall call) {
        call.resolve(estadoJS());
    }

    /** La persona tocó la pantalla de la app: el celular se está usando, no armar durante unos segundos. */
    @PluginMethod
    public void perturbar(PluginCall call) {
        SismoBus.perturbar = true;
        call.resolve();
    }

    /** Lo que la persona tocó en la notificación ("si" | "pregunta" | null). Se consume al leerlo. */
    @PluginMethod
    public void consumirAccion(PluginCall call) {
        JSObject o = new JSObject();
        String a = SismoBus.consumirAccion(getContext());
        o.put("accion", a == null ? JSObject.NULL : a);
        call.resolve(o);
    }

    /** Abre los ajustes para excluir a Ayni del ahorro de batería (algunos fabricantes matan los servicios). */
    @PluginMethod
    public void ajustesBateria(PluginCall call) {
        try {
            Intent i = new Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getContext().startActivity(i);
        } catch (Exception e) {
            try {
                getContext().startActivity(new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:" + getContext().getPackageName())).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
            } catch (Exception ignorada) { }
        }
        call.resolve();
    }

    // ---- SismoBus.Oyente (se llama desde el hilo del sensor)
    @Override
    public void sacudida(double rms, double pico, double duracion) {
        JSObject o = new JSObject();
        o.put("rms", rms);
        o.put("pico", pico);
        o.put("duracion", duracion);
        notifyListeners("sacudida", o);
    }

    @Override
    public void lectura(double rms, double fondo, boolean armado) {
        JSObject o = new JSObject();
        o.put("rms", rms);
        o.put("fondo", fondo);
        o.put("armado", armado);
        notifyListeners("lectura", o);
    }
}
