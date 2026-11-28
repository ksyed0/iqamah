import Foundation

/// Builds a prayer notification identifier from the locale-independent `PrayerID.rawValue`.
///
/// `platform` preserves the per-target prefix: `""` (iOS), `"watch."`, `"macos."`.
/// e.g. `prayer.fajr.2026-11-27`, `watch.prayer.fajr.2026-11-27`.
public func notificationIdentifier(_ id: PrayerID, dayKey: String, platform: String) -> String {
    "\(platform)prayer.\(id.rawValue).\(dayKey)"
}

/// True for pre-i18n prayer notification identifiers that embed the English
/// `storageKey` (e.g. `prayer.Fajr.2026-11-27`, `watch.prayer.Fajr.…`).
public func isLegacyPrayerNotificationIdentifier(_ identifier: String) -> Bool {
    for prefix in ["", "watch.", "macos."] {
        for id in PrayerID.allCases
            where identifier.hasPrefix("\(prefix)prayer.\(id.storageKey).") {
            return true
        }
    }
    return false
}
