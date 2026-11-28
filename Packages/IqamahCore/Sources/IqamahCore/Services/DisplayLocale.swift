import Foundation

/// The one rule for user-visible dates, times, Hijri months and catalog-plural formatting
/// (i18n Task 15d; Arabic pilot findings F1, F2, F3). Foundation-only.
///
/// - `"system"` and any English code (`en`, `en-GB`, …): **the old behaviour, byte-identical.**
///   Fixed-`dateFormat` sites keep the `en_US` pin Task 5 gave them (`fixedFormatLocale`),
///   `timeStyle` sites keep the user's current locale (`explicitLocale` is nil, so they leave
///   `formatter.locale` alone), and `String(format:)` is called without a locale.
/// - An explicit shipped non-English language (today `ar`): `AppLocale.make(...)` — the
///   language with the system region, calendar, numbering and hour cycle (spec §6.1).
///
/// Callers pass an **already-validated** language: `LaunchLanguage.current` in UI code, or the
/// live `appLanguage` passed through `LanguageEnvironment.validate` in notification and
/// extension code (a stale, unshipped code therefore arrives here as `"system"`).
public enum DisplayLocale {
    /// The locale Task 5 pinned the fixed-format English display sites to.
    public static let englishFixedFormatLocale = Locale(identifier: "en_US")

    /// True only for an explicit non-English language.
    public static func followsLanguage(_ language: String) -> Bool {
        language != "system" && L10n.baseLanguageCode(language) != "en"
    }

    /// The language's formatting locale, or nil when the site must keep its old behaviour.
    public static func explicitLocale(
        language: String,
        systemLocale: Locale = .current,
        use24HourTime: Bool? = nil
    ) -> Locale? {
        guard followsLanguage(language) else { return nil }
        return AppLocale.make(language: language, systemLocale: systemLocale, use24HourTime: use24HourTime)
    }

    /// For sites with an explicit `dateFormat`: the language's locale, else the `en_US` pin.
    public static func fixedFormatLocale(language: String, systemLocale: Locale = .current) -> Locale {
        explicitLocale(language: language, systemLocale: systemLocale) ?? englishFixedFormatLocale
    }

    /// A time with a fixed pattern (`h:mm a`, `HH:mm`, `h:mm`): the pattern already encodes the
    /// app's 12/24-hour choice, so only the locale changes (Arabic gets ص/م and its digits).
    public static func configureTime(
        _ formatter: DateFormatter,
        format: String,
        language: String,
        systemLocale: Locale = .current
    ) {
        formatter.locale = fixedFormatLocale(language: language, systemLocale: systemLocale)
        formatter.dateFormat = format
    }

    /// A Gregorian date. English keeps `englishFormat` with `en_US`; an explicit language uses
    /// `template` localized for its locale (field order and separators follow the language)
    /// and forces the Gregorian calendar, because the locale may default to another one
    /// (e.g. `ar` + `SA` defaults to Umm al-Qura) and these sites sit next to a Hijri date.
    public static func configureDate(
        _ formatter: DateFormatter,
        englishFormat: String,
        template: String,
        language: String,
        systemLocale: Locale = .current
    ) {
        guard let locale = explicitLocale(language: language, systemLocale: systemLocale) else {
            formatter.locale = englishFixedFormatLocale
            formatter.dateFormat = englishFormat
            return
        }
        formatter.locale = locale
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.setLocalizedDateFormatFromTemplate(template)
    }

    /// The Gregorian month name for `locale` (1-based). Used by tests.
    static func gregorianMonthName(month: Int, locale: Locale) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = locale
        let symbols = f.monthSymbols ?? []
        return (1 ... symbols.count).contains(month) ? symbols[month - 1] : ""
    }
}

// MARK: - Hijri months

/// Hijri month names (F3). English keeps the app's own spellings (Foundation's differ:
/// "Rabiʻ I", "Dhuʻl-Hijjah"); an explicit non-English language uses Foundation's Umm al-Qura
/// month symbols for its locale, falling back to English if Foundation has none.
public enum HijriMonthNames {
    public enum Style: Sendable {
        /// "Rabi' al-Awwal" (phone, Mac, widgets, Live Activity).
        case full
        /// "Rabi' I" (the watch header). Explicit languages use the same symbols as `.full`.
        case short
    }

