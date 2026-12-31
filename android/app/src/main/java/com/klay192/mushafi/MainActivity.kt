package com.klay192.mushafi

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.border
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
        setContent { MushafiApp() }
    }
}

@Composable
private fun MushafiApp() {
    var tab by remember { mutableStateOf("home") }
    val context = LocalContext.current
    val preferences = remember { context.getSharedPreferences("mushafi", android.content.Context.MODE_PRIVATE) }
    var saved by remember { mutableStateOf(preferences.getStringSet("saved_verses", emptySet())?.toSet() ?: emptySet()) }
    MaterialTheme(colorScheme = darkColorScheme(background = Black, surface = Surface, primary = Gold, onPrimary = Black, onBackground = Color.White, onSurface = Color.White)) {
        Scaffold(containerColor = Black, bottomBar = {
            NavigationBar(containerColor = Color(0xFF101114), contentColor = Gold, tonalElevation = 0.dp) {
                NavigationBarItem(selected = tab == "home", onClick = { tab = "home" }, icon = { Text("⌂") }, label = { Text("الرئيسية") }, colors = NavigationBarItemDefaults.colors(selectedIconColor = GoldLight, selectedTextColor = GoldLight, indicatorColor = Color(0xFF332A1B), unselectedIconColor = Muted, unselectedTextColor = Muted))
                NavigationBarItem(selected = tab == "quran", onClick = { tab = "quran" }, icon = { Text("۞") }, label = { Text("القرآن") }, colors = NavigationBarItemDefaults.colors(selectedIconColor = GoldLight, selectedTextColor = GoldLight, indicatorColor = Color(0xFF332A1B), unselectedIconColor = Muted, unselectedTextColor = Muted))
                NavigationBarItem(selected = tab == "azkar", onClick = { tab = "azkar" }, icon = { Text("✧") }, label = { Text("الأذكار") }, colors = NavigationBarItemDefaults.colors(selectedIconColor = GoldLight, selectedTextColor = GoldLight, indicatorColor = Color(0xFF332A1B), unselectedIconColor = Muted, unselectedTextColor = Muted))
                NavigationBarItem(selected = tab == "prayer", onClick = { tab = "prayer" }, icon = { Text("◷") }, label = { Text("الصلاة") }, colors = NavigationBarItemDefaults.colors(selectedIconColor = GoldLight, selectedTextColor = GoldLight, indicatorColor = Color(0xFF332A1B), unselectedIconColor = Muted, unselectedTextColor = Muted))
                NavigationBarItem(selected = tab == "report", onClick = { tab = "report" }, icon = { Text("!") }, label = { Text("بلاغ") }, colors = NavigationBarItemDefaults.colors(selectedIconColor = GoldLight, selectedTextColor = GoldLight, indicatorColor = Color(0xFF332A1B), unselectedIconColor = Muted, unselectedTextColor = Muted))
            }
        }) { padding ->
            when (tab) {
                "quran" -> QuranScreen(saved, { key ->
                    val updated = if (key in saved) saved - key else saved + key
                    saved = updated
                    preferences.edit().putStringSet("saved_verses", updated).apply()
                }, Modifier.padding(padding))
                "azkar" -> AzkarScreen(Modifier.padding(padding))
                "prayer" -> PrayerSettingsScreen(Modifier.padding(padding))
                "report" -> ReportProblemScreen(Modifier.padding(padding))
                else -> MushafiHomeDashboard({ tab = "quran" }, { tab = "azkar" }, { tab = "prayer" }, Modifier.padding(padding))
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

private val surahNames = listOf("الفاتحة","البقرة","آل عمران","النساء","المائدة","الأنعام","الأعراف","الأنفال","التوبة","يونس","هود","يوسف","الرعد","إبراهيم","الحجر","النحل","الإسراء","الكهف","مريم","طه","الأنبياء","الحج","المؤمنون","النور","الفرقان","الشعراء","النمل","القصص","العنكبوت","الروم","لقمان","السجدة","الأحزاب","سبأ","فاطر","يس","الصافات","ص","الزمر","غافر","فصلت","الشورى","الزخرف","الدخان","الجاثية","الأحقاف","محمد","الفتح","الحجرات","ق","الذاريات","الطور","النجم","القمر","الرحمن","الواقعة","الحديد","المجادلة","الحشر","الممتحنة","الصف","الجمعة","المنافقون","التغابن","الطلاق","التحريم","الملك","القلم","الحاقة","المعارج","نوح","الجن","المزمل","المدثر","القيامة","الإنسان","المرسلات","النبأ","النازعات","عبس","التكوير","الانفطار","المطففين","الانشقاق","البروج","الطارق","الأعلى","الغاشية","الفجر","البلد","الشمس","الليل","الضحى","الشرح","التين","العلق","القدر","البينة","الزلزلة","العاديات","القارعة","التكاثر","العصر","الهمزة","الفيل","قريش","الماعون","الكوثر","الكافرون","النصر","المسد","الإخلاص","الفلق","الناس")
private val surahCounts = listOf(7,286,200,176,120,165,206,75,129,109,123,111,43,52,99,128,111,110,98,135,112,78,118,64,77,227,93,88,69,60,34,30,73,54,45,83,182,88,75,85,54,53,89,59,37,35,38,29,18,45,60,49,62,55,78,96,29,22,24,13,14,11,11,18,12,12,30,52,52,44,28,28,20,56,40,31,50,40,46,42,29,19,36,25,22,17,19,26,30,20,15,21,11,8,8,19,5,8,8,11,11,8,3,9,5,4,7,3,6,3,5,4,5,6)
@OptIn(ExperimentalFoundationApi::class)
@Composable
private fun QuranScreen(saved:Set<String>, onToggle:(String)->Unit, modifier:Modifier=Modifier) {
 val context=LocalContext.current
 var chosen by remember { mutableIntStateOf(0) }
 var search by remember { mutableStateOf("") }
 var verses by remember { mutableStateOf<List<String>>(emptyList()) }
 var error by remember { mutableStateOf<String?>(null) }
 val silver=Color(0xFFC8C9CC)
 val silverSoft=Color(0xFF85888E)
 val ink=Color(0xFFF7F5F1)
 LaunchedEffect(chosen) { if(chosen>0) try {
  val path="quran/"+chosen.toString().padStart(3,'0')+".txt"
  val loaded=context.assets.open(path).bufferedReader(Charsets.UTF_8).useLines { it.filter(String::isNotBlank).toList() }
  check(loaded.size==surahCounts[chosen-1]); verses=loaded; error=null
 } catch(e:Exception) { verses=emptyList(); error="تعذر فتح سورة "+surahNames[chosen-1] } }
 Column(modifier.fillMaxSize().background(Black)) {
  Row(Modifier.fillMaxWidth().padding(horizontal=16.dp, vertical=12.dp),verticalAlignment=Alignment.CenterVertically) {
   if(chosen>0) TextButton(onClick={chosen=0}) { Text("السور",color=Gold) }
   Spacer(Modifier.weight(1f))
   Text(if(chosen==0) "القرآن الكريم" else "سورة "+surahNames[chosen-1],color=GoldLight,fontSize=23.sp,fontWeight=FontWeight.Bold)
  }
  if(chosen==0) {
   Text("١١٤ سورة • تعمل دون إنترنت",color=Muted,modifier=Modifier.align(Alignment.End).padding(horizontal=18.dp))
   OutlinedTextField(value=search,onValueChange={search=it},modifier=Modifier.fillMaxWidth().padding(horizontal=12.dp, vertical=8.dp),singleLine=true,placeholder={Text("ابحث عن سورة بالاسم أو الرقم")},leadingIcon={Text("⌕")},colors=OutlinedTextFieldDefaults.colors(focusedBorderColor=Gold,unfocusedBorderColor=Surface,focusedTextColor=Color.White,unfocusedTextColor=Color.White,focusedPlaceholderColor=Muted,unfocusedPlaceholderColor=Muted))
   val filtered=surahNames.mapIndexed { i,n -> i to n }.filter { (i,n) -> n.contains(search.trim(),ignoreCase=true) || (i+1).toString()==search.trim() }
   LazyColumn(Modifier.fillMaxSize(),contentPadding=PaddingValues(12.dp),verticalArrangement=Arrangement.spacedBy(6.dp)) {
    itemsIndexed(filtered) { _, pair ->
     val i=pair.first; val n=pair.second
     Card(Modifier.fillMaxWidth().clickable { chosen=i+1 },colors=CardDefaults.cardColors(containerColor=Surface)) {
      Row(Modifier.fillMaxWidth().padding(16.dp),verticalAlignment=Alignment.CenterVertically) {
       Text("${surahCounts[i]} آية",color=Muted,fontSize=12.sp); Spacer(Modifier.weight(1f))
       Column(horizontalAlignment=Alignment.End) { Text(n,color=GoldLight,fontSize=18.sp,fontWeight=FontWeight.SemiBold); Text("السورة ${i+1}",color=Muted,fontSize=11.sp) }
       Spacer(Modifier.width(12.dp)); Text((i+1).toString(),color=Gold,fontWeight=FontWeight.Bold)
      }
     }
    }
   }
  } else {
   Row(Modifier.fillMaxWidth().padding(horizontal=17.dp, vertical=3.dp),verticalAlignment=Alignment.CenterVertically) {
    Text("القرآن الكريم",color=silver,fontSize=12.sp)
    Spacer(Modifier.weight(1f))
    Text("سُورَةُ "+surahNames[chosen-1],color=Color.White,fontSize=15.sp,fontWeight=FontWeight.SemiBold)
   }
   Text("❖  ۞  ❖  ۞  ❖  ۞  ❖  ۞  ❖",color=silverSoft,fontSize=19.sp,modifier=Modifier.fillMaxWidth(),textAlign=TextAlign.Center)
   Box(Modifier.fillMaxSize().padding(horizontal=7.dp, vertical=3.dp).border(2.dp,silver,RoundedCornerShape(2.dp)).padding(3.dp).border(1.dp,silverSoft,RoundedCornerShape(1.dp))) {
    Column(Modifier.fillMaxSize().background(Color(0xFF050506)).padding(horizontal=12.dp, vertical=9.dp)) {
     Row(Modifier.fillMaxWidth(),verticalAlignment=Alignment.CenterVertically) {
      Text("الجزء",color=silver,fontSize=11.sp)
      Spacer(Modifier.weight(1f))
      Text("سُورَةُ "+surahNames[chosen-1],color=Color.White,fontSize=15.sp,fontWeight=FontWeight.Medium)
     }
     Text("❖ ❧ ❖ ❧ ❖ ❧ ❖ ❧ ❖",color=silverSoft,fontSize=16.sp,modifier=Modifier.fillMaxWidth(),textAlign=TextAlign.Center)
     if(error!=null) {
      Text(error!!,color=Color(0xFFFF7777),modifier=Modifier.padding(20.dp))
     } else if(verses.isEmpty()) {
      Box(Modifier.fillMaxSize(),contentAlignment=Alignment.Center) { CircularProgressIndicator(color=Gold) }
     } else {
      LazyColumn(Modifier.weight(1f).fillMaxWidth(),contentPadding=PaddingValues(horizontal=5.dp,vertical=9.dp),verticalArrangement=Arrangement.spacedBy(7.dp)) {
       itemsIndexed(verses) { i,v ->
        val key="$chosen:${i+1}"; val marked=key in saved
        Row(Modifier.fillMaxWidth().combinedClickable(onClick={},onDoubleClick={onToggle(key)}).background(if(marked) Color(0x223B7A55) else Color.Transparent).padding(vertical=3.dp),verticalAlignment=Alignment.CenterVertically,horizontalArrangement=Arrangement.Center) {
         Text(v,color=if(marked) Color(0xFFB9D9C5) else ink,fontSize=22.sp,lineHeight=39.sp,textAlign=TextAlign.Center)
         Spacer(Modifier.width(5.dp))
         Box(Modifier.size(27.dp).border(1.dp,silverSoft,RoundedCornerShape(50)),contentAlignment=Alignment.Center) {
          Text((i+1).toString(),color=silver,fontSize=10.sp)
         }
        }
       }
      }
     }
     Text("❖ ❧ ❖ ❧ ❖ ❧ ❖ ❧ ❖",color=silverSoft,fontSize=16.sp,modifier=Modifier.fillMaxWidth(),textAlign=TextAlign.Center)
     Text("مُصْحَفِي  •  ${saved.count { it.startsWith("$chosen:") }} آية محفوظة",color=silver,fontSize=11.sp,modifier=Modifier.fillMaxWidth().padding(top=4.dp),textAlign=TextAlign.Center)
    }
   }
  }
 }
}
private data class DhikrItem(val id: String, val text: String, val repeat: Int)
private val dhikrGroups = linkedMapOf(
 "الصباح" to listOf(DhikrItem("m1","أصبحنا وأصبح الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",1),DhikrItem("m2","اللهم بك أصبحنا، وبك أمسينا، وبك نحيا، وبك نموت، وإليك النشور.",1),DhikrItem("m3","اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي؛ فإنه لا يغفر الذنوب إلا أنت.",1),DhikrItem("m4","رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.",3),DhikrItem("m5","بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.",3),DhikrItem("m6","اللهم إني أسألك العفو والعافية في الدنيا والآخرة.",1),DhikrItem("m7","اللهم عافني في بدني، اللهم عافني في سمعي، اللهم عافني في بصري، لا إله إلا أنت.",3),DhikrItem("m8","يا حي يا قيوم برحمتك أستغيث، أصلح لي شأني كله، ولا تكلني إلى نفسي طرفة عين.",1),DhikrItem("m9","سبحان الله وبحمده.",100)),
 "المساء" to listOf(DhikrItem("e1","أمسينا وأمسى الملك لله، والحمد لله، لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",1),DhikrItem("e2","اللهم بك أمسينا، وبك أصبحنا، وبك نحيا، وبك نموت، وإليك المصير.",1),DhikrItem("e3","اللهم أنت ربي لا إله إلا أنت، خلقتني وأنا عبدك، وأنا على عهدك ووعدك ما استطعت، أعوذ بك من شر ما صنعت، أبوء لك بنعمتك علي، وأبوء بذنبي فاغفر لي؛ فإنه لا يغفر الذنوب إلا أنت.",1),DhikrItem("e4","رضيت بالله ربًا، وبالإسلام دينًا، وبمحمد ﷺ نبيًا.",3),DhikrItem("e5","بسم الله الذي لا يضر مع اسمه شيء في الأرض ولا في السماء وهو السميع العليم.",3),DhikrItem("e6","أعوذ بكلمات الله التامات من شر ما خلق.",3),DhikrItem("e7","اللهم إني أسألك العفو والعافية في الدنيا والآخرة.",1),DhikrItem("e8","سبحان الله وبحمده.",100)),
 "بعد الصلاة" to listOf(DhikrItem("a1","أستغفر الله.",3),DhikrItem("a2","اللهم أنت السلام ومنك السلام، تباركت يا ذا الجلال والإكرام.",1),DhikrItem("a3","سبحان الله.",33),DhikrItem("a4","الحمد لله.",33),DhikrItem("a5","الله أكبر.",33),DhikrItem("a6","لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.",1)),
 "النوم" to listOf(DhikrItem("s1","باسمك اللهم أموت وأحيا.",1),DhikrItem("s2","اللهم قني عذابك يوم تبعث عبادك.",3),DhikrItem("s3","سبحان الله.",33),DhikrItem("s4","الحمد لله.",33),DhikrItem("s5","الله أكبر.",34)),
 "الاستيقاظ" to listOf(DhikrItem("w1","الحمد لله الذي أحيانا بعدما أماتنا وإليه النشور.",1),DhikrItem("w2","لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير، سبحان الله، والحمد لله، ولا إله إلا الله، والله أكبر، ولا حول ولا قوة إلا بالله.",1)),
 "دخول الخلاء" to listOf(DhikrItem("b1","بسم الله، اللهم إني أعوذ بك من الخبث والخبائث.",1)),
 "الخروج من الخلاء" to listOf(DhikrItem("b2","غفرانك.",1)),
 "دخول المنزل" to listOf(DhikrItem("h1","بسم الله ولجنا، وبسم الله خرجنا، وعلى ربنا توكلنا.",1)),
 "الخروج من المنزل" to listOf(DhikrItem("h2","بسم الله، توكلت على الله، ولا حول ولا قوة إلا بالله.",1)),
 "المسجد" to listOf(DhikrItem("msh1","اللهم افتح لي أبواب رحمتك.",1),DhikrItem("msh2","بسم الله، والصلاة والسلام على رسول الله، اللهم إني أسألك من فضلك.",1)),
 "الطعام" to listOf(DhikrItem("f1","بسم الله.",1),DhikrItem("f2","الحمد لله الذي أطعمني هذا ورزقنيه من غير حول مني ولا قوة.",1)),
 "السفر" to listOf(DhikrItem("t1","الله أكبر، الله أكبر، الله أكبر، سبحان الذي سخر لنا هذا وما كنا له مقرنين وإنا إلى ربنا لمنقلبون.",1),DhikrItem("t2","اللهم إنا نسألك في سفرنا هذا البر والتقوى، ومن العمل ما ترضى.",1)),
 "الكرب" to listOf(DhikrItem("d1","لا إله إلا الله العظيم الحليم، لا إله إلا الله رب العرش العظيم، لا إله إلا الله رب السماوات ورب الأرض ورب العرش الكريم.",1),DhikrItem("d2","اللهم رحمتك أرجو، فلا تكلني إلى نفسي طرفة عين، وأصلح لي شأني كله، لا إله إلا أنت.",1)),
 "المطر" to listOf(DhikrItem("r1","اللهم صيبًا نافعًا.",1),DhikrItem("r2","مُطرنا بفضل الله ورحمته.",1))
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
