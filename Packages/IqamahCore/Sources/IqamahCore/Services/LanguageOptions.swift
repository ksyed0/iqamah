import Foundation

/// One row of the in-app language picker (i18n Task 10, spec §6.1 / §6.4 item 6).
public struct LanguageOption: Equatable, Hashable, Sendable, Identifiable {
    /// The picker value meaning "follow the system language".
    public static let systemCode = "system"

    /// `"system"` or a BCP-47 code.
    public let code: String
    /// The language's own name in its own language (العربية, Türkçe). Empty for the System row,
    /// whose label is the localised "System Language" string supplied by the view.
    public let endonym: String
    /// True for every language without a recorded native review (`native-reviewed.json`).
    public let isBeta: Bool

    public var id: String { code }
    public var isSystem: Bool { code == Self.systemCode }

    public init(code: String, endonym: String, isBeta: Bool) {
        self.code = code
        self.endonym = endonym
        self.isBeta = isBeta
    }
}

public enum LanguageOptions {
    /// System row first, then one row per supported language in the given order.
    /// Beta rule: `baseLanguage(code) != "en" && !nativeReviewed.contains(code)`. English is the
    /// source language, not a translation, so `en`/`en-GB` are never Beta. The System row is
    /// never Beta.
    public static func make(supported: [String], nativeReviewed: Set<String>) -> [LanguageOption] {
        var seen = Set<String>()
        let codes = supported.filter { $0 != "Base" && $0 != LanguageOption.systemCode && seen.insert($0).inserted }
        return [LanguageOption(code: LanguageOption.systemCode, endonym: "", isBeta: false)]
            + codes.map { LanguageOption(code: $0, endonym: endonym(for: $0), isBeta: isBeta($0, nativeReviewed: nativeReviewed)) }
    }

    /// See `make(supported:nativeReviewed:)`.
    public static func isBeta(_ code: String, nativeReviewed: Set<String>) -> Bool {
        L10n.baseLanguageCode(code) != "en" && !nativeReviewed.contains(code)
    }

    /// The language's name in itself, first letter capitalised in that language's rules
    /// (`Locale(identifier: code).localizedString(forIdentifier: code)`); the code if unknown.
    public static func endonym(for code: String) -> String {
        let locale = Locale(identifier: code)
        guard let name = locale.localizedString(forIdentifier: code), let first = name.first else { return code }
        return String(first).uppercased(with: locale) + name.dropFirst()
    }

    /// Languages a user can pick: those the core catalog ships **and** the app bundle ships,
    /// in the core bundle's order (`Base` excluded). Today both are English-only → `["en"]`.
    public static func supportedCodes(core: Bundle, app: Bundle) -> [String] {
        let appCodes = Set(AppLocale.supportedLanguages(bundle: app))
        return AppLocale.supportedLanguages(bundle: core).filter { appCodes.contains($0) }
    }

    /// Decodes a `native-reviewed.json` array of language codes. Malformed data → empty set
    /// (every language stays Beta: the safe direction).
    public static func nativeReviewed(json data: Data) -> Set<String> {
        Set((try? JSONDecoder().decode([String].self, from: data)) ?? [])
    }
}
