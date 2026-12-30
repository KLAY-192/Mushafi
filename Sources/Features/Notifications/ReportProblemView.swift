import SwiftUI
import UIKit

struct ReportProblemView: View {
    @State private var category = "مشكلة تقنية"
    @State private var details = ""

    private let categories = ["مشكلة تقنية", "مشكلة في عرض القرآن", "مواقيت الصلاة", "الإشعارات", "اقتراح أو تحسين", "أخرى"]

    private var reportText: String {
        """
        بلاغ عن مشكلة في تطبيق مصحفي
        النوع: \(category)
        التفاصيل:
        \(details.trimmingCharacters(in: .whitespacesAndNewlines))
        الجهاز: \(UIDevice.current.model)
        إصدار النظام: \(UIDevice.current.systemVersion)
        """
    }

    var body: some View {
        Form {
            Section("نوع البلاغ") {
                Picker("التصنيف", selection: $category) {
                    ForEach(categories, id: \.self) { Text($0).tag($0) }
                }
            }
            Section("وصف المشكلة") {
                TextEditor(text: $details).frame(minHeight: 150)
                Text("اذكر ما حدث والخطوات التي سبقت المشكلة.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section {
                ShareLink(item: reportText) {
                    Label("مشاركة البلاغ", systemImage: "paperplane.fill").frame(maxWidth: .infinity)
                }
                .disabled(details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            } footer: {
                Text("سيُفتح لك خيار مشاركة البلاغ عبر البريد أو أي تطبيق متاح على جهازك.")
            }
        }
        .navigationTitle("الإبلاغ عن مشكلة")
        .environment(\.layoutDirection, .rightToLeft)
    }
}
