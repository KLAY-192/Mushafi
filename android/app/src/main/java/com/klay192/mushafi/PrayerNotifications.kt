package com.klay192.mushafi

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.batoulapps.adhan.CalculationMethod
import com.batoulapps.adhan.Coordinates
import com.batoulapps.adhan.data.DateComponents
import com.batoulapps.adhan.PrayerTimes
import java.util.Calendar
import java.util.Date

data class PrayerCity(val name: String, val latitude: Double, val longitude: Double) {
    override fun toString(): String = name
    companion object {
        val all = listOf(
            PrayerCity("مكة المكرمة", 21.3891, 39.8579),
            PrayerCity("المدينة المنورة", 24.5247, 39.5692),
            PrayerCity("الرياض", 24.7136, 46.6753),
            PrayerCity("جدة", 21.4858, 39.1925),
            PrayerCity("الطائف", 21.2703, 40.4158),
            PrayerCity("الدمام", 26.4207, 50.0888),
            PrayerCity("الخبر", 26.2172, 50.1971),
            PrayerCity("أبها", 18.2164, 42.5053),
            PrayerCity("تبوك", 28.3838, 36.5550),
            PrayerCity("بريدة", 26.3260, 43.9750),
            PrayerCity("حائل", 27.5114, 41.7208),
            PrayerCity("جازان", 16.8892, 42.5511)
        )
    }
}

object PrayerAlarmScheduler {
    private const val PREFS = "mushafi_prayer_android"
    private const val PREFIX = "mushafi.prayer."
    private const val EXTRA_CHANNEL = "channel_id"
    private const val EXTRA_TITLE = "prayer_title"
    private const val EXTRA_BODY = "prayer_body"

    fun schedule(context: Context, city: PrayerCity, adhanMode: Boolean, soundUri: String?, enabled: Set<String>) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        prefs.edit()
            .putString("city", city.name)
            .putFloat("latitude", city.latitude.toFloat())
            .putFloat("longitude", city.longitude.toFloat())
            .putBoolean("adhan_mode", adhanMode)
            .putString("sound_uri", soundUri.orEmpty())
            .putStringSet("enabled_prayers", enabled)
            .apply()

        val channelId = channelId(adhanMode, soundUri)
        createChannel(context, channelId, adhanMode, soundUri)
        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val now = System.currentTimeMillis()
        val coordinates = Coordinates(city.latitude, city.longitude)
        val parameters = CalculationMethod.UMM_AL_QURA.getParameters()
        val calendar = Calendar.getInstance()

        repeat(7) { offset ->
            calendar.timeInMillis = now
            calendar.add(Calendar.DAY_OF_YEAR, offset)
            val date = DateComponents(calendar.get(Calendar.YEAR), calendar.get(Calendar.MONTH) + 1, calendar.get(Calendar.DAY_OF_MONTH))
            val times = PrayerTimes(coordinates, date, parameters)
            val entries = listOf(
                Triple("fajr", "الفجر", times.fajr),
                Triple("dhuhr", "الظهر", times.dhuhr),
                Triple("asr", "العصر", times.asr),
                Triple("maghrib", "المغرب", times.maghrib),
                Triple("isha", "العشاء", times.isha)
            )
            entries.filter { it.first in enabled && it.third.time > now }.forEach { (id, title, time) ->
                val requestCode = (id + "_" + calendar.get(Calendar.YEAR) + "_" +
                    calendar.get(Calendar.DAY_OF_YEAR)).hashCode()
                val intent = Intent(context, PrayerAlarmReceiver::class.java).apply {
                    action = "$PREFIX$id"
                    putExtra(EXTRA_CHANNEL, channelId)
                    putExtra(EXTRA_TITLE, "حان الآن وقت صلاة $title")
                    putExtra(EXTRA_BODY, "مصحفي • حيّ على الصلاة")
                }
                val pending = PendingIntent.getBroadcast(
                    context, requestCode, intent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                try {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && alarmManager.canScheduleExactAlarms()) {
                        alarmManager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time.time, pending)
                    } else {
                        alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time.time, pending)
                    }
                } catch (_: SecurityException) {
                    alarmManager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time.time, pending)
                }
            }
        }
    }

    fun scheduleTest(context: Context, adhanMode: Boolean, soundUri: String?, delaySeconds: Int = 5) {
        val channelId = channelId(adhanMode, soundUri)
        createChannel(context, channelId, adhanMode, soundUri)
        val intent = Intent(context, PrayerAlarmReceiver::class.java).apply {
            action = "mushafi.prayer.test"
            putExtra(EXTRA_CHANNEL, channelId)
            putExtra(EXTRA_TITLE, "مصحفي — تجربة صوت الأذان")
            putExtra(EXTRA_BODY, "هذا اختبار للصوت الذي اخترته.")
        }
        val pending = PendingIntent.getBroadcast(
            context, 87001, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val alarms = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {\n            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, System.currentTimeMillis() + delaySeconds.coerceIn(5, 10) * 1000L, pending)\n        } else {\n            alarms.set(AlarmManager.RTC_WAKEUP, System.currentTimeMillis() + delaySeconds.coerceIn(5, 10) * 1000L, pending)\n        }
    }

    fun rescheduleSaved(context: Context) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val cityName = prefs.getString("city", null) ?: return
        val lat = prefs.getFloat("latitude", Float.NaN).toDouble()
        val lon = prefs.getFloat("longitude", Float.NaN).toDouble()
        val city = if (lat.isFinite() && lon.isFinite()) PrayerCity(cityName, lat, lon)
            else PrayerCity.all.firstOrNull { it.name == cityName } ?: return
        val enabled = prefs.getStringSet("enabled_prayers", setOf("fajr", "dhuhr", "asr", "maghrib", "isha"))
            ?: setOf("fajr", "dhuhr", "asr", "maghrib", "isha")
        schedule(context, city, prefs.getBoolean("adhan_mode", false), prefs.getString("sound_uri", null), enabled)
    }

    private fun channelId(adhanMode: Boolean, soundUri: String?): String {
        val signature = if (adhanMode) (soundUri ?: "default").hashCode().toUInt().toString(16) else "normal"
        return "mushafi_prayer_$signature"
    }

    private fun createChannel(context: Context, id: String, adhanMode: Boolean, soundUri: String?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (manager.getNotificationChannel(id) == null) {
                val channel = NotificationChannel(
                    id,
                    if (adhanMode) "تنبيهات الأذان بالصوت المختار" else "تنبيهات مواقيت الصلاة",
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = "تنبيهات أوقات الصلاة من تطبيق مصحفي"
                    setSound(
                        if (adhanMode && !soundUri.isNullOrBlank()) Uri.parse(soundUri) else RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION),
                        AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_NOTIFICATION).build()
                    )
                }
                manager.createNotificationChannel(channel)
            }
        }
    }
}

class PrayerAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            PrayerAlarmScheduler.rescheduleSaved(context)
            return
        }
        val channel = intent.getStringExtra("channel_id") ?: return
        val title = intent.getStringExtra("prayer_title") ?: "تنبيه من مصحفي"
        val body = intent.getStringExtra("prayer_body") ?: "حان وقت الصلاة"
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return
        val notification = NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.mushafi_app_icon)
            .setContentTitle(title)
            .setContentText(body)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .build()
        try {
            NotificationManagerCompat.from(context).notify(intent.action.hashCode(), notification)
        } catch (_: SecurityException) { }
    }
}

class PrayerBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED ||
            intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            PrayerAlarmScheduler.rescheduleSaved(context)
        }
    }
}
