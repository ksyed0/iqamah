import IqamahCore
import Foundation
import Testing
import UserNotifications
import WatchConnectivity

@Suite("WatchSessionManager — applyUserInfo")
@MainActor
struct WatchSessionManagerTests {

    // Call applyUserInfo directly — avoids Task-timing races that arise when
    // testing through the nonisolated session(_:didReceiveUserInfo:) delegate.

    @Test("updates calculationMethod when received from phone")
    func receivesCalculationMethod() {
        let settings = SettingsManager.watchStub()
        settings.calculationMethod = .isna
        WatchSessionManager.shared.wireSettings(settings)
        WatchSessionManager.shared.applyUserInfo([
            "calculationMethod": CalculationMethod.muslimWorldLeague.rawValue,
        ])
        #expect(settings.calculationMethod == .muslimWorldLeague)
    }

    @Test("updates asrMethod when received from phone")
    func receivesAsrMethod() {
        let settings = SettingsManager.watchStub()
        settings.asrMethod = .standard
        WatchSessionManager.shared.wireSettings(settings)
        WatchSessionManager.shared.applyUserInfo([
            "asrMethod": AsrJuristicMethod.hanafi.rawValue,
        ])
        #expect(settings.asrMethod == .hanafi)
    }

    @Test("updates use24HourTime when received from phone")
    func receives24HourPreference() {
        let settings = SettingsManager.watchStub()
        settings.use24HourTime = false
        WatchSessionManager.shared.wireSettings(settings)
        WatchSessionManager.shared.applyUserInfo(["use24HourTime": true])
        #expect(settings.use24HourTime == true)
    }

    @Test("saves city when all location fields are present")
    func receivesCity() {
        let settings = SettingsManager.watchStub()
        WatchSessionManager.shared.wireSettings(settings)
        WatchSessionManager.shared.applyUserInfo([
            "selectedCityName": "London",
            "selectedCityCountryCode": "GB",
            "selectedCityLatitude": 51.5074,
            "selectedCityLongitude": -0.1278,
            "selectedCityTimezone": "Europe/London",
        ])
        #expect(settings.loadCity()?.name == "London")
    }

    @Test("ignores partial city info — does not save without all required fields")
    func ignoresPartialCityInfo() {
        let settings = SettingsManager.watchStub()
        let cityBefore = settings.loadCity()?.name
        WatchSessionManager.shared.wireSettings(settings)
        // Missing countryCode, lat, lon, timezone — city save is skipped
        WatchSessionManager.shared.applyUserInfo(["selectedCityName": "ShouldNotSave"])
        #expect(settings.loadCity()?.name == cityBefore)
    }

    // MARK: - appLanguage (i18n Task 11)

    /// A bundle that declares `en` and `tr` localizations, standing in for a watch build that ships Turkish.
    private static func makeBundle(_ languages: [String]) throws -> Bundle {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("WatchLang-\(UUID().uuidString).bundle")
        for lang in languages {
            let lproj = dir.appendingPathComponent("\(lang).lproj")
            try FileManager.default.createDirectory(at: lproj, withIntermediateDirectories: true)
            try Data().write(to: lproj.appendingPathComponent("Localizable.strings"))
        }
        return try #require(Bundle(path: dir.path))
    }

    private func makeSettings() -> (SettingsManager, UserDefaults) {
        let suite = UserDefaults.isolated()
        return (SettingsManager(userDefaults: suite), suite)
    }

    @Test("appLanguage supported by the watch build is applied and persisted to the shared suite")
    func appliesSupportedLanguage() throws {
        let (settings, suite) = makeSettings()
        let manager = WatchSessionManager.shared
        manager.wireSettings(settings)
        manager.languageValidationBundle = try Self.makeBundle(["en", "tr"])
        defer { manager.languageValidationBundle = L10n.coreBundle }
        manager.applyUserInfo([SettingsManager.appLanguageDefaultsKey: "tr"])
        #expect(settings.appLanguage == "tr")
        #expect(settings.languageFallbackNotice == false)
        // The suite is the watch App Group in production (SettingsManager.shared); the watch widget reads it.
        #expect(suite.string(forKey: "appLanguage") == "tr")
    }

    @Test("an unsupported appLanguage falls back to system, raises the notice and writes nothing")
    func unsupportedLanguageFallsBack() throws {
        let (settings, suite) = makeSettings()
        let manager = WatchSessionManager.shared
        manager.wireSettings(settings)
        manager.languageValidationBundle = try Self.makeBundle(["en", "tr"])
        defer { manager.languageValidationBundle = L10n.coreBundle }
        manager.applyUserInfo([SettingsManager.appLanguageDefaultsKey: "zz"])
        #expect(settings.appLanguage == "system")
        #expect(settings.languageFallbackNotice == true)
        #expect(suite.object(forKey: "appLanguage") == nil)
    }

