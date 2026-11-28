import Foundation
import IqamahCore
import Testing
import UserNotifications
@testable import iqamah_iOS

/// i18n Task 10 — a local `appLanguage` change must reschedule prayer notifications at once
/// (through the real `NotificationScheduler` with the mock center) and reload widgets.
@Suite("Language change reschedule (iOS)")
@MainActor
struct LanguageChangeRescheduleTests {
    private func makeSUT() -> (SettingsManager, MockNotificationCenter, LanguageChangeCoordinator, () -> Int) {
        let settings = SettingsManager.iOSStub()
        let center = MockNotificationCenter()
        center.authorizationStatus = .authorized
        let scheduler = NotificationScheduler(center: center)
        var reloads = 0
        let coordinator = LanguageChangeCoordinator(settings: settings, scheduler: scheduler,
                                                    reloadWidgets: { reloads += 1 })
        return (settings, center, coordinator, { reloads })
    }

    @Test("nothing is rescheduled at startup")
    func noRescheduleAtStartup() {
        let (_, center, coordinator, reloads) = makeSUT()
        #expect(coordinator.lastReschedule == nil)
        #expect(center.removeAllCallCount == 0)
        #expect(reloads() == 0)
    }

    @Test("a local appLanguage change clears and rebuilds the pending prayer notifications and reloads widgets")
    func localChangeReschedules() async {
        let (settings, center, coordinator, reloads) = makeSUT()
        settings.appLanguage = "en"
        await coordinator.lastReschedule?.value
        #expect(center.removeAllCallCount == 1)
        #expect(!center.addedRequests.isEmpty)
        #expect(center.addedRequests.allSatisfy { $0.identifier.hasPrefix("prayer.") })
        #expect(reloads() == 1)
        // Bodies are built from the live (new) language, not the launch snapshot.
        let body = center.addedRequests.first?.content.body ?? ""
        #expect(body.hasPrefix(String(L10n.string("notification.prayerTime.body", language: "en",
                                                  bundle: L10n.coreBundle, comment: "test").prefix(6))))
    }

    @Test("assigning the same language again does not reschedule")
    func equalAssignmentDoesNothing() async {
        let (settings, center, coordinator, reloads) = makeSUT()
        settings.appLanguage = "en"
        await coordinator.lastReschedule?.value
        settings.appLanguage = "en"
        await coordinator.lastReschedule?.value
        #expect(center.removeAllCallCount == 1)
        #expect(reloads() == 1)
    }

    @Test("a synced (KVS) language change reschedules too")
    func remoteChangeReschedules() async {
        let (settings, center, coordinator, _) = makeSUT()
        settings.applyRemoteLanguage("en")
        await coordinator.lastReschedule?.value
        #expect(center.removeAllCallCount == 1)
        #expect(!center.addedRequests.isEmpty)
    }
}
