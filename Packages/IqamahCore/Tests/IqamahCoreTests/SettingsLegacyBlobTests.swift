import Foundation
@testable import IqamahCore
import Testing

/// i18n Step 0 — persisted prayer-keyed settings (`prayerAdjustments`,
/// `prayerAdhaanIds`, `mutedPrayers`, `enabledPrayers`) stay keyed by the legacy
/// English name (`PrayerID.storageKey`). A blob written by the pre-PrayerID build
/// must load unchanged through the `PrayerID` API and be written back with
/// identical keys, so older builds on the same iCloud account keep working.
@Suite("Settings legacy prayer-key blob", .serialized)
struct SettingsLegacyBlobTests {
    private struct Fixture: Decodable {
        let prayerAdjustments: [String: Int]
        let prayerAdhaanIds: [String: String]
        let mutedPrayers: [String]
        let enabledPrayers: [String]
    }

    private static func loadFixture() throws -> Fixture {
        let url = try #require(Bundle.module.url(forResource: "settings-legacy-prayer-keys", withExtension: "json"))
        return try JSONDecoder().decode(Fixture.self, from: Data(contentsOf: url))
    }

    /// Fresh isolated suite seeded exactly the way the current build writes these keys.
    private static func seededDefaults(_ f: Fixture, adjustmentsAsData: Bool = false) -> (UserDefaults, String) {
        let name = "SettingsLegacyBlobTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        if adjustmentsAsData {
            // KVS-applied form: JSON-encoded [String: Int]
            d.set(try! JSONEncoder().encode(f.prayerAdjustments), forKey: "prayerAdjustments")
        } else {
            d.set(f.prayerAdjustments, forKey: "prayerAdjustments")
        }
        d.set(f.prayerAdhaanIds, forKey: "prayerAdhaanIds")
        d.set(f.mutedPrayers, forKey: "mutedPrayers")
        d.set(f.enabledPrayers, forKey: "enabledPrayers")
        return (d, name)
    }

    @Test("legacy blob loads unchanged through the PrayerID API")
    func loadsThroughPrayerID() throws {
        let f = try Self.loadFixture()
        let (d, name) = Self.seededDefaults(f)
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)

        #expect(s.prayerAdjustments == f.prayerAdjustments)
        for id in PrayerID.obligatory + [.sunrise] {
            #expect(s.getAdjustment(for: id) == f.prayerAdjustments[id.storageKey], "\(id)")
            #expect(s.isPrayerMuted(id) == f.mutedPrayers.contains(id.storageKey), "\(id)")
            #expect(s.isPrayerEnabled(id) == f.enabledPrayers.contains(id.storageKey), "\(id)")
        }
        #expect(s.enabledPrayers == Set(f.enabledPrayers))
        // Unknown adhaan ids fall back to silent, known ones resolve; silent is always known.
        #expect(s.getAdhaan(for: .asr).id == "silent")
    }

    @Test("JSON-Data form of prayerAdjustments (KVS-applied) also loads")
    func loadsAdjustmentsFromData() throws {
        let f = try Self.loadFixture()
        let (d, name) = Self.seededDefaults(f, adjustmentsAsData: true)
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        #expect(s.prayerAdjustments == f.prayerAdjustments)
        #expect(s.prayerAdjustments[PrayerID.isha.storageKey] == -4)
    }

    /// BUG-0073: a Data-form value (written by an earlier remote apply) must be
    /// readable by the getters, and an edit must keep the other prayers' values.
    @Test("Data-form adjustments are read by getAdjustment and survive an edit")
    func dataFormAdjustmentsReadAndSurviveEdit() throws {
        let f = try Self.loadFixture()
        let (d, name) = Self.seededDefaults(f, adjustmentsAsData: true)
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        #expect(s.getAdjustment(for: .isha) == -4)
        #expect(s.hasAnyAdjustments())

        s.setAdjustment(7, for: .fajr)
        #expect(s.getAdjustment(for: .fajr) == 7)
        for (k, v) in f.prayerAdjustments where k != PrayerID.fajr.storageKey {
            #expect(s.getAdjustment(for: k) == v)
        }
        // Rewritten in dictionary form.
        #expect(d.dictionary(forKey: "prayerAdjustments") as? [String: Int] != nil)
    }

    @Test("writes through the PrayerID API keep identical legacy keys")
    func roundTripKeepsLegacyKeys() throws {
        let f = try Self.loadFixture()
        let (d, name) = Self.seededDefaults(f)
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)

        // Re-write every value it already holds, via the typed API.
        for id in PrayerID.obligatory + [.sunrise] {
            s.setAdjustment(f.prayerAdjustments[id.storageKey] ?? 0, for: id)
            s.setPrayerMuted(f.mutedPrayers.contains(id.storageKey), for: id)
            s.setPrayerEnabled(f.enabledPrayers.contains(id.storageKey), for: id)
            if let raw = f.prayerAdhaanIds[id.storageKey] {
                s.setAdhaan(Adhaan(id: raw, displayName: raw, filename: raw), for: id)
            }
        }

        let adjustments = try #require(d.dictionary(forKey: "prayerAdjustments") as? [String: Int])
        #expect(adjustments == f.prayerAdjustments)
        let adhaanIds = try #require(d.dictionary(forKey: "prayerAdhaanIds") as? [String: String])
        #expect(adhaanIds == f.prayerAdhaanIds)
        #expect(Set(d.stringArray(forKey: "mutedPrayers") ?? []) == Set(f.mutedPrayers))
        // enabledPrayers is written sorted.
        #expect(d.stringArray(forKey: "enabledPrayers") == f.enabledPrayers.sorted())

        // A fresh manager (an "older build" reading the same store) sees the same values.
        let reread = SettingsManager(userDefaults: d)
        #expect(reread.prayerAdjustments == f.prayerAdjustments)
        #expect(reread.enabledPrayers == Set(f.enabledPrayers))
    }

    @Test("new writes use legacy English keys, never rawValue")
    func newWritesUseStorageKey() {
        let name = "SettingsLegacyBlobTests.\(UUID().uuidString)"
        let d = UserDefaults(suiteName: name)!
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)

        s.setAdjustment(7, for: .maghrib)
        s.setPrayerMuted(true, for: .fajr)
        s.setAdhaan(.silent, for: .dhuhr)

        #expect((d.dictionary(forKey: "prayerAdjustments") as? [String: Int]) == ["Maghrib": 7])
        #expect(d.stringArray(forKey: "mutedPrayers") == ["Fajr"])
        #expect((d.dictionary(forKey: "prayerAdhaanIds") as? [String: String]) == ["Dhuhr": "silent"])
        #expect(SettingsManager.defaultEnabledPrayers == ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"])
    }
}