    @Test("an unchanged appLanguage writes nothing")
    func unchangedLanguageWritesNothing() throws {
        let (settings, suite) = makeSettings()
        let manager = WatchSessionManager.shared
        manager.wireSettings(settings)
        manager.languageValidationBundle = try Self.makeBundle(["en", "tr"])
        defer { manager.languageValidationBundle = L10n.coreBundle }
        manager.applyUserInfo([SettingsManager.appLanguageDefaultsKey: "system"])
        #expect(suite.object(forKey: "appLanguage") == nil)
        manager.applyUserInfo([SettingsManager.appLanguageDefaultsKey: "tr"])
        suite.removeObject(forKey: "appLanguage")
        manager.applyUserInfo([SettingsManager.appLanguageDefaultsKey: "tr"])
        #expect(suite.object(forKey: "appLanguage") == nil)
    }

    @Test("a payload without appLanguage leaves the language alone")
    func missingLanguageKeyIsIgnored() {
        let (settings, _) = makeSettings()
        WatchSessionManager.shared.wireSettings(settings)
        WatchSessionManager.shared.applyUserInfo(["use24HourTime": true])
        #expect(settings.appLanguage == "system")
        #expect(settings.languageFallbackNotice == false)
    }

    // MARK: language change -> reschedule (only when watch prayer notifications are active)

    private func makeCoordinator(
        settings: SettingsManager, center: MockWatchNotificationCenter
    ) -> (WatchLanguageChangeCoordinator, () -> (reloads: Int, fasting: Int)) {
        var reloads = 0
        var fasting = 0
        let coordinator = WatchLanguageChangeCoordinator(
            settings: settings,
            scheduler: WatchNotificationScheduler(center: center),
            reloadWidgets: { reloads += 1 },
            requestFastingReschedule: { fasting += 1 })
        return (coordinator, { (reloads, fasting) })
    }

    private func receive(_ code: String, on settings: SettingsManager) throws {
        let manager = WatchSessionManager.shared
        manager.wireSettings(settings)
        manager.languageValidationBundle = try Self.makeBundle(["en", "tr"])
        manager.applyUserInfo([SettingsManager.appLanguageDefaultsKey: code])
        manager.languageValidationBundle = L10n.coreBundle
    }

    @Test("a received language change reschedules when the prayer-notification toggle is on")
    func reschedulesWhenHilalOn() async throws {
        let (settings, _) = makeSettings()
        settings.hilalNotificationEnabled = true
        let center = MockWatchNotificationCenter()
        let (coordinator, counts) = makeCoordinator(settings: settings, center: center)
        try receive("tr", on: settings)
        await coordinator.lastReschedule?.value
        #expect(center.removeAllCallCount == 1)
        #expect(counts().reloads == 1)
        #expect(counts().fasting == 1)
    }

    @Test("a received language change reschedules when watch prayer requests are pending")
    func reschedulesWhenPending() async throws {
        let (settings, _) = makeSettings()
        settings.hilalNotificationEnabled = false
        let center = MockWatchNotificationCenter()
        let content = UNMutableNotificationContent()
        content.title = "x"
        center.addedRequests = [UNNotificationRequest(identifier: "watch.prayer.fajr.2026-11-27",
                                                      content: content, trigger: nil)]
        let (coordinator, _) = makeCoordinator(settings: settings, center: center)
        try receive("tr", on: settings)
        await coordinator.lastReschedule?.value
        #expect(center.removeAllCallCount == 1)
    }

    @Test("a received language change never prompts or schedules for a user with no watch prayer notifications")
    func noRescheduleWhenInactive() async throws {
        let (settings, _) = makeSettings()
        settings.hilalNotificationEnabled = false
        let center = MockWatchNotificationCenter()
        let (coordinator, counts) = makeCoordinator(settings: settings, center: center)
        try receive("tr", on: settings)
        await coordinator.lastReschedule?.value
        #expect(center.requestAuthorizationCallCount == 0)
        #expect(center.removeAllCallCount == 0)
        #expect(center.addedRequests.isEmpty)
        // Widgets still pick up the new language, and the self-guarded fasting reschedule runs.
        #expect(counts().reloads == 1)
    }

    @Test("an unchanged or unsupported language does not reschedule")
    func noRescheduleWithoutAChange() async throws {
        let (settings, _) = makeSettings()
        settings.hilalNotificationEnabled = true
        let center = MockWatchNotificationCenter()
        let (coordinator, counts) = makeCoordinator(settings: settings, center: center)
        try receive("system", on: settings)
        try receive("zz", on: settings)
        await coordinator.lastReschedule?.value
        #expect(coordinator.lastReschedule == nil)
        #expect(center.removeAllCallCount == 0)
        #expect(counts().reloads == 0)
    }
}
