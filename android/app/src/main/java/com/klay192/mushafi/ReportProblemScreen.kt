package com.klay192.mushafi

import android.content.Intent
import android.os.Build
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

@Composable
fun ReportProblemScreen(modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val categories = listOf("مشكلة تقنية", "مشكلة في عرض القرآن", "مواقيت الصلاة", "الإشعارات", "اقتراح أو تحسين", "أخرى")
    var category by remember { mutableStateOf(categories.first()) }
    var expanded by remember { mutableStateOf(false) }
    var details by remember { mutableStateOf("") }
    var status by remember { mutableStateOf<String?>(null) }

    Column(
        modifier = modifier.fillMaxSize().background(Color(0xFF09090B)).padding(20.dp),
        horizontalAlignment = Alignment.End,
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        Text("الإبلاغ عن مشكلة", color = Color(0xFFF4DDA9), fontSize = 26.sp, fontWeight = FontWeight.Bold)
        Text("ساعدنا على تحسين مصحفي بوصف المشكلة التي واجهتك.", color = Color(0xFFA59D8F), fontSize = 14.sp)
        Box {
            OutlinedButton(onClick = { expanded = true }, modifier = Modifier.fillMaxWidth()) {
                Text(category, color = Color(0xFFF4DDA9))
            }
            DropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                categories.forEach { item ->
                    DropdownMenuItem(text = { Text(item) }, onClick = { category = item; expanded = false })
                }
            }
        }
        OutlinedTextField(
            value = details,
            onValueChange = { details = it },
            modifier = Modifier.fillMaxWidth().heightIn(min = 170.dp),
            label = { Text("وصف المشكلة") },
            placeholder = { Text("اكتب ما حدث والخطوات التي سبقت المشكلة...") },
            minLines = 5,
            colors = OutlinedTextFieldDefaults.colors(
                focusedBorderColor = Color(0xFFDCB870),
                unfocusedBorderColor = Color(0xFF45413A),
                focusedTextColor = Color.White,
                unfocusedTextColor = Color.White
            )
        )
        Button(
            onClick = {
                val body = "بلاغ عن مشكلة في تطبيق مصحفي\nالنوع: $category\nالتفاصيل:\n${details.trim()}\nالجهاز: ${Build.MANUFACTURER} ${Build.MODEL}\nإصدار Android: ${Build.VERSION.RELEASE}"
                val intent = Intent(Intent.ACTION_SEND).apply {
                    type = "text/plain"
                    putExtra(Intent.EXTRA_SUBJECT, "بلاغ عن مشكلة في مصحفي")
                    putExtra(Intent.EXTRA_TEXT, body)
                }
                context.startActivity(Intent.createChooser(intent, "إرسال البلاغ عبر"))
                status = "اختر تطبيقاً لإرسال البلاغ."
            },
            enabled = details.isNotBlank(),
            modifier = Modifier.fillMaxWidth(),
            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFFDCB870), contentColor = Color(0xFF09090B)),
            shape = RoundedCornerShape(14.dp)
        ) {
            Text("مشاركة البلاغ", fontWeight = FontWeight.Bold)
        }
        status?.let { Text(it, color = Color(0xFFA59D8F), fontSize = 12.sp) }
        Text("ستتم مشاركة البلاغ من خلال تطبيق تختاره على جهازك.", color = Color(0xFFA59D8F), fontSize = 12.sp)
    }
}
