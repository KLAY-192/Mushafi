import SwiftUI

struct QuranReaderView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "book.closed")
                .font(.system(size: 42))
                .foregroundStyle(.secondary)
            Text("المصحف قيد التجهيز")
                .font(.title3.bold())
            Text("ستُضاف صفحات مصحف المدينة وقاعدة النص العثماني من المصدر الرسمي بعد التحقق من الملفات ومطابقتها.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 28)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .navigationTitle("قراءة القرآن")
        .environment(\.layoutDirection, .rightToLeft)
    }
}
