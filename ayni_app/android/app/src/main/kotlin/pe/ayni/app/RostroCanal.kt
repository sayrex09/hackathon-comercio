package pe.ayni.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.PointF
import android.graphics.Rect
import android.graphics.RectF
import android.os.Handler
import android.os.Looper
import androidx.exifinterface.media.ExifInterface
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.face.Face
import com.google.mlkit.vision.face.FaceContour
import com.google.mlkit.vision.face.FaceDetection
import com.google.mlkit.vision.face.FaceDetector
import com.google.mlkit.vision.face.FaceDetectorOptions
import com.google.mlkit.vision.face.FaceLandmark
import io.flutter.FlutterInjector
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.tensorflow.lite.Interpreter
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.concurrent.Executors
import kotlin.math.floor
import kotlin.math.hypot
import kotlin.math.max
import kotlin.math.min

/**
 * Reconocimiento facial dentro del teléfono (Etapa 8B).
 *
 * - Detecta la cara con ML Kit (modelo incluido en el APK: no usa red ni
 *   Google Play).
 * - Recorta como face-api con `useDlibAlignment` (lo que hace happyface):
 *   un cuadrado de lado (distancia ojos→boca)/0,45 alrededor del centro de
 *   ojos y boca, relleno negro hasta cuadrar y escala a 150×150.
 * - Calcula 128 números con la red ResNet de dlib que usa face-api,
 *   convertida a TFLite (ver tool/rostro/ y docs/ayni-2.0/rostro.md).
 *
 * Solo devuelve números: la foto se lee de la caché y la borra el lado Dart.
 * Nada sale del teléfono.
 */
