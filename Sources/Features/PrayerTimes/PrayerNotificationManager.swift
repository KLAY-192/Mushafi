import Foundation
import UserNotifications
import Adhan

enum PrayerNotificationManager {
    private static let prefix = "mushafi.prayer."

    static func requestPermission() async throws {
        let center = UNUserNotificationCenter.current()
        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        guard granted else { throw NotificationError.permissionDenied }
    }

    static func refreshIfAuthorized(latitude: Double, longitude: Double) async {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        guard settings.authorizationStatus == .authorized ||
              settings.authorizationStatus == .provisional else { return }
        do {
            try await scheduleUpcoming(latitude: latitude, longitude: longitude, daysAhead: 12)
        } catch {
            // Keep the app usable if iOS temporarily rejects a notification request.
        }
    }

    static func scheduleTestNotification() async throws {
        try await requestPermission()
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["mushafi.test.notification"])
        let content = UNMutableNotificationContent()
        content.title = "مصحفي — اختبار الإشعارات"
        content.body = "رائع! إشعارات مصحفي تعمل على هذا الجهاز."
        content.sound = .default
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "mushafi.test.notification",
            content: content,
            trigger: trigger
        )
        try await center.add(request)
    }

    static func scheduleTestAdhanSound() async throws {
        try await requestPermission()
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["mushafi.test.adhan"])
        let content = UNMutableNotificationContent()
        content.title = "مصحفي — تجربة صوت الأذان"
        content.body = "هذا اختبار للصوت الذي اخترته."
        content.sound = customAdhanSound()
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(identifier: "mushafi.test.adhan", content: content, trigger: trigger)
        try await center.add(request)
    }

    static func scheduleDailyReminders(azkarEnabled: Bool, tipsEnabled: Bool) async throws {
        try await requestPermission()
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let oldIDs = pending.map(\.identifier).filter { $0.hasPrefix("mushafi.daily.") }
        center.removePendingNotificationRequests(withIdentifiers: oldIDs)

        let calendar = Calendar.current
        let now = Date()
        let tips = [
            "ابدأ يومك بذكر الله، ولو بالقليل.",
            "حافظ على الصلاة في وقتها، فهي من أحب الأعمال.",
            "اقرأ اليوم ولو صفحة من القرآن الكريم.",
            "أكثر من الاستغفار والصلاة على النبي ﷺ.",
            "برّ والديك وأحسن إلى من حولك.",
            "اجعل لك وردًا ثابتًا من أذكار الصباح والمساء.",
            "تذكّر شكر الله على نعمه في يومك."
        ]

        for offset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: offset, to: now) else { continue }

            if azkarEnabled {
                for (hour, minute, title, body) in [
                    (7, 0, "حان وقت أذكار الصباح", "ابدأ يومك بذكر الله."),
                    (17, 0, "حان وقت أذكار المساء", "لا تنس أذكار المساء.")
                ] {
                    guard let date = calendar.date(bySettingHour: hour, minute: minute, second: 0, of: day),
                          date > now else { continue }
                    let content = UNMutableNotificationContent()
                    content.title = title
                    content.body = body
                    content.sound = .default
                    let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
                    let request = UNNotificationRequest(
                        identifier: "mushafi.daily.azkar.\(offset).\(hour)",
                        content: content,
                        trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                    )
                    try await center.add(request)
                }
            }

            if tipsEnabled,
               let date = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day),
               date > now {
                let content = UNMutableNotificationContent()
                content.title = "نصيحة اليوم من مصحفي"
                content.body = tips[offset]
                content.sound = .default
                let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
                let request = UNNotificationRequest(
                    identifier: "mushafi.daily.tip.\(offset)",
                    content: content,
                    trigger: UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                )
                try await center.add(request)
            }
        }
    }

    static func scheduleUpcoming(latitude: Double, longitude: Double, daysAhead: Int = 7) async throws {
        try await requestPermission()
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let oldIDs = pending.map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: oldIDs)

        let defaults = UserDefaults.standard
        let alertMode = defaults.string(forKey: "mushafi.prayer.alertMode") ?? "normal"
        let soundName = customAdhanSound()

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let now = Date()
        // Leave room under iOS pending-notification limits for Azkar and daily tips.
        let safeDays = min(max(daysAhead, 1), 7)

        for dayOffset in 0..<safeDays {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: now),
                  let prayers = PrayerTimesCalculator.calculate(
                    latitude: latitude,
                    longitude: longitude,
                    on: day
                  ) else { continue }

            for prayer in prayers where prayer.date > now && isPrayerEnabled(prayer.id, defaults: defaults) {
                let content = UNMutableNotificationContent()
                content.title = "حان الآن وقت صلاة \(prayer.title)"
                content.body = "مصحفي • حيّ على الصلاة"
                content.sound = alertMode == "adhan" ? soundName : .default
                content.categoryIdentifier = "MUSHAFI_PRAYER"
                content.interruptionLevel = .active

                let components = calendar.dateComponents(
                    [.year, .month, .day, .hour, .minute],
                    from: prayer.date
                )
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let dayKey = calendar.startOfDay(for: prayer.date).timeIntervalSince1970
                let identifier = "\(prefix)\(prayer.id).\(Int(dayKey))"
                let request = UNNotificationRequest(
                    identifier: identifier,
                    content: content,
                    trigger: trigger
                )
                try await center.add(request)
            }
        }
    }

    private static func isPrayerEnabled(_ prayerID: String, defaults: UserDefaults) -> Bool {
        let key = "mushafi.prayer.enabled.\(prayerID)"
        // Existing installations default to all five prayers enabled.
        guard defaults.object(forKey: key) != nil else { return true }
        return defaults.bool(forKey: key)
    }

    private static func customAdhanSound() -> UNNotificationSound {
        let file = UserDefaults.standard.string(forKey: "mushafi.prayer.customSoundFile") ?? ""
        guard !file.isEmpty else { return .default }
        let soundsDirectory = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Sounds", isDirectory: true)
        let soundURL = soundsDirectory.appendingPathComponent(file)
        guard FileManager.default.fileExists(atPath: soundURL.path) else { return .default }
        return UNNotificationSound(named: UNNotificationSoundName(rawValue: file))
    }

    enum NotificationError: LocalizedError {
        case permissionDenied
        var errorDescription: String? {
            "لم يتم السماح بالإشعارات. فعّل إشعارات مصحفي من إعدادات الآيفون."
        }
    }
}
