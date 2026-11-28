import Foundation

/// Shared string resolver for every target (app UI, AppKit status item/menu,
/// notifications, widgets, Live Activity). i18n spec §6.1.
///
/// `String(localized:locale:)` does not choose the language of the lookup — it only
/// affects formatting — so strings are resolved through the bundle's
/// `<language>.lproj` sub-bundle explicitly. Built bundles contain compiled
/// `.lproj/Localizable.strings` (from `Localizable.xcstrings`), which is what this reads.
///
/// This file is Foundation-only on purpose so it can later be compiled into targets
/// that do not link IqamahCore. The SwiftUI `LayoutDirection` wrapper lives in
/// `L10n+LayoutDirection.swift`.
public enum L10n {
    /// Base language codes laid out right-to-left. Explicit list (spec §4 languages);
    /// everything else is left-to-right.
    static let rightToLeftLanguages: Set<String> = ["ar", "ur", "fa", "ps"]

    /// Resolves `key` in `language` (`"system"` or a BCP-47 / `ll_RR` code).
    ///
    /// Lookup order: best-matching `<language>.lproj` (exact, then base language,
    /// e.g. `ar-MA` → `ar`), then the bundle's development localization `.lproj`
    /// (English source), then the bundle's own default lookup. Returns `key` when no
    /// table contains it. `bundle` has no default on purpose: the catalog lives in the
    /// IqamahCore resource bundle, not `Bundle.main`, so callers must name it.
    public static func string(
        _ key: String,
        language: String,
        bundle: Bundle,
        comment: StaticString
    ) -> String {
        string(key, language: language, bundle: bundle, preferred: Locale.preferredLanguages)
    }

    /// Testable core of `string(_:language:bundle:comment:)` with injected OS preferences.
    static func string(_ key: String, language: String, bundle: Bundle, preferred: [String]) -> String {
        let missing = "\u{0}__l10n_missing__"
        for candidate in lookupBundles(language: language, bundle: bundle, preferred: preferred) {
            let value = candidate.localizedString(forKey: key, value: missing, table: nil)
            if value != missing { return value }
        }
        return key
    }

    /// The localizations the host bundle ships (`Bundle.main`: the app in app targets, the
    /// extension's own bundle in an extension), without `Base`.
    public static var hostSupportedLanguages: [String] {
        Bundle.main.localizations.filter { $0 != "Base" }
    }

    /// The one resolver for `"system"` (i18n Task 15e): the shipped localization in `supported`
    /// that best matches the OS preference list — the same rule Foundation uses to pick the
    /// bundle's `.lproj`, so strings, layout direction, dates and plurals all agree with what the
    /// system shows (`["ur", "ar"]` with `[en, ar]` → `"ar"`; `["fr"]` → `"en"`). An explicit
    /// code is returned unchanged (callers validate it). Never the raw first preference.
    public static func effectiveLanguage(
        _ language: String,
        supported: [String],
        preferred: [String] = Locale.preferredLanguages
    ) -> String {
        guard language == "system" else { return language }
        let available = supported.filter { $0 != "Base" }
        return Bundle.preferredLocalizations(from: available, forPreferences: preferred).first ?? "en"
    }

    /// `"system"` → `effectiveLanguage` against `supported` (default: the host bundle);
    /// otherwise `language`.
    public static func resolvedLanguage(
        _ language: String,
        supported: [String] = hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages
    ) -> String {
        effectiveLanguage(language, supported: supported, preferred: preferred)
    }

    /// Lowercased ISO 639 base code (`"ar-MA"` / `"ar_EG"` / `"ur-Arab-PK"` → `"ar"`/`"ur"`).
    static func baseLanguageCode(_ language: String) -> String {
        let normalized = language.replacingOccurrences(of: "_", with: "-")
        let code = Locale.Language(identifier: normalized).languageCode?.identifier
            ?? normalized.split(separator: "-").first.map(String.init)
            ?? normalized
        return code.lowercased()
    }

    /// True for right-to-left languages (`ar ur fa ps`, any region/script suffix).
    public static func isRightToLeft(
        _ language: String,
        supported: [String] = hostSupportedLanguages,
        preferred: [String] = Locale.preferredLanguages
    ) -> Bool {
        rightToLeftLanguages.contains(baseLanguageCode(resolvedLanguage(language, supported: supported, preferred: preferred)))
    }

    // MARK: - Lookup chain

    static func lookupBundles(language: String, bundle: Bundle,
                              preferred: [String] = Locale.preferredLanguages) -> [Bundle] {
        var result: [Bundle] = []
        var seen = Set<String>()
        func add(_ lproj: String?) {
            guard let lproj, !seen.contains(lproj),
                  let path = bundle.path(forResource: lproj, ofType: "lproj"),
                  let sub = Bundle(path: path) else { return }
            seen.insert(lproj)
            result.append(sub)
        }

        let available = bundle.localizations
        // "system" resolves against THIS bundle's localizations, so the lookup agrees with the
        // `.lproj` Foundation itself would pick for the same preferences.
        let resolved = resolvedLanguage(language, supported: available, preferred: preferred)
        for wanted in candidateLocalizations(resolved) {
            // Case-insensitive match against what the bundle actually ships.
            add(available.first { $0.caseInsensitiveCompare(wanted) == .orderedSame })
        }
        if let dev = bundle.developmentLocalization {
            add(available.first { $0.caseInsensitiveCompare(dev) == .orderedSame } ?? dev)
        }
        add("en")
        result.append(bundle)
        return result
    }

    /// `"zh_Hant_TW"` → `["zh-Hant-TW", "zh_Hant_TW", "zh-Hant", "zh"]` (most to least specific).
    /// `language` is already resolved (never `"system"`; `lookupBundles` resolves it first).
    static func candidateLocalizations(_ language: String) -> [String] {
        let resolved = language
        let hyphen = resolved.replacingOccurrences(of: "_", with: "-")
        var out = [hyphen, resolved]
        var parts = hyphen.split(separator: "-").map(String.init)
        while parts.count > 1 {
            parts.removeLast()
            out.append(parts.joined(separator: "-"))
        }
        var seen = Set<String>()
        return out.filter { !$0.isEmpty && seen.insert($0).inserted }
    }
}
