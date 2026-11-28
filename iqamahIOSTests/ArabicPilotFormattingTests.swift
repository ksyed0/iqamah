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

    @Test("prayerRow.a11y.adjusted in Arabic: one/two/few/many for 1/2/3/11")
    func adjustedArabic() {
        #expect(adjusted("ar", 1).hasSuffix("دقيقة"))
        #expect(adjusted("ar", 2).hasSuffix("دقيقتين"))
        #expect(adjusted("ar", 3).hasSuffix("دقائق"))
        #expect(adjusted("ar", 11).hasSuffix("دقيقة"))
        #expect(adjusted("ar", 2) != adjusted("ar", 3).replacingOccurrences(of: "3", with: "2"))
    }

    @Test("moon.phase.a11y in Arabic: one/two/few/many for 1/2/3/11")
    func moonArabic() {
        #expect(moon("ar", 1).contains("يوم واحد"))
        #expect(moon("ar", 2).contains("يومان"))
        #expect(moon("ar", 3).contains("أيام"))
        #expect(moon("ar", 11).contains("يومًا"))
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
