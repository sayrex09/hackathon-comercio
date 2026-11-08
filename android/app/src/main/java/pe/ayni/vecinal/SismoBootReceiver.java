package pe.ayni.vecinal;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** Tras reiniciar el teléfono, retoma la vigilancia si la persona la tenía activada. */
public class SismoBootReceiver extends BroadcastReceiver {
    @Override
    public void onReceive(Context c, Intent i) {
        if (Intent.ACTION_BOOT_COMPLETED.equals(i.getAction()) && SismoBus.activado(c)) {
            try {
                SismoService.arrancar(c);
            } catch (Exception ignorada) {
                // Android puede negar el arranque en segundo plano en algunos fabricantes; la app lo reintenta al abrirse
            }
        }
    }
}
