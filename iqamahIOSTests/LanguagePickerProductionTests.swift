import Foundation
import IqamahCore
import Testing
@testable import iqamah_iOS

/// i18n Task 10 — the shipped picker, built from the hosted app's real `Bundle.main` and the
/// IqamahCore catalog bundle. A language is listed only when BOTH the app catalog and the core catalog
/// carry it (every wave adds languages, so the expectation is read from the catalogs, not hard-coded).
@Suite("Language picker (hosted app bundle)")
@MainActor
struct LanguagePickerProductionTests {
    /// Languages with at least one localization in the catalog at `relativePath` (plus `en`).
    private static func languages(in relativePath: String, file: String = #filePath) -> Set<String> {
        let repo = URL(fileURLWithPath: file).deletingLastPathComponent().deletingLastPathComponent()
        guard let data = try? Data(contentsOf: repo.appendingPathComponent(relativePath)),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let strings = json["strings"] as? [String: Any] else { return [] }
        var found: Set<String> = ["en"]
        for case let entry as [String: Any] in strings.values {
            if let localizations = entry["localizations"] as? [String: Any] {
                found.formUnion(localizations.keys)
            }
        }
        return found
    }

    @Test("the shipped picker lists System Language and exactly the languages both catalogs carry; all but English are Beta")
    func productionRows() {
        let rows = LanguagePickerView.productionOptions
        let expected = Self.languages(in: "iqamah/Localizable.xcstrings")
            .intersection(Self.languages(in: "Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings"))
        #expect(rows.first?.code == "system")
        #expect(Set(rows.map(\.code)) == expected.union(["system"]))
        #expect(expected.isSuperset(of: ["en", "ar"]), "the Arabic pilot ships")
        #expect(rows.first { $0.code == "ar" }?.isBeta == true, "native-reviewed.json is empty")
        #expect(rows.first { $0.code == "en" }?.isBeta == false)
        // Plan order, whatever order Bundle.localizations returns.
        let known = LanguageOptions.pickerOrder.filter(expected.contains)
        #expect(rows.dropFirst().map(\.code).prefix(known.count).elementsEqual(known))
    }
}
