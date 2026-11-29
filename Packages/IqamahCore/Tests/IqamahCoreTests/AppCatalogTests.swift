import Foundation
import Testing
@testable import IqamahCore

/// 9b: the app String Catalog (`iqamah/Localizable.xcstrings`, shared by the macOS and
/// iOS app targets) is complete and annotated, and every `L10n.string(…, bundle: .main, …)`
/// key used by app sources exists in it. 9d: the same holds for each extension / watch
/// catalog, which its own target bundles (there `Bundle.main` is that target's bundle).
/// Parses the repo files directly so it runs under `swift test` with no app bundle.
@Suite("App catalog")
struct AppCatalogTests {
    /// Repo root: …/Packages/IqamahCore/Tests/IqamahCoreTests/AppCatalogTests.swift → up 5.
    /// Repo files are read via `#filePath`, so this breaks if the package moves within the repo.
    private static let repoRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()

    /// Source directory → the catalog bundled by every target that compiles it (see
    /// `iqamah.xcodeproj`: IqamahWidget/Localizable.xcstrings is in IqamahWidget and
    /// IqamahWidgetMac Resources, the others in their own target only).
    static let catalogBySourceDirectory: [String: String] = [
        "iqamah": "iqamah/Localizable.xcstrings",
        "IqamahWidget": "IqamahWidget/Localizable.xcstrings",
        "IqamahLiveActivity": "IqamahLiveActivity/Localizable.xcstrings",
        "IqamahWatch": "IqamahWatch/Localizable.xcstrings",
        "IqamahWatchWidget": "IqamahWatchWidget/Localizable.xcstrings",
    ]

    private static func appCatalog() throws -> [String: [String: Any]] {
        try catalog("iqamah/Localizable.xcstrings")
    }

    private static func catalog(_ path: String) throws -> [String: [String: Any]] {
        let url = repoRoot.appendingPathComponent(path)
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

    @Test("every entry of every catalog has a translator comment and an English value")
    func everyEntryAnnotated() throws {
        // Floors catch an emptied or unparsed catalog (counts at 9d: 316 / 7 / 12 / 51 / 8).
        let minimumEntries = [
            "iqamah/Localizable.xcstrings": 200,
            "IqamahWidget/Localizable.xcstrings": 5,
            "IqamahLiveActivity/Localizable.xcstrings": 10,
            "IqamahWatch/Localizable.xcstrings": 40,
            "IqamahWatchWidget/Localizable.xcstrings": 5,
        ]
        for path in Self.catalogBySourceDirectory.values.sorted() {
            let strings = try Self.catalog(path)
            #expect(strings.count >= minimumEntries[path] ?? 1, "\(path) has only \(strings.count) entries")
            for (key, entry) in strings {
                let comment = entry["comment"] as? String ?? ""
                #expect(!comment.isEmpty, "\(path) key \(key.debugDescription) needs a comment")
                let en = ((entry["localizations"] as? [String: Any])?["en"] as? [String: Any])?["stringUnit"]
                    as? [String: Any]
                #expect(en?["value"] is String, "\(path) key \(key.debugDescription) needs an en value")
            }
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

    @Test("positional watch formats render byte-identical English to the pre-Task-14 strings")
    func positionalWatchFormatsUnchanged() throws {
        func en(_ path: String, _ key: String) throws -> String {
            let strings = try Self.catalog(path)
            let unit = ((strings[key]?["localizations"] as? [String: Any])?["en"] as? [String: Any])?["stringUnit"]
            return try #require((unit as? [String: Any])?["value"] as? String, "\(path) \(key)")
        }
        let face = try en("IqamahWatch/Localizable.xcstrings", "watch.qibla.face")
        #expect(face == "Face %1$.0f° %2$@")
        for bearing in [0.0, 57.6, 359.4] {
            #expect(String(format: face, bearing, "NE") == String(format: "Face %.0f° %@", bearing, "NE"))
        }
        let hm = try en("IqamahWatchWidget/Localizable.xcstrings", "complication.countdown.hoursMinutes")
        #expect(hm == "%1$lldh %2$lldm")
        for (h, m) in [(Int64(2), Int64(14)), (Int64(11), Int64(0))] {
            #expect(String(format: hm, h, m) == String(format: "%lldh %lldm", h, m))
        }
        #expect(String(format: hm, Int64(2), Int64(14)) == "2h 14m")
    }

    @Test("SwiftUI literal keys were extracted (interpolations become format keys)")
    func extractedLiteralKeys() throws {
        let strings = try Self.appCatalog()
        for key in ["Settings", "TIME FOR PRAYER", "Mute %@ adhaan", "Step %lld of %lld",
                    "Hilal Watch", "Qiblah direction", "Today · %@"] {
            #expect(strings[key] != nil, "missing extracted key \(key.debugDescription)")
        }
    }

    @Test("each extension's bundle: .main keys are in that extension's own catalog")
    func extensionKeysInOwnCatalog() throws {
        // In the watch app and extensions `.main` is their own bundle, so a key that is only in
        // another target's catalog would show raw. Floors catch a broken scan (9d: 1/10/19/3).
        let minimumKeys = ["IqamahWidget": 1, "IqamahLiveActivity": 10, "IqamahWatch": 15, "IqamahWatchWidget": 3]
        for (directory, minimum) in minimumKeys.sorted(by: { $0.key < $1.key }) {
            let path = try #require(Self.catalogBySourceDirectory[directory])
            let strings = try Self.catalog(path)
            let used = try Self.mainBundleKeys(in: [directory])
            #expect(used.count >= minimum, "\(directory): regex found only \(used.count) keys — scan broken?")
            for (key, file) in used.sorted(by: { $0.key < $1.key }) {
                #expect(strings[key] != nil, "\(file) uses L10n key \(key.debugDescription) missing from \(path)")
                #expect(strings[key]?["extractionState"] as? String == "manual",
                        "\(path) key \(key.debugDescription) should be a manual entry")
            }
        }
    }

    @Test("Live Activity prayer and fasting keys keep the Core English values")
    func liveActivityMirrorsCoreEnglish() throws {
        // IqamahLiveActivity does not link IqamahCore, so it carries its own copy of these keys.
        let la = try Self.catalog("IqamahLiveActivity/Localizable.xcstrings")
        func en(_ key: String) -> String? {
            let unit = ((la[key]?["localizations"] as? [String: Any])?["en"] as? [String: Any])?["stringUnit"]
            return (unit as? [String: Any])?["value"] as? String
        }
        for id in PrayerID.allCases {
            #expect(en("prayer.\(id.rawValue)") == id.displayName(language: "en"), "prayer.\(id.rawValue)")
        }
        #expect(en("fasting.label.suhoor") == L10n.string("fasting.label.suhoor", language: "en",
                                                          bundle: L10n.coreBundle, comment: "test"))
        #expect(en("fasting.label.iftar") == L10n.string("fasting.label.iftar", language: "en",
                                                         bundle: L10n.coreBundle, comment: "test"))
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
        // French ships now (ENH-0019 wave 1): the real bundle follows Foundation's French name.
        #expect(germany.displayName(language: "fr") == Locale(identifier: "fr").localizedString(forRegionCode: "DE"))
        // A language no catalog ships still falls back to the cities.json English name.
        #expect(germany.displayName(language: "xx") == "Germany")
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
