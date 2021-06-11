package im.cwtch.flwtch

import android.app.*
import android.content.Context
import android.content.Context.ACTIVITY_SERVICE
import android.content.Intent
import android.graphics.BitmapFactory
import android.graphics.Color
import android.os.Build
import android.util.Log
import androidx.annotation.RequiresApi
import androidx.core.app.NotificationCompat
import androidx.localbroadcastmanager.content.LocalBroadcastManager
import androidx.work.*
import cwtch.Cwtch
import io.flutter.FlutterInjector
import org.json.JSONObject


class FlwtchWorker(context: Context, parameters: WorkerParameters) :
        CoroutineWorker(context, parameters) {
    private val CWTCH_EVENTBUS = "test.flutter.dev/eventBus"

    private val notificationManager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as
                    NotificationManager

    private var notificationID: MutableMap<String, Int> = mutableMapOf()
    private var notificationIDnext: Int = 1;

    override suspend fun doWork(): Result {
        val method = inputData.getString(KEY_METHOD)
                ?: return Result.failure()
        val args = inputData.getString(KEY_ARGS)
                ?: return Result.failure()
        Log.i("FlwtchWorker.kt", "got call $method with args $args")
        // Mark the Worker as important
        val progress = "Trying to do a Flwtch"
        setForeground(createForegroundInfo(progress))
        return handleCwtch(method, args)
    }

    private fun getNotificationID(profile: String, contact: String): Int {
        val k = "$profile $contact"
        if (!notificationID.containsKey(k)) {
            notificationID[k] = notificationIDnext++
        }
        return notificationID[k] ?: -1
    }

    private suspend fun handleCwtch(method: String, args: String): Result {
        val a = JSONObject(args);
        when (method) {
            "Start" -> {
                Log.i("FlwtchWorker.kt", "handleAppInfo Start")
                val appDir = (a.get("appDir") as? String) ?: ""
                val torPath = (a.get("torPath") as? String) ?: "tor"
                Log.i("FlwtchWorker.kt", "appDir: '$appDir' torPath: '$torPath'")

                if (Cwtch.startCwtch(appDir, torPath) != 0.toByte()) return Result.failure()

                // infinite coroutine :)
                while(true) {
                    val evt = MainActivity.AppbusEvent(Cwtch.getAppBusEvent())
                    //Log.i("FlwtchWorker.kt", "got appbusEvent: " + evt)
                    if (isStopped) {
                        Log.i("FlwtchWorker.kt", "COROUTINEWORKER DOT ISSTOPPED TRUE OH MY")
                    }

                    if (evt.EventType == "NewMessageFromPeer") {
                        val data = JSONObject(evt.Data)

//                        val appProcesses: List<ActivityManager.RunningAppProcessInfo> = (applicationContext.getSystemService(ACTIVITY_SERVICE) as ActivityManager).runningAppProcesses
//                        for (appProcess in appProcesses) {
//                            if (appProcess.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND) {
//                                Log.i("Foreground App", appProcess.processName)
//                            }
//                        }
                        val channelId =
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                createMessageNotificationChannel(data.getString("RemotePeer"), data.getString("RemotePeer"))
                            } else {
                                // If earlier version channel ID is not used
                                // https://developer.android.com/reference/android/support/v4/app/NotificationCompat.Builder.html#NotificationCompat.Builder(android.content.Context)
                                ""
                            }

                        val loader = FlutterInjector.instance().flutterLoader()
                        val key = loader.getLookupKeyForAsset("assets/"+data.getString("Picture"))//"assets/profiles/001-centaur.png")
                        val fh = applicationContext.assets.open(key)

                        val clickIntent = Intent(applicationContext, MainActivity::class.java).also { intent ->
                            intent.setAction(Intent.ACTION_RUN)//("im.cwtch.flwtch.broadcast.SERVICE_EVENT_BUS")
                            //intent.setClassName("im.cwtch.flwtch", "MainActivity")
                            intent.putExtra("EventType", "NotificationClicked")
                            intent.putExtra("ProfileOnion", data.getString("ProfileOnion"))
                            intent.putExtra("RemotePeer", data.getString("RemotePeer"))
                        }

                        val newNotification = NotificationCompat.Builder(applicationContext, channelId)
                            .setContentTitle(data.getString("Nick"))
                            .setContentText("New message")
                            .setLargeIcon(BitmapFactory.decodeStream(fh))
                            .setSmallIcon(R.mipmap.knott)
                            .setContentIntent(PendingIntent.getActivity(applicationContext, 1, clickIntent, PendingIntent.FLAG_UPDATE_CURRENT))
                            .setAutoCancel(true)
                            .build()
                        notificationManager.notify(getNotificationID(data.getString("ProfileOnion"), data.getString("RemotePeer")), newNotification)
                    }
                    //todo: this elides evt.EventID which may be needed at some point?
//                    val data = Data.Builder()
//                            .putString("EventType", evt.EventType)
//                            .putString("Data", evt.Data)
//                            .putString("EventID", evt.EventID)
//                            .build()
                    //setProgress(data)//progress can only hold a single undelivered value so it's possible for observers to miss rapidfire updates
                    //Thread.sleep(200)//this is a kludge to make it mostly-work until a proper channel is implemented
                    Intent().also { intent ->
                        intent.setAction("im.cwtch.flwtch.broadcast.SERVICE_EVENT_BUS")
                        intent.putExtra("EventType", evt.EventType)
                        intent.putExtra("Data", evt.Data)
                        intent.putExtra("EventID", evt.EventID)
                        LocalBroadcastManager.getInstance(applicationContext).sendBroadcast(intent)
                    }
                }
            }
            "ReconnectCwtchForeground" -> {
                Cwtch.reconnectCwtchForeground()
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
                return Result.success(Data.Builder().putLong("result", Cwtch.numMessages(profile, handle)).build())
            }
            "GetMessage" -> {
                //Log.i("MainActivivity.kt", (a.get("index")));

//                var args : HashMap<String, dynamic> = a.gets();
//                Log.i("FlwtchWorker.kt", args);


                val profile = (a.get("profile") as? String) ?: "";
                val handle = (a.get("contact") as? String) ?: "";
                val indexI = a.getInt("index") ?: 0;
                Log.i("FlwtchWorker.kt", "indexI = " + indexI)
                return Result.success(Data.Builder().putString("result", Cwtch.getMessage(profile, handle, indexI.toLong())).build())
            }
            "GetMessages" -> {
                val profile = (a.get("profile") as? String) ?: "";
                val handle = (a.get("contact") as? String) ?: "";
                val start = (a.get("start") as? Long) ?: 0;
                val end = (a.get("end") as? Long) ?: 0;
                return Result.success(Data.Builder().putString("result", Cwtch.getMessages(profile, handle, start, end)).build())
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
            else -> return Result.failure()
        }
        return Result.success()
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


    @RequiresApi(Build.VERSION_CODES.O)
    private fun createMessageNotificationChannel(channelId: String, channelName: String): String{
        val chan = NotificationChannel(channelId,
                channelName, NotificationManager.IMPORTANCE_HIGH)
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
