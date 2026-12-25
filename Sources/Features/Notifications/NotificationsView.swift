import SwiftUI

struct NotificationsView: View {
    @AppStorage("mushafi.notifications.azkar") private var azkarEnabled = false
    @AppStorage("mushafi.notifications.tips") private var tipsEnabled = false
    @State private var isSaving = false
    @State private var statusMessage: String?

    var body: some View {
        Form {
            Section("التنبيهات اليومية") {
                Toggle(isOn: $azkarEnabled) {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("تذكير الأذكار")
                        Text("الصباح 7:00 ص والمساء 5:00 م")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                Toggle(isOn: $tipsEnabled) {
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("نصيحة يومية")
                        Text("تذكير يومي بعمل صالح أو فائدة")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }
                Button {
                    Task { await savePreferences() }
                } label: {
                    HStack {
                        if isSaving { ProgressView() }
                        Text("حفظ وتفعيل التنبيهات")
                    }.frame(maxWidth: .infinity)
                }
                .disabled(isSaving)
            }

            Section("اختبار الإشعارات") {
                Button {
                    Task { await testNotification() }
                } label: {
                    Label("إرسال إشعار تجريبي بعد 5 ثوانٍ", systemImage: "bell.badge")
                        .frame(maxWidth: .infinity)
                }
            }

            if let statusMessage {
                Section("الحالة") {
                    Text(statusMessage).font(.footnote).foregroundStyle(.secondary)
                }
            }

            Section("معلومة") {
                Text("اسمح لمصحفي بإرسال الإشعارات عند ظهور طلب الإذن. سيظهر الاختبار بعد خمس ثوانٍ حتى إذا خرجت من التطبيق. لإظهار الإشعار على شاشة القفل، اقفل الشاشة يدويًا بعد بدء الاختبار. لا يستطيع التطبيق قفل الآيفون بنفسه.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("الإشعارات")
        .environment(\.layoutDirection, .rightToLeft)
    }

    @MainActor
    private func savePreferences() async {
        isSaving = true
        defer { isSaving = false }
        do {
            try await PrayerNotificationManager.scheduleDailyReminders(
                azkarEnabled: azkarEnabled,
                tipsEnabled: tipsEnabled
            )
            statusMessage = "تم حفظ جدول التنبيهات. تأكد من السماح بالإشعارات في إعدادات الآيفون."
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    @MainActor
    private func testNotification() async {
        do {
            try await PrayerNotificationManager.scheduleTestNotification()
            statusMessage = "تم جدولة إشعار الاختبار. انتظر خمس ثوانٍ، ويمكنك قفل الشاشة يدويًا."
        } catch {
            statusMessage = error.localizedDescription
        }
    }
}
