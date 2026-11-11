package pe.ayni.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    // Reconocimiento facial en el teléfono (lib/features/familia/rostro).
    private var rostro: RostroCanal? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        rostro = RostroCanal(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        rostro?.cerrar()
        rostro = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
