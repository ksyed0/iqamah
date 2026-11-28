import Foundation
@testable import IqamahCore
import Testing

/// i18n Step 0 — `PrayerID` is the stable identity for every prayer row.
/// `storageKey` must equal the legacy English name so persisted settings,
/// iCloud KVS dictionaries and accessibility identifiers written by older
/// builds keep resolving.
@Suite("PrayerID")
struct PrayerIDTests {
    /// The exact strings the pre-PrayerID build used as keys (PrayerTimes.prayers
    /// tuple names, plus the ENH-0008 sunnah rows).
    private static let legacyNames: [(String, PrayerID)] = [
        ("Fajr", .fajr), ("Sunrise", .sunrise), ("Dhuhr", .dhuhr), ("Asr", .asr),
        ("Maghrib", .maghrib), ("Isha", .isha), ("Tahajjud", .tahajjud), ("Duha", .duha),
    ]

    @Test("every legacy name round-trips through init?(legacyName:)")
    func legacyNameRoundTrip() {
        for (name, id) in Self.legacyNames {
            #expect(PrayerID(legacyName: name) == id, "\(name)")
            #expect(PrayerID(legacyName: name)?.storageKey == name, "\(name)")
        }
    }

    @Test("storageKey of each case equals the legacy English name")
    func storageKeyIsLegacyName() {
        for (name, id) in Self.legacyNames {
            #expect(id.storageKey == name)
        }
        #expect(Self.legacyNames.count == PrayerID.allCases.count)
    }

    @Test("rawValues are unique and lowercase")
    func rawValuesUnique() {
        let raws = PrayerID.allCases.map(\.rawValue)
        #expect(Set(raws).count == raws.count)
        for raw in raws {
            #expect(raw == raw.lowercased())
        }
    }

    @Test("englishName is the current display text (== storageKey)")
    func englishNameMatchesStorageKey() {
        for id in PrayerID.allCases {
            #expect(id.englishName == id.storageKey)
        }
    }

    @Test("unknown names do not map")
    func unknownLegacyName() {
        #expect(PrayerID(legacyName: "fajr") == nil)
        #expect(PrayerID(legacyName: "") == nil)
        #expect(PrayerID(legacyName: "Zuhr") == nil)
    }

    @Test("obligatory list is the five fard prayers")
    func obligatory() {
        #expect(PrayerID.obligatory == [.fajr, .dhuhr, .asr, .maghrib, .isha])
    }
}
