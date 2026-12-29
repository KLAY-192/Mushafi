package com.klay192.mushafi

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.compose.ui.platform.LocalContext
import com.batoulapps.adhan.CalculationMethod
import com.batoulapps.adhan.Coordinates
import com.batoulapps.adhan.PrayerTimes
import com.batoulapps.adhan.data.DateComponents
import kotlinx.coroutines.delay
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

private val HomeBlack = Color(0xFF0B0B0D)
private val HomeCard = Color(0xFF151518)
private val HomeGold = Color(0xFFD4AF37)
private val HomeGoldLight = Color(0xFFE8CC79)
private val HomeMuted = Color(0xFFA5A5A5)

private data class HomePrayer(val id: String, val name: String, val time: Date)

@Composable
fun MushafiHomeDashboard(
    onQuran: () -> Unit,
    onAzkar: () -> Unit,
    onPrayer: () -> Unit,
    modifier: Modifier = Modifier
) {
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("mushafi_prayer_android", android.content.Context.MODE_PRIVATE) }
    var now by remember { mutableLongStateOf(System.currentTimeMillis()) }
    LaunchedEffect(Unit) {
        while (true) {
            now = System.currentTimeMillis()
            delay(1000)
        }
    }

    val cityName = prefs.getString("city", "مكة المكرمة") ?: "مكة المكرمة"
    val latitude = prefs.getFloat("latitude", Float.NaN).toDouble()
    val longitude = prefs.getFloat("longitude", Float.NaN).toDouble()
    val city = remember(cityName, latitude, longitude) {
        if (latitude.isFinite() && longitude.isFinite()) PrayerCity(cityName, latitude, longitude)
        else PrayerCity.all.firstOrNull { it.name == cityName } ?: PrayerCity.all.first()
    }
    val calendar = Calendar.getInstance().apply { timeInMillis = now }
    val today = remember(calendar.get(Calendar.YEAR), calendar.get(Calendar.DAY_OF_YEAR), city) {
        val date = DateComponents(calendar.get(Calendar.YEAR), calendar.get(Calendar.MONTH) + 1, calendar.get(Calendar.DAY_OF_MONTH))
        val calculated = PrayerTimes(Coordinates(city.latitude, city.longitude), date, CalculationMethod.UMM_AL_QURA.getParameters())
        listOf(
            HomePrayer("fajr", "الفجر", calculated.fajr),
            HomePrayer("dhuhr", "الظهر", calculated.dhuhr),
            HomePrayer("asr", "العصر", calculated.asr),
            HomePrayer("maghrib", "المغرب", calculated.maghrib),
            HomePrayer("isha", "العشاء", calculated.isha)
        )
    }
    val nextPrayer = today.firstOrNull { it.time.time > now } ?: run {
        val tomorrow = Calendar.getInstance().apply { timeInMillis = now; add(Calendar.DAY_OF_YEAR, 1) }
        val date = DateComponents(tomorrow.get(Calendar.YEAR), tomorrow.get(Calendar.MONTH) + 1, tomorrow.get(Calendar.DAY_OF_MONTH))
        val fajr = PrayerTimes(Coordinates(city.latitude, city.longitude), date, CalculationMethod.UMM_AL_QURA.getParameters()).fajr
        HomePrayer("fajr", "الفجر", fajr)
    }
    val remaining = (nextPrayer.time.time - now).coerceAtLeast(0L) / 1000L
    val countdown = String.format(Locale.US, "%02d:%02d:%02d", remaining / 3600, (remaining % 3600) / 60, remaining % 60)
    val timeFormat = remember { SimpleDateFormat("hh:mm", Locale("ar")) }
    val nextTime = remember(nextPrayer.time) { timeFormat.format(nextPrayer.time) }

    LazyColumn(
        modifier = modifier.fillMaxSize().background(HomeBlack),
        contentPadding = PaddingValues(start = 18.dp, end = 18.dp, top = 22.dp, bottom = 28.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp),
        horizontalAlignment = Alignment.End
    ) {
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text("۞", color = HomeGold, fontSize = 38.sp)
                Spacer(Modifier.width(12.dp))
                Column(Modifier.weight(1f), horizontalAlignment = Alignment.End) {
                    Text("مصحفي", color = HomeGoldLight, fontSize = 29.sp, fontWeight = FontWeight.Bold)
                    Text("رفيقك للقرآن والذكر والصلاة", color = HomeMuted, fontSize = 12.sp)
                }
            }
        }
        item {
            Surface(
                modifier = Modifier.fillMaxWidth(),
                color = HomeCard,
                shape = RoundedCornerShape(24.dp),
                border = androidx.compose.foundation.BorderStroke(1.dp, HomeGold.copy(alpha = 0.55f))
            ) {
                Column(
                    Modifier.fillMaxWidth().padding(20.dp),
                    horizontalAlignment = Alignment.End,
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Text("الصلاة القادمة", color = HomeGold, fontWeight = FontWeight.SemiBold)
                    Text(nextPrayer.name, color = Color.White, fontSize = 30.sp, fontWeight = FontWeight.Bold)
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Text(nextTime, color = HomeGoldLight, fontSize = 14.sp)
                        Spacer(Modifier.width(8.dp))
                        Text("موعدها", color = HomeMuted, fontSize = 12.sp)
                    }
                    Text(countdown, color = HomeGold, fontSize = 34.sp, fontWeight = FontWeight.Bold)
                    Text("المتبقي على أذان ${nextPrayer.name}", color = HomeMuted, fontSize = 12.sp)
                }
            }
        }
        item {
            Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically) {
                Text(city.name, color = HomeMuted, fontSize = 12.sp)
                Spacer(Modifier.weight(1f))
                Text("مواقيت الصلاة", color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Bold)
            }
        }
        item {
            Surface(color = HomeCard, shape = RoundedCornerShape(18.dp)) {
                Column(Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 4.dp)) {
                    today.forEachIndexed { index, prayer ->
                        val active = prayer.id == nextPrayer.id && nextPrayer.time.time < today.last().time.time + 24L * 60L * 60L * 1000L
                        Row(
                            Modifier.fillMaxWidth().padding(vertical = 11.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(timeFormat.format(prayer.time), color = if (active) HomeGoldLight else HomeMuted, fontSize = 14.sp)
                            Spacer(Modifier.weight(1f))
                            Text(prayer.name, color = if (active) HomeGoldLight else Color.White, fontWeight = if (active) FontWeight.Bold else FontWeight.Normal)
                            Spacer(Modifier.width(12.dp))
                            Text(if (active) "●" else "○", color = if (active) HomeGold else HomeMuted, fontSize = 12.sp)
                        }
                        if (index != today.lastIndex) HorizontalDivider(color = Color.White.copy(alpha = 0.07f), thickness = 0.5.dp)
                    }
                }
            }
        }
        item {
            Text("مساحتك اليومية", color = Color.White, fontSize = 18.sp, fontWeight = FontWeight.Bold, modifier = Modifier.fillMaxWidth())
        }
        item {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                QuickActionCard("الأذكار", "وردك اليومي", "✧", onAzkar, Modifier.weight(1f))
                QuickActionCard("القرآن الكريم", "تابع قراءتك", "۞", onQuran, Modifier.weight(1f))
            }
        }
        item {
            Surface(color = HomeCard, shape = RoundedCornerShape(18.dp), onClick = onPrayer) {
                Row(Modifier.fillMaxWidth().padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                    Text("‹", color = HomeGold, fontSize = 24.sp)
                    Spacer(Modifier.weight(1f))
                    Column(horizontalAlignment = Alignment.End) {
                        Text("إعدادات الصلاة والتنبيهات", color = Color.White, fontWeight = FontWeight.SemiBold)
                        Text("المدينة، صوت التنبيه، ومواعيد الإشعارات", color = HomeMuted, fontSize = 11.sp)
                    }
                    Spacer(Modifier.width(12.dp))
                    Text("◷", color = HomeGold, fontSize = 25.sp)
                }
            }
        }
        item {
            Surface(color = Color(0xFF191711), shape = RoundedCornerShape(18.dp)) {
                Column(Modifier.fillMaxWidth().padding(16.dp), horizontalAlignment = Alignment.End) {
                    Text("وقفة اليوم", color = HomeGold, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.height(6.dp))
                    Text("﴿ فَاذْكُرُونِي أَذْكُرْكُمْ ﴾", color = Color.White, fontSize = 23.sp, textAlign = TextAlign.End)
                    Text("البقرة • ١٥٢", color = HomeMuted, fontSize = 11.sp)
                }
            }
        }
    }
}

@Composable
private fun QuickActionCard(title: String, subtitle: String, symbol: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Surface(
        modifier = modifier.height(112.dp),
        color = HomeCard,
        shape = RoundedCornerShape(18.dp),
        border = androidx.compose.foundation.BorderStroke(0.7.dp, HomeGold.copy(alpha = 0.25f)),
        onClick = onClick
    ) {
        Column(Modifier.fillMaxSize().padding(14.dp), horizontalAlignment = Alignment.End, verticalArrangement = Arrangement.SpaceBetween) {
            Text(symbol, color = HomeGold, fontSize = 25.sp)
            Column(horizontalAlignment = Alignment.End) {
                Text(title, color = Color.White, fontWeight = FontWeight.SemiBold)
                Text(subtitle, color = HomeMuted, fontSize = 11.sp)
            }
        }
    }
}
