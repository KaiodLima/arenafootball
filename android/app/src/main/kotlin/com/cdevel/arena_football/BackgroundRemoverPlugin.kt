package com.cdevel.arena_football

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Handler
import android.os.Looper
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.common.MlKitException
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.segmentation.subject.SubjectSegmentation
import com.google.mlkit.vision.segmentation.subject.SubjectSegmenterOptions
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.ExecutionException
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

/**
 * Recorte do atleta (foto sem fundo) no Android, pela ML Kit Subject
 * Segmentation do Google Play Services (modelo baixado com o app pela
 * meta-data `subject_segment` do manifest). Mesmo canal do iOS:
 * `arena/background_remover`, método `removeBackground` ({bytes: JPEG} → PNG
 * com transparência do primeiro plano). Erros:
 * - `unsupported`: sem Google Play Services ou o modelo ainda não baixou;
 * - `no_subject`: ninguém na foto;
 * - `cutout_failed`: outra falha (a mensagem diz o motivo).
 */
class BackgroundRemoverPlugin private constructor() : MethodChannel.MethodCallHandler {
    companion object {
        private const val CHANNEL = "arena/background_remover"

        fun register(engine: FlutterEngine) {
            MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
                .setMethodCallHandler(BackgroundRemoverPlugin())
        }
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSimulator" -> result.success(false)
            "removeBackground" -> {
                val bytes = call.argument<ByteArray>("bytes")
                if (bytes == null) {
                    result.error("cutout_failed", "Foto não recebida", null)
                    return
                }
                executor.execute { removeBackground(bytes, result) }
            }
            else -> result.notImplemented()
        }
    }

    private fun reply(block: () -> Unit) {
        main.post(block)
    }

    private fun removeBackground(bytes: ByteArray, result: MethodChannel.Result) {
        val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
        if (bitmap == null) {
            reply { result.error("cutout_failed", "Foto inválida", null) }
            return
        }
        val segmenter = try {
            SubjectSegmentation.getClient(
                SubjectSegmenterOptions.Builder().enableForegroundBitmap().build()
            )
        } catch (e: Exception) {
            reply { result.error("unsupported", e.message ?: "ML Kit indisponível", null) }
            return
        }
        try {
            val segmentation = Tasks.await(
                segmenter.process(InputImage.fromBitmap(bitmap, 0)), 60, TimeUnit.SECONDS
            )
            val foreground = segmentation.foregroundBitmap
            if (foreground == null) {
                reply { result.error("no_subject", "Nenhuma pessoa encontrada na foto", null) }
                return
            }
            val out = ByteArrayOutputStream()
            foreground.compress(Bitmap.CompressFormat.PNG, 100, out)
            val png = out.toByteArray()
            reply { result.success(png) }
        } catch (e: ExecutionException) {
            val cause = e.cause
            if (cause is MlKitException && cause.errorCode == MlKitException.UNAVAILABLE) {
                reply { result.error("unsupported", cause.message ?: "Modelo ainda não baixado", null) }
            } else {
                reply { result.error("cutout_failed", cause?.message ?: e.message, null) }
            }
        } catch (e: Exception) {
            reply { result.error("cutout_failed", e.message ?: e.toString(), null) }
        } finally {
            try {
                segmenter.close()
            } catch (_: Exception) {
            }
        }
    }
}
