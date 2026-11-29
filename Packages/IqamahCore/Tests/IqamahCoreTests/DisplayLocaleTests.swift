import Foundation
@testable import IqamahCore
import Testing

/// i18n Task 15d (Arabic pilot F1, F2, F3). English ("system" or any `en` code) must stay
/// byte-identical to the pre-15d output; only an explicit shipped non-English language follows
/// the language. Every "old" value below is rebuilt exactly the way the code built it before.

private let utc = TimeZone(identifier: "UTC")!
/// 2026-11-28 06:02 UTC (18 Jumada II 1448 in Umm al-Qura).
private let sample = Date(timeIntervalSince1970: 1_795_845_720)
private let usSystem = Locale(identifier: "en_US")

private func containsArabicScript(_ s: String) -> Bool {
    s.unicodeScalars.contains { (0x0600 ... 0x06FF).contains($0.value) }
}

private func containsLatinLetter(_ s: String) -> Bool {
    s.unicodeScalars.contains { ("A" ... "Z").contains($0) || ("a" ... "z").contains($0) }
}

@Suite("Display locale decision (Task 15d)")
struct DisplayLocaleDecisionTests {
    @Test("system and every English code keep the old behaviour (nil)", arguments: ["system", "en", "en-GB", "en_US"])
    func englishIsNil(language: String) {
        #expect(DisplayLocale.explicitLocale(language: language, systemLocale: usSystem) == nil)
        #expect(DisplayLocale.followsLanguage(language) == false)
    }

    @Test("an explicit non-English language gives AppLocale.make's locale")
    func arabicIsExplicit() throws {
        let locale = try #require(DisplayLocale.explicitLocale(language: "ar", systemLocale: usSystem, use24HourTime: true))
        #expect(locale == AppLocale.make(language: "ar", systemLocale: usSystem, use24HourTime: true))
        #expect(locale.language.languageCode?.identifier == "ar")
        #expect(DisplayLocale.followsLanguage("ar"))
    }

    @Test("fixed-format sites: English leaves the locale unset (base: the current locale)")
    func fixedFormatFallback() {
        #expect(DisplayLocale.fixedFormatLocale(language: "system", supported: ["en", "ar"], preferred: ["en-US"]) == nil)
        #expect(DisplayLocale.fixedFormatLocale(language: "en") == nil)
        #expect(DisplayLocale.fixedFormatLocale(language: "en", systemLocale: Locale(identifier: "en_GB")) == Locale(identifier: "en_GB"))
        #expect(DisplayLocale.fixedFormatLocale(language: "ar", systemLocale: usSystem)?.language.languageCode?.identifier == "ar")
    }
}

@Suite("Display times and Gregorian dates (Task 15d, F2)")
struct DisplayDateTimeTests {
    private func oldTimeFormatter(_ use24: Bool) -> DateFormatter {
        let f = DateFormatter()
        f.dateFormat = use24 ? "HH:mm" : "h:mm a"
        f.timeZone = utc
        return f // base 3839704: no locale set (the current locale)
    }

