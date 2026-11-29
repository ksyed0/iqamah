import SwiftUI

/// The only SwiftUI dependency of `L10n`, isolated so `L10n.swift` stays Foundation-only.
public extension L10n {
    /// RTL for `ar ur fa ps` (with any region/script suffix), LTR otherwise.
    /// `"system"` resolves through `L10n.effectiveLanguage` against the host bundle's shipped
    /// localizations (i18n Task 15e), never the raw first OS preference. Roots still go through
    /// `LanguageEnvironment.resolve`, which injects nothing for `"system"`.
    static func layoutDirection(for language: String) -> LayoutDirection {
        isRightToLeft(language) ? .rightToLeft : .leftToRight
    }
}

public extension View {
    /// Applies the in-app language to a SwiftUI root (i18n Task 10). Decided by
    /// `LanguageEnvironment.resolve`: only an explicit, shipped language injects `\.locale`
    /// (`AppLocale.make`) and `\.layoutDirection`; `"system"` (or a stale code) injects nothing,
    /// so the root inherits the system's values exactly as before. App roots pass
    /// `LaunchLanguage.current` with the core catalog's languages; extensions pass their own
    /// language and their own bundle's localizations.
    func appLanguageEnvironment(_ language: String, supported: [String], explicitUse24HourTime: Bool?) -> some View {
        modifier(AppLanguageEnvironmentModifier(
            resolution: LanguageEnvironment.resolve(launchLanguage: language, supported: supported,
                                                    explicitUse24HourTime: explicitUse24HourTime)
        ))
    }

    /// App roots: the process launch language, validated against the IqamahCore catalog.
    func appLaunchLanguageEnvironment(explicitUse24HourTime: Bool?) -> some View {
        appLanguageEnvironment(LaunchLanguage.current,
                               supported: AppLocale.supportedLanguages(bundle: L10n.coreBundle),
                               explicitUse24HourTime: explicitUse24HourTime)
    }
}

/// Re-injects the inherited value when the resolution says "inherit", so nothing changes for
/// `"system"`.
private struct AppLanguageEnvironmentModifier: ViewModifier {
    let resolution: LanguageEnvironment.Resolution
    @Environment(\.locale) private var inheritedLocale
    @Environment(\.layoutDirection) private var inheritedDirection

    func body(content: Content) -> some View {
        content
            .environment(\.locale, resolution.locale ?? inheritedLocale)
            .environment(\.layoutDirection, resolution.isRightToLeft.map { $0 ? .rightToLeft : .leftToRight } ?? inheritedDirection)
    }
}
