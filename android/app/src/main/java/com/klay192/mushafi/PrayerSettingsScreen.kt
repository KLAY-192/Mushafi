package com.klay192.mushafi

import android.Manifest
import android.content.Context
import android.location.LocationManager
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.core.content.ContextCompat

private val PrayerGoldLight = Color(0xFFF4DDA9)
private val PrayerGold = Color(0xFFDCB870)
private val PrayerMuted = Color(0xFFA59D8F)
private val PrayerSurface = Color(0xFF171719)
private val PrayerBlack = Color(0xFF09090B)

private val PrayerNames = listOf(
    "fajr" to "الفجر",
    "dhuhr" to "الظهر",
    "asr" to "العصر",
    "maghrib" to "المغرب",
    "isha" to "العشاء"
)

@Composable
fun PrayerSettingsScreen(modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val prefs = remember { context.getSharedPreferences("mushafi_prayer_android", Context.MODE_PRIVATE) }
    var selectedCity by remember {
        mutableStateOf(PrayerCity.all.firstOrNull { it.name == prefs.getString("city", "مكة المكرمة") }
            ?: PrayerCity.all.first())
    }
    var adhanMode by remember { mutableStateOf(prefs.getBoolean("adhan_mode", false)) }
    var soundUri by remember { mutableStateOf(prefs.getString("sound_uri", null)) }
    var enabled by remember {
        mutableStateOf(prefs.getStringSet("enabled_prayers", PrayerNames.map { it.first }.toSet())
            ?.toSet() ?: PrayerNames.map { it.first }.toSet())
    }
    var cityMenu by remember { mutableStateOf(false) }
    var autoLocation by remember { mutableStateOf(prefs.getBoolean("auto_location", false)) }
    var status by remember { mutableStateOf("") }\n    var pendingTestDelay by remember { mutableIntStateOf(5) }

    val schedule = {
        PrayerAlarmScheduler.schedule(context, selectedCity, adhanMode, soundUri, enabled)
        status = "تم حفظ الإعدادات وجدولة تنبيهات الصلاة للأيام السبعة القادمة."
    }

    val notificationPermission = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted ->
        if (granted) schedule()
        else status = "اسمح لمصحفي بإرسال الإشعارات من إعدادات الجهاز."
    }

    val locationPermission = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { grants ->
        if (grants[Manifest.permission.ACCESS_FINE_LOCATION] == true || grants[Manifest.permission.ACCESS_COARSE_LOCATION] == true) {
            val manager = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
            try {
                val location = manager.getLastKnownLocation(LocationManager.NETWORK_PROVIDER) ?: manager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
                if (location != null) {
                    selectedCity = PrayerCity("موقعي الحالي", location.latitude, location.longitude)
                    schedule()
                } else status = "تعذر تحديد الموقع الآن. حاول مجددًا أو اختر مدينة يدويًا."
            } catch (_: SecurityException) { status = "تعذر الوصول إلى الموقع." }
        } else status = "لم تسمح بالوصول للموقع؛ يمكنك اختيار المدينة يدويًا."
    }

    LaunchedEffect(autoLocation) {
        prefs.edit().putBoolean("auto_location", autoLocation).apply()
        if (autoLocation) locationPermission.launch(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION))
    }


    val testNotificationPermission = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted ->
        if (granted) {
            PrayerAlarmScheduler.scheduleTest(context, adhanMode, soundUri, pendingTestDelay)
            status = "سيصل الإشعار التجريبي بعد ${pendingTestDelay} ثوانٍ."
        } else status = "اسمح لمصحفي بإرسال الإشعارات لتجربة التنبيه."
    }

    val requestTest: (Int) -> Unit = { seconds ->
        pendingTestDelay = seconds
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) testNotificationPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
        else {
            PrayerAlarmScheduler.scheduleTest(context, adhanMode, soundUri, seconds)
            status = "تم جدولة الإشعار التجريبي بعد ${seconds} ثوانٍ."
        }
    }

    val soundPicker = rememberLauncherForActivityResult(
        ActivityResultContracts.OpenDocument()
    ) { uri: Uri? ->
        if (uri != null) {
            try {
                context.contentResolver.takePersistableUriPermission(
                    uri, android.content.Intent.FLAG_GRANT_READ_URI_PERMISSION
                )
                soundUri = uri.toString()
                adhanMode = true
                status = "تم اختيار الصوت. اضغط حفظ وجدولة لتطبيقه."
            } catch (_: Exception) {
                status = "تعذر حفظ صلاحية الوصول للصوت. اختر الملف مرة أخرى."
            }
        }
    }

    Column(
        modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(18.dp),
        horizontalAlignment = Alignment.End,
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Text("مواقيت الصلاة", color = PrayerGoldLight, style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
        Text("تُحسب المواقيت على الجهاز بطريقة أم القرى، وتعمل الحسابات دون إنترنت.", color = PrayerMuted)

        OutlinedButton(onClick = { locationPermission.launch(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)) }) {
            Text("استخدم موقعي الحالي", color = PrayerGoldLight)
        }

        Row(verticalAlignment = Alignment.CenterVertically) {
            Text("تحديث موقعي تلقائيًا عند فتح صفحة الصلاة", color = Color.White, modifier = Modifier.weight(1f))
            Switch(checked = autoLocation, onCheckedChange = { autoLocation = it })
        }

        Card(colors = CardDefaults.cardColors(containerColor = PrayerSurface)) {
            Column(Modifier.fillMaxWidth().padding(16.dp), horizontalAlignment = Alignment.End) {
                Text("اختبار الإشعار", color = PrayerGold, fontWeight = FontWeight.Bold)
                Text("سيظهر إشعار تجريبي بعد المدة المحددة، باستخدام نوع الصوت المختار.", color = PrayerMuted)
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedButton(onClick = { requestTest(5) }, modifier = Modifier.weight(1f)) {
                        Text("تجربة بعد 5 ثوانٍ", color = PrayerGoldLight)
                    }
                    OutlinedButton(onClick = { requestTest(10) }, modifier = Modifier.weight(1f)) {
                        Text("تجربة بعد 10 ثوانٍ", color = PrayerGoldLight)
                    }
                }
            }
        }

        Card(colors = CardDefaults.cardColors(containerColor = PrayerSurface)) {
            Column(Modifier.fillMaxWidth().padding(16.dp), horizontalAlignment = Alignment.End) {
                Text("المدينة", color = PrayerGold, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(8.dp))
                Box {
                    OutlinedButton(onClick = { cityMenu = true }) {
                        Text(selectedCity.name, color = PrayerGoldLight)
                    }
                    DropdownMenu(expanded = cityMenu, onDismissRequest = { cityMenu = false }) {
                        PrayerCity.all.forEach { city ->
                            DropdownMenuItem(
                                text = { Text(city.name) },
                                onClick = { selectedCity = city; cityMenu = false }
                            )
                        }
                    }
                }
            }
        }

        Card(colors = CardDefaults.cardColors(containerColor = PrayerSurface)) {
            Column(Modifier.fillMaxWidth().padding(16.dp), horizontalAlignment = Alignment.End) {
                Text("نوع التنبيه", color = PrayerGold, fontWeight = FontWeight.Bold)
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("إشعار عادي", color = Color.White)
                    RadioButton(selected = !adhanMode, onClick = { adhanMode = false })
                }
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text("أذان بصوت أختاره", color = Color.White)
                    RadioButton(selected = adhanMode, onClick = { adhanMode = true })
                }
                if (adhanMode) {
                    Text(
                        if (soundUri == null) "لم يتم اختيار صوت بعد" else "تم اختيار ملف صوت مخصص",
                        color = PrayerMuted
                    )
                    OutlinedButton(onClick = { soundPicker.launch(arrayOf("audio/*")) }) {
                        Text("اختيار صوت من الجهاز", color = PrayerGoldLight)
                    }
                    Text(
                        "اختر ملفًا تملك حق استخدامه. يفضّل أن يكون قصيرًا بصيغة صوتية شائعة. قد تختلف طريقة تشغيل الصوت حسب إصدار أندرويد وإعدادات الإشعارات.",
                        color = PrayerMuted,
                        style = MaterialTheme.typography.bodySmall
                    )
                    Button(
                        onClick = {
                            if (soundUri == null) status = "اختر ملف الصوت أولًا."
                            else {
                                PrayerAlarmScheduler.scheduleTest(context, true, soundUri)
                                status = "تم جدولة تجربة الصوت بعد خمس ثوانٍ."
                            }
                        },
                        colors = ButtonDefaults.buttonColors(containerColor = PrayerGold, contentColor = PrayerBlack)
                    ) { Text("تجربة صوت الأذان") }
                }
            }
        }

        Card(colors = CardDefaults.cardColors(containerColor = PrayerSurface)) {
            Column(Modifier.fillMaxWidth().padding(16.dp), horizontalAlignment = Alignment.End) {
                Text("تفعيل التنبيه لكل صلاة", color = PrayerGold, fontWeight = FontWeight.Bold)
                PrayerNames.forEach { (id, name) ->
                    Row(Modifier.fillMaxWidth(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.End) {
                        Text(name, color = Color.White)
                        Spacer(Modifier.width(10.dp))
                        Switch(
                            checked = id in enabled,
                            onCheckedChange = { checked ->
                                enabled = if (checked) enabled + id else enabled - id
                            }
                        )
                    }
                }
            }
        }

        Button(
            onClick = {
                if (Build.VERSION.SDK_INT >= 33 &&
                    ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
                ) {
                    notificationPermission.launch(Manifest.permission.POST_NOTIFICATIONS)
                } else if (adhanMode && soundUri == null) {
                    status = "اختر صوت الأذان أولًا، أو اختر الإشعار العادي."
                } else schedule()
            },
            modifier = Modifier.fillMaxWidth(),
            colors = ButtonDefaults.buttonColors(containerColor = PrayerGold, contentColor = PrayerBlack)
        ) {
            Text("حفظ وجدولة تنبيهات الصلاة", fontWeight = FontWeight.Bold)
        }

        if (status.isNotBlank()) Text(status, color = PrayerGoldLight, modifier = Modifier.fillMaxWidth())

        Text(
            "ملاحظة: أندرويد قد يؤخر بعض التنبيهات حسب وضع توفير البطارية وإعدادات الشركة المصنّعة. تأكد من السماح بالإشعارات والصوت لمصحفي.",
            color = PrayerMuted,
            style = MaterialTheme.typography.bodySmall
        )
    }
}
