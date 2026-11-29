import Foundation

/// Loader for the checked-in `native-reviewed.json` (Resources). Kept apart from
/// `LanguageOptions.swift` so that file never references `Bundle.module`.
public extension LanguageOptions {
    /// Codes with a recorded native review, from `bundle`'s `native-reviewed.json`
    /// (default: the IqamahCore resource bundle). Missing file → empty set.
    static func nativeReviewed(bundle: Bundle = L10n.coreBundle) -> Set<String> {
        guard let url = bundle.url(forResource: "native-reviewed", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        return nativeReviewed(json: data)
    }
}
