import Foundation
@testable import IqamahCore
import SwiftUI
import Testing

/// i18n Task 8 — `L10n` resolves strings through the `<language>.lproj` sub-bundle of a
/// given bundle, independent of the process language. The fixture catalog
/// (`Fixtures/Localizable.xcstrings`, `en` + `ar`) lives in the TEST bundle only.
@Suite("L10n")
struct L10nTests {
    private let bundle = Bundle.module

    @Test("fixture bundle exposes ar and en localizations")
    func fixtureLocalizations() {
        #expect(bundle.localizations.contains("ar"))
        #expect(bundle.localizations.contains("en"))
    }

    @Test("ar resolves to the Arabic value while the process language is English")
    func arabicFromLproj() {
        // The process (test runner) resolves the bundle's default lookup to English:
        // proves the Arabic result below comes from explicit lproj selection.
        #expect(bundle.localizedString(forKey: "greeting", value: nil, table: nil) == "Hello")
        #expect(L10n.string("greeting", language: "ar", bundle: bundle, comment: "test") == "مرحبا")
    }

    @Test("region/script-suffixed codes fall back to the base language lproj")
    func regionSuffix() {
        #expect(L10n.string("greeting", language: "ar-MA", bundle: bundle, comment: "test") == "مرحبا")
        #expect(L10n.string("greeting", language: "ar_EG", bundle: bundle, comment: "test") == "مرحبا")
    }

    @Test("en resolves to the English value")
    func english() {
        #expect(L10n.string("greeting", language: "en", bundle: bundle, comment: "test") == "Hello")
    }

    @Test("unsupported language falls back to the English/source value")
    func unsupportedFallsBack() {
        #expect(L10n.string("greeting", language: "zz", bundle: bundle, comment: "test") == "Hello")
        #expect(L10n.string("greeting", language: "fr", bundle: bundle, comment: "test") == "Hello")
    }

    @Test("key present in en but missing in ar falls back to English")
    func partialTranslationFallsBack() {
        #expect(L10n.string("fixture.english.only", language: "ar", bundle: bundle, comment: "test") == "English only")
    }

    @Test("coreBundle is the IqamahCore resource bundle holding the production catalog")
    func coreBundle() {
        #expect(L10n.coreBundle != Bundle.main)
        #expect(AppLocale.supportedLanguages(bundle: L10n.coreBundle).contains("en"))
        #expect(L10n.string("settings.language.title", language: "en", bundle: L10n.coreBundle, comment: "test") == "Language")
    }

    @Test("missing key returns the key itself")
    func missingKey() {
        #expect(L10n.string("no.such.key", language: "ar", bundle: bundle, comment: "test") == "no.such.key")
    }

    @Test("RTL for ar ur fa ps, including region/script suffixes", arguments: [
        "ar", "ur", "fa", "ps", "ar-MA", "ar_EG", "ur-PK", "fa-IR", "ps-AF", "ur-Arab-PK", "AR",
    ])
    func rtl(_ code: String) {
        #expect(L10n.layoutDirection(for: code) == .rightToLeft)
        #expect(L10n.isRightToLeft(code))
    }

    @Test("LTR otherwise", arguments: ["en", "en-US", "tr", "id", "fr", "de", "zz", "", "ms", "bn"])
    func ltr(_ code: String) {
        #expect(L10n.layoutDirection(for: code) == .leftToRight)
        #expect(!L10n.isRightToLeft(code))
    }

    @Test("system resolves via the best shipped match for the preferences (Task 15e), not the raw first one")
    func systemUsesEffectiveLanguage() {
        #expect(L10n.resolvedLanguage("system", supported: ["en", "ar"], preferred: ["ur", "ar"]) == "ar")
        #expect(L10n.resolvedLanguage("system", supported: ["en", "ar"], preferred: ["fr"]) == "en")
        let effective = L10n.effectiveLanguage("system", supported: L10n.hostSupportedLanguages,
                                               preferred: Locale.preferredLanguages)
        #expect(L10n.layoutDirection(for: "system") == L10n.layoutDirection(for: effective))
        #expect(L10n.resolvedLanguage("system") == effective)
        #expect(L10n.resolvedLanguage("ar") == "ar")
    }
}
