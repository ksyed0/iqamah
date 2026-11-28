import Foundation

/// The pure decision behind every SwiftUI root's `\.locale` / `\.layoutDirection` injection
/// (i18n Task 10, fix round 1). Foundation-only, so the Live Activity (which compiles this file
/// directly) uses the same rule.
///
/// Rule: only an explicit, **validated** (shipped) language injects anything. `"system"` — and a
/// stale code the bundle no longer ships — injects nothing, so the views inherit the system's
/// locale and layout direction exactly as before Task 10. When a direction is still needed for
/// `"system"`, it comes from the best match among the languages the app ships
/// (`Bundle.preferredLocalizations(from:forPreferences:)`), never the raw OS language list: an
/// English-only build on an Arabic device stays LTR.
public enum LanguageEnvironment {
    public struct Resolution: Equatable {
        /// The locale to inject, or nil to inherit the environment's.
        public let locale: Locale?
        /// The direction to inject (`true` = RTL), or nil to inherit the environment's.
        public let isRightToLeft: Bool?
        /// The language the UI actually shows: the validated choice, or for `"system"` the
        /// shipped localization that best matches `preferred`.
        public let effectiveLanguage: String
        /// Direction of `effectiveLanguage`.
        public var effectiveIsRightToLeft: Bool { L10n.isRightToLeft(effectiveLanguage) }
        /// True when anything is injected.
        public var injects: Bool { locale != nil || isRightToLeft != nil }
    }

    /// `"system"` for nil, `"system"`, or a code not in `supported`; otherwise the code.
    /// (Here rather than in `LaunchLanguage` so this file stays free of `Bundle.module`.)
    public static func validate(_ stored: String?, supported: [String]) -> String {
        guard let stored, stored != "system", supported.contains(stored) else { return "system" }
        return stored
    }

    /// - Parameters:
    ///   - launchLanguage: the snapshot (`LaunchLanguage.current`) or an extension's language.
    ///   - supported: the localizations the relevant bundle ships (`AppLocale.supportedLanguages`).
    ///   - preferred: the OS preference list (normally `Locale.preferredLanguages`).
    ///   - systemLocale: normally `Locale.current`.
    ///   - explicitUse24HourTime: the app's 24-hour setting if the user set it, else nil.
    public static func resolve(
        launchLanguage: String,
        supported: [String],
        preferred: [String] = Locale.preferredLanguages,
        systemLocale: Locale = .current,
        explicitUse24HourTime: Bool?
    ) -> Resolution {
        let validated = validate(launchLanguage, supported: supported)
        guard validated != "system" else {
            // The same resolver L10n.string and DisplayLocale use (i18n Task 15e).
            return Resolution(locale: nil, isRightToLeft: nil,
                              effectiveLanguage: L10n.effectiveLanguage("system", supported: supported, preferred: preferred))
        }
        return Resolution(
            locale: AppLocale.make(language: validated, systemLocale: systemLocale, use24HourTime: explicitUse24HourTime),
            isRightToLeft: L10n.isRightToLeft(validated),
            effectiveLanguage: validated
        )
    }
}
