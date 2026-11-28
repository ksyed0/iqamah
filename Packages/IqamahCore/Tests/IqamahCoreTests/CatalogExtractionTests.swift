import Foundation
import Testing
@testable import IqamahCore

/// 9a: Core user-visible strings live in the production catalog and English output is unchanged.
@Suite("Core catalog extraction")
struct CatalogExtractionTests {
    private static let packageRoot = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

    private static func catalogKeys() throws -> [String: String] {
        let url = packageRoot.appendingPathComponent("Sources/IqamahCore/Resources/Localizable.xcstrings")
        let json = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as! [String: Any]
        let strings = json["strings"] as! [String: [String: Any]]
        var out: [String: String] = [:]
        for (key, entry) in strings {
            let loc = (entry["localizations"] as? [String: Any])?["en"] as? [String: Any]
            out[key] = ((loc?["stringUnit"] as? [String: Any])?["value"] as? String) ?? ""
            #expect(entry["comment"] is String, "catalog key \(key) needs a comment")
        }
        return out
    }

    @Test("PrayerID.displayName(en) equals englishName for every case")
    func prayerEnglishNames() {
        for id in PrayerID.allCases {
            #expect(id.displayName(language: "en") == id.englishName)
        }
    }

    @Test("prayer keys exist in the production catalog with English values")
    func prayerKeysInCatalog() throws {
        let keys = try Self.catalogKeys()
        for id in PrayerID.allCases {
            #expect(keys["prayer.\(id.rawValue)"] == id.englishName)
        }
    }

    @Test("every L10n.string literal key used in Core source is in the catalog")
    func allCoreKeysInCatalog() throws {
        let keys = try Self.catalogKeys()
        let sources = Self.packageRoot.appendingPathComponent("Sources/IqamahCore")
        let regex = try NSRegularExpression(pattern: #"L10n\.string\(\s*"([^"]+)""#)
        var used = Set<String>()
        let files = FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil)!
        for case let url as URL in files where url.pathExtension == "swift" {
            let text = try String(contentsOf: url, encoding: .utf8)
            for m in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                used.insert(String(text[Range(m.range(at: 1), in: text)!]))
            }
        }
        #expect(used.count >= 40)
        for key in used { #expect(keys[key] != nil, "missing catalog key \(key)") }
    }

    @Test("English strings are byte-identical to the previous hard-coded text")
    func englishUnchanged() {
        #expect(CalculationMethod.isna.displayName(language: "en") == "Islamic Society of North America (ISNA)")
        #expect(CalculationMethod.jafari.shortName(language: "en") == "Ja'fari")
        #expect(AsrJuristicMethod.standard.displayName(language: "en") == "Standard (Shafi'i/Maliki/Hanbali)")
        #expect(ProhibitedDay.tashriq12.displayName(language: "en") == "12 Dhul-Hijjah (Tashriq)")
        #expect(VisibilityCategory.C.label(language: "en") == "May need optical aid")
        #expect(CalculationMethod.recommendationLabel(forCountryCode: "CA", language: "en") == "Recommended for \(Locale.current.localizedString(forRegionCode: "CA")!)")
        let suhoor = FastingNotificationPlanner.suhoorReminder(trigger: .autoRamadan, leadMinutes: 30, language: "en")
        #expect(suhoor.title == "🌙 Suhoor reminder")
        #expect(suhoor.body == "Suhoor ends in 30 min")
        let iftar = FastingNotificationPlanner.iftarReminder(trigger: .weeklySchedule, leadMinutes: 15, maghribTime: "6:01 PM", language: "en")
        #expect(iftar.title == "🕗 Iftar approaches")
        #expect(iftar.body == "Iftar in 15 min — Maghrib at 6:01 PM")
    }
}
