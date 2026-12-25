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

    static func scheduleUpcoming(latitude: Double, longitude: Double, daysAhead: Int = 7) async throws {
        try await requestPermission()
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        let oldIDs = pending.map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: oldIDs)

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let now = Date()
        let safeDays = min(max(daysAhead, 1), 12)

        for dayOffset in 0..<safeDays {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: now),
                  let prayers = PrayerTimesCalculator.calculate(
                    latitude: latitude,
                    longitude: longitude,
                    on: day
                  ) else { continue }

            for prayer in prayers where prayer.date > now {
                let content = UNMutableNotificationContent()
                content.title = "حان الآن وقت صلاة \(prayer.title)"
                content.body = "مصحفي • حيّ على الصلاة"
                content.sound = .default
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

    enum NotificationError: LocalizedError {
        case permissionDenied
        var errorDescription: String? {
            "لم يتم السماح بالإشعارات. فعّل إشعارات مصحفي من إعدادات الآيفون."
        }
    }
}
