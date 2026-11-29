import Foundation

/// Stable, locale-independent identity of a prayer row (i18n Step 0, ENH-0019 §6.2).
///
/// Logic, persistence, accessibility identifiers and cross-process payloads use
/// `PrayerID` — never a display string. Display names are never compared.
///
/// - `rawValue` (lowercase, e.g. `"fajr"`) is reserved for notification identifiers.
/// - `storageKey` (legacy English name, e.g. `"Fajr"`) keys every persisted
///   dictionary / iCloud KVS entry and every accessibility identifier, so older
///   builds on the same iCloud account and existing UI tests keep working.
///
/// This file is Foundation-only on purpose: it is also compiled directly into the
/// IqamahLiveActivity extension (multi-target membership), which does not link
/// IqamahCore. Keep it free of other IqamahCore dependencies.
public enum PrayerID: String, CaseIterable, Codable, Hashable, Sendable {
    case fajr, sunrise, dhuhr, asr, maghrib, isha, tahajjud, duha

    /// The five obligatory (fard) prayers, in daily order.
    public static let obligatory: [PrayerID] = [.fajr, .dhuhr, .asr, .maghrib, .isha]

    /// Legacy English name. Used as the key for persisted settings, KVS and
    /// accessibility identifiers (e.g. `adhaanPill-Fajr`). Never change these strings.
    public var storageKey: String {
        switch self {
        case .fajr: "Fajr"
        case .sunrise: "Sunrise"
        case .dhuhr: "Dhuhr"
        case .asr: "Asr"
        case .maghrib: "Maghrib"
        case .isha: "Isha"
        case .tahajjud: "Tahajjud"
        case .duha: "Duha"
        }
    }

    /// Maps a legacy English name (as persisted or sent across a process boundary)
    /// back to its ID. Exact, case-sensitive match on `storageKey`.
    public init?(legacyName: String) {
        guard let match = PrayerID.allCases.first(where: { $0.storageKey == legacyName }) else {
            return nil
        }
        self = match
    }

    /// Temporary English display text — identical to the strings the UI shows today.
    /// TODO(i18n Task 9): replace call sites with `displayName(language:)`.
    public var englishName: String { storageKey }

    /// Sunrise is a time marker, not a prayer.
    public var isSunrise: Bool { self == .sunrise }
}
