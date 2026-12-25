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

        // Umm al-Qura uses a 120-minute Isha interval during Ramadan.
        // Adhan's Umm al-Qura preset uses 90 minutes, so add 30 minutes
        // to Isha for dates that fall in the Hijri month of Ramadan.
        var hijriCalendar = Calendar(identifier: .islamicUmmAlQura)
        hijriCalendar.timeZone = .current
        if hijriCalendar.component(.month, from: date) == 9 {
            parameters.adjustments.isha = 30
        }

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
