package com.wy.kaoyan.kaoyan_english_app

import android.Manifest
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ComponentName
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

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        if (Build.VERSION.SDK_INT >= 33 &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 1001)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "wengu/icon")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "set" -> {
                        val id = call.argument<String>("id") ?: ""
                        result.success(IconSwitcher.apply(this, id))
                    }
                    "current" -> result.success(IconSwitcher.current(this))
                    else -> result.notImplemented()
                }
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
                        Notifier.schedule(this, id, title, body, minutes)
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

object IconSwitcher {
    /**
     * Android 换桌面图标的唯一办法：manifest 里每个图标一个 activity-alias，
     * 运行时只让其中一个处于启用状态。别名单子由 id 推出来：wen_smile → IconWenSmile。
     */
    private fun aliasFor(pkg: String, id: String): String =
        "Icon" + id.split("_").joinToString("") { part ->
            part.replaceFirstChar { it.uppercase() }
        }.let { "$pkg.$it" }

    private fun allAliases(context: Context): List<ComponentName> {
        val pkg = context.packageName
        val info = context.packageManager.getPackageInfo(
            pkg,
            PackageManager.GET_ACTIVITIES or PackageManager.MATCH_DISABLED_COMPONENTS,
        )
        return info.activities.orEmpty()
            .map { it.name }
            .filter { it.startsWith("$pkg.Icon") }
            .map { ComponentName(pkg, it) }
    }

    fun apply(context: Context, id: String): Boolean {
        val target = aliasFor(context.packageName, id)
        val aliases = allAliases(context)
        if (aliases.none { it.className == target }) return false
        val pm = context.packageManager
        // 先打开目标，再关掉其他的：反过来会让桌面先闪一下「应用已移除」
        pm.setComponentEnabledSetting(
            ComponentName(context.packageName, target),
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        for (alias in aliases) {
            if (alias.className == target) continue
            pm.setComponentEnabledSetting(
                alias,
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
        return true
    }

    fun current(context: Context): String {
        val pm = context.packageManager
        val enabled = allAliases(context).firstOrNull {
            pm.getComponentEnabledSetting(it) ==
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
        } ?: return "wen_smile"
        val simple = enabled.className.substringAfterLast('.')
            .removePrefix("Icon")
        return simple.replace(Regex("([a-z])([A-Z])"), "$1_$2").lowercase()
    }
}

object Notifier {
    private const val CHANNEL_ID = "wengu_daily"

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

    fun schedule(context: Context, id: Int, title: String, body: String, minutes: Int) {
        val alarm = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            putExtra("title", title)
            putExtra("body", body)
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
            if (timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }
        alarm.setInexactRepeating(
            AlarmManager.RTC_WAKEUP,
            calendar.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            pending
        )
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
    }
}

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        Notifier.show(
            context,
            intent.getStringExtra("title") ?: "温故",
            intent.getStringExtra("body") ?: ""
        )
    }
}
