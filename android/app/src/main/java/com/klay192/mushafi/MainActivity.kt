package com.klay192.mushafi

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.combinedClickable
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
                NavigationBarItem(selected = tab == "prayer", onClick = { tab = "prayer" }, icon = { Text("◷") }, label = { Text("الصلاة") })
            }
        }) { padding ->
            when (tab) {
                "quran" -> QuranScreen(verses, saved, { index ->
                    val updated = if (index in saved) saved - index else saved + index
                    saved = updated
                    preferences.edit().putStringSet("saved_verses", updated.map { it.toString() }.toSet()).apply()
                }, Modifier.padding(padding))
                "azkar" -> AzkarScreen(Modifier.padding(padding))
                "prayer" -> PrayerSettingsScreen(Modifier.padding(padding))
                else -> HomeScreen({ tab = "quran" }, { tab = "azkar" }, { tab = "prayer" }, Modifier.padding(padding))
            }
        }
    }
}

@Composable
private fun HomeScreen(onQuran: () -> Unit, onAzkar: () -> Unit, onPrayer: () -> Unit, modifier: Modifier = Modifier) {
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
        HomeTile("مواقيت الصلاة", "المواقيت وتنبيهات الأذان", "◷", onPrayer)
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

@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun QuranScreen(verses: List<String>, saved: Set<Int>, onToggle: (Int) -> Unit, modifier: Modifier = Modifier) {
    val paper = Color(0xFFF7F0DF)
    val ink = Color(0xFF242019)
    Column(modifier.fillMaxSize().background(Black)) {
        Text("القرآن الكريم", color = GoldLight, fontSize = 25.sp, fontWeight = FontWeight.Bold,
            modifier = Modifier.fillMaxWidth().padding(horizontal = 18.dp, vertical = 12.dp), textAlign = TextAlign.End)
        Text("آيات محفوظة: ${saved.size} • اضغط مرتين على الآية للحفظ", color = Muted,
            modifier = Modifier.align(Alignment.End).padding(horizontal = 18.dp, vertical = 4.dp), fontSize = 12.sp)
        LazyColumn(
            modifier = Modifier.fillMaxSize().padding(horizontal = 8.dp, vertical = 8.dp)
                .background(paper, RoundedCornerShape(10.dp)),
            contentPadding = PaddingValues(horizontal = 18.dp, vertical = 20.dp),
            verticalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            itemsIndexed(verses) { index, verse ->
                val isSaved = index in saved
                Text(
                    text = verse + "  ﴿" + (index + 1) + "﴾",
                    modifier = Modifier.fillMaxWidth()
                        .combinedClickable(onClick = {}, onDoubleClick = { onToggle(index) })
                        .background(if (isSaved) Color(0x223B7A55) else Color.Transparent)
                        .padding(vertical = 5.dp, horizontal = 2.dp),
                    color = if (isSaved) Color(0xFF276044) else ink,
                    fontSize = 23.sp,
                    lineHeight = 39.sp,
                    textAlign = TextAlign.Center
                )
            }
        }
    }
}

private data class DhikrItem(val id: String, val text: String, val repeat: Int)
private val dhikrGroups = linkedMapOf(
 "الصباح" to listOf(DhikrItem("m1","أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",1),DhikrItem("m2","اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور.",1),DhikrItem("m3","اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي؛ فإنه لا يغفر الذنوب إلا أنت.",1),DhikrItem("m4","رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.",3),DhikrItem("m5","بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.",3),DhikrItem("m6","اللهم إني أسألك العفو والعافية في الدنيا والآخرة.",1),DhikrItem("m7","اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت.",3),DhikrItem("m8","يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين.",1),DhikrItem("m9","سبحان الله وبحمده.",100)),
 "المساء" to listOf(DhikrItem("e1","أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",1),DhikrItem("e2","اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير.",1),DhikrItem("e3","اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي؛ فإنه لا يغفر الذنوب إلا أنت.",1),DhikrItem("e4","رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.",3),DhikrItem("e5","بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.",3),DhikrItem("e6","أعوذ بكلمات الله التامات من شر ما خلق.",3),DhikrItem("e7","اللهم إني أسألك العفو والعافية في الدنيا والآخرة.",1),DhikrItem("e8","سبحان الله وبحمده.",100)),
 "بعد الصلاة" to listOf(DhikrItem("a1","أستغفر الله.",3),DhikrItem("a2","اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام.",1),DhikrItem("a3","سبحان الله.",33),DhikrItem("a4","الحمد لله.",33),DhikrItem("a5","الله أكبر.",33),DhikrItem("a6","لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",1)),
 "النوم" to listOf(DhikrItem("s1","باسمك اللهم أموت وأحيا.",1),DhikrItem("s2","اللهم قني عذابك يوم تبعث عبادك.",3),DhikrItem("s3","سبحان الله.",33),DhikrItem("s4","الحمد لله.",33),DhikrItem("s5","الله أكبر.",34))
)
@Composable
private fun AzkarScreen(modifier: Modifier = Modifier) {
 val context = LocalContext.current
 val prefs = remember { context.getSharedPreferences("mushafi_azkar", android.content.Context.MODE_PRIVATE) }
 val today = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US).format(java.util.Date())
 if (prefs.getString("last_reset", "") != today) {
  dhikrGroups.values.flatten().forEach { prefs.edit().remove(it.id).apply() }
  prefs.edit().putString("last_reset", today).apply()
 }
 var group by remember { mutableStateOf("الصباح") }
 val list = dhikrGroups[group] ?: emptyList()
 var index by remember(group) { mutableIntStateOf(list.indexOfFirst { prefs.getInt(it.id,0) < it.repeat }.let { if (it < 0) list.size else it }) }
 var count by remember(group,index) { mutableIntStateOf(if(index < list.size) prefs.getInt(list[index].id,0) else 0) }
 val completed = list.count { prefs.getInt(it.id,0) >= it.repeat }
 val ratio = if(list.isEmpty()) 0f else completed.toFloat()/list.size
 Column(modifier.fillMaxSize().background(Black).padding(14.dp), horizontalAlignment=Alignment.End) {
  Row(Modifier.fillMaxWidth(), horizontalArrangement=Arrangement.SpaceBetween) {
   dhikrGroups.keys.forEach { name -> TextButton(onClick={group=name}) { Text(name,color=if(group==name) Gold else Muted) } }
  }
  Text("إنجاز المجموعة: " + (ratio*100).toInt() + "٪",color=Gold,fontWeight=FontWeight.Bold)
  LinearProgressIndicator(progress={ratio},modifier=Modifier.fillMaxWidth().padding(vertical=8.dp),color=Gold,trackColor=Surface)
  Text(completed.toString()+" من "+list.size+" أذكار مكتملة",color=Muted)
  if(index < list.size) {
   val item=list[index]
   Text("ذكر "+(index+1)+" من "+list.size,color=Muted,modifier=Modifier.padding(vertical=16.dp))
   Spacer(Modifier.weight(1f))
   Card(Modifier.fillMaxWidth(),colors=CardDefaults.cardColors(containerColor=Surface),shape=RoundedCornerShape(24.dp)) {
    Text(item.text,Modifier.fillMaxWidth().padding(24.dp),color=GoldLight,fontSize=24.sp,lineHeight=38.sp,textAlign=TextAlign.Center)
   }
   Spacer(Modifier.weight(1f))
   Button(onClick={
    val next=count+1
    count=next
    prefs.edit().putInt(item.id,next).apply()
    if(next>=item.repeat) { index=(index+1).coerceAtMost(list.size); count=if(index<list.size) prefs.getInt(list[index].id,0) else 0 }
   },enabled=count<item.repeat,colors=ButtonDefaults.buttonColors(containerColor=Gold,contentColor=Black),modifier=Modifier.fillMaxWidth().height(68.dp),shape=RoundedCornerShape(18.dp)) {
    Column(horizontalAlignment=Alignment.CenterHorizontally) {
     Text("اضغط للتسبيح",fontWeight=FontWeight.Bold)
     Text(count.toString()+" / "+item.repeat,fontSize=20.sp)
    }
   }
  } else {
   Spacer(Modifier.weight(1f))
   Text("أتممت أذكار "+group,color=GoldLight,fontSize=25.sp,fontWeight=FontWeight.Bold)
   Text("بارك الله في ذكرك وتقبّل منك • ١٠٠٪",color=Gold)
   TextButton(onClick={list.forEach{prefs.edit().remove(it.id).apply()};index=0;count=0}) { Text("إعادة المجموعة",color=Gold) }
   Spacer(Modifier.weight(1f))
  }
  if(index>0) OutlinedButton(onClick={index=(index-1).coerceAtLeast(0);count=prefs.getInt(list[index].id,0)},modifier=Modifier.fillMaxWidth(),colors=ButtonDefaults.outlinedButtonColors(contentColor=Gold)) { Text("الذكر السابق") }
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