class RostroCanal(private val contexto: Context, mensajero: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    companion object {
        const val CANAL = "pe.ayni.app/rostro"
        const val MODELO = "assets/models/rostro_dlib_128.tflite"
        private const val LADO = 150
        private const val DIM = 128
        private const val LADO_MAX_FOTO = 1280

        // Constantes de alineación de face-api (FaceLandmarks.alignDlib).
        private const val REL_X = 0.5f
        private const val REL_Y = 0.43f
        private const val REL_ESCALA = 0.45f
    }

    private val canal = MethodChannel(mensajero, CANAL).also {
        it.setMethodCallHandler(this)
    }

    // Un solo hilo: el intérprete de LiteRT no es seguro entre hilos.
    private val hilo = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())
    private var interprete: Interpreter? = null
    private var detector: FaceDetector? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "preparar" -> enHilo(result, "modelo") {
                preparar()
                null
            }

            "analizar" -> {
                val ruta = call.argument<String>("ruta")
                if (ruta == null) {
                    result.error("argumento", "Falta la ruta de la foto", null)
                } else {
                    enHilo(result, "analisis") { analizar(ruta) }
                }
            }

            "liberar" -> enHilo(result, "liberar") {
                liberar()
                null
            }

            else -> result.notImplemented()
        }
    }

    fun cerrar() {
        canal.setMethodCallHandler(null)
        hilo.execute { liberar() }
        hilo.shutdown()
    }

    private fun enHilo(result: MethodChannel.Result, codigo: String, trabajo: () -> Any?) {
        hilo.execute {
            try {
                val r = trabajo()
                principal.post { result.success(r) }
            } catch (e: Throwable) {
                principal.post { result.error(codigo, e.message ?: e.javaClass.simpleName, null) }
            }
        }
    }

    private fun preparar() {
        if (interprete == null) {
            val clave = FlutterInjector.instance().flutterLoader().getLookupKeyForAsset(MODELO)
            val bytes = contexto.assets.open(clave).use { it.readBytes() }
            val modelo = ByteBuffer.allocateDirect(bytes.size).order(ByteOrder.nativeOrder())
            modelo.put(bytes).rewind()
            interprete = Interpreter(modelo, Interpreter.Options().setNumThreads(2))
        }
        if (detector == null) {
            detector = FaceDetection.getClient(
                FaceDetectorOptions.Builder()
                    .setPerformanceMode(FaceDetectorOptions.PERFORMANCE_MODE_ACCURATE)
                    .setLandmarkMode(FaceDetectorOptions.LANDMARK_MODE_ALL)
                    .setContourMode(FaceDetectorOptions.CONTOUR_MODE_ALL)
                    .setMinFaceSize(0.1f)
                    .build(),
            )
        }
    }

    private fun liberar() {
        interprete?.close()
        interprete = null
        detector?.close()
        detector = null
    }

    /**
     * {caras, ancho?, giro?, vector?}: cuántas caras hay, el ancho de la más
     * grande respecto a la foto, su giro (grados, 0 = de frente) y su vector.
     */
    private fun analizar(ruta: String): Map<String, Any?> {
        preparar()
        val foto = leerFoto(ruta) ?: throw IllegalArgumentException("No se pudo leer la foto")
        try {
            val caras = Tasks.await(detector!!.process(InputImage.fromBitmap(foto, 0)))
            if (caras.isEmpty()) return mapOf("caras" to 0)
            val cara = caras.maxBy { it.boundingBox.width() * it.boundingBox.height() }
            val datos = mutableMapOf<String, Any?>(
                "caras" to caras.size,
                "ancho" to cara.boundingBox.width().toDouble() / foto.width,
                "giro" to cara.headEulerAngleY.toDouble(),
            )
            val puntos = puntosDeAlineacion(cara) ?: return datos
            // Para comparar el recorte con face-api (tool/rostro/).
            datos["puntos"] = listOf(
                puntos.ojoA.x, puntos.ojoA.y, puntos.ojoB.x, puntos.ojoB.y, puntos.boca.x, puntos.boca.y,
            ).map { it.toDouble() }
            val recorte = recorteAlineado(foto, puntos) ?: return datos
            try {
                datos["vector"] = descriptor(recorte)
            } finally {
                recorte.recycle()
            }
            return datos
        } finally {
            foto.recycle()
        }
    }

    private fun leerFoto(ruta: String): Bitmap? {
        val limites = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(ruta, limites)
        if (limites.outWidth <= 0 || limites.outHeight <= 0) return null
        var muestra = 1
        while (max(limites.outWidth, limites.outHeight) / (muestra * 2) >= LADO_MAX_FOTO) muestra *= 2
        val opciones = BitmapFactory.Options().apply {
            inSampleSize = muestra
            inPreferredConfig = Bitmap.Config.ARGB_8888
        }
        val original = BitmapFactory.decodeFile(ruta, opciones) ?: return null
        val orientacion = ExifInterface(ruta).getAttributeInt(
            ExifInterface.TAG_ORIENTATION,
            ExifInterface.ORIENTATION_NORMAL,
        )
        val matriz = matrizExif(orientacion) ?: return original
        val derecha = Bitmap.createBitmap(original, 0, 0, original.width, original.height, matriz, true)
        if (derecha != original) original.recycle()
        return derecha
    }

    private fun matrizExif(orientacion: Int): Matrix? {
        val m = Matrix()
        when (orientacion) {
            ExifInterface.ORIENTATION_ROTATE_90 -> m.postRotate(90f)
            ExifInterface.ORIENTATION_ROTATE_180 -> m.postRotate(180f)
            ExifInterface.ORIENTATION_ROTATE_270 -> m.postRotate(270f)
            ExifInterface.ORIENTATION_FLIP_HORIZONTAL -> m.postScale(-1f, 1f)
            ExifInterface.ORIENTATION_FLIP_VERTICAL -> m.postScale(1f, -1f)
            ExifInterface.ORIENTATION_TRANSPOSE -> {
                m.postRotate(90f)
                m.postScale(-1f, 1f)
            }

            ExifInterface.ORIENTATION_TRANSVERSE -> {
                m.postRotate(270f)
                m.postScale(-1f, 1f)
            }

            else -> return null
        }
        return m
    }

    private class Puntos(val ojoA: PointF, val ojoB: PointF, val boca: PointF)

    private fun centro(ps: List<PointF>): PointF? =
        if (ps.isEmpty()) {
            null
        } else {
            PointF(ps.map { it.x }.average().toFloat(), ps.map { it.y }.average().toFloat())
        }

    /** Centros de los ojos y de la boca: contornos si hay, si no puntos. */
    private fun puntosDeAlineacion(c: Face): Puntos? {
        val ojoA = centro(c.getContour(FaceContour.LEFT_EYE)?.points.orEmpty())
            ?: c.getLandmark(FaceLandmark.LEFT_EYE)?.position
            ?: return null
        val ojoB = centro(c.getContour(FaceContour.RIGHT_EYE)?.points.orEmpty())
            ?: c.getLandmark(FaceLandmark.RIGHT_EYE)?.position
            ?: return null
        val labios = listOf(
            FaceContour.UPPER_LIP_TOP,
            FaceContour.UPPER_LIP_BOTTOM,
            FaceContour.LOWER_LIP_TOP,
            FaceContour.LOWER_LIP_BOTTOM,
        ).flatMap { c.getContour(it)?.points.orEmpty() }
        val esquinas = listOfNotNull(
            c.getLandmark(FaceLandmark.MOUTH_LEFT)?.position,
            c.getLandmark(FaceLandmark.MOUTH_RIGHT)?.position,
            c.getLandmark(FaceLandmark.MOUTH_BOTTOM)?.position,
        )
        val boca = centro(labios) ?: (if (esquinas.size == 3) centro(esquinas) else null) ?: return null
        return Puntos(ojoA, ojoB, boca)
    }

    /** Igual que face-api: alignDlib → clipAtImageBorders → padToSquare → 150. */
    private fun recorteAlineado(foto: Bitmap, p: Puntos): Bitmap? {
        fun aBoca(a: PointF) = hypot(p.boca.x - a.x, p.boca.y - a.y)
        val ojosBoca = (aBoca(p.ojoA) + aBoca(p.ojoB)) / 2f
        val lado = floor(ojosBoca / REL_ESCALA).toInt()
        if (lado < 8) return null
        val refX = (p.ojoA.x + p.ojoB.x + p.boca.x) / 3f
        val refY = (p.ojoA.y + p.ojoB.y + p.boca.y) / 3f
        val x = floor(max(0f, refX - REL_X * lado)).toInt()
        val y = floor(max(0f, refY - REL_Y * lado)).toInt()
        if (x >= foto.width || y >= foto.height) return null
        val w = min(foto.width, x + lado) - x
        val h = min(foto.height, y + lado) - y
        val salida = Bitmap.createBitmap(LADO, LADO, Bitmap.Config.ARGB_8888)
        val lienzo = Canvas(salida)
        lienzo.drawColor(Color.BLACK)
        val escala = LADO.toFloat() / max(w, h)
        val dw = w * escala
        val dh = h * escala
        val dx = (LADO - dw) / 2f
        val dy = (LADO - dh) / 2f
        lienzo.drawBitmap(
            foto,
            Rect(x, y, x + w, y + h),
            RectF(dx, dy, dx + dw, dy + dh),
            Paint(Paint.FILTER_BITMAP_FLAG),
        )
        return salida
    }

    /** RGB 0..255 → 128 números (la normalización va dentro del modelo). */
    private fun descriptor(recorte: Bitmap): FloatArray {
        val px = IntArray(LADO * LADO)
        recorte.getPixels(px, 0, LADO, 0, 0, LADO, LADO)
        val entrada = ByteBuffer.allocateDirect(4 * LADO * LADO * 3).order(ByteOrder.nativeOrder())
        for (c in px) {
            entrada.putFloat(((c shr 16) and 0xFF).toFloat())
            entrada.putFloat(((c shr 8) and 0xFF).toFloat())
            entrada.putFloat((c and 0xFF).toFloat())
        }
        entrada.rewind()
        val salida = Array(1) { FloatArray(DIM) }
        interprete!!.run(entrada, salida)
        return salida[0]
    }
}
