import SwiftUI

struct QuranReaderView: View {
    var body: some View {
        ContentUnavailableView(
            "المصحف قيد التجهيز",
            systemImage: "book.closed",
            description: Text("ستُضاف صفحات مصحف المدينة وقاعدة النص العثماني من المصدر الرسمي بعد التحقق من الملفات ومطابقتها.")
        )
        .navigationTitle("قراءة القرآن")
        .environment(\.layoutDirection, .rightToLeft)
    }
}
