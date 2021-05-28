package im.cwtch.flwtch

import SplashView
import androidx.annotation.NonNull
import android.content.pm.PackageManager
import android.os.Bundle
import android.os.Looper
import android.util.Log

import androidx.work.Data
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.WorkRequest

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
        when (call.method) {
            "Start" -> {
                Log.i("MainActivity.kt", "handleAppInfo Start")
                val appDir = (call.argument("appDir") as? String) ?: "";
                val torPath = (call.argument("torPath") as? String) ?: "tor";
                Log.i("MainActivity.kt", "  appDir: '" + appDir + "' torPath: '" + torPath + "'")

                //Cwtch.startCwtch(appDir, torPath)// todo
                val data: Data = Data.Builder().putString(FlwtchWorker.KEY_APP_DIR, appDir).putString(FlwtchWorker.KEY_TOR_PATH, torPath).build()
                val uploadWorkRequest: WorkRequest = OneTimeWorkRequestBuilder<FlwtchWorker>().setInputData(data).build()
                WorkManager.getInstance(this).enqueue(uploadWorkRequest)

                // seperate coroutine to poll event bus and send to dart
//                val eventbus_chan = MethodChannel(flutterEngine?.dartExecutor?.binaryMessenger, CWTCH_EVENTBUS)
//                Log.i("MainActivity.kt", "got event chan: " + eventbus_chan + " launching corouting...")
//                GlobalScope.launch(Dispatchers.IO)  {
//                    while(true) {
//                        val evt = AppbusEvent(Cwtch.getAppBusEvent())
//                        Log.i("MainActivity.kt", "got appbusEvent: " + evt)
//                        launch(Dispatchers.Main) {
//                            //todo: this elides evt.EventID which may be needed at some point?
//                            eventbus_chan.invokeMethod(evt.EventType, evt.Data)
//                       }
//                    }
//                }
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
            "AcceptContact" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val handle = (call.argument("handle") as? String) ?: "";
                Cwtch.acceptContact(profile, handle);
            }
            "BlockContact" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val handle = (call.argument("handle") as? String) ?: "";
                Cwtch.blockContact(profile, handle);
            }
            "DebugResetContact" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val handle = (call.argument("handle") as? String) ?: "";
                Cwtch.debugResetContact(profile, handle);
            }
            "SendMessage" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val handle = (call.argument("handle") as? String) ?: "";
                val message = (call.argument("message") as? String) ?: "";
                Cwtch.sendMessage(profile, handle, message);
            }
            "SendInvitation" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val handle = (call.argument("handle") as? String) ?: "";
                val target = (call.argument("target") as? String) ?: "";
                Cwtch.sendInvitation(profile, handle, target);
            }
            "SendProfileEvent" -> {
                val onion = (call.argument("onion") as? String) ?: "";
                val jsonEvent = (call.argument("jsonEvent") as? String) ?: "";
                Cwtch.sendProfileEvent(onion, jsonEvent);
            }
            "SendAppEvent" -> {
                val jsonEvent = (call.argument("jsonEvent") as? String) ?: "";
                Cwtch.sendAppEvent(jsonEvent);
            }
            "ResetTor" -> {
                Cwtch.resetTor();
            }
            "ImportBundle" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val bundle = (call.argument("bundle") as? String) ?: "";
                Cwtch.importBundle(profile, bundle);
            }
            "SetGroupAttribute" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val groupHandle = (call.argument("groupHandle") as? String) ?: "";
                val key = (call.argument("key") as? String) ?: "";
                val value = (call.argument("value") as? String) ?: "";
                Cwtch.setGroupAttribute(profile, groupHandle, key, value);
            }
            "CreateGroup" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val server = (call.argument("server") as? String) ?: "";
                val groupName = (call.argument("groupname") as? String) ?: "";
                Cwtch.createGroup(profile, server, groupName);
            }
            "LeaveGroup" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val groupHandle = (call.argument("groupHandle") as? String) ?: "";
                Cwtch.leaveGroup(profile, groupHandle);
            }
            "RejectInvite" -> {
                val profile = (call.argument("ProfileOnion") as? String) ?: "";
                val groupHandle = (call.argument("groupHandle") as? String) ?: "";
                Cwtch.rejectInvite(profile, groupHandle);
            }
            else -> result.notImplemented()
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
