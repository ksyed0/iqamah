import Foundation

/// Builds the formatting `Locale` for the in-app language. i18n spec §6.1 + addendum.
///
/// Rule: selected language (+ its script) with the **system region**; numbering system =
/// the system locale's explicit `@numbers=` override if present, otherwise the CLDR
/// default for (language, region) — so `ar` + `MA`, `ur` + `PK` and `ar` + `US` give Latin
/// digits and `fa` + `IR` gives extended Arabic-Indic. The system's calendar, week start,
/// measurement and collation are kept; the hour cycle follows the app's 24-hour setting only
/// when the user set it, else the system's. Foundation-only.
public enum AppLocale {
    /// Languages the bundle ships, excluding `Base` (and duplicates). `en` is included when
    /// the bundle has it.
    public static func supportedLanguages(bundle: Bundle) -> [String] {
        var seen = Set<String>()
        return bundle.localizations.filter { $0 != "Base" && seen.insert($0).inserted }
    }

    /// - Parameters:
    ///   - language: `"system"` or a BCP-47 / `ll_RR` code. Only language + script are used.
    ///   - systemLocale: normally `Locale.current`. Everything except the language is carried
    ///     over from it: region (incl. an `rg` override), calendar, first weekday, measurement
    ///     system, collation, explicit numbering (`@numbers=`) and explicit hour cycle.
    ///   - use24HourTime: the app's 24-hour setting **only if the user set it**
    ///     (`SettingsManager.explicitUse24HourTime`). `nil` keeps the system's hour cycle (its
    ///     explicit override, else the CLDR default for language + region).
    public static func make(language: String, systemLocale: Locale, use24HourTime: Bool? = nil) -> Locale {
        let selected: Locale.Language = language == "system"
            ? systemLocale.language
            : Locale.Language(identifier: language.replacingOccurrences(of: "_", with: "-"))

        // Components built from a locale carry only what it sets explicitly (`@numbers=`,
        // `@hours=`, `@calendar=`, `@fw=`, …); unset fields stay nil → CLDR defaults for the new
        // language + the system region.
        var components = Locale.Components(locale: systemLocale)
        components.languageComponents = Locale.Language.Components(
            languageCode: selected.languageCode,
            script: selected.script,
            region: systemLocale.region ?? selected.region
        )
        if let use24HourTime {
            components.hourCycle = use24HourTime ? .zeroToTwentyThree : .oneToTwelve
        }
        return Locale(components: components)
    }
}
