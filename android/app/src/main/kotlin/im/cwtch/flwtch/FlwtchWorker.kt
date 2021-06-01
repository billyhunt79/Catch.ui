package im.cwtch.flwtch

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.graphics.Color
import android.os.Build
import android.util.Log

import androidx.annotation.RequiresApi
import androidx.core.app.NotificationCompat
import androidx.work.CoroutineWorker
import androidx.work.Data
import androidx.work.ForegroundInfo
import androidx.work.WorkerParameters
import androidx.work.WorkManager

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.GlobalScope
import kotlinx.coroutines.launch

import org.json.JSONObject

import cwtch.Cwtch

class FlwtchWorker(context: Context, parameters: WorkerParameters) :
        CoroutineWorker(context, parameters) {
    private val CWTCH_EVENTBUS = "test.flutter.dev/eventBus"

    private val notificationManager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as
                    NotificationManager

    override suspend fun doWork(): Result {
        val method = inputData.getString(KEY_METHOD)
                ?: return Result.failure()
        val args = inputData.getString(KEY_ARGS)
                ?: return Result.failure()
        Log.i("FlwtchWorker.kt", "got call $method with args $args")
        // Mark the Worker as important
        val progress = "Trying to do a Flwtch"
        setForeground(createForegroundInfo(progress))
        handleCwtch(method, args)
        return Result.success()
    }

    private suspend fun handleCwtch(method: String, args: String) {
        var a = JSONObject(args);
        when (method) {
            "Start" -> {
                Log.i("FlwtchWorker.kt", "handleAppInfo Start")
                val appDir = (a.get("appDir") as? String) ?: "";
                val torPath = (a.get("torPath") as? String) ?: "tor";
                Log.i("FlwtchWorker.kt", "  appDir: '" + appDir + "' torPath: '" + torPath + "'")

                Cwtch.startCwtch(appDir, torPath)

                // infinite coroutine :)
                while(true) {
                    val evt = MainActivity.AppbusEvent(Cwtch.getAppBusEvent())
                    Log.i("FlwtchWorker.kt", "got appbusEvent: " + evt)
                    if (isStopped) {
                        Log.i("FlwtchWorker.kt", "COROUTINEWORKER DOT ISSTOPPED TRUE OH MY")
                    }
                    //todo: this elides evt.EventID which may be needed at some point?
                    val data = Data.Builder().putString("EventType", evt.EventType).putString("Data", evt.Data).build()
                    setProgress(data)
                    Thread.sleep(200)
                }
            }
            "SelectProfile" -> {
                val onion = (a.get("profile") as? String) ?: "";
                Cwtch.selectProfile(onion)
            }
            "CreateProfile" -> {
                val nick = (a.get("nick") as? String) ?: "";
                val pass = (a.get("pass") as? String) ?: "";
                Cwtch.createProfile(nick, pass)
            }
            "LoadProfiles" -> {
                val pass = (a.get("pass") as? String) ?: "";
                Cwtch.loadProfiles(pass)
            }
            "GetProfiles" -> Result.success(Data.Builder().putString("result", Cwtch.getProfiles()).build())
            // "ACNEvents" -> result.success(Cwtch.acnEvents())
            "ContactEvents" -> Result.success(Data.Builder().putString("result", Cwtch.contactEvents()).build())
            "NumMessages" -> {
                val profile = (a.get("profile") as? String) ?: "";
                val handle = (a.get("contact") as? String) ?: "";
                Result.success(Data.Builder().putLong("result", Cwtch.numMessages(profile, handle)).build())
            }
            "GetMessage" -> {
                //Log.i("MainActivivity.kt", (a.get("index")));

//                var args : HashMap<String, dynamic> = a.gets();
//                Log.i("FlwtchWorker.kt", args);


                val profile = (a.get("profile") as? String) ?: "";
                val handle = (a.get("contact") as? String) ?: "";
                val indexI = a.getInt("index") ?: 0;
                Log.i("FlwtchWorker.kt", "indexI = " + indexI)
                Result.success(Data.Builder().putString("result", Cwtch.getMessage(profile, handle, indexI.toLong())).build())
            }
            "GetMessages" -> {
                val profile = (a.get("profile") as? String) ?: "";
                val handle = (a.get("contact") as? String) ?: "";
                val start = (a.get("start") as? Long) ?: 0;
                val end = (a.get("end") as? Long) ?: 0;
                Result.success(Data.Builder().putString("result", Cwtch.getMessages(profile, handle, start, end)).build())
            }
            "AcceptContact" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val handle = (a.get("handle") as? String) ?: "";
                Cwtch.acceptContact(profile, handle);
            }
            "BlockContact" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val handle = (a.get("handle") as? String) ?: "";
                Cwtch.blockContact(profile, handle);
            }
            "DebugResetContact" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val handle = (a.get("handle") as? String) ?: "";
                Cwtch.debugResetContact(profile, handle);
            }
            "SendMessage" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val handle = (a.get("handle") as? String) ?: "";
                val message = (a.get("message") as? String) ?: "";
                Cwtch.sendMessage(profile, handle, message);
            }
            "SendInvitation" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val handle = (a.get("handle") as? String) ?: "";
                val target = (a.get("target") as? String) ?: "";
                Cwtch.sendInvitation(profile, handle, target);
            }
            "SendProfileEvent" -> {
                val onion = (a.get("onion") as? String) ?: "";
                val jsonEvent = (a.get("jsonEvent") as? String) ?: "";
                Cwtch.sendProfileEvent(onion, jsonEvent);
            }
            "SendAppEvent" -> {
                val jsonEvent = (a.get("jsonEvent") as? String) ?: "";
                Cwtch.sendAppEvent(jsonEvent);
            }
            "ResetTor" -> {
                Cwtch.resetTor();
            }
            "ImportBundle" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val bundle = (a.get("bundle") as? String) ?: "";
                Cwtch.importBundle(profile, bundle);
            }
            "SetGroupAttribute" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val groupHandle = (a.get("groupHandle") as? String) ?: "";
                val key = (a.get("key") as? String) ?: "";
                val value = (a.get("value") as? String) ?: "";
                Cwtch.setGroupAttribute(profile, groupHandle, key, value);
            }
            "CreateGroup" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val server = (a.get("server") as? String) ?: "";
                val groupName = (a.get("groupname") as? String) ?: "";
                Cwtch.createGroup(profile, server, groupName);
            }
            "LeaveGroup" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val groupHandle = (a.get("groupHandle") as? String) ?: "";
                Log.i("FlwtchWorker.kt", "LeaveGroup: need to recompile aar and uncomment this line")//todo
                //Cwtch.leaveGroup(profile, groupHandle);
            }
            "RejectInvite" -> {
                val profile = (a.get("ProfileOnion") as? String) ?: "";
                val groupHandle = (a.get("groupHandle") as? String) ?: "";
                Cwtch.rejectInvite(profile, groupHandle);
            }
            else -> Result.failure()
        }
    }

    private suspend fun launchCwtch(appDir: String, torPath: String) {
        Cwtch.startCwtch(appDir, torPath)
        // seperate coroutine to poll event bus and send to dart
        //Log.i("FlwtchWorker.kt", "got event chan: " + eventbus_chan + " launching corouting...")
        GlobalScope.launch(Dispatchers.IO)  {
            while(true) {
                val evt = AppbusEvent(Cwtch.getAppBusEvent())
                Log.i("FlwtchWorker.kt", "got appbusEvent: " + evt)
                launch(Dispatchers.Main) {
                    //todo: this elides evt.EventID which may be needed at some point?
                    val flutterEngine = FlutterEngine(applicationContext)
                    val eventbus_chan = MethodChannel(flutterEngine?.dartExecutor?.binaryMessenger, CWTCH_EVENTBUS)
                    eventbus_chan.invokeMethod(evt.EventType, evt.Data)
                }
            }
        }
    }

    // Creates an instance of ForegroundInfo which can be used to update the
    // ongoing notification.
    private fun createForegroundInfo(progress: String): ForegroundInfo {
        val id = "flwtch"
        val title = "Flwtch"
        val cancel = "Nevermind"//todo: translate
        // This PendingIntent can be used to cancel the worker
        val intent = WorkManager.getInstance(applicationContext)
                .createCancelPendingIntent(getId())

        val channelId =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    createNotificationChannel(id, id)
                } else {
                    // If earlier version channel ID is not used
                    // https://developer.android.com/reference/android/support/v4/app/NotificationCompat.Builder.html#NotificationCompat.Builder(android.content.Context)
                    ""
                }

        val notification = NotificationCompat.Builder(applicationContext, id)
                .setContentTitle(title)
                .setTicker(title)
                .setContentText(progress)
                .setSmallIcon(R.mipmap.knott)
                .setOngoing(true)
                // Add the cancel action to the notification which can
                // be used to cancel the worker
                .addAction(android.R.drawable.ic_delete, cancel, intent)
                .build()

        return ForegroundInfo(101, notification)
    }


    @RequiresApi(Build.VERSION_CODES.O)
    private fun createNotificationChannel(channelId: String, channelName: String): String{
        val chan = NotificationChannel(channelId,
                channelName, NotificationManager.IMPORTANCE_NONE)
        chan.lightColor = Color.MAGENTA
        chan.lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        notificationManager.createNotificationChannel(chan)
        return channelId
    }

    companion object {
        const val KEY_METHOD = "KEY_METHOD"
        const val KEY_ARGS = "KEY_ARGS"
    }

    class AppbusEvent(json: String) : JSONObject(json) {
        val EventType = this.optString("EventType")
        val EventID = this.optString("EventID")
        val Data = this.optString("Data")
    }
}
