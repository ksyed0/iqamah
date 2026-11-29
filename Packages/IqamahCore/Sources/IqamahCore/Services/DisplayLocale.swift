import Foundation

/// The one rule for user-visible dates, times, Hijri months and catalog-plural formatting
/// (i18n Task 15d; Arabic pilot findings F1, F2, F3). Foundation-only.
///
/// The language is first resolved with `L10n.effectiveLanguage` (i18n Task 15e): `"system"` becomes
/// the shipped localization that best matches the OS preferences (`supported` defaults to the host
/// bundle), so a system user on an Arabic device gets Arabic formatting, consistent with the Arabic
/// strings and RTL the system already shows.
///
/// - Effective language English (explicit `en`/`en-GB`, or `"system"` resolving to `en`):
///   **the base (pre-i18n, 3839704) behaviour:** the formatter's locale is left UNSET, i.e. the
///   user's current locale, exactly as `DateFormatter()` with only `dateFormat` did. (Tasks 5–15e
///   pinned `en_US` here; the whole-branch review found that changed en_GB "pm" to "PM", an en_SA
///   date line from its own calendar to Gregorian, and dropped `@numbers=` overrides.) `timeStyle`
///   sites likewise keep the current locale, and `String(format:)` is called without a locale.
///   `systemLocale:` is a test seam standing in for the current locale; production passes nil.
/// - Effective language non-English (today `ar`, explicit or via system): `AppLocale.make(...)` — the
///   language with the system region, calendar, numbering and hour cycle (spec §6.1).
///
/// Callers pass an **already-validated** language: `LaunchLanguage.current` in UI code, or the
/// live `appLanguage` passed through `LanguageEnvironment.validate` in notification and
/// extension code (a stale, unshipped code therefore arrives here as `"system"`).
public enum DisplayLocale {
    /// True when the effective language is not English.
    public static func followsLanguage(
        _ language: String,
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages
    ) -> Bool {
        L10n.baseLanguageCode(L10n.effectiveLanguage(language, supported: supported, preferred: preferred)) != "en"
    }

    /// The language's formatting locale, or nil when the site must keep its old behaviour.
    public static func explicitLocale(
        language: String,
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale? = nil,
        use24HourTime: Bool? = nil
    ) -> Locale? {
        let effective = L10n.effectiveLanguage(language, supported: supported, preferred: preferred)
        guard L10n.baseLanguageCode(effective) != "en" else { return nil }
        return AppLocale.make(language: effective, systemLocale: systemLocale ?? .current, use24HourTime: use24HourTime)
    }

    /// For sites with an explicit `dateFormat`: the language's locale for a non-English effective
    /// language; otherwise `systemLocale` (the test seam), and nil in production = leave the
    /// formatter's locale unset (the current locale, as base did).
    public static func fixedFormatLocale(
        language: String,
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale? = nil
    ) -> Locale? {
        explicitLocale(language: language, supported: supported, preferred: preferred, systemLocale: systemLocale)
            ?? systemLocale
    }

    /// A time with a fixed pattern (`h:mm a`, `HH:mm`, `h:mm`): the pattern already encodes the
    /// app's 12/24-hour choice, so only the locale changes (Arabic gets ص/م and its digits).
    public static func configureTime(
        _ formatter: DateFormatter,
        format: String,
        language: String,
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale? = nil
    ) {
        if let locale = fixedFormatLocale(language: language, supported: supported, preferred: preferred,
                                          systemLocale: systemLocale) {
            formatter.locale = locale
        }
        formatter.dateFormat = format
    }

    /// A Gregorian date. English keeps `englishFormat` in the current locale (unset, as base did,
    /// so the system calendar applies); a non-English effective language uses
    /// `template` localized for its locale (field order and separators follow the language)
    /// and forces the Gregorian calendar, because the locale may default to another one
    /// (e.g. `ar` + `SA` defaults to Umm al-Qura) and these sites sit next to a Hijri date.
    public static func configureDate(
        _ formatter: DateFormatter,
        englishFormat: String,
        template: String,
        language: String,
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale? = nil
    ) {
        guard let locale = explicitLocale(language: language, supported: supported, preferred: preferred,
                                          systemLocale: systemLocale) else {
            if let systemLocale { formatter.locale = systemLocale }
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
/// "Rabiʻ I", "Dhuʻl-Hijjah"); a non-English effective language uses Foundation's Umm al-Qura
/// month symbols for its locale, and never an English name (spec §6.3): "" if Foundation has none.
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
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale? = nil
    ) -> String {
        guard (1 ... 12).contains(month) else { return "" }
        guard let locale = DisplayLocale.explicitLocale(language: language, supported: supported, preferred: preferred,
                                                        systemLocale: systemLocale) else {
            return (style == .full ? englishFull : englishShort)[month - 1]
        }
        let f = DateFormatter()
        f.locale = locale
        f.calendar = Calendar(identifier: calendarIdentifier)
        guard let symbols = f.monthSymbols, symbols.count == 12 else { return "" }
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
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale? = nil
    ) -> String {
        let cal = Calendar(identifier: HijriMonthNames.calendarIdentifier)
        guard let locale = DisplayLocale.explicitLocale(language: language, supported: supported, preferred: preferred,
                                                        systemLocale: systemLocale) else {
            let comps = cal.dateComponents([.day, .month, .year], from: date)
            let name = HijriMonthNames.name(month: comps.month ?? 1, language: "system")
            let text = "\((comps.day ?? 1) + offset) \(name) \(comps.year ?? 1446)"
            return withEra ? text + " AH" : text
        }
        let shifted = cal.date(byAdding: .day, value: offset, to: date) ?? date
        let f = DateFormatter()
        f.locale = locale
        f.calendar = cal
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
    /// categories (F1: Arabic zero/one/two/few/many/other). For an English effective language this is
    /// exactly the old `String(format:)` call (no locale): English output is byte-identical.
    public static func format(
        _ format: String,
        language: String,
        supported: [String] = L10n.hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale? = nil,
        arguments: [CVarArg]
    ) -> String {
        guard let locale = DisplayLocale.explicitLocale(language: language, supported: supported, preferred: preferred,
                                                        systemLocale: systemLocale) else {
            return String(format: format, arguments: arguments)
        }
        return String(format: format, locale: locale, arguments: arguments)
    }
}
