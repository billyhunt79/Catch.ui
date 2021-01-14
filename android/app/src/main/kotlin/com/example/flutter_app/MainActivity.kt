package com.example.flutter_app

import io.flutter.embedding.android.FlutterActivity
import androidx.annotation.NonNull
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import android.content.pm.PackageManager

import android.util.Log

import cwtch.Cwtch


class MainActivity: FlutterActivity() {

    private val CHANNEL_APP_INFO = "test.flutter.dev/applicationInfo"
    private val CALL_APP_INFO = "getNativeLibDir"

    private val CHANNEL_CWTCH = "cwtch"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Note: this method is invoked on the main thread.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_APP_INFO).setMethodCallHandler { call, result -> handleAppInfo(call, result) }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL_CWTCH).setMethodCallHandler { call, result -> handleCwtch(call, result) }
    }

    private fun handleAppInfo(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            CALL_APP_INFO -> result.success(getNativeLibDir())
                    ?: result.error("Unavailable", "nativeLibDir not available", null);
            else -> result.notImplemented()
        }
    }

    private fun getNativeLibDir(): String {
        val ainfo = this.applicationContext.packageManager.getApplicationInfo(
                "com.example.flutter_app", // Must be app name
                PackageManager.GET_SHARED_LIBRARY_FILES)
        return ainfo.nativeLibraryDir
    }

    private fun handleCwtch(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "Start" -> {
                Log.i("MainActivity.kt", "handleAppInfo Start")
                val appDir = (call.argument("appDir") as? String) ?: "";
                val torPath = (call.argument("torPath") as? String) ?: "tor";
                Log.i("MainActivity.kt", "  appDir: '" + appDir + "' torPath: '" + torPath + "'")
                Cwtch.startCwtch(appDir, torPath)
            }
            "SelectProfile" -> {
                val onion = (call.argument("profile") as? String) ?: "";
                Cwtch.selectProfile(onion)
            }
            "GetProfiles" -> result.success(Cwtch.getProfiles())
            "ACNEvents" -> result.success(Cwtch.acnEvents())
            "ContactEvents" -> result.success(Cwtch.contactEvents())
            "GetContacts" -> {
                val onion = (call.argument("profile") as? String) ?: "";
                result.success(Cwtch.getContacts(onion))
            }
            "NumMessages" -> {
                val profile = (call.argument("profile") as? String) ?: "";
                val handle = (call.argument("contact") as? String) ?: "";
                result.success(Cwtch.numMessages(profile, handle))
            }
            "GetMessage" -> {
                val profile = (call.argument("profile") as? String) ?: "";
                val handle = (call.argument("contact") as? String) ?: "";
                val index = (call.argument("index") as? Long) ?: 0;
                result.success(Cwtch.getMessage(profile, handle, index))
            }
            "GetMessages" -> {
                val profile = (call.argument("profile") as? String) ?: "";
                val handle = (call.argument("contact") as? String) ?: "";
                val start = (call.argument("start") as? Long) ?: 0;
                val end = (call.argument("end") as? Long) ?: 0;
                result.success(Cwtch.getMessages(profile, handle, start, end))
            }
            else -> result.notImplemented()
        }
    }
}
