package im.cwtch.flwtch

import SplashView
import androidx.annotation.NonNull
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Looper
import android.util.Log
import androidx.lifecycle.Observer
import androidx.work.*

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch

import io.flutter.embedding.android.SplashScreen
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

import cwtch.Cwtch
import io.flutter.plugin.common.EventChannel
import kotlin.concurrent.thread

import org.json.JSONObject
import java.io.File

class MainActivity: FlutterActivity() {

    override fun provideSplashScreen(): SplashScreen? = SplashView()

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
                "im.cwtch.flwtch", // Must be app name
                PackageManager.GET_SHARED_LIBRARY_FILES)

        return ainfo.nativeLibraryDir
    }

    private fun handleCwtch(@NonNull call: MethodCall, @NonNull result: Result) {
        val argmap: Map<String, String> = call.arguments as Map<String, String>
        val data: Data = Data.Builder().putString(FlwtchWorker.KEY_METHOD, call.method).putString(FlwtchWorker.KEY_ARGS, JSONObject(argmap).toString()).build()
        var tag = ""
        if (call.method == "Start") {
            tag = "cwtchEventBus"
        }
        val workRequest: WorkRequest = OneTimeWorkRequestBuilder<FlwtchWorker>().setInputData(data).addTag(tag).build()
        WorkManager.getInstance(this).enqueue(workRequest)
        if (call.method == "Start") {
            val eventbus_chan = MethodChannel(flutterEngine?.dartExecutor?.binaryMessenger, CWTCH_EVENTBUS)
            WorkManager.getInstance(applicationContext)
                    // requestId is the WorkRequest id
                    .getWorkInfosByTagLiveData("cwtchEventBus")
                    .observe(this, Observer<List<WorkInfo>> { listOfWorkInfo ->
                        if (listOfWorkInfo.isNullOrEmpty()) {
                            return@Observer
                        }

                        for (workInfo in listOfWorkInfo) {
                            if (workInfo != null) {
                                val progress = workInfo.progress
                                val eventType = progress.getString("EventType") ?: ""
                                val eventData = progress.getString("Data")
                                val output = progress.keyValueMap.toString()
                                try {
                                    if (eventType != "") {
                                        Log.i("MainActivity.kt", "got event $output $eventType $eventData")
                                        eventbus_chan.invokeMethod(eventType, eventData)
                                    }
                                } catch (e: Exception) {
                                    Log.i("MainActivity.kt", "event bus exception")
                                }
                            } else {
                                Log.i("MainActivity.kt", "got null workInfo")
                            }
                        }
                    })
        }
    }

// source: https://web.archive.org/web/20210203022531/https://stackoverflow.com/questions/41928803/how-to-parse-json-in-kotlin/50468095
// for reference:
//
//    class Response(json: String) : JSONObject(json) {
//        val type: String? = this.optString("type")
//        val data = this.optJSONArray("data")
//                ?.let { 0.until(it.length()).map { i -> it.optJSONObject(i) } } // returns an array of JSONObject
//                ?.map { Foo(it.toString()) } // transforms each JSONObject of the array into Foo
//    }
//
//    class Foo(json: String) : JSONObject(json) {
//        val id = this.optInt("id")
//        val title: String? = this.optString("title")
//    }
    class AppbusEvent(json: String) : JSONObject(json) {
        val EventType = this.optString("EventType")
        val EventID = this.optString("EventID")
        val Data = this.optString("Data")
    }
}
