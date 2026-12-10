package com.ramtinmoradiii.daymark

import android.Manifest
import android.os.Build
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.ramtinmoradiii.daymark/notifications",
        ).setMethodCallHandler { call, result ->
            if (call.method == "shouldShowNotificationPermissionRationale") {
                val shouldShow =
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU ||
                        ActivityCompat.shouldShowRequestPermissionRationale(
                            this,
                            Manifest.permission.POST_NOTIFICATIONS,
                        )
                result.success(shouldShow)
            } else {
                result.notImplemented()
            }
        }
    }
}
