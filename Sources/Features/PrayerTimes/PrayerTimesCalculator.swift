import Foundation
import Adhan

struct PrayerTimeItem: Identifiable {
    let id: String
    let title: String
    let date: Date
}

enum PrayerTimesCalculator {
    static func calculate(latitude: Double, longitude: Double, on date: Date = Date()) -> [PrayerTimeItem]? {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        let dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
        let coordinates = Coordinates(latitude: latitude, longitude: longitude)

        // Umm al-Qura is the regional preset for Saudi Arabia.
        var parameters = CalculationMethod.ummAlQura.params
        parameters.madhab = .shafi

        guard let times = PrayerTimes(
            coordinates: coordinates,
            date: dateComponents,
            calculationParameters: parameters
        ) else {
            return nil
        }

        return [
            PrayerTimeItem(id: "fajr", title: "الفجر", date: times.fajr),
            PrayerTimeItem(id: "dhuhr", title: "الظهر", date: times.dhuhr),
            PrayerTimeItem(id: "asr", title: "العصر", date: times.asr),
            PrayerTimeItem(id: "maghrib", title: "المغرب", date: times.maghrib),
            PrayerTimeItem(id: "isha", title: "العشاء", date: times.isha)
        ]
    }
}
