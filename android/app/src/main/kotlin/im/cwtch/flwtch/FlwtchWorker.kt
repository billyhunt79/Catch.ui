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
        val appDir = inputData.getString(KEY_APP_DIR)
                ?: return Result.failure()
        val torPath = inputData.getString(KEY_TOR_PATH)
                ?: return Result.failure()
        // Mark the Worker as important
        val progress = "Trying to do a Flwtch"
        setForeground(createForegroundInfo(progress))
        download(appDir, torPath)
        return Result.success()
    }

    private suspend fun download(appDir: String, torPath: String) {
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
        chan.lightColor = Color.BLUE
        chan.lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        notificationManager.createNotificationChannel(chan)
        return channelId
    }

    companion object {
        const val KEY_APP_DIR = "KEY_APP_DIR"
        const val KEY_TOR_PATH = "KEY_TOR_PATH"
    }

    class AppbusEvent(json: String) : JSONObject(json) {
        val EventType = this.optString("EventType")
        val EventID = this.optString("EventID")
        val Data = this.optString("Data")
    }
}
