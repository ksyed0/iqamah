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
        // Every rebuilt body is the full English notification text for its prayer. Step 0 ships
        // English only, so this pins the body but CANNOT tell the live language from the launch
        // snapshot (both resolve to English here). That the scheduler reads the live
        // `settings.appLanguage` is structural (it never reads LaunchLanguage); a fixture-driven
        // live-vs-launch check needs a second shipped language (a later wave).
        let format = L10n.string("notification.prayerTime.body", language: "en", bundle: L10n.coreBundle, comment: "test")
        for request in center.addedRequests {
            let parts = request.identifier.split(separator: ".")
            let id = parts.count > 1 ? PrayerID(rawValue: String(parts[1])) : nil
            #expect(id != nil, "unexpected identifier \(request.identifier)")
            if let id {
                #expect(request.content.body == String(format: format, id.displayName(language: "en")))
            }
        }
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
