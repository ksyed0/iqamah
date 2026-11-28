import Foundation
@testable import IqamahCore
import Testing

/// i18n Task 8 — `AppLocale.make` rule: selected language + system region; numbering
/// system = the system locale's explicit `@numbers=` override if present, otherwise the
/// CLDR default for (language, region); hour cycle from the app's `use24HourTime`.
/// Digit expectations are verified empirically by formatting 123.
@Suite("AppLocale")
struct AppLocaleTests {
    private static func digits(_ locale: Locale) -> String {
        let f = NumberFormatter()
        f.locale = locale
        return f.string(from: 123) ?? ""
    }

    private static let latin = "123"
    private static let arabicIndic = "\u{0661}\u{0662}\u{0663}" // ١٢٣
    private static let extendedArabicIndic = "\u{06F1}\u{06F2}\u{06F3}" // ۱۲۳

    @Test("ar with system ar_MA -> Latin digits")
    func arMorocco() {
        let l = AppLocale.make(language: "ar", systemLocale: Locale(identifier: "ar_MA"))
        #expect(l.language.languageCode?.identifier == "ar")
        #expect(l.region?.identifier == "MA")
        #expect(l.numberingSystem.identifier == "latn")
        #expect(Self.digits(l) == Self.latin)
    }

    @Test("ur with system ur_PK -> Latin digits")
    func urPakistan() {
        let l = AppLocale.make(language: "ur", systemLocale: Locale(identifier: "ur_PK"))
        #expect(l.numberingSystem.identifier == "latn")
        #expect(Self.digits(l) == Self.latin)
    }

    @Test("fa with system fa_IR -> extended Arabic-Indic digits")
    func faIran() {
        let l = AppLocale.make(language: "fa", systemLocale: Locale(identifier: "fa_IR"))
        #expect(l.numberingSystem.identifier == "arabext")
        #expect(Self.digits(l) == Self.extendedArabicIndic)
    }

    @Test("ar with system en_US -> Latin digits (system region wins)")
    func arUS() {
        let l = AppLocale.make(language: "ar", systemLocale: Locale(identifier: "en_US"))
        #expect(l.language.languageCode?.identifier == "ar")
        #expect(l.region?.identifier == "US")
        #expect(Self.digits(l) == Self.latin)
    }

    @Test("ar with system ar_EG -> CLDR default Arabic-Indic digits")
    func arEgypt() {
        let l = AppLocale.make(language: "ar", systemLocale: Locale(identifier: "ar_EG"))
        #expect(Self.digits(l) == Self.arabicIndic)
    }

    @Test("explicit system @numbers= override wins over the CLDR default")
    func explicitNumbersOverride() {
        let latnInEgypt = AppLocale.make(language: "ar", systemLocale: Locale(identifier: "ar_EG@numbers=latn"))
        #expect(Self.digits(latnInEgypt) == Self.latin)
        let arabInUS = AppLocale.make(language: "ar", systemLocale: Locale(identifier: "en_US@numbers=arab"))
        #expect(Self.digits(arabInUS) == Self.arabicIndic)
    }

    @Test("hour cycle: an explicit app setting overrides; unset (nil) keeps the system's")
    func hourCycle() {
        let sys = Locale(identifier: "en_US@hours=h23")
        #expect(AppLocale.make(language: "en", systemLocale: sys, use24HourTime: false).hourCycle == .oneToTwelve)
        #expect(AppLocale.make(language: "en", systemLocale: Locale(identifier: "en_US"), use24HourTime: true).hourCycle == .zeroToTwentyThree)
        // nil = the user never set the app's 24-hour toggle: the system's explicit h23 is kept…
        #expect(AppLocale.make(language: "en", systemLocale: sys).hourCycle == .zeroToTwentyThree)
        // …and with no system override, the CLDR default for (language, region) applies.
        #expect(AppLocale.make(language: "en", systemLocale: Locale(identifier: "en_US")).hourCycle == .oneToTwelve)
        #expect(AppLocale.make(language: "en", systemLocale: Locale(identifier: "en_GB")).hourCycle == .zeroToTwentyThree)
    }

    @Test("a Buddhist-calendar system locale keeps its calendar")
    func buddhistCalendarPreserved() {
        let l = AppLocale.make(language: "ar", systemLocale: Locale(identifier: "th_TH@calendar=buddhist"))
        #expect(l.calendar.identifier == .buddhist)
        #expect(l.language.languageCode == .arabic)
        #expect(l.region?.identifier == "TH")
    }

    @Test("an en_GB system keeps GB region, Monday week start and UK measurement")
    func enGBPreserved() {
        let l = AppLocale.make(language: "tr", systemLocale: Locale(identifier: "en_GB"))
        #expect(l.language.languageCode?.identifier == "tr")
        #expect(l.region?.identifier == "GB")
        #expect(l.firstDayOfWeek == .monday)
        #expect(l.measurementSystem == .uk)
    }

    @Test("explicit system first-weekday, measurement and collation overrides are carried over")
    func explicitOverridesPreserved() {
        let l = AppLocale.make(language: "ar", systemLocale: Locale(identifier: "en_US@fw=mon;measure=metric;collation=phonebook"))
        #expect(l.firstDayOfWeek == .monday)
        #expect(l.measurementSystem == .metric)
        #expect(l.collation.identifier == "phonebook")
        #expect(l.language.languageCode == .arabic)
    }

    @Test("system language uses the system locale's language")
    func systemLanguage() {
        let l = AppLocale.make(language: "system", systemLocale: Locale(identifier: "tr_TR"))
        #expect(l.language.languageCode?.identifier == "tr")
        #expect(l.region?.identifier == "TR")
    }

    @Test("supportedLanguages lists bundle localizations without Base")
    func supported() {
        let langs = AppLocale.supportedLanguages(bundle: Bundle.module)
        #expect(langs.contains("ar"))
        #expect(langs.contains("en"))
        #expect(!langs.contains("Base"))
        #expect(Set(langs).count == langs.count)
    }
}
