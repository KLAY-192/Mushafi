package com.klay192.mushafi

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.Build
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.outlined.LocationOn
import androidx.compose.material.icons.outlined.MenuBook
import androidx.compose.material.icons.outlined.NotificationsActive
import androidx.compose.material.icons.outlined.SelfImprovement
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.core.content.ContextCompat
import com.batoulapps.adhan.CalculationMethod
import com.batoulapps.adhan.Coordinates
import com.batoulapps.adhan.PrayerTimes
import com.batoulapps.adhan.data.DateComponents
import kotlinx.coroutines.delay
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.concurrent.Executor

private val MushafiBg = Color(0xFF08090B)
private val MushafiPanel = Color(0xFF141619)
private val MushafiGold = Color(0xFFD7B56D)
private val MushafiGoldBright = Color(0xFFF0D99C)
private val MushafiText = Color(0xFFF7F4ED)
private val MushafiSecondary = Color(0xFF9B9DA3)
private val MushafiLine = Color(0xFF292C31)

private data class DashboardPrayer(val id: String, val title: String, val time: Date)

@Composable
fun MushafiHomeDashboard(onQuran: () -> Unit, onAzkar: () -> Unit, onPrayer: () -> Unit, modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("mushafi_prayer_android", Context.MODE_PRIVATE) }
    var now by remember { mutableLongStateOf(System.currentTimeMillis()) }
    var cityName by remember { mutableStateOf(prefs.getString("city", "جدة") ?: "جدة") }
    var latitude by remember { mutableDoubleStateOf(prefs.getFloat("latitude", Float.NaN).toDouble()) }
    var longitude by remember { mutableDoubleStateOf(prefs.getFloat("longitude", Float.NaN).toDouble()) }
    var locationStatus by remember { mutableStateOf("") }

    val applyLocation: (Location?) -> Unit = { location ->
        if (location != null) {
            cityName = "موقعك الحالي"
            latitude = location.latitude
            longitude = location.longitude
            prefs.edit().putString("city", cityName).putFloat("latitude", latitude.toFloat())
                .putFloat("longitude", longitude.toFloat()).putBoolean("auto_location", true).apply()
            PrayerAlarmScheduler.rescheduleSaved(context)
            locationStatus = "تم تحديث المواقيت حسب موقعك"
        } else locationStatus = "تعذر تحديد موقعك الآن؛ تحقق من تشغيل الموقع."
    }

    val locationPermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { grants ->
        if (grants[Manifest.permission.ACCESS_FINE_LOCATION] == true || grants[Manifest.permission.ACCESS_COARSE_LOCATION] == true) {
            refreshMushafiLocation(context, applyLocation)
        } else locationStatus = "فعّل إذن الموقع لتحديث المواقيت تلقائياً."
    }

    LaunchedEffect(Unit) {
        while (true) { now = System.currentTimeMillis(); delay(30_000) }
    }
    LaunchedEffect(Unit) {
        if (prefs.getBoolean("auto_location", false) &&
            (ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED ||
             ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED)
        ) refreshMushafiLocation(context, applyLocation)
    }

    val city = remember(cityName, latitude, longitude) {
        if (latitude.isFinite() && longitude.isFinite()) PrayerCity(cityName, latitude, longitude)
        else PrayerCity.all.firstOrNull { it.name == cityName } ?: PrayerCity.all.firstOrNull { it.name == "جدة" }!!
    }
    val cal = Calendar.getInstance().apply { timeInMillis = now }
    val prayers = remember(cal.get(Calendar.YEAR), cal.get(Calendar.DAY_OF_YEAR), city) {
        val date = DateComponents(cal.get(Calendar.YEAR), cal.get(Calendar.MONTH) + 1, cal.get(Calendar.DAY_OF_MONTH))
        val times = PrayerTimes(Coordinates(city.latitude, city.longitude), date, CalculationMethod.UMM_AL_QURA.getParameters())
        listOf(DashboardPrayer("fajr", "الفجر", times.fajr), DashboardPrayer("dhuhr", "الظهر", times.dhuhr),
            DashboardPrayer("asr", "العصر", times.asr), DashboardPrayer("maghrib", "المغرب", times.maghrib),
            DashboardPrayer("isha", "العشاء", times.isha))
    }
    val next = prayers.firstOrNull { it.time.time > now } ?: run {
        val tomorrow = Calendar.getInstance().apply { timeInMillis = now; add(Calendar.DAY_OF_YEAR, 1) }
        val date = DateComponents(tomorrow.get(Calendar.YEAR), tomorrow.get(Calendar.MONTH) + 1, tomorrow.get(Calendar.DAY_OF_MONTH))
        DashboardPrayer("fajr", "الفجر", PrayerTimes(Coordinates(city.latitude, city.longitude), date, CalculationMethod.UMM_AL_QURA.getParameters()).fajr)
    }
    val seconds = (next.time.time - now).coerceAtLeast(0L) / 1000L
    val countdown = String.format(Locale.US, "%02d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
    val timeFormat = remember { SimpleDateFormat("hh:mm", Locale("ar")) }
    val dateFormat = remember { SimpleDateFormat("EEEE، d MMMM", Locale("ar")) }

    LazyColumn(
        modifier = modifier.fillMaxSize().background(Brush.verticalGradient(listOf(Color(0xFF101216), MushafiBg, MushafiBg))),
        contentPadding = PaddingValues(start = 18.dp, end = 18.dp, top = 20.dp, bottom = 28.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp)
    ) {
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Surface(onClick = onPrayer, color = MushafiPanel, shape = CircleShape, border = BorderStroke(1.dp, MushafiLine)) {
                    Icon(Icons.Outlined.NotificationsActive, contentDescription = "الإعدادات والتنبيهات", tint = MushafiGold, modifier = Modifier.padding(12.dp).size(21.dp))
                }
                Spacer(Modifier.weight(1f))
                Column(horizontalAlignment = Alignment.End) {
                    Text("مصحفي", color = MushafiGoldBright, fontSize = 29.sp, fontWeight = FontWeight.Bold)
                    Text("مساحة يومية للقرآن والسكينة", color = MushafiSecondary, fontSize = 12.sp)
                }
            }
        }
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text(dateFormat.format(Date(now)), color = MushafiSecondary, fontSize = 12.sp)
                Spacer(Modifier.weight(1f))
                Surface(onClick = { locationPermission.launch(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)) },
                    color = MushafiPanel, shape = RoundedCornerShape(50), border = BorderStroke(1.dp, MushafiLine)) {
                    Row(Modifier.padding(horizontal = 12.dp, vertical = 8.dp), verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Outlined.LocationOn, contentDescription = null, tint = MushafiGold, modifier = Modifier.size(16.dp))
                        Spacer(Modifier.width(5.dp))
                        Text(cityName, color = MushafiText, fontSize = 12.sp)
                    }
                }
            }
        }
        item {
            Surface(Modifier.fillMaxWidth(), shape = RoundedCornerShape(26.dp), color = Color.Transparent,
                border = BorderStroke(1.dp, MushafiGold.copy(alpha = 0.42f))) {
                Box(Modifier.background(Brush.linearGradient(listOf(Color(0xFF292216), Color(0xFF171719), Color(0xFF101114))))) {
                    Column(Modifier.fillMaxWidth().padding(22.dp), horizontalAlignment = Alignment.End) {
                        Text("الصلاة القادمة", color = MushafiGold, fontSize = 13.sp, fontWeight = FontWeight.SemiBold)
                        Spacer(Modifier.height(8.dp))
                        Text(next.title, color = MushafiText, fontSize = 32.sp, fontWeight = FontWeight.Bold)
                        Text("موعد الأذان  ${timeFormat.format(next.time)}", color = MushafiSecondary, fontSize = 13.sp)
                        Spacer(Modifier.height(15.dp))
                        Text(countdown, color = MushafiGoldBright, fontSize = 37.sp, fontWeight = FontWeight.Light, letterSpacing = 2.sp)
                        Text("الوقت المتبقي", color = MushafiSecondary, fontSize = 11.sp)
                    }
                }
            }
        }
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text("تتحدث المواقيت تلقائياً", color = MushafiSecondary, fontSize = 11.sp)
                Spacer(Modifier.weight(1f))
                Text("مواقيت اليوم", color = MushafiText, fontSize = 18.sp, fontWeight = FontWeight.Bold)
            }
        }
        item {
            Surface(color = MushafiPanel, shape = RoundedCornerShape(22.dp), border = BorderStroke(1.dp, MushafiLine)) {
                Column(Modifier.fillMaxWidth().padding(horizontal = 15.dp, vertical = 5.dp)) {
                    prayers.forEachIndexed { index, prayer ->
                        val active = prayer.id == next.id && next.time == prayer.time
                        Row(Modifier.fillMaxWidth().padding(vertical = 13.dp), verticalAlignment = Alignment.CenterVertically) {
                            Text(timeFormat.format(prayer.time), color = if (active) MushafiGoldBright else MushafiSecondary, fontSize = 14.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Normal)
                            Spacer(Modifier.weight(1f))
                            Text(prayer.title, color = if (active) MushafiGoldBright else MushafiText, fontSize = 15.sp, fontWeight = if (active) FontWeight.Bold else FontWeight.Medium)
                            Spacer(Modifier.width(11.dp))
                            Box(Modifier.size(8.dp).background(if (active) MushafiGold else MushafiLine, CircleShape))
                        }
                        if (index != prayers.lastIndex) HorizontalDivider(color = MushafiLine, thickness = 0.7.dp)
                    }
                }
            }
        }
        item {
            Text("اختصاراتك", color = MushafiText, fontSize = 18.sp, fontWeight = FontWeight.Bold)
            Row(Modifier.fillMaxWidth().padding(top = 11.dp), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                ShortcutTile("القرآن الكريم", "أكمل وردك", Icons.Outlined.MenuBook, onQuran, Modifier.weight(1f))
                ShortcutTile("الأذكار", "أذكارك اليومية", Icons.Outlined.SelfImprovement, onAzkar, Modifier.weight(1f))
            }
        }
        if (locationStatus.isNotBlank()) item {
            Text(locationStatus, color = MushafiGoldBright, fontSize = 12.sp, modifier = Modifier.fillMaxWidth(), textAlign = TextAlign.End)
        }
        item {
            Surface(color = Color(0xFF171611), shape = RoundedCornerShape(20.dp), border = BorderStroke(1.dp, Color(0xFF4A3D22))) {
                Column(Modifier.fillMaxWidth().padding(17.dp), horizontalAlignment = Alignment.End) {
                    Text("آية اليوم", color = MushafiGold, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                    Spacer(Modifier.height(8.dp))
                    Text("﴿ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ ﴾", color = MushafiText, fontSize = 21.sp, textAlign = TextAlign.End, lineHeight = 34.sp)
                    Text("الرعد • ٢٨", color = MushafiSecondary, fontSize = 11.sp)
                }
            }
        }
    }
}

