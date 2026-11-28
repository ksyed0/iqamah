import Foundation
import IqamahCore
import Testing
import UserNotifications

@Suite("Notification identifier migration (watch)")
@MainActor
struct WatchNotificationMigrationTests {
    private func legacyRequest(_ id: String) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.title = "Time for Fajr"
        return UNNotificationRequest(identifier: id, content: content, trigger: nil)
    }

    @Test("first launch removes legacy IDs and equals exactly one reschedule")
    func migratesOnce() async throws {
        let settings = SettingsManager.watchStub()
        #expect(settings.didMigratePrayerIDs == false)

        let refCenter = MockWatchNotificationCenter()
        await WatchNotificationScheduler(center: refCenter).rescheduleAll(settings: settings)
        let expected = refCenter.addedRequests.map(\.identifier).sorted()
        try #require(!expected.isEmpty)

        let center = MockWatchNotificationCenter()
        center.addedRequests = [
            legacyRequest("watch.prayer.Fajr.2026-11-27"),
            legacyRequest("watch.prayer.Isha.2026-11-27"),
        ]
        let scheduler = WatchNotificationScheduler(center: center)
        await scheduler.migrateLegacyIdentifiersIfNeeded(settings: settings)

        let ids = center.addedRequests.map(\.identifier)
        #expect(!ids.contains(where: isLegacyPrayerNotificationIdentifier))
        #expect(ids.sorted() == expected)
        #expect(Set(ids).count == ids.count, "no duplicates")
        #expect(settings.didMigratePrayerIDs == true)
    }

    @Test("second launch makes no changes")
    func secondLaunchNoOp() async {
        let settings = SettingsManager.watchStub()
        let center = MockWatchNotificationCenter()
        let scheduler = WatchNotificationScheduler(center: center)
        await scheduler.migrateLegacyIdentifiersIfNeeded(settings: settings)
        let before = center.addedRequests.map(\.identifier)
        let removeCalls = center.removeAllCallCount

        await scheduler.migrateLegacyIdentifiersIfNeeded(settings: settings)
        #expect(center.addedRequests.map(\.identifier) == before)
        #expect(center.removeAllCallCount == removeCalls)
    }

    @Test("flag is not set when authorization is denied, so migration retries")
    func deniedDoesNotSetFlag() async {
        let settings = SettingsManager.watchStub()
        let center = MockWatchNotificationCenter()
        center.authorizationGranted = false
        await WatchNotificationScheduler(center: center).migrateLegacyIdentifiersIfNeeded(settings: settings)
        #expect(settings.didMigratePrayerIDs == false)
    }
}
