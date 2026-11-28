import IqamahCore
import Testing
@testable import iqamah_iOS

/// i18n Task 10 — the shipped picker, built from the hosted app's real `Bundle.main` and the
/// IqamahCore catalog bundle. Step 0 ships English only.
@Suite("Language picker (hosted app bundle)")
@MainActor
struct LanguagePickerProductionTests {
    @Test("the shipped picker lists System Language and English")
    func productionRows() {
        #expect(LanguagePickerView.productionOptions.map(\.code) == ["system", "en"])
    }
}
