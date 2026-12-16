package com.wy.kaoyan.kaoyan_english_app

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.Calendar
import org.json.JSONObject

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wengu/notifications")
            .setMethodCallHandler { call, result ->
                val title = call.argument<String>("title") ?: "温故"
                val body = call.argument<String>("body") ?: ""
                when (call.method) {
                    "show" -> {
                        Notifier.show(this, title, body)
                        result.success(true)
                    }
                    "schedule" -> {
                        val id = call.argument<Int>("id") ?: 0
                        val minutes = call.argument<Int>("minutes") ?: 0
                        val skipToday = call.argument<Boolean>("skipToday") ?: false
                        Notifier.schedule(this, id, title, body, minutes, skipToday)
                        result.success(true)
                    }
                    "cancel" -> {
                        val id = call.argument<Int>("id") ?: 0
                        Notifier.cancel(this, id)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wengu/share")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "shareText" -> {
                        val text = call.argument<String>("text") ?: ""
                        try {
                            val send = Intent(Intent.ACTION_SEND).apply {
                                type = "text/plain"
                                putExtra(Intent.EXTRA_TEXT, text)
                            }
                            startActivity(Intent.createChooser(send, "分享温故"))
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("share", e.message, null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wengu/update")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // 用于在 split-per-abi 的安装包里挑对 CPU 架构。
                    "supportedAbis" -> result.success(Build.SUPPORTED_ABIS.toList())
                    "canInstall" -> result.success(
                        Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
                            packageManager.canRequestPackageInstalls()
                    )
                    "openInstallSettings" -> {
                        try {
                            startActivity(
                                Intent(
                                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                    Uri.parse("package:$packageName")
                                )
                            )
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("settings", e.message, null)
                        }
                    }
                    "install" -> {
                        val path = call.argument<String>("path")
                        if (path.isNullOrEmpty()) {
                            result.error("install", "缺少安装包路径", null)
                            return@setMethodCallHandler
                        }
                        try {
                            val apk = File(path)
                            if (!apk.exists()) {
                                result.error("install", "安装包不存在", null)
                                return@setMethodCallHandler
                            }
                            val uri = FileProvider.getUriForFile(
                                this,
                                "$packageName.fileprovider",
                                apk
                            )
                            val intent = Intent(Intent.ACTION_VIEW).apply {
                                setDataAndType(
                                    uri,
                                    "application/vnd.android.package-archive"
                                )
                                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (e: Exception) {
                            result.error("install", e.message ?: "无法打开安装器", null)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }
}

object Notifier {
    private const val CHANNEL_ID = "wengu_daily"
    private const val ALARM_PREFS = "wengu_alarms"

    private fun alarmPrefs(context: Context) =
        context.getSharedPreferences(ALARM_PREFS, Context.MODE_PRIVATE)

    private fun saveAlarm(
        context: Context,
        id: Int,
        title: String,
        body: String,
        minutes: Int
    ) {
        try {
            val data = JSONObject()
                .put("title", title)
                .put("body", body)
                .put("minutes", minutes)
            alarmPrefs(context).edit().putString("alarm_$id", data.toString()).apply()
        } catch (_: Exception) {}
    }

    private fun removeAlarm(context: Context, id: Int) {
        alarmPrefs(context).edit().remove("alarm_$id").apply()
    }

    fun restoreAll(context: Context) {
        val all = alarmPrefs(context).all
        for ((key, value) in all) {
            if (!key.startsWith("alarm_")) continue
            val id = key.removePrefix("alarm_").toIntOrNull() ?: continue
            try {
                val data = JSONObject(value.toString())
                schedule(
                    context,
                    id,
                    data.optString("title", "温故"),
                    data.optString("body", ""),
                    data.optInt("minutes", 0),
                    false
                )
            } catch (_: Exception) {}
        }
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager =
                context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (manager.getNotificationChannel(CHANNEL_ID) == null) {
                manager.createNotificationChannel(
                    NotificationChannel(CHANNEL_ID, "每日推送", NotificationManager.IMPORTANCE_DEFAULT)
                )
            }
        }
    }

    fun show(context: Context, title: String, body: String) {
        ensureChannel(context)
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pending = PendingIntent.getActivity(
            context,
            0,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            Notification.Builder(context)
        }
        builder.setSmallIcon(android.R.drawable.ic_popup_reminder)
            .setContentTitle(title)
            .setContentText(body)
            .setAutoCancel(true)
            .setContentIntent(pending)
        val manager =
            context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(System.currentTimeMillis().toInt(), builder.build())
    }

    /// 每天只安排下一次提醒；[skipToday] 为 true 时直接排到明天同一时间。
    fun schedule(
        context: Context,
        id: Int,
        title: String,
        body: String,
        minutes: Int,
        skipToday: Boolean = false
    ) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            putExtra("id", id)
            putExtra("title", title)
            putExtra("body", body)
            putExtra("minutes", minutes)
        }
        val pending = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val calendar = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, minutes / 60)
            set(Calendar.MINUTE, minutes % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (skipToday || timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, calendar.timeInMillis, pending)
        } else {
            alarm.set(AlarmManager.RTC_WAKEUP, calendar.timeInMillis, pending)
        }
        saveAlarm(context, id, title, body, minutes)
    }

    fun cancel(context: Context, id: Int) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java)
        val pending = PendingIntent.getBroadcast(
            context,
            id,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarm.cancel(pending)
        removeAlarm(context, id)
    }
}

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val title = intent.getStringExtra("title") ?: "温故"
        val body = intent.getStringExtra("body") ?: ""
        val id = intent.getIntExtra("id", 0)
        val minutes = intent.getIntExtra("minutes", 0)
        Notifier.show(context, title, body)
        // 响完后自动安排到明天；如果今天任务已完成，客户端会提前取消并改排明天。
        Notifier.schedule(context, id, title, body, minutes, skipToday = true)
    }
}

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            Notifier.restoreAll(context)
        }
    }
}
