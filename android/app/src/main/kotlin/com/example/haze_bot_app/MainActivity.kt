package com.d2vsolutions.haze_bot_app

import android.os.Build
import android.os.Process
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File
import java.io.IOException
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "haze/feedback").setMethodCallHandler { call, result ->
            if (call.method == "supportsHaptics") {
                val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    getSystemService(VibratorManager::class.java)?.defaultVibrator
                } else {
                    @Suppress("DEPRECATION")
                    getSystemService(VIBRATOR_SERVICE) as? Vibrator
                }
                result.success(vibrator?.hasVibrator() == true)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(messenger, "haze/cards").setMethodCallHandler { call, result ->
            when (call.method) {
                "directory" -> result.success(File(noBackupFilesDir, "board-cards").absolutePath)
                else -> result.notImplemented()
            }
        }
        MethodChannel(
            messenger, "haze/litert", StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue()
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isSupported" -> result.success(Build.VERSION.SDK_INT >= 30 &&
                    Process.is64Bit() && Build.SUPPORTED_64_BIT_ABIS.contains("arm64-v8a"))
                "modelDigest" -> try {
                    val file = File(call.arguments as String).canonicalFile
                    require(file.startsWith(File(applicationInfo.dataDir).canonicalFile))
                    result.success(modelDigest(file))
                } catch (error: IOException) {
                    result.error("model_read", error.message, null)
                }
                else -> result.notImplemented()
            }
        }
    }

    // Stream the first install through Android's optimized SHA-256 provider.
    private fun modelDigest(file: File): String {
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { stream ->
            val buffer = ByteArray(256 * 1024)
            while (true) {
                val count = stream.read(buffer)
                if (count < 0) break
                digest.update(buffer, 0, count)
            }
        }
        return digest.digest().joinToString("") { "%02x".format(it) }
    }
}
