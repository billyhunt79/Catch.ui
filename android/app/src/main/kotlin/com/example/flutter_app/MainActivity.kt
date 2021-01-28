package com.example.flutter_app

import androidx.annotation.NonNull
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Looper
import android.util.Log

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

import cwtch.Cwtch
import io.flutter.plugin.common.EventChannel
import kotlin.concurrent.thread

class MainActivity: FlutterActivity() {

    // Channel to get app info
    private val CHANNEL_APP_INFO = "test.flutter.dev/applicationInfo"
    private val CALL_APP_INFO = "getNativeLibDir"

    // Channel to get cwtch api calls on
    private val CHANNEL_CWTCH = "cwtch"

    // Channel to send eventbus events on
    private val CWTCH_EVENTBUS = "test.flutter.dev/eventBus"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Note: this methods are invoked on the main thread.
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

                // seperate coroutine to poll event bus and send to dart
                val eventbus_chan = MethodChannel(flutterEngine?.dartExecutor?.binaryMessenger, CWTCH_EVENTBUS)
                Log.i("MainActivity.kt", "got event chan: " + eventbus_chan + " launching corouting...")
                GlobalScope.launch(Dispatchers.IO)  {
                    while(true) {
                        //val jsonEvent = Cwtch.getAppBusEvent()
                       // Log.i("MainActivity.kt", "got appbusEvent: " + jsonEvent)
                       // launch(Dispatchers.Main) {
                       //     //eventbus_chan.invokeMethod("AppbusEvent", jsonEvent)
                        //}
                    }
                }


            }
            "SelectProfile" -> {
                val onion = (call.argument("profile") as? String) ?: "";
                Cwtch.selectProfile(onion)
            }
            "CreateProfile" -> {
                val nick = (call.argument("nick") as? String) ?: "";
                val pass = (call.argument("pass") as? String) ?: "";
                Cwtch.createProfile(nick, pass)
            }
            "LoadProfiles" -> {
                val pass = (call.argument("pass") as? String) ?: "";
                Cwtch.loadProfiles(pass)
            }
            "GetProfiles" -> result.success(Cwtch.getProfiles())
           // "ACNEvents" -> result.success(Cwtch.acnEvents())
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
                //Log.i("MainActivivity.kt", (call.argument("index")));

//                var args : HashMap<String, dynamic> = call.arguments();
//                Log.i("MainActivity.kt", args);


                val profile = (call.argument("profile") as? String) ?: "";
                val handle = (call.argument("contact") as? String) ?: "";
                val indexI = call.argument<Int>("index") ?: 0;
                Log.i("MainActivity.kt", "indexI = " + indexI)
                result.success(Cwtch.getMessage(profile, handle, indexI.toLong()))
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
