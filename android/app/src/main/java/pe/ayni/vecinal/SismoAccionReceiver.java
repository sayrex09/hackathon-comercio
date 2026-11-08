package pe.ayni.vecinal;

import android.app.NotificationManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Botón "No fue un sismo" de la notificación: la cierra y no hace nada más. */
public class SismoAccionReceiver extends BroadcastReceiver {
    static final String ACCION_NO = "pe.ayni.vecinal.SISMO_NO";

    @Override
    public void onReceive(Context c, Intent i) {
        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
        nm.cancel(SismoService.ID_ALERTA);
    }
}
