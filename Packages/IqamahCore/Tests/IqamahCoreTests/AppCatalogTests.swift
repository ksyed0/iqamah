import Foundation
import Testing
@testable import IqamahCore

/// 9b: the app String Catalog (`iqamah/Localizable.xcstrings`, shared by the macOS and
/// iOS app targets) is complete and annotated, and every `L10n.string(…, bundle: .main, …)`
/// key used by app or watch sources exists in it. Parses the repo files directly so it runs
/// under `swift test` with no app bundle.
@Suite("App catalog")
struct AppCatalogTests {
    /// Repo root: …/Packages/IqamahCore/Tests/IqamahCoreTests/AppCatalogTests.swift → up 5.
    /// Repo files are read via `#filePath`, so this breaks if the package moves within the repo.
    private static let repoRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()

    private static func appCatalog() throws -> [String: [String: Any]] {
        let url = repoRoot.appendingPathComponent("iqamah/Localizable.xcstrings")
        let json = try #require(try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        #expect(json["sourceLanguage"] as? String == "en")
        return try #require(json["strings"] as? [String: [String: Any]])
    }

    /// `L10n.string("key", …, bundle: .main, …)` keys in Swift sources under `directories`.
    /// The match is bounded to one call (no nested `L10n.string(`) so `bundle:` is the call's own.
    static func mainBundleKeys(in directories: [String]) throws -> [String: String] {
        let regex = try NSRegularExpression(
            pattern: #"L10n\.string\(\s*"([^"]+)"((?:(?!L10n\.string\()[^;])*?)bundle:\s*([.\w]+)"#,
            options: [.dotMatchesLineSeparators]
        )
        var keys: [String: String] = [:]
        for directory in directories {
            let base = repoRoot.appendingPathComponent(directory)
            guard let walker = FileManager.default.enumerator(at: base, includingPropertiesForKeys: nil) else {
                continue
            }
            for case let url as URL in walker where url.pathExtension == "swift" {
                let source = try String(contentsOf: url, encoding: .utf8)
                let range = NSRange(source.startIndex..., in: source)
                for match in regex.matches(in: source, range: range) {
                    guard let key = Range(match.range(at: 1), in: source),
                          let bundle = Range(match.range(at: 3), in: source),
                          source[bundle] == ".main" else { continue }
                    keys[String(source[key])] = String(url.path.dropFirst(repoRoot.path.count + 1))
                }
            }
        }
        return keys
    }

    @Test("every catalog entry has a translator comment and an English value")
    func everyEntryAnnotated() throws {
        let strings = try Self.appCatalog()
        #expect(strings.count > 200)
        for (key, entry) in strings {
            let comment = entry["comment"] as? String ?? ""
            #expect(!comment.isEmpty, "app catalog key \(key.debugDescription) needs a comment")
            let en = ((entry["localizations"] as? [String: Any])?["en"] as? [String: Any])?["stringUnit"]
                as? [String: Any]
            #expect(en?["value"] is String, "app catalog key \(key.debugDescription) needs an en value")
        }
    }

    @Test("manual entries keep the English value the UI showed before Task 9b")
    func manualEnglishValues() throws {
        let strings = try Self.appCatalog()
        func en(_ key: String) -> String? {
            let unit = ((strings[key]?["localizations"] as? [String: Any])?["en"] as? [String: Any])?["stringUnit"]
            return (unit as? [String: Any])?["value"] as? String
        }
        #expect(en("menu.openMainWindow") == "Open Main Window")
        #expect(en("menu.moonSighting") == "Moon Sighting…")
        #expect(en("menu.quit") == "Quit Iqamah")
        #expect(en("banner.arc.maghribShort") == "Mghrb")
        #expect(en("adhaan.option.noAlert") == "No alert")
        #expect(en("moon.phase.waxingCrescent") == "Waxing Crescent")
        #expect(en("prayerRow.a11y.atTime") == "%1$@ at %2$@")
        #expect(strings["menu.openMainWindow"]?["extractionState"] as? String == "manual")
    }

    @Test("SwiftUI literal keys were extracted (interpolations become format keys)")
    func extractedLiteralKeys() throws {
        let strings = try Self.appCatalog()
        for key in ["Settings", "TIME FOR PRAYER", "Mute %@ adhaan", "Step %lld of %lld",
                    "Hilal Watch", "Qiblah direction", "Today · %@"] {
            #expect(strings[key] != nil, "missing extracted key \(key.debugDescription)")
        }
    }

    @Test("no source outside iqamah/** uses bundle: .main (those targets do not bundle the app catalog)")
    func noMainBundleKeysOutsideAppTargets() throws {
        // Only iqamah/** compiles into iqamah + iqamah-iOS, which bundle iqamah/Localizable.xcstrings.
        // In the watch app and extensions `.main` is their own bundle: the raw key would show.
        let outside = try Self.mainBundleKeys(
            in: ["IqamahWatch", "IqamahWidget", "IqamahLiveActivity", "IqamahWatchWidget"]
        )
        for (key, file) in outside.sorted(by: { $0.key < $1.key }) {
            Issue.record("\(file) uses L10n key \(key.debugDescription) with bundle: .main outside the app targets")
        }
    }

    @Test("every L10n key used with bundle: .main in iqamah/** is in the app catalog")
    func appSourceKeysInCatalog() throws {
        let strings = try Self.appCatalog()
        let used = try Self.mainBundleKeys(in: ["iqamah"])
        #expect(used.count >= 50, "regex found only \(used.count) keys — scan broken?")
        for (key, file) in used.sorted(by: { $0.key < $1.key }) {
            #expect(strings[key] != nil, "\(file) uses L10n key \(key.debugDescription) missing from iqamah/Localizable.xcstrings")
        }
    }

    @Test("Country.displayName follows shipped localizations; English keeps the cities.json name")
    func countryDisplayName() {
        let turkey = Country(name: "Turkey", code: "TR")
        let germany = Country(name: "Germany", code: "DE")
        #expect(turkey.displayName(language: "en") == "Turkey")
        #expect(turkey.displayName(language: "en-GB") == "Turkey")
        // English-only catalogs today: a French user still sees English (no Step 0 change).
        #expect(germany.displayName(language: "fr") == "Germany")
        #expect(germany.displayName(language: "fr", shipped: ["en", "Base"]) == "Germany")
        // Once French ships, Foundation's name is used.
        let french = germany.displayName(language: "fr", shipped: ["en", "fr"])
        #expect(french == Locale(identifier: "fr").localizedString(forRegionCode: "DE"))
        #expect(french != "Germany")
        #expect(turkey.displayName(language: "en", shipped: ["en", "fr"]) == "Turkey")
    }

    @Test("AppAppearance.displayName(en) is unchanged")
    func appearanceEnglish() {
        #expect(AppAppearance.system.displayName(language: "en") == "System")
        #expect(AppAppearance.light.displayName(language: "en") == "Light")
        #expect(AppAppearance.dark.displayName(language: "en") == "Dark")
    }
}
