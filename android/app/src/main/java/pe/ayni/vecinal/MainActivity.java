package pe.ayni.vecinal;

import android.os.Bundle;
import com.getcapacitor.BridgeActivity;

public class MainActivity extends BridgeActivity {
    @Override
    public void onCreate(Bundle savedInstanceState) {
        // los plugins locales se registran ANTES de super.onCreate
        registerPlugin(AyniNearbyPlugin.class);
        super.onCreate(savedInstanceState);
    }
}
