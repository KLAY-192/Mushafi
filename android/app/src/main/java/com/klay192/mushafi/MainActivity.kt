package com.klay192.mushafi

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

private val Black = Color(0xFF09090B)
private val Surface = Color(0xFF171719)
private val Gold = Color(0xFFDCB870)
private val GoldLight = Color(0xFFF4DDA9)
private val Muted = Color(0xFFA59D8F)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val verses = assets.open("quran/tanzil-uthmani-1.1.txt").bufferedReader().useLines {
            it.filter { line -> line.isNotBlank() && !line.startsWith("#") }.toList()
        }
        setContent { MushafiApp(verses) }
    }
}

@Composable
private fun MushafiApp(verses: List<String>) {
    var tab by remember { mutableStateOf("home") }
    val context = LocalContext.current
    val preferences = remember { context.getSharedPreferences("mushafi", android.content.Context.MODE_PRIVATE) }
    var saved by remember {
        mutableStateOf(preferences.getStringSet("saved_verses", emptySet())!!.mapNotNull { it.toIntOrNull() }.toSet())
    }
    MaterialTheme(colorScheme = darkColorScheme(background = Black, surface = Surface, primary = Gold, onPrimary = Black, onBackground = Color.White, onSurface = Color.White)) {
        Scaffold(containerColor = Black, bottomBar = {
            NavigationBar(containerColor = Surface) {
                NavigationBarItem(selected = tab == "home", onClick = { tab = "home" }, icon = { Text("⌂") }, label = { Text("الرئيسية") })
                NavigationBarItem(selected = tab == "quran", onClick = { tab = "quran" }, icon = { Text("۞") }, label = { Text("القرآن") })
                NavigationBarItem(selected = tab == "azkar", onClick = { tab = "azkar" }, icon = { Text("✧") }, label = { Text("الأذكار") })
            }
        }) { padding ->
            when (tab) {
                "quran" -> QuranScreen(verses, saved, { index ->
                    val updated = if (index in saved) saved - index else saved + index
                    saved = updated
                    preferences.edit().putStringSet("saved_verses", updated.map { it.toString() }.toSet()).apply()
                }, Modifier.padding(padding))
                "azkar" -> SimpleScreen("الأذكار", "أذكار الصباح والمساء وبعد الصلاة والنوم", Modifier.padding(padding))
                else -> HomeScreen({ tab = "quran" }, { tab = "azkar" }, Modifier.padding(padding))
            }
        }
    }
}

@Composable
private fun HomeScreen(onQuran: () -> Unit, onAzkar: () -> Unit, modifier: Modifier = Modifier) {
    Column(modifier.fillMaxSize().background(Black).padding(20.dp), horizontalAlignment = Alignment.End, verticalArrangement = Arrangement.spacedBy(18.dp)) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(horizontalAlignment = Alignment.End) {
                Text("مصحفي", color = GoldLight, fontSize = 32.sp, fontWeight = FontWeight.Bold)
                Text("سكينتك تبدأ بآية", color = Muted)
            }
            Spacer(Modifier.width(14.dp))
            Text("۞", color = Gold, fontSize = 42.sp)
        }
        Card(colors = CardDefaults.cardColors(containerColor = Surface), shape = RoundedCornerShape(24.dp)) {
            Column(Modifier.fillMaxWidth().padding(20.dp), horizontalAlignment = Alignment.End) {
                Text("وِردك اليوم", color = Gold, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(12.dp))
                Text("﴿ وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ ﴾", color = Color.White, fontSize = 23.sp, textAlign = TextAlign.End)
                Text("الحديد • ٤", color = Muted, fontSize = 12.sp)
            }
        }
        HomeTile("القرآن الكريم", "تصفح القرآن دون إنترنت", "۞", onQuran)
        HomeTile("الأذكار", "الصباح والمساء وبعد الصلاة والنوم", "✧", onAzkar)
        HomeTile("مواقيت الصلاة", "تضاف في المرحلة التالية", "◷", {})
    }
}

@Composable
private fun HomeTile(title: String, subtitle: String, symbol: String, action: () -> Unit) {
    Card(modifier = Modifier.fillMaxWidth().clickable(onClick = action), colors = CardDefaults.cardColors(containerColor = Surface), shape = RoundedCornerShape(20.dp)) {
        Row(Modifier.fillMaxWidth().padding(18.dp), verticalAlignment = Alignment.CenterVertically) {
            Text(symbol, color = Gold, fontSize = 26.sp)
            Spacer(Modifier.width(14.dp))
            Column(Modifier.weight(1f), horizontalAlignment = Alignment.End) {
                Text(title, color = Color.White, fontWeight = FontWeight.SemiBold)
                Text(subtitle, color = Muted, fontSize = 12.sp)
            }
        }
    }
}

@Composable
private fun QuranScreen(verses: List<String>, saved: Set<Int>, onToggle: (Int) -> Unit, modifier: Modifier = Modifier) {
    Column(modifier.fillMaxSize().background(Black)) {
        Text("القرآن الكريم", color = GoldLight, fontSize = 27.sp, fontWeight = FontWeight.Bold, modifier = Modifier.fillMaxWidth().padding(18.dp), textAlign = TextAlign.End)
        Text("آيات محفوظة: ${saved.size}", color = Muted, modifier = Modifier.align(Alignment.End).padding(horizontal = 18.dp))
        LazyColumn(contentPadding = PaddingValues(14.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            itemsIndexed(verses) { index, verse ->
                Card(colors = CardDefaults.cardColors(containerColor = Surface), shape = RoundedCornerShape(16.dp)) {
                    Column(Modifier.fillMaxWidth().padding(16.dp), horizontalAlignment = Alignment.End) {
                        Text(verse, color = Color.White, fontSize = 22.sp, lineHeight = 38.sp, textAlign = TextAlign.End)
                        TextButton(onClick = { onToggle(index) }) { Text(if (index in saved) "✓ محفوظة" else "علّمتها للحفظ", color = Gold) }
                    }
                }
            }
        }
    }
}

@Composable
private fun SimpleScreen(title: String, subtitle: String, modifier: Modifier = Modifier) {
    Column(modifier.fillMaxSize().background(Black).padding(24.dp), horizontalAlignment = Alignment.End) {
        Text(title, color = GoldLight, fontSize = 28.sp, fontWeight = FontWeight.Bold)
        Spacer(Modifier.height(12.dp))
        Text(subtitle, color = Muted)
    }
}
