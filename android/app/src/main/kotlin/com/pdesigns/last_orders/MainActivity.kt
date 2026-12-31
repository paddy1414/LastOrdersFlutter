package com.pdesigns.last_orders

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Lets the app offer satellite view only if this build has a key.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "last_orders/maps")
            .setMethodCallHandler { _, result ->
                val info = packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)
                val key = info.metaData?.getString("com.google.android.geo.API_KEY")
                result.success(!key.isNullOrBlank())
            }
    }
}
