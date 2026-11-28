import IqamahCore
import WatchConnectivity
import WidgetKit

@MainActor
final class WatchSessionManager: NSObject, ObservableObject, WCSessionDelegate {
    static let shared = WatchSessionManager()
    private var settingsRef: SettingsManager?
    override private init() {}

    /// Bundle whose localizations decide which received languages this watch build supports.
    /// IqamahCore's resource bundle by default (Task 8); tests inject a fixture bundle.
    var languageValidationBundle: Bundle = L10n.coreBundle

    func activate(settings: SettingsManager) {
        settingsRef = settings
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // Internal accessor used by unit tests to inject a settings instance without
    // requiring a live WCSession (which isn't available on simulator).
    func wireSettings(_ settings: SettingsManager) {
        settingsRef = settings
    }

    nonisolated func session(_: WCSession,
                             didReceiveUserInfo userInfo: [String: Any]) {
        Task { @MainActor in applyUserInfo(userInfo) }
    }

    // Extracted so unit tests can call this synchronously without Task-timing races.
    func applyUserInfo(_ userInfo: [String: Any]) {
        guard let settings = settingsRef else { return }
        if let raw = userInfo["calculationMethod"] as? String,
           let method = CalculationMethod(rawValue: raw) {
            settings.calculationMethod = method
        }
        if let raw = userInfo["asrMethod"] as? String,
           let asr = AsrJuristicMethod(rawValue: raw) {
            settings.asrMethod = asr
        }
        if let use24 = userInfo["use24HourTime"] as? Bool {
            settings.use24HourTime = use24
        }
        // i18n Task 11: validated by `applyRemoteLanguage` (unsupported -> "system" + notice; an equal
        // value writes nothing; never echoes to KVS). SettingsManager.shared persists into the watch's
        // App Group suite, which the watch widget reads. The reschedule and widget reload on a real
        // change are driven by WatchLanguageChangeCoordinator.
        if let code = userInfo[SettingsManager.appLanguageDefaultsKey] as? String {
            settings.applyRemoteLanguage(code, bundle: languageValidationBundle)
        }
        if let name = userInfo["selectedCityName"] as? String,
           let code = userInfo["selectedCityCountryCode"] as? String,
           let lat = userInfo["selectedCityLatitude"] as? Double,
           let lon = userInfo["selectedCityLongitude"] as? Double,
           let tz = userInfo["selectedCityTimezone"] as? String,
           let city = try? City(name: name, countryCode: code,
                                latitude: lat, longitude: lon, timezone: tz) {
            settings.saveCity(city)
            settings.locationSource = "manual"
        }
        WidgetCenter.shared.reloadAllTimelines()
    }

    nonisolated func session(_: WCSession,
                             activationDidCompleteWith _: WCSessionActivationState,
                             error _: Error?) {}
}
