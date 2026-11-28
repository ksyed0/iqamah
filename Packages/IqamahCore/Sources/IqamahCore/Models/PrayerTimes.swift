import Foundation

public struct PrayerTimes {
    public let fajr: Date
    public let sunrise: Date
    public let dhuhr: Date
    public let asr: Date
    public let maghrib: Date
    public let isha: Date
    public let date: Date

    public init(fajr: Date, sunrise: Date, dhuhr: Date, asr: Date, maghrib: Date, isha: Date, date: Date) {
        self.fajr = fajr
        self.sunrise = sunrise
        self.dhuhr = dhuhr
        self.asr = asr
        self.maghrib = maghrib
        self.isha = isha
        self.date = date
    }

    /// The six daily rows (five prayers plus Sunrise), in order, keyed by `PrayerID`.
    public var prayers: [(id: PrayerID, time: Date)] {
        [
            (.fajr, fajr),
            (.sunrise, sunrise),
            (.dhuhr, dhuhr),
            (.asr, asr),
            (.maghrib, maghrib),
            (.isha, isha),
        ]
    }

    /// Time of a daily row; `nil` for the sunnah IDs (see `sunnahTimes(nextFajr:)`).
    public func time(for id: PrayerID) -> Date? {
        switch id {
        case .fajr: fajr
        case .sunrise: sunrise
        case .dhuhr: dhuhr
        case .asr: asr
        case .maghrib: maghrib
        case .isha: isha
        case .tahajjud, .duha: nil
        }
    }

    public func formattedTime(for prayer: Date, using formatter: DateFormatter) -> String {
        formatter.string(from: prayer)
    }
}

extension PrayerTimes {
    public static func timeFormatter(for timezone: TimeZone = .current, use24Hour: Bool = false) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = use24Hour ? "HH:mm" : "h:mm a"
        formatter.timeZone = timezone
        formatter.locale = Locale(identifier: "en_US") // TODO(i18n Task 9): use selected app locale
        return formatter
    }
}