    @Test("PrayerTimes.timeFormatter: English byte-identical", arguments: ["system", "en"], [false, true])
    func timeEnglishUnchanged(language: String, use24: Bool) {
        let new = PrayerTimes.timeFormatter(for: utc, use24Hour: use24, language: language)
        #expect(new.string(from: sample) == oldTimeFormatter(use24).string(from: sample))
        // Default parameter = old behaviour.
        #expect(PrayerTimes.timeFormatter(for: utc, use24Hour: use24).string(from: sample)
            == oldTimeFormatter(use24).string(from: sample))
    }

    @Test("PrayerTimes.timeFormatter: Arabic uses the Arabic day-period marker")
    func timeArabic() {
        let s = PrayerTimes.timeFormatter(for: utc, use24Hour: false, language: "ar", systemLocale: usSystem).string(from: sample)
        #expect(containsArabicScript(s))
        #expect(!s.contains("AM") && !s.contains("PM"))
    }

    @Test("configureTime keeps the fixed format and swaps only the locale")
    func configureTime() {
        let en = DateFormatter()
        DisplayLocale.configureTime(en, format: "h:mm", language: "system")
        #expect(en.dateFormat == "h:mm")
        #expect(en.locale == DateFormatter().locale, "English leaves the locale unset, as base did")
        let ar = DateFormatter()
        DisplayLocale.configureTime(ar, format: "h:mm a", language: "ar", systemLocale: usSystem)
        #expect(ar.dateFormat == "h:mm a")
        #expect(ar.locale.language.languageCode?.identifier == "ar")
    }

    @Test("formattedGregorianDate: English byte-identical", arguments: ["system", "en", "en-GB"])
    func gregorianEnglish(language: String) {
        let old = DateFormatter()
        old.dateFormat = "EEEE, MMMM d, yyyy" // base 3839704: no locale set
        #expect(sample.formattedGregorianDate(language: language) == old.string(from: sample))
        #expect(sample.formattedGregorianDate() == old.string(from: sample))
    }

    @Test("formattedGregorianDate: Arabic is Arabic and Gregorian, also on a Saudi (islamic-default) system")
    func gregorianArabic() {
        for system in [usSystem, Locale(identifier: "ar_SA")] {
            let s = sample.formattedGregorianDate(language: "ar", systemLocale: system)
            #expect(containsArabicScript(s))
            #expect(!containsLatinLetter(s))
            let gregorianMonth = DisplayLocale.gregorianMonthName(month: 11, locale: AppLocale.make(language: "ar", systemLocale: system))
            #expect(s.contains(gregorianMonth), "\(s) should name the Gregorian month \(gregorianMonth)")
        }
    }

    @Test("configureDate: English keeps the English pattern, Arabic uses the localized template")
    func configureDate() {
        let en = DateFormatter()
        DisplayLocale.configureDate(en, englishFormat: "MMMM yyyy", template: "MMMMy", language: "system")
        #expect(en.dateFormat == "MMMM yyyy")
        #expect(en.locale == DateFormatter().locale, "English leaves the locale unset, as base did")
        let ar = DateFormatter()
        DisplayLocale.configureDate(ar, englishFormat: "MMMM yyyy", template: "MMMMy", language: "ar", systemLocale: usSystem)
        ar.timeZone = utc
        #expect(containsArabicScript(ar.string(from: sample)))
        #expect(ar.calendar.identifier == .gregorian)
    }
}

@Suite("Hijri month names (Task 15d, F3)")
struct HijriMonthNamesTests {
    /// The arrays as they were in PrayerTimesView, PrayerCalculator and MoonHijriHelpers.
    private let oldFull = ["Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Thani",
                           "Jumada al-Awwal", "Jumada al-Thani", "Rajab", "Sha'ban",
                           "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"]
    /// The array as it was in IqamahWatch/PrayerTimesTab.
    private let oldWatch = ["Muharram", "Safar", "Rabi' I", "Rabi' II",
                            "Jumada I", "Jumada II", "Rajab", "Sha'ban",
                            "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"]

    @Test("English full names equal the old array for all 12 months", arguments: ["system", "en", "en-GB"])
    func englishFull(language: String) {
        for m in 1 ... 12 {
            #expect(HijriMonthNames.name(month: m, language: language, style: .full) == oldFull[m - 1])
        }
    }

    @Test("English short (watch) names equal the old watch array for all 12 months", arguments: ["system", "en"])
    func englishShort(language: String) {
        for m in 1 ... 12 {
            #expect(HijriMonthNames.name(month: m, language: language, style: .short) == oldWatch[m - 1])
        }
    }

    @Test("out-of-range months give an empty string (old behaviour)", arguments: [0, 13, -1])
    func outOfRange(month: Int) {
        #expect(HijriMonthNames.name(month: month, language: "system") == "")
        #expect(HijriMonthNames.name(month: month, language: "ar") == "")
    }

    @Test("Arabic names are Foundation's Umm al-Qura month symbols: non-empty, Arabic script, no Latin")
    func arabic() {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .islamicUmmAlQura)
        f.locale = Locale(identifier: "ar")
        let foundation = f.monthSymbols ?? []
        #expect(foundation.count == 12)
        for m in 1 ... 12 {
            for style in [HijriMonthNames.Style.full, .short] {
                let name = HijriMonthNames.name(month: m, language: "ar", style: style, systemLocale: usSystem)
                #expect(!name.isEmpty)
                #expect(containsArabicScript(name))
                #expect(!containsLatinLetter(name))
                #expect(name == foundation[m - 1])
            }
        }
    }
}

@Suite("Hijri date text (Task 15d, F3)")
struct HijriDateTextTests {
    private func oldComponents(_ date: Date, offset: Int) -> (day: Int, month: Int, year: Int) {
        let cal = Calendar(identifier: .islamicUmmAlQura)
        let c = cal.dateComponents([.day, .month, .year], from: date)
        return ((c.day ?? 1) + offset, c.month ?? 1, c.year ?? 1446)
    }

