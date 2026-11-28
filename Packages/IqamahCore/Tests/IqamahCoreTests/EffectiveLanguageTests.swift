import Foundation
@testable import IqamahCore
import Testing

/// i18n Task 15e — one resolver for `"system"`: the shipped localization that best matches the
/// OS preference list (`Bundle.preferredLocalizations`), the same rule as
/// `LanguageEnvironment.resolve`. Strings, dates, Hijri months and plurals must all agree with
/// it, and every preference list that resolves to English must give exactly the old output.

private let shipped = ["en", "ar"]
private let us = Locale(identifier: "en_US")
private let utc = TimeZone(identifier: "UTC")!
/// 2026-11-28 06:02 UTC (Jumada II 1448).
private let sample = Date(timeIntervalSince1970: 1_795_845_720)

private func arabicScript(_ s: String) -> Bool {
    s.unicodeScalars.contains { (0x0600 ... 0x06FF).contains($0.value) }
}

private func latinLetter(_ s: String) -> Bool {
    s.unicodeScalars.contains { ("A" ... "Z").contains($0) || ("a" ... "z").contains($0) }
}

/// Preference lists whose best shipped match is English.
private let englishPreferences: [[String]] = [["en-GB"], ["fr"], [], ["en-US"], ["fr-FR", "de"]]
/// Preference lists whose best shipped match is Arabic.
private let arabicPreferences: [[String]] = [["ar"], ["ur", "ar"], ["fr-FR", "ar"], ["ur-PK", "ar-SA"], ["ar-SA"]]

@Suite("Effective language for system (Task 15e)")
struct EffectiveLanguageTests {
    @Test("system resolves to en", arguments: englishPreferences)
    func english(preferred: [String]) {
        #expect(L10n.effectiveLanguage("system", supported: shipped, preferred: preferred) == "en")
        #expect(L10n.resolvedLanguage("system", supported: shipped, preferred: preferred) == "en")
        #expect(!L10n.isRightToLeft("system", supported: shipped, preferred: preferred))
    }

    @Test("system resolves to ar", arguments: arabicPreferences)
    func arabic(preferred: [String]) {
        #expect(L10n.effectiveLanguage("system", supported: shipped, preferred: preferred) == "ar")
        #expect(L10n.isRightToLeft("system", supported: shipped, preferred: preferred))
    }

    @Test("an English-only bundle keeps system users on en even with Arabic preferences", arguments: arabicPreferences)
    func englishOnlyBundle(preferred: [String]) {
        #expect(L10n.effectiveLanguage("system", supported: ["en"], preferred: preferred) == "en")
        #expect(DisplayLocale.explicitLocale(language: "system", supported: ["en"], preferred: preferred) == nil)
    }

    @Test("explicit codes pass through unchanged")
    func explicitPassThrough() {
        #expect(L10n.effectiveLanguage("ar", supported: shipped, preferred: ["en"]) == "ar")
        #expect(L10n.effectiveLanguage("en", supported: shipped, preferred: ["ar"]) == "en")
    }

    @Test("LanguageEnvironment.resolve agrees with the resolver", arguments: englishPreferences + arabicPreferences)
    func environmentAgrees(preferred: [String]) {
        let resolution = LanguageEnvironment.resolve(launchLanguage: "system", supported: shipped, preferred: preferred,
                                                     systemLocale: us, explicitUse24HourTime: nil)
        #expect(resolution.effectiveLanguage == L10n.effectiveLanguage("system", supported: shipped, preferred: preferred))
    }
}

@Suite("System strings follow the effective language (Task 15e)")
struct SystemStringTests {
    private let bundle = Bundle.module

    @Test("L10n.string agrees with the bundle's own choice", arguments: arabicPreferences)
    func arabicStrings(preferred: [String]) {
        #expect(L10n.string("greeting", language: "system", bundle: bundle, preferred: preferred) == "مرحبا")
    }

    @Test("English preferences give English strings", arguments: englishPreferences)
    func englishStrings(preferred: [String]) {
        #expect(L10n.string("greeting", language: "system", bundle: bundle, preferred: preferred) == "Hello")
    }
}

@Suite("System display formatting follows the effective language (Task 15e)")
struct SystemDisplayTests {
    private let oldFull = ["Muharram", "Safar", "Rabi' al-Awwal", "Rabi' al-Thani",
                           "Jumada al-Awwal", "Jumada al-Thani", "Rajab", "Sha'ban",
                           "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"]

