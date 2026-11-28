import Foundation
@testable import IqamahCore
import Testing

/// i18n Task 7 — notification identifiers use the lowercase `PrayerID.rawValue`
/// (locale-independent, never a display string). Platform prefixes are preserved.
@Suite("notificationIdentifier")
struct NotificationIdentifierTests {
    @Test("iOS identifiers have no platform prefix")
    func iosFormat() {
        #expect(notificationIdentifier(.fajr, dayKey: "2026-11-27", platform: "") == "prayer.fajr.2026-11-27")
    }

    @Test("watch identifiers use the watch. prefix")
    func watchFormat() {
        #expect(notificationIdentifier(.fajr, dayKey: "2026-11-27", platform: "watch.") == "watch.prayer.fajr.2026-11-27")
    }

    @Test("macOS identifiers use the macos. prefix")
    func macosFormat() {
        #expect(notificationIdentifier(.isha, dayKey: "2026-11-27", platform: "macos.") == "macos.prayer.isha.2026-11-27")
    }

    @Test("every PrayerID yields a lowercase identifier distinct from the legacy form")
    func allCases() {
        for id in PrayerID.allCases {
            let new = notificationIdentifier(id, dayKey: "2026-01-01", platform: "")
            #expect(new == "prayer.\(id.rawValue).2026-01-01")
            #expect(new == new.lowercased())
            #expect(new != "prayer.\(id.storageKey).2026-01-01")
        }
    }

    @Test("legacy and new identifier detection")
    func legacyDetection() {
        #expect(isLegacyPrayerNotificationIdentifier("prayer.Fajr.2026-11-27"))
        #expect(isLegacyPrayerNotificationIdentifier("watch.prayer.Fajr.2026-11-27"))
        #expect(!isLegacyPrayerNotificationIdentifier("prayer.fajr.2026-11-27"))
        #expect(!isLegacyPrayerNotificationIdentifier("fastingmode.suhoor.2026-11-27"))
    }
}