    @Test("English: hijriDateString, formattedHijriDate and HijriDateText keep the old composition", arguments: [0, 1, -1])
    func english(offset: Int) {
        let c = oldComponents(sample, offset: offset)
        let name = ["Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Thani",
                    "Jumada al-Awwal", "Jumada al-Thani", "Rajab", "Sha'ban",
                    "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"][c.month - 1]
        #expect(hijriDateString(for: sample, offset: offset) == "\(c.day) \(name) \(c.year)")
        #expect(hijriDateString(for: sample, offset: offset, language: "en") == "\(c.day) \(name) \(c.year)")
        #expect(HijriDateText.string(for: sample, offset: offset, language: "system", withEra: true) == "\(c.day) \(name) \(c.year) AH")
        if offset == 0 {
            #expect(sample.formattedHijriDate() == "\(c.day) \(name) \(c.year) AH")
            #expect(sample.formattedHijriDate(language: "system") == "\(c.day) \(name) \(c.year) AH")
            #expect(sample.hijriDate(language: "system").monthName == name)
        }
    }

    @Test("Arabic: Arabic month and era, no Latin letters")
    func arabic() {
        let era = {
            let f = DateFormatter()
            f.calendar = Calendar(identifier: .islamicUmmAlQura)
            f.locale = Locale(identifier: "ar")
            return f.eraSymbols?.first ?? ""
        }()
        let withEra = HijriDateText.string(for: sample, offset: 0, language: "ar", withEra: true, systemLocale: usSystem)
        let plain = hijriDateString(for: sample, offset: 0, language: "ar", systemLocale: usSystem)
        let monthName = HijriMonthNames.name(month: 6, language: "ar", systemLocale: usSystem)
        for s in [withEra, plain, sample.formattedHijriDate(language: "ar", systemLocale: usSystem)] {
            #expect(containsArabicScript(s))
            #expect(!containsLatinLetter(s), "\(s)")
            #expect(s.contains(monthName), "\(s) should contain \(monthName)")
        }
        #expect(withEra.contains(era))
        #expect(!plain.contains(era))
        #expect(sample.hijriDate(language: "ar", systemLocale: usSystem).monthName == monthName)
    }

    @Test("Arabic: the day offset moves the date (and can cross a month)")
    func arabicOffset() {
        let base = HijriDateText.string(for: sample, offset: 0, language: "ar", withEra: false, systemLocale: usSystem)
        let plus = HijriDateText.string(for: sample, offset: 1, language: "ar", withEra: false, systemLocale: usSystem)
        #expect(base != plus)
    }
}

@Suite("Locale-aware plural formatting (Task 15d, F1)")
struct PluralFormatTests {
    private let bundle = Bundle.module

    private func minutes(_ language: String, _ n: Int) -> String {
        L10n.format(
            L10n.string("fixture.plural.minutes", language: language, bundle: bundle, comment: "test"),
            language: language, systemLocale: usSystem, arguments: [n]
        )
    }

    private func days(_ language: String, _ n: Int) -> String {
        L10n.format(
            L10n.string("fixture.plural.days", language: language, bundle: bundle, comment: "test"),
            language: language, systemLocale: usSystem, arguments: ["Moon", n]
        )
    }

    @Test("Arabic plain plural picks one/two/few/many for 1/2/3/11")
    func arabicPlain() {
        #expect(minutes("ar", 1).hasPrefix("واحد"))
        #expect(minutes("ar", 2).hasPrefix("اثنان"))
        #expect(minutes("ar", 3).hasPrefix("قليل"))
        #expect(minutes("ar", 11).hasPrefix("كثير"))
        #expect(minutes("ar", 100).hasPrefix("آخر"))
    }

    @Test("Arabic substitution plural picks one/two/few/many for 1/2/3/11")
    func arabicSubstitution() {
        #expect(days("ar", 1).contains("يوم واحد"))
        #expect(days("ar", 2).contains("يومان"))
        #expect(days("ar", 3).contains("أيام"))
        #expect(days("ar", 11).contains("يومًا"))
    }

    @Test("English is byte-identical to the old String(format:) call", arguments: ["system", "en"], [0, 1, 2, 3, 11, -2])
    func englishUnchanged(language: String, n: Int) {
        let plainFormat = L10n.string("fixture.plural.minutes", language: language, bundle: bundle, comment: "test")
        #expect(minutes(language, n) == String(format: plainFormat, n))
        let daysFormat = L10n.string("fixture.plural.days", language: language, bundle: bundle, comment: "test")
        #expect(days(language, n) == String(format: daysFormat, "Moon", n))
        #expect(days(language, 1) == "Moon, 1 days old")
    }
}