    private func oldTime(_ use24: Bool) -> String {
        let f = DateFormatter()
        f.dateFormat = use24 ? "HH:mm" : "h:mm a"
        f.timeZone = utc
        f.locale = Locale(identifier: "en_US")
        return f.string(from: sample)
    }

    private func oldGregorian() -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMMM d, yyyy"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: sample)
    }

    private func oldHijri(offset: Int) -> String {
        let c = Calendar(identifier: .islamicUmmAlQura).dateComponents([.day, .month, .year], from: sample)
        return "\((c.day ?? 1) + offset) \(oldFull[(c.month ?? 1) - 1]) \(c.year ?? 1446)"
    }

    @Test("English preferences: byte-identical dates, times, Hijri and plurals", arguments: englishPreferences)
    func englishUnchanged(preferred: [String]) {
        #expect(DisplayLocale.explicitLocale(language: "system", supported: shipped, preferred: preferred) == nil)
        #expect(DisplayLocale.fixedFormatLocale(language: "system", supported: shipped, preferred: preferred) == Locale(identifier: "en_US"))
        for use24 in [false, true] {
            let f = PrayerTimes.timeFormatter(for: utc, use24Hour: use24, language: "system",
                                              supported: shipped, preferred: preferred)
            #expect(f.string(from: sample) == oldTime(use24))
        }
        #expect(sample.formattedGregorianDate(language: "system", supported: shipped, preferred: preferred) == oldGregorian())
        for m in 1 ... 12 {
            #expect(HijriMonthNames.name(month: m, language: "system", supported: shipped, preferred: preferred) == oldFull[m - 1])
        }
        #expect(HijriDateText.string(for: sample, offset: 1, language: "system", withEra: true,
                                     supported: shipped, preferred: preferred) == oldHijri(offset: 1) + " AH")
        #expect(hijriDateString(for: sample, offset: 0, language: "system", supported: shipped, preferred: preferred) == oldHijri(offset: 0))
        #expect(sample.formattedHijriDate(language: "system", supported: shipped, preferred: preferred) == oldHijri(offset: 0) + " AH")

        let format = L10n.string("fixture.plural.days", language: "system", bundle: .module, preferred: preferred)
        for n in [0, 1, 2, 3, 11, 100] {
            #expect(L10n.format(format, language: "system", supported: shipped, preferred: preferred, arguments: ["Moon", n])
                == String(format: format, "Moon", n))
        }
    }

    @Test("Arabic preferences: Arabic dates, times, months and six-form plurals", arguments: arabicPreferences)
    func arabicFollows(preferred: [String]) throws {
        let locale = try #require(DisplayLocale.explicitLocale(language: "system", supported: shipped, preferred: preferred,
                                                               systemLocale: us))
        #expect(locale.language.languageCode?.identifier == "ar")
        let time = PrayerTimes.timeFormatter(for: utc, use24Hour: false, language: "system", supported: shipped,
                                             preferred: preferred, systemLocale: us).string(from: sample)
        #expect(arabicScript(time) && !latinLetter(time))
        let gregorian = sample.formattedGregorianDate(language: "system", supported: shipped, preferred: preferred, systemLocale: us)
        #expect(arabicScript(gregorian) && !latinLetter(gregorian))
        let month = HijriMonthNames.name(month: 6, language: "system", supported: shipped, preferred: preferred, systemLocale: us)
        #expect(month == HijriMonthNames.name(month: 6, language: "ar", systemLocale: us))
        #expect(arabicScript(month))
        let hijri = HijriDateText.string(for: sample, offset: 0, language: "system", withEra: true,
                                         supported: shipped, preferred: preferred, systemLocale: us)
        #expect(arabicScript(hijri) && !latinLetter(hijri))

        // Strings and formatting agree: the Arabic table with the Arabic plural rules.
        let format = L10n.string("fixture.plural.minutes", language: "system", bundle: .module, preferred: preferred)
        func minutes(_ n: Int) -> String {
            L10n.format(format, language: "system", supported: shipped, preferred: preferred, systemLocale: us, arguments: [n])
        }
        #expect(minutes(0).hasPrefix("صفر"))
        #expect(minutes(1).hasPrefix("واحد"))
        #expect(minutes(2).hasPrefix("اثنان"))
        #expect(minutes(3).hasPrefix("قليل"))
        #expect(minutes(11).hasPrefix("كثير"))
        #expect(minutes(100).hasPrefix("آخر"))
    }
}
