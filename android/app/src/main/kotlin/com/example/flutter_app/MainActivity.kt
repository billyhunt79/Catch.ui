package com.example.flutter_app

import io.flutter.embedding.android.FlutterActivity
import androidx.annotation.NonNull
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.pm.PackageManager

class MainActivity: FlutterActivity() {

    private val CHANNEL = "test.flutter.dev/applicationInfo"
    private val CALL_NATIVE_LIB_DIR = "getNativeLibDir"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            // Note: this method is invoked on the main thread.
            call, result ->
            if (call.method == CALL_NATIVE_LIB_DIR) {
                val nativeLibDir = getNativeLibDir()

                if (nativeLibDir != "") {
                    result.success(nativeLibDir)
                } else {
                    result.error("UNAVAILABLE", "nativeLibDir not available.", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun getNativeLibDir(): String {

        val ainfo = this.applicationContext.packageManager.getApplicationInfo(
                "com.example.flutter_app", // Must be app name
                PackageManager.GET_SHARED_LIBRARY_FILES)
        return ainfo.nativeLibraryDir
    }
}
