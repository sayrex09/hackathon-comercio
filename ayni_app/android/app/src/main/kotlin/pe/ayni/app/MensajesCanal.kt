package pe.ayni.app

import android.content.Context
import android.net.Uri
import android.os.BatteryManager
import android.os.Handler
import android.os.Looper
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.barcode.BarcodeScanner
import com.google.mlkit.vision.barcode.BarcodeScannerOptions
import com.google.mlkit.vision.barcode.BarcodeScanning
import com.google.mlkit.vision.barcode.common.Barcode
import com.google.mlkit.vision.common.InputImage
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Lo nativo de «Mensajes sin internet» (flujo 11):
 *
 * - `bateria`: nivel 0–100 (para «Cuidar mi batería»), o -1 si no se sabe.
 * - `leerQr`: texto del primer código QR de una foto de la caché, con ML Kit
 *   y su modelo incluido en el APK (sin Google Play ni red). La foto la borra
 *   el lado Dart; aquí no se guarda nada.
 */
class MensajesCanal(private val contexto: Context, mensajero: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    companion object {
        const val CANAL = "pe.ayni.app/mensajes"
    }

    private val canal = MethodChannel(mensajero, CANAL).also {
        it.setMethodCallHandler(this)
    }
    private val hilo = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())
    private var lector: BarcodeScanner? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "bateria" -> {
                val bm = contexto.getSystemService(Context.BATTERY_SERVICE) as? BatteryManager
                val nivel = bm?.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY) ?: -1
                result.success(if (nivel in 0..100) nivel else -1)
            }
            "leerQr" -> {
                val ruta = call.argument<String>("ruta")
                if (ruta == null) {
                    result.error("argumento", "Falta la ruta de la foto", null)
                    return
                }
                hilo.execute {
                    try {
                        val texto = leer(ruta)
                        principal.post { result.success(texto) }
                    } catch (e: Exception) {
                        principal.post {
                            result.error("qr", e.message ?: e.javaClass.simpleName, null)
                        }
                    }
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun leer(ruta: String): String? {
        val l = lector ?: BarcodeScanning.getClient(
            BarcodeScannerOptions.Builder()
                .setBarcodeFormats(Barcode.FORMAT_QR_CODE)
                .build(),
        ).also { lector = it }
        val imagen = InputImage.fromFilePath(contexto, Uri.fromFile(File(ruta)))
        val codigos = Tasks.await(l.process(imagen))
        return codigos.firstNotNullOfOrNull { it.rawValue }
    }

    fun cerrar() {
        canal.setMethodCallHandler(null)
        hilo.execute {
            lector?.close()
            lector = null
        }
        hilo.shutdown()
    }
}
