import SwiftUI

/// The only SwiftUI dependency of `L10n`, isolated so `L10n.swift` stays Foundation-only.
public extension L10n {
    /// RTL for `ar ur fa ps` (with any region/script suffix), LTR otherwise.
    /// `"system"` resolves via the first preferred language.
    static func layoutDirection(for language: String) -> LayoutDirection {
        isRightToLeft(language) ? .rightToLeft : .leftToRight
    }
}

public extension View {
    /// Applies the in-app language to a SwiftUI root (i18n Task 10): `\.locale` from
    /// `AppLocale.make` (language + system region/numbering + the app's hour cycle) and
    /// `\.layoutDirection` from `L10n.layoutDirection(for:)`. App roots pass
    /// `LaunchLanguage.current`; extensions pass their own language helper's value.
    func appLanguageEnvironment(_ language: String, use24HourTime: Bool, systemLocale: Locale = .current) -> some View {
        environment(\.locale, AppLocale.make(language: language, systemLocale: systemLocale, use24HourTime: use24HourTime))
            .environment(\.layoutDirection, L10n.layoutDirection(for: language))
    }
}
