import IqamahCore
import Testing
@testable import iqamah_iOS

/// i18n Task 10 — the shipped picker, built from the hosted app's real `Bundle.main` and the
/// IqamahCore catalog bundle. The Arabic pilot (Task 15) ships `ar`, Beta until a native review.
@Suite("Language picker (hosted app bundle)")
@MainActor
struct LanguagePickerProductionTests {
    @Test("the shipped picker lists System Language, English and Arabic; Arabic is Beta")
    func productionRows() {
        let rows = LanguagePickerView.productionOptions
        // Order follows Bundle.localizations, which is not guaranteed: compare as a set.
        #expect(rows.first?.code == "system")
        #expect(Set(rows.map(\.code)) == ["system", "en", "ar"])
        #expect(rows.first { $0.code == "ar" }?.isBeta == true, "native-reviewed.json is empty")
        #expect(rows.first { $0.code == "en" }?.isBeta == false)
    }
}
