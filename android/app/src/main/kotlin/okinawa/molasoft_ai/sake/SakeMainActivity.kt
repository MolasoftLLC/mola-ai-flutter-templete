package okinawa.molasoft_ai.sake

import android.content.ComponentName
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class SakeMainActivity: FlutterActivity() {
    private val appIdentityChannel = "okinawa.molasoft_ai.sake/app_identity"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sake_mikke/launcher_icon")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isUsingSakeMikke" -> result.success(isUsingSakeMikkeIcon())
                    "useSakeMikke" -> runCatching { useSakeMikkeIcon() }
                        .onSuccess { result.success(null) }
                        .onFailure { result.error("ICON_CHANGE_FAILED", it.message, null) }
                    else -> result.notImplemented()
                }
            }
        // Register the custom image picker plugin
        flutterEngine.plugins.add(CustomImagePickerPlugin())

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, appIdentityChannel)
            .setMethodCallHandler { call, result ->
                if (call.method == "getSigningCertificateSha1") {
                    runCatching { signingCertificateSha1() }
                        .onSuccess(result::success)
                        .onFailure { result.error("SIGNATURE_ERROR", it.message, null) }
                } else {
                    result.notImplemented()
                }
            }
    }

    private val originalLauncher get() = ComponentName(packageName, "$packageName.MainActivity")
    private val mikkeLauncher get() = ComponentName(packageName, "$packageName.MikkeLauncher")

    private fun isUsingSakeMikkeIcon(): Boolean =
        packageManager.getComponentEnabledSetting(mikkeLauncher) ==
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED &&
            packageManager.getComponentEnabledSetting(originalLauncher) ==
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED

    private fun useSakeMikkeIcon() {
        if (isUsingSakeMikkeIcon()) return
        val old = originalLauncher
        val new = mikkeLauncher
        val enable = PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        val disable = PackageManager.COMPONENT_ENABLED_STATE_DISABLED
        val flags = PackageManager.DONT_KILL_APP
        val originalNewState = packageManager.getComponentEnabledSetting(new)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.setComponentEnabledSettings(
                listOf(
                    PackageManager.ComponentEnabledSetting(new, enable, flags),
                    PackageManager.ComponentEnabledSetting(old, disable, flags),
                )
            )
        } else {
            packageManager.setComponentEnabledSetting(new, enable, flags)
            try {
                packageManager.setComponentEnabledSetting(old, disable, flags)
            } catch (error: RuntimeException) {
                packageManager.setComponentEnabledSetting(new, originalNewState, flags)
                throw error
            }
        }
    }

    @Suppress("DEPRECATION")
    private fun signingCertificateSha1(): String {
        val packageInfo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNING_CERTIFICATES)
        } else {
            packageManager.getPackageInfo(packageName, PackageManager.GET_SIGNATURES)
        }
        val signature = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            packageInfo.signingInfo?.apkContentsSigners?.firstOrNull()
        } else {
            packageInfo.signatures?.firstOrNull()
        } ?: error("Signing certificate was not found")
        return MessageDigest.getInstance("SHA-1")
            .digest(signature.toByteArray())
            .joinToString("") { byte -> "%02X".format(byte) }
    }
}