    static let englishFull = [
        "Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Thani",
        "Jumada al-Awwal", "Jumada al-Thani", "Rajab", "Sha'ban",
        "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah",
    ]

    static let englishShort = [
        "Muharram", "Safar", "Rabi' I", "Rabi' II",
        "Jumada I", "Jumada II", "Rajab", "Sha'ban",
        "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah",
    ]

    /// The calendar every Hijri site uses for its month number.
    static let calendarIdentifier: Calendar.Identifier = .islamicUmmAlQura

    /// `month` is 1-based; out of range gives "" (as the old arrays' callers did).
    public static func name(
        month: Int,
        language: String,
        style: Style = .full,
        systemLocale: Locale = .current
    ) -> String {
        guard (1 ... 12).contains(month) else { return "" }
        let english = style == .full ? englishFull : englishShort
        guard let locale = DisplayLocale.explicitLocale(language: language, systemLocale: systemLocale) else {
            return english[month - 1]
        }
        let f = DateFormatter()
        f.calendar = Calendar(identifier: calendarIdentifier)
        f.locale = locale
        guard let symbols = f.monthSymbols, symbols.count == 12, !symbols[month - 1].isEmpty else {
            return english[month - 1]
        }
        return symbols[month - 1]
    }
}

/// A full Hijri date ("18 Jumada al-Thani 1448 AH").
public enum HijriDateText {
    /// - Parameters:
    ///   - offset: the user's Hijri day offset (`SettingsManager.hijriDayOffset`).
    ///   - withEra: append the era ("AH" in English, Foundation's era symbol otherwise).
    ///
    /// English keeps the old composition exactly: Umm al-Qura components, `day + offset`
    /// (unwrapped), the app's month spelling and a literal " AH". An explicit language shifts
    /// the date by `offset` days and formats it with the language's own Hijri pattern
    /// (template `d MMMM y`, plus `G` for the era), so digits, separators and order follow it.
    public static func string(
        for date: Date,
        offset: Int,
        language: String,
        withEra: Bool,
        systemLocale: Locale = .current
    ) -> String {
        let cal = Calendar(identifier: HijriMonthNames.calendarIdentifier)
        guard let locale = DisplayLocale.explicitLocale(language: language, systemLocale: systemLocale) else {
            let comps = cal.dateComponents([.day, .month, .year], from: date)
            let name = HijriMonthNames.name(month: comps.month ?? 1, language: "system")
            let text = "\((comps.day ?? 1) + offset) \(name) \(comps.year ?? 1446)"
            return withEra ? text + " AH" : text
        }
        let shifted = cal.date(byAdding: .day, value: offset, to: date) ?? date
        let f = DateFormatter()
        f.calendar = cal
        f.locale = locale
        f.setLocalizedDateFormatFromTemplate(withEra ? "dMMMMyG" : "dMMMMy")
        if !withEra, f.dateFormat.contains("G") {
            // Some locales (e.g. ar-SA) add the era to every non-Gregorian pattern.
            f.dateFormat = f.dateFormat
                .replacingOccurrences(of: "G", with: "")
                .trimmingCharacters(in: .whitespaces)
        }
        return f.string(from: shifted)
    }
}

// MARK: - Catalog plural formatting

extension L10n {
    /// Formats a catalog value (straight from `L10n.string`, so its plural rules are intact)
    /// with the language's locale, so `String(format:locale:)` applies that language's plural
    /// categories (F1: Arabic zero/one/two/few/many/other). For `"system"` and English this is
    /// exactly the old `String(format:)` call (no locale): English output is byte-identical.
    public static func format(
        _ format: String,
        language: String,
        systemLocale: Locale = .current,
        arguments: [CVarArg]
    ) -> String {
        guard let locale = DisplayLocale.explicitLocale(language: language, systemLocale: systemLocale) else {
            return String(format: format, arguments: arguments)
        }
        return String(format: format, locale: locale, arguments: arguments)
    }
}
