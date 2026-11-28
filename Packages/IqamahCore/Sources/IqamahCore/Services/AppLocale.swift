import Foundation

/// Builds the formatting `Locale` for the in-app language. i18n spec §6.1 + addendum.
///
/// Rule: selected language (+ its script) with the **system region**; numbering system =
/// the system locale's explicit `@numbers=` override if present, otherwise the CLDR
/// default for (language, region) — so `ar` + `MA`, `ur` + `PK` and `ar` + `US` give Latin
/// digits and `fa` + `IR` gives extended Arabic-Indic. The hour cycle is an app setting
/// (`SettingsManager.use24HourTime`), never taken from the system. Foundation-only.
public enum AppLocale {
    /// Languages the bundle ships, excluding `Base` (and duplicates). `en` is included when
    /// the bundle has it.
    public static func supportedLanguages(bundle: Bundle) -> [String] {
        var seen = Set<String>()
        return bundle.localizations.filter { $0 != "Base" && seen.insert($0).inserted }
    }

    /// - Parameters:
    ///   - language: `"system"` or a BCP-47 / `ll_RR` code. Only language + script are used.
    ///   - systemLocale: normally `Locale.current`; supplies region and any explicit numbering override.
    ///   - use24HourTime: the app's `use24HourTime`. **Production callers must pass
    ///     `SettingsManager.use24HourTime`** — the hour cycle is an app setting. `nil` exists
    ///     only for callers that do not format times; it leaves the CLDR default for
    ///     (language, region). The system's own hour-cycle override is always ignored.
    public static func make(language: String, systemLocale: Locale, use24HourTime: Bool? = nil) -> Locale {
        let selected: Locale.Language = language == "system"
            ? systemLocale.language
            : Locale.Language(identifier: language.replacingOccurrences(of: "_", with: "-"))

        var components = Locale.Components(
            languageCode: selected.languageCode,
            script: selected.script,
            languageRegion: systemLocale.region ?? selected.region
        )
        // Components built from a locale carry `numberingSystem` only when it was set
        // explicitly (`@numbers=`); otherwise nil → CLDR default for language + region.
        if let explicitNumbers = Locale.Components(locale: systemLocale).numberingSystem {
            components.numberingSystem = explicitNumbers
        }
        if let use24HourTime {
            components.hourCycle = use24HourTime ? .zeroToTwentyThree : .oneToTwelve
        }
        return Locale(components: components)
    }
}
