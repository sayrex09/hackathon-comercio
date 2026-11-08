package pe.ayni.vecinal;

import android.app.NotificationManager;
import android.content.Context;
import android.content.Intent;
import android.os.Bundle;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        // los plugins locales se registran ANTES de super.onCreate
        registerPlugin(AyniNearbyPlugin.class);
        registerPlugin(AyniSismoPlugin.class);
        super.onCreate(savedInstanceState);
        alIntent(getIntent());
        // si la persona dejó la vigilancia activada, retomarla (p. ej. si el sistema cerró el servicio)
        if (SismoBus.activado(this) && !SismoBus.corriendo) {
            try { SismoService.arrancar(this); } catch (Exception ignorada) { }
        }
    }

    @Override
    protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        alIntent(intent);
    }

    /** Botones de la notificación "¿Sentiste un sismo?": se guarda la respuesta; la web la lee al volver a primer plano. */
    private void alIntent(Intent i) {
        if (i == null) return;
        String a = i.getStringExtra("ayni_sismo");
        if (a == null) return;
        i.removeExtra("ayni_sismo");
        SismoBus.guardarAccion(this, a);
        ((NotificationManager) getSystemService(Context.NOTIFICATION_SERVICE)).cancel(SismoService.ID_ALERTA);
    }
}
