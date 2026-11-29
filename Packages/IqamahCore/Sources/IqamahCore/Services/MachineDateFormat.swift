import Foundation

/// Locale- and calendar-independent date formatting for machine use
/// (notification identifiers, de-duplication keys, persistence).
///
/// A plain `DateFormatter` follows the user's locale and calendar, so e.g. an
/// Arabic or Thai user would produce keys in a Buddhist/Hijri year or with
/// non-Latin digits. Everything here is pinned to `en_US_POSIX` + Gregorian.
public enum MachineDateFormat {
    /// `yyyy-MM-dd` for `date` as seen in `timeZone`.
    public static func dayKey(_ date: Date, timeZone: TimeZone) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
