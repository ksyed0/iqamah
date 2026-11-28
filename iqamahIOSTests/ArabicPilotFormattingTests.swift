import Foundation
import IqamahCore
import Testing
@testable import iqamah_iOS

/// i18n Task 15d — the Arabic pilot fixes F1 and F5 against the **production** app catalog in
/// the hosted app's `Bundle.main`, through the exact calls `PrayerTimeRow` and `PrayerTimesView`
/// make (`L10n.string` straight into `L10n.format`). English must stay byte-identical to the
/// old `String(format:)` call; Arabic must pick its plural forms.
@Suite("Arabic pilot formatting (hosted app catalog)")
struct ArabicPilotFormattingTests {
    private let us = Locale(identifier: "en_US")

    private func adjusted(_ language: String, _ n: Int) -> String {
        L10n.format(L10n.string("prayerRow.a11y.adjusted", language: language, bundle: .main, comment: "test"),
                    language: language, systemLocale: us, arguments: [n])
    }

    private func moon(_ language: String, _ days: Int) -> String {
        L10n.format(L10n.string("moon.phase.a11y", language: language, bundle: .main, comment: "test"),
                    language: language, systemLocale: us, arguments: ["Full", days])
    }

    @Test("the app bundle ships ar")
    func shipsArabic() {
        #expect(Bundle.main.localizations.contains("ar"))
    }

    /// The production catalog's `ar` plural forms, read from the checked-in source catalog.
    private static func arabicForms(_ key: String, file: StaticString = #filePath) throws -> [String: String] {
        let repo = URL(fileURLWithPath: "\(file)").deletingLastPathComponent().deletingLastPathComponent()
        let data = try Data(contentsOf: repo.appendingPathComponent("iqamah/Localizable.xcstrings"))
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        let entry = try #require((json["strings"] as? [String: Any])?[key] as? [String: Any])
        let ar = try #require((entry["localizations"] as? [String: Any])?["ar"] as? [String: Any])
        let variations: [String: Any]
        if let subs = ar["substitutions"] as? [String: Any], let days = subs["days"] as? [String: Any] {
            variations = try #require(days["variations"] as? [String: Any])
        } else {
            variations = try #require(ar["variations"] as? [String: Any])
        }
        let plural = try #require(variations["plural"] as? [String: Any])
        var forms: [String: String] = [:]
        for (category, value) in plural {
            let unit = try #require((value as? [String: Any])?["stringUnit"] as? [String: Any])
            forms[category] = try #require(unit["value"] as? String)
        }
        return forms
    }

    /// CLDR Arabic plural category for each count used below.
    private static let cases: [(n: Int, category: String)] = [
        (0, "zero"), (1, "one"), (2, "two"), (3, "few"), (11, "many"), (100, "other"),
    ]

    private var arabicLocale: Locale { AppLocale.make(language: "ar", systemLocale: us) }

    @Test("prayerRow.a11y.adjusted in Arabic: each of the six catalog forms for 0/1/2/3/11/100")
    func adjustedArabic() throws {
        let forms = try Self.arabicForms("prayerRow.a11y.adjusted")
        #expect(Set(forms.keys) == ["zero", "one", "two", "few", "many", "other"])
        for (n, category) in Self.cases {
            let form = try #require(forms[category])
            let expected = String(format: form, locale: arabicLocale, n)
            #expect(adjusted("ar", n) == expected, "n=\(n) should use the \(category) form")
        }
        #expect(adjusted("ar", 2) != String(format: try #require(forms["other"]), locale: arabicLocale, 2))
        #expect(adjusted("ar", 3) != String(format: try #require(forms["other"]), locale: arabicLocale, 3))
    }

    @Test("moon.phase.a11y in Arabic: each of the six catalog forms for 0/1/2/3/11/100")
    func moonArabic() throws {
        let forms = try Self.arabicForms("moon.phase.a11y")
        #expect(Set(forms.keys) == ["zero", "one", "two", "few", "many", "other"])
        for (n, category) in Self.cases {
            let form = try #require(forms[category])
            let number = String(format: "%lld", locale: arabicLocale, n)
            let expected = form.replacingOccurrences(of: "%arg", with: number)
            #expect(moon("ar", n).contains(expected), "n=\(n): \(moon("ar", n)) should contain the \(category) form \(expected)")
        }
        // 1 and 11 (one vs many) and 0 vs 100 (zero vs other) are told apart where the forms differ.
        #expect(moon("ar", 1).contains("يوم واحد") && !moon("ar", 11).contains("يوم واحد"))
        #expect(moon("ar", 11).contains("يومًا") && !moon("ar", 100).contains("يومًا"))
    }

    @Test("English is byte-identical to the old String(format:) call", arguments: ["system", "en"], [1, 2, 3, 11, -2])
    func englishUnchanged(language: String, n: Int) {
        let adjustedFormat = L10n.string("prayerRow.a11y.adjusted", language: language, bundle: .main, comment: "test")
        #expect(adjusted(language, n) == String(format: adjustedFormat, n))
        let moonFormat = L10n.string("moon.phase.a11y", language: language, bundle: .main, comment: "test")
        #expect(moon(language, n) == String(format: moonFormat, "Full", n))
        #expect(adjusted("en", 1) == "adjusted 1 min")
        #expect(moon("en", 1) == "Full, 1 days old")
    }

    @Test("a11y.listSeparator: English ', ' exactly; Arabic '، '")
    func listSeparator() {
        #expect(L10n.string("a11y.listSeparator", language: "en", bundle: .main, comment: "test") == ", ")
        #expect(L10n.string("a11y.listSeparator", language: "system", bundle: .main, comment: "test") == ", ")
        #expect(L10n.string("a11y.listSeparator", language: "ar", bundle: .main, comment: "test") == "، ")
    }
}
