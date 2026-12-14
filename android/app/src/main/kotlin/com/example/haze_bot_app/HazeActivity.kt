package com.d2vsolutions.haze_bot_app

import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.os.Vibrator
import android.os.VibratorManager
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File
import java.io.IOException
import java.security.MessageDigest

class HazeActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "haze/app_icon").setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "current" -> result.success(queuedIcon ?: currentIcon())
                    "select" -> {
                        val icon = call.arguments as? String
                        require(icon == "Mint" || icon == "Midnight")
                        queuedIcon = icon.takeUnless { it == currentIcon() }
                        result.success(icon)
                    }
                    else -> result.notImplemented()
                }
            } catch (error: RuntimeException) {
                result.error("app_icon", error.message, null)
            }
        }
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

    private val mint by lazy { ComponentName(this, "$packageName.MainActivity") }
    private val midnight by lazy { ComponentName(this, "$packageName.MidnightLauncher") }
    private var queuedIcon: String? = null

    // Disabling the active launcher can close the foreground task even with
    // DONT_KILL_APP. Wait until Haze is off screen and apply only the last tap.
    override fun onStop() {
        super.onStop()
        val icon = queuedIcon ?: return
        queuedIcon = null
        try {
            selectIcon(icon == "Midnight")
        } catch (error: RuntimeException) {
            // On resume the picker checks the actual launcher and offers a retry.
            Log.w("Haze", "Cannot change the launcher icon", error)
        }
    }

    private fun currentIcon(): String =
        if (packageManager.getComponentEnabledSetting(midnight) ==
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        ) "Midnight" else "Mint"

    private fun selectIcon(useMidnight: Boolean) {
        val next = if (useMidnight) midnight else mint
        val previous = if (useMidnight) mint else midnight
        val enabled = PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        val disabled = PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        val flags = PackageManager.DONT_KILL_APP
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.setComponentEnabledSettings(
                listOf(
                    PackageManager.ComponentEnabledSetting(next, enabled, flags),
                    PackageManager.ComponentEnabledSetting(previous, disabled, flags)
                )
            )
        } else {
            // Older Android has no batch API. Keep at least one launcher available.
            val original = packageManager.getComponentEnabledSetting(next)
            packageManager.setComponentEnabledSetting(next, enabled, flags)
            try {
                packageManager.setComponentEnabledSetting(previous, disabled, flags)
            } catch (error: RuntimeException) {
                packageManager.setComponentEnabledSetting(next, original, flags)
                throw error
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
