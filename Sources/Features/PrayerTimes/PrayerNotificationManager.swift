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

        let defaults = UserDefaults.standard
        let alertMode = defaults.string(forKey: "mushafi.prayer.alertMode") ?? "normal"
        let reciter = defaults.string(forKey: "mushafi.prayer.reciter") ?? "mishary"
        let soundName = customAdhanSound(for: reciter)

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

    private static func customAdhanSound(for reciter: String) -> UNNotificationSound {
        let file: String
        switch reciter {
        case "sudais": file = "adhan_sudais.caf"
        case "ali_jaber": file = "adhan_ali_jaber.caf"
        default: file = "adhan_mishary.caf"
        }
        let name = (file as NSString).deletingPathExtension
        let ext = (file as NSString).pathExtension
        guard Bundle.main.url(forResource: name, withExtension: ext) != nil else {
            return .default
        }
        return UNNotificationSound(named: UNNotificationSoundName(rawValue: file))
    }

    enum NotificationError: LocalizedError {
        case permissionDenied
        var errorDescription: String? {
            "لم يتم السماح بالإشعارات. فعّل إشعارات مصحفي من إعدادات الآيفون."
        }
    }
}
