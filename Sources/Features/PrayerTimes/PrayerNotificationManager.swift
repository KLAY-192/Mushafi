import Foundation
import UserNotifications
import Adhan

enum PrayerNotificationManager {
    static func requestPermission() async throws {
        let center = UNUserNotificationCenter.current()
        let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
        if !granted {
            throw NotificationError.permissionDenied
        }
    }

    static func scheduleWeek(latitude: Double, longitude: Double) async throws {
        try await requestPermission()
        let center = UNUserNotificationCenter.current()
        let identifiers = (0..<7).flatMap { day in
            ["fajr", "dhuhr", "asr", "maghrib", "isha"].map { "\($0)-\(day)" }
        }
        center.removePendingNotificationRequests(withIdentifiers: identifiers)

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current

        for dayOffset in 0..<7 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: Date()),
                  let prayers = PrayerTimesCalculator.calculate(
                    latitude: latitude,
                    longitude: longitude,
                    on: day
                  ) else { continue }

            for prayer in prayers where prayer.date > Date() {
                let content = UNMutableNotificationContent()
                content.title = "حان وقت صلاة \(prayer.title)"
                content.body = "حيّ على الصلاة"
                content.sound = .default

                let components = calendar.dateComponents(
                    [.year, .month, .day, .hour, .minute],
                    from: prayer.date
                )
                let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
                let identifier = "\(prayer.id)-\(dayOffset)"
                let request = UNNotificationRequest(
                    identifier: identifier,
                    content: content,
                    trigger: trigger
                )
                try await center.add(request)
            }
        }
    }

    enum NotificationError: LocalizedError {
        case permissionDenied
        var errorDescription: String? {
            "لم يتم السماح بالإشعارات. يمكنك تفعيلها من إعدادات الآيفون."
        }
    }
}
