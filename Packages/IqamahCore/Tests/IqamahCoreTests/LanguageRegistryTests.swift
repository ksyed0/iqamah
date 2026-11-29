import Foundation
@testable import IqamahCore
import Testing

/// Test-only view of which languages a String Catalog actually carries a localization for.
/// Reads the checked-in catalog from the repository (like `CatalogGateTests`), so expectations
/// track the source, not hard-coded language lists that every wave would have to edit.
enum CatalogLanguages {
    static let repoRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()

    /// Languages with at least one localization in `relativePath`'s catalog, plus the source language.
    static func languages(in relativePath: String) -> Set<String> {
        let url = repoRoot.appendingPathComponent(relativePath)
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let strings = json["strings"] as? [String: Any] else { return [] }
        var found: Set<String> = [(json["sourceLanguage"] as? String) ?? "en"]
        for case let entry as [String: Any] in strings.values {
            if let localizations = entry["localizations"] as? [String: Any] {
                found.formUnion(localizations.keys)
            }
        }
        return found
    }

    static let core = languages(in: "Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings")
}

/// i18n wave plumbing: the 29 wave languages plus Arabic are registered (picker order, autonyms, RTL,
/// Beta), a language appears in the picker only when a catalog ships it, and `docs/i18n/languages.json`
/// agrees with the Swift registry.
@Suite("Language registry")
struct LanguageRegistryTests {
    static let waves: [[String]] = [
        ["ur", "id", "tr", "fr", "bn", "fa", "ms"],
        ["hi", "ru", "de", "es", "pt-BR", "zh-Hans", "sw", "ha"],
        ["uz", "ps", "so", "az", "kk", "ta", "it", "nl"],
        ["ja", "ko", "zh-Hant", "sq", "bs", "ml"],
    ]
    static var allWaveCodes: [String] { waves.flatMap { $0 } }
    static let rtl: Set<String> = ["ar", "ur", "fa", "ps"]

    @Test("picker order is English, Arabic, then waves 1 to 4: 31 codes, no duplicates")
    func pickerOrderIsTheWavePlan() {
        #expect(LanguageOptions.pickerOrder == ["en", "ar"] + Self.allWaveCodes)
        #expect(LanguageOptions.pickerOrder.count == 31)
        #expect(Set(LanguageOptions.pickerOrder).count == 31)
    }

    @Test("every code has a fixed, non-empty autonym and the table has no extra codes")
    func autonymsCoverEveryCode() {
        #expect(Set(LanguageOptions.autonyms.keys) == Set(LanguageOptions.pickerOrder))
        for code in LanguageOptions.pickerOrder {
            #expect(!LanguageOptions.endonym(for: code).isEmpty, "\(code)")
            #expect(LanguageOptions.endonym(for: code) == LanguageOptions.autonyms[code], "\(code)")
        }
        #expect(LanguageOptions.endonym(for: "uz") == "Oʻzbekcha", "uz is Latin script")
        #expect(LanguageOptions.endonym(for: "kk") == "Қазақ тілі", "kk is Cyrillic")
        #expect(LanguageOptions.endonym(for: "pt-BR") == "Português (Brasil)")
    }

    @Test("an unknown code falls back to the ICU name, then to the code")
    func endonymFallback() {
        #expect(LanguageOptions.endonym(for: "en-GB") == "English (United Kingdom)")
        #expect(LanguageOptions.endonym(for: "zz-not-a-language") == "zz-not-a-language")
    }

    @Test("make() orders known languages by the plan whatever order the bundle lists them in; unknown codes last")
    func makeOrdersByThePlan() {
        let shuffled = ["ml", "ar", "xx", "en", "ur", "pt-BR", "aa", "zh-Hant", "tr"]
        let rows = LanguageOptions.make(supported: shuffled, nativeReviewed: [])
        #expect(rows.map(\.code) == ["system", "en", "ar", "ur", "tr", "pt-BR", "zh-Hant", "ml", "aa", "xx"])
    }

    @Test("every wave language is Beta until it is native-reviewed; English and System never are")
    func betaForAll() {
        let rows = LanguageOptions.make(supported: LanguageOptions.pickerOrder, nativeReviewed: [])
        #expect(rows.count == 32)
        for row in rows {
            let expected = row.code != "system" && row.code != "en"
            #expect(row.isBeta == expected, "\(row.code)")
        }
        let reviewed = LanguageOptions.make(supported: LanguageOptions.pickerOrder, nativeReviewed: ["ur", "fa"])
        #expect(reviewed.filter { !$0.isBeta }.map(\.code) == ["system", "en", "ur", "fa"])
    }

    @Test("RTL is exactly ar ur fa ps, with or without a region or script suffix")
    func rightToLeftSet() {
        #expect(L10n.rightToLeftLanguages == Self.rtl)
        for code in LanguageOptions.pickerOrder {
            // An explicit code is returned unchanged by the resolver, so `supported` is irrelevant here.
            #expect(L10n.isRightToLeft(code, supported: [code], preferred: []) == Self.rtl.contains(code), "\(code)")
            #expect((L10n.layoutDirection(for: code) == .rightToLeft) == Self.rtl.contains(code), "\(code)")
        }
        for code in ["ur-PK", "fa-IR", "fa-AF", "ps-AF", "ar-EG", "ar-MA"] {
            #expect(L10n.isRightToLeft(code, supported: [code], preferred: []), "\(code)")
        }
        for code in ["tr-TR", "hi-IN", "zh-Hans-CN", "en-GB"] {
            #expect(!L10n.isRightToLeft(code, supported: [code], preferred: []), "\(code)")
        }
    }

