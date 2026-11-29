import Foundation
@testable import IqamahCore
import Testing

/// Whole-branch review I1: the "old behaviour" for an English effective language is the BASE
/// (3839704) behaviour — `DateFormatter()` with only `dateFormat` set, i.e. the current locale —
/// not an `en_US` pin. These tests inject a current-locale seam (`systemLocale:`) and compare with
/// a plain formatter built the base way under that locale, so en_GB/en_AU keep "am"/"pm" and an
/// en_SA-style locale keeps its own calendar on the date line.

private let utc = TimeZone(identifier: "UTC")!
/// 2026-11-28 14:24 UTC (afternoon, so the day period is PM).
private let afternoon = Date(timeIntervalSince1970: 1_795_875_840)
private let shipped = ["en", "ar"]

private func baseTime(_ locale: Locale, use24: Bool) -> String {
    let f = DateFormatter()
    f.locale = locale // stands in for the process's current locale
    f.dateFormat = use24 ? "HH:mm" : "h:mm a"
    f.timeZone = utc
    return f.string(from: afternoon)
}

private func baseDate(_ locale: Locale, _ format: String) -> String {
    let f = DateFormatter()
    f.locale = locale
    f.dateFormat = format
    f.timeZone = utc
    return f.string(from: afternoon)
}

@Suite("English effective language keeps the base (current-locale) formatting")
struct BaseLocaleBehaviourTests {
    @Test("12/24-hour time equals a plain base formatter under the system locale",
          arguments: ["en_GB", "en_AU", "en_IE", "en_US", "en_SA", "fr_FR"], ["system", "en"])
    func time(identifier: String, language: String) {
        let system = Locale(identifier: identifier)
        for use24 in [false, true] {
            let f = PrayerTimes.timeFormatter(for: utc, use24Hour: use24, language: language,
                                              supported: shipped, preferred: ["en-GB"], systemLocale: system)
            #expect(f.string(from: afternoon) == baseTime(system, use24: use24))
        }
    }

    @Test("en_GB and en_AU say 'pm' in lowercase, as base did (the en_US pin said 'PM')", arguments: ["en_GB", "en_AU"])
    func lowercaseDayPeriod(identifier: String) {
        let s = PrayerTimes.timeFormatter(for: utc, use24Hour: false, language: "system", supported: shipped,
                                          preferred: ["en-GB"], systemLocale: Locale(identifier: identifier))
            .string(from: afternoon)
        #expect(s.hasSuffix("pm"), "\(identifier): \(s)")
        #expect(!s.contains("PM"))
    }

    @Test("the Gregorian date line follows the system locale's calendar, as base did",
          arguments: ["en_SA", "en_GB", "en_US", "en_US@calendar=islamic-umalqura"])
    func gregorianLine(identifier: String) {
        let system = Locale(identifier: identifier)
        let s = afternoon.formattedGregorianDate(language: "system", supported: shipped, preferred: ["en"],
                                                 systemLocale: system)
        let base = DateFormatter()
        base.locale = system
        base.dateFormat = "EEEE, MMMM d, yyyy"
        #expect(s == base.string(from: afternoon))
    }

    @Test("configureTime/configureDate leave the locale unset without a seam (base: current locale)")
    func unsetWithoutSeam() {
        let t = DateFormatter()
        DisplayLocale.configureTime(t, format: "h:mm a", language: "system", supported: shipped, preferred: ["en"])
        #expect(t.locale == DateFormatter().locale)
        let d = DateFormatter()
        DisplayLocale.configureDate(d, englishFormat: "MMMM yyyy", template: "MMMMyyyy", language: "en")
        #expect(d.locale == DateFormatter().locale)
        #expect(d.calendar == DateFormatter().calendar)
    }

    @Test("an explicit @numbers= override in the system locale is honoured, as base did")
    func numberingOverride() {
        let system = Locale(identifier: "en_US@numbers=arab")
        let s = PrayerTimes.timeFormatter(for: utc, use24Hour: true, language: "system", supported: shipped,
                                          preferred: ["en"], systemLocale: system).string(from: afternoon)
        #expect(s == baseTime(system, use24: true))
    }

    @Test("Hijri popover-style line for English is the app's text (base had no formatter there)")
    func hijriEnglishUnchanged() {
        let text = HijriDateText.string(for: afternoon, offset: 0, language: "system", withEra: true,
                                        supported: shipped, preferred: ["en-GB"], systemLocale: Locale(identifier: "en_GB"))
        #expect(text.hasSuffix(" AH"))
        #expect(text == HijriDateText.string(for: afternoon, offset: 0, language: "en", withEra: true))
    }
}