@Composable
private fun ShortcutTile(title: String, subtitle: String, icon: androidx.compose.ui.graphics.vector.ImageVector, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Surface(modifier = modifier.height(112.dp), onClick = onClick, color = MushafiPanel, shape = RoundedCornerShape(20.dp), border = BorderStroke(1.dp, MushafiLine)) {
        Column(Modifier.fillMaxSize().padding(15.dp), verticalArrangement = Arrangement.SpaceBetween, horizontalAlignment = Alignment.End) {
            Icon(icon, contentDescription = null, tint = MushafiGold, modifier = Modifier.size(25.dp))
            Column(horizontalAlignment = Alignment.End) {
                Text(title, color = MushafiText, fontWeight = FontWeight.SemiBold, fontSize = 14.sp)
                Text(subtitle, color = MushafiSecondary, fontSize = 11.sp)
            }
        }
    }
}

private fun refreshMushafiLocation(context: Context, onResult: (Location?) -> Unit) {
    val fine = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
    val coarse = ContextCompat.checkSelfPermission(context, Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
    if (!fine && !coarse) { onResult(null); return }
    val manager = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val provider = if (manager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) LocationManager.NETWORK_PROVIDER else LocationManager.GPS_PROVIDER
            manager.getCurrentLocation(provider, CancellationSignal(), Executor { command -> Handler(Looper.getMainLooper()).post(command) }, onResult)
        } else {
            val location = sequenceOf(LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER)
                .mapNotNull { provider -> try { manager.getLastKnownLocation(provider) } catch (_: SecurityException) { null } }
                .maxByOrNull { it.time }
            onResult(location)
        }
    } catch (_: SecurityException) { onResult(null) }
}