    @Test("an explicit shipped language injects its locale and direction; a stale code injects nothing")
    func environmentForEveryLanguage() {
        let us = Locale(identifier: "en_US")
        for code in LanguageOptions.pickerOrder {
            let resolution = LanguageEnvironment.resolve(launchLanguage: code, supported: LanguageOptions.pickerOrder,
                                                         preferred: ["en-US"], systemLocale: us, explicitUse24HourTime: nil)
            #expect(resolution.effectiveLanguage == code, "\(code)")
            #expect(resolution.isRightToLeft == Self.rtl.contains(code), "\(code)")
            #expect(resolution.locale?.language.languageCode?.identifier == L10n.baseLanguageCode(code), "\(code)")
        }
        let hans = LanguageEnvironment.resolve(launchLanguage: "zh-Hans", supported: ["en", "zh-Hans"], preferred: [],
                                               systemLocale: us, explicitUse24HourTime: nil)
        #expect(hans.locale?.language.script?.identifier == "Hans")
        let stale = LanguageEnvironment.resolve(launchLanguage: "ur", supported: ["en", "ar"], preferred: ["en-US"],
                                                systemLocale: us, explicitUse24HourTime: nil)
        #expect(!stale.injects)
    }

    @Test("a language is listed only when the bundle ships it: none of the 29 is listed by default")
    func pickerListsOnlyShippedLanguages() {
        // A language with no catalog entries has no .lproj, so it is not in `Bundle.localizations`.
        let shipped = Set(AppLocale.supportedLanguages(bundle: L10n.coreBundle))
        #expect(shipped.contains("en"))
        let rows = LanguageOptions.make(supported: LanguageOptions.supportedCodes(core: L10n.coreBundle, app: L10n.coreBundle),
                                        nativeReviewed: LanguageOptions.nativeReviewed(bundle: L10n.coreBundle))
        #expect(Set(rows.map(\.code)).subtracting(["system"]).isSubset(of: shipped))
        for code in LanguageOptions.pickerOrder where !shipped.contains(code) {
            #expect(!rows.contains { $0.code == code }, "\(code) has no localization and must not be listed")
        }
    }

    #if os(macOS)
        @Test("the production core bundle ships exactly the languages the core catalog carries")
        func coreBundleMatchesCatalog() {
            let catalog = CatalogLanguages.core
            #expect(catalog.contains("en") && catalog.contains("ar"))
            #expect(Set(AppLocale.supportedLanguages(bundle: L10n.coreBundle)) == catalog)
        }
    #endif

    /// A throwaway bundle directory with one `<code>.lproj/Localizable.strings` per code.
    private static func makeBundle(languages: [String]) throws -> Bundle {
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("LanguageRegistryTests-\(UUID().uuidString).bundle")
        for code in languages {
            let lproj = root.appendingPathComponent("\(code).lproj")
            try FileManager.default.createDirectory(at: lproj, withIntermediateDirectories: true)
            try #""k" = "v";"#.write(to: lproj.appendingPathComponent("Localizable.strings"), atomically: true, encoding: .utf8)
        }
        return try #require(Bundle(url: root))
    }

    @Test("dropping a translated catalog in makes the language appear (Beta); a language without one does not")
    func translatedLanguageAppearsAndUntranslatedDoesNot() throws {
        let core = try Self.makeBundle(languages: ["en", "ur", "tr"])
        let app = try Self.makeBundle(languages: ["en", "ur", "tr"])
        defer {
            try? FileManager.default.removeItem(at: core.bundleURL)
            try? FileManager.default.removeItem(at: app.bundleURL)
        }
        let codes = LanguageOptions.supportedCodes(core: core, app: app)
        #expect(Set(codes) == ["en", "ur", "tr"])
        let rows = LanguageOptions.make(supported: codes, nativeReviewed: [])
        #expect(rows.map(\.code) == ["system", "en", "ur", "tr"])
        #expect(rows.first { $0.code == "ur" }?.isBeta == true)
        #expect(rows.first { $0.code == "tr" }?.isBeta == true)
        #expect(!rows.contains { $0.code == "fr" }, "fr has no catalog entries: not listed")
    }

    @Test("a language shipped by the core catalog but not by the app bundle is not listed")
    func bothBundlesMustShipIt() throws {
        let core = try Self.makeBundle(languages: ["en", "ur", "fa"])
        let app = try Self.makeBundle(languages: ["en", "ur"])
        defer {
            try? FileManager.default.removeItem(at: core.bundleURL)
            try? FileManager.default.removeItem(at: app.bundleURL)
        }
        #expect(Set(LanguageOptions.supportedCodes(core: core, app: app)) == ["en", "ur"])
    }

    #if os(macOS)
        @Test("docs/i18n/languages.json agrees with the Swift registry")
        func registryMatchesLanguagesJSON() throws {
            let url = CatalogLanguages.repoRoot.appendingPathComponent("docs/i18n/languages.json")
            let data = try Data(contentsOf: url)
            let json = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
            let languages = try #require(json["languages"] as? [String: [String: Any]])
            // `en` is the source language and is not a target in languages.json.
            #expect(Set(languages.keys) == Set(LanguageOptions.pickerOrder).subtracting(["en"]))
            for (code, info) in languages {
                #expect(info["autonym"] as? String == LanguageOptions.autonyms[code], "\(code) autonym")
                #expect(info["rtl"] as? Bool == L10n.rightToLeftLanguages.contains(code), "\(code) rtl")
            }
        }
    #endif
}
