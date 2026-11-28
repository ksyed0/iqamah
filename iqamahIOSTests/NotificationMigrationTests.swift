import Foundation
import IqamahCore
import Testing
import UserNotifications
@testable import iqamah_iOS

@Suite("Notification identifier migration (iOS)")
@MainActor
struct NotificationMigrationTests {
    private func legacyRequest(_ id: String) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "Iqamah"
        return UNNotificationRequest(identifier: id, content: content, trigger: nil)
    }

    private func isLegacy(_ id: String) -> Bool { isLegacyPrayerNotificationIdentifier(id) }

    @Test("first launch removes legacy IDs and equals exactly one reschedule")
    func migratesOnce() async throws {
        let settings = SettingsManager.iOSStub()
        #expect(settings.didMigratePrayerIDs == false)

        // Reference: what one clean reschedule produces.
        let refCenter = MockNotificationCenter()
        await NotificationScheduler(center: refCenter).rescheduleAll(settings: settings)
        let expected = refCenter.addedRequests.map(\.identifier).sorted()
        try #require(!expected.isEmpty)

        let center = MockNotificationCenter()
        center.addedRequests = [
            legacyRequest("prayer.Fajr.2026-11-27"),
            legacyRequest("prayer.Isha.2026-11-27"),
        ]
        let scheduler = NotificationScheduler(center: center)
        await scheduler.migrateLegacyIdentifiersIfNeeded(settings: settings)

        let ids = center.addedRequests.map(\.identifier)
        #expect(!ids.contains(where: isLegacy))
        #expect(ids.sorted() == expected)
        #expect(Set(ids).count == ids.count, "no duplicates")
        #expect(settings.didMigratePrayerIDs == true)
    }

    @Test("English prayer body is unchanged: 'It is time for <Prayer>'")
    func englishPrayerBody() async throws {
        let settings = SettingsManager.iOSStub()
        let center = MockNotificationCenter()
        await NotificationScheduler(center: center).rescheduleAll(settings: settings)
        let prayerRequests = center.addedRequests.filter { $0.identifier.hasPrefix("prayer.") }
        try #require(!prayerRequests.isEmpty)
        let valid = Set(PrayerID.allCases.map { "It is time for \($0.englishName)" })
        for request in prayerRequests {
            #expect(request.content.title == "Iqamah")
            #expect(valid.contains(request.content.body), "unexpected body: \(request.content.body)")
        }
    }

    @Test("second launch makes no changes")
    func secondLaunchNoOp() async {
        let settings = SettingsManager.iOSStub()
        let center = MockNotificationCenter()
        let scheduler = NotificationScheduler(center: center)
        await scheduler.migrateLegacyIdentifiersIfNeeded(settings: settings)
        let before = center.addedRequests.map(\.identifier)
        let removeCalls = center.removeAllCallCount

        await scheduler.migrateLegacyIdentifiersIfNeeded(settings: settings)
        #expect(center.addedRequests.map(\.identifier) == before)
        #expect(center.removeAllCallCount == removeCalls)
    }

    @Test("flag is not set when authorization is denied, so migration retries")
    func deniedDoesNotSetFlag() async {
        let settings = SettingsManager.iOSStub()
        let center = MockNotificationCenter()
        center.authorizationStatus = .denied
        await NotificationScheduler(center: center).migrateLegacyIdentifiersIfNeeded(settings: settings)
        #expect(settings.didMigratePrayerIDs == false)
    }

    @Test("didMigratePrayerIDs persists device-locally")
    func flagPersists() {
        let defaults = UserDefaults.isolated()
        let a = SettingsManager(userDefaults: defaults)
        a.didMigratePrayerIDs = true
        #expect(SettingsManager(userDefaults: defaults).didMigratePrayerIDs == true)
    }
}
