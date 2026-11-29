import BackgroundTasks
import CoreLocation
import IqamahCore
import SwiftUI
import WatchConnectivity
import WidgetKit

@main
struct IqamahiOSApp: App {
    @UIApplicationDelegateAdaptor(IqamahAppDelegate.self) private var appDelegate
    @StateObject private var settings = SettingsManager.shared
    @Environment(\.scenePhase) private var scenePhase
    // BUG-0069: held strongly so the one-shot CLLocationManager callback fires.
    @State private var autoDetectLocationService: LocationService?
    /// i18n Task 10: reschedules notifications and reloads widgets on every appLanguage change.
    @State private var languageChangeCoordinator = LanguageChangeCoordinator(
        settings: .shared,
        scheduler: .shared,
        reloadWidgets: { WidgetCenter.shared.reloadAllTimelines() }
    )

    init() {
        // Pre-seed Toronto / ISNA settings so XCUITests skip setup flow (AC-0326, US-0067).
        if ProcessInfo.processInfo.arguments.contains("--uitesting") {
            bootstrapUITestSettings()
        }
        // Register BGAppRefreshTask for 1h-before Live Activity auto-start (US-0045).
        // Must register here — before the first scene body renders.
        BGTaskScheduler.shared.register(
            forTaskWithIdentifier: "com.fablesoft.iqamah.prayerLARefresh",
            using: nil
        ) { task in
            task.expirationHandler = {
                task.setTaskCompleted(success: false)
            }
            Task { @MainActor in
                await PrayerActivityManager.shared.startOrUpdateActivity(settings: SettingsManager.shared)
                PrayerActivityManager.shared.scheduleBGRefreshTask(settings: SettingsManager.shared)
                task.setTaskCompleted(success: true)
            }
        }
    }

    /// Mirrors the macOS AppDelegate bootstrap — must run before body is first rendered.
    private func bootstrapUITestSettings() {
        let toronto = try? City(
            name: "Toronto",
            countryCode: "CA",
            latitude: 43.6534,
            longitude: -79.3834,
            timezone: "America/Toronto"
        )
        if let city = toronto {
            SettingsManager.shared.completeSetup(
                city: city,
                calculationMethod: .isna,
                asrMethod: .standard
            )
        }
    }

    var body: some Scene {
        WindowGroup {
            IOSRootView()
                .environmentObject(settings)
                .preferredColorScheme(settings.appearance.colorScheme)
                // i18n Task 10: the launch-time language for the whole process (applies on next launch).
                .appLaunchLanguageEnvironment(explicitUse24HourTime: settings.explicitUse24HourTime)
                // F7: one-time "translation preview" notice for a Beta effective language.
                .betaPreviewNotice()
                .onAppear {
                    activateWCSession()
                    NotificationScheduler.shared.requestFastingReschedule()
                    migratePrayerNotificationIDs()
                    performAutoDetectMoveCheck()
                }
                .onChange(of: settings.fastingModeSettings) { _, _ in
                    NotificationScheduler.shared.requestFastingReschedule()
                }
                // Reschedule when settings that affect prayer times change
                .onChange(of: settings.calculationMethod) { _, _ in reschedule(); reloadWidget(); pushSettingsToWatch() }
                .onChange(of: settings.asrMethod) { _, _ in reschedule(); reloadWidget(); pushSettingsToWatch() }
                .onChange(of: settings.enabledPrayers) { _, _ in reschedule() }
                .onChange(of: settings.use24HourTime) { _, _ in pushSettingsToWatch() }
                // Reschedule on each app-active to advance the 7-day window
                .onChange(of: scenePhase) { _, phase in
                    if phase == .active {
                        reschedule()
                        NotificationScheduler.shared.requestFastingReschedule()
                        reloadWidget()
                        // Tell PrayerTimesView to recalculate so "NEXT" label is current
                        NotificationCenter.default.post(name: .refreshPrayerTimes, object: nil)
                        // Pre-compute Hilal grid in background so sheet opens instantly
                        HilalWatchPreloader.shared.prefetch(settings: settings)
                        if settings.liveActivityEnabled {
                            Task { await PrayerActivityManager.shared.startOrUpdateActivity(settings: settings) }
                        }
                    }
                }
                .onChange(of: settings.hilalNotificationEnabled) { _, enabled in
                    Task {
                        if enabled {
                            guard let coord = settings.activeCoordinate else { return }
                            await HilalNotificationScheduler.shared.scheduleNextWatchEvening(
                                latitude: coord.latitude,
                                longitude: coord.longitude
                            )
                        } else {
                            HilalNotificationScheduler.shared.cancel()
                        }
                    }
                }
                // Live Activity: refresh on every app-active and on settings changes
                .onChange(of: settings.liveActivityEnabled) { _, enabled in
                    Task {
                        if enabled {
                            await PrayerActivityManager.shared.startOrUpdateActivity(settings: settings)
                        } else {
                            await PrayerActivityManager.shared.endActivity()
                        }
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .settingsDidChange)) { _ in
                    pushSettingsToWatch()
                    guard settings.liveActivityEnabled else { return }
                    Task {
                        await PrayerActivityManager.shared.startOrUpdateActivity(settings: settings)
                    }
                }
            #if os(visionOS)
                .ornament(attachmentAnchor: .scene(.bottom)) {
                    NextPrayerOrnament()
                        .environmentObject(settings)
                }
            #endif
        }
        #if os(visionOS)
            // TODO(i18n Task 10): inject `.appLaunchLanguageEnvironment(explicitUse24HourTime:)` into the
            // ornament, the Qibla volume and the immersive space once the visionOS scenes build again.
            WindowGroup(id: VisionSceneIDs.qiblaVolume) {
                QiblaVolumeView()
                    .environmentObject(settings)
            }
            .windowStyle(.volumetric)
            .defaultSize(width: 0.4, height: 0.5, depth: 0.4, in: .meters)

            ImmersiveSpace(id: VisionSceneIDs.adhanImmersive) {
                AdhanImmersiveView()
            }
            .immersionStyle(selection: .constant(.mixed), in: .mixed)
        #endif
    }

    /// BUG-0069: launch-time auto-detect (opt-in). Skips silently if disabled or onboarding incomplete.
    @MainActor
    private func performAutoDetectMoveCheck() {
        guard settings.hasCompletedSetup, settings.autoDetectOnMove, settings.loadCity() != nil else { return }
        let service = LocationService()
        autoDetectLocationService = service
        Task { @MainActor in
            do {
                let coord = try await service.requestLocationAsync()
                let outcome = AutoDetectMoveCheck.evaluate(
                    settings: settings,
                    currentCoordinate: coord
                )
                guard case let .shouldPrompt(distance, savedName) = outcome else {
                    autoDetectLocationService = nil
                    return
                }
                CLGeocoder().reverseGeocodeLocation(
                    CLLocation(latitude: coord.latitude, longitude: coord.longitude)
                ) { placemarks, _ in
                    let locality = placemarks?.first?.locality ?? placemarks?.first?.name ?? ""
                    DispatchQueue.main.async {
                        let payload = MoveDetectedPayload(
                            savedCityName: savedName,
                            detectedCoordinate: coord,
                            distanceMeters: distance,
                            detectedLocality: locality
                        )
                        NotificationCenter.default.post(name: .didDetectMove, object: payload)
                        autoDetectLocationService = nil
                    }
                }
            } catch {
                autoDetectLocationService = nil
            }
        }
    }

    /// One-time (flag-guarded) rebuild of pending prayer notifications under PrayerID identifiers.
    /// `rescheduleAll` clears every pending request, so fasting reminders are re-queued afterwards.
    private func migratePrayerNotificationIDs() {
        guard !settings.didMigratePrayerIDs else { return }
        Task {
            await NotificationScheduler.shared.migrateLegacyIdentifiersIfNeeded(settings: settings)
            NotificationScheduler.shared.requestFastingReschedule()
        }
    }

    private func reschedule() {
        Task { await NotificationScheduler.shared.rescheduleAll() }
        PrayerActivityManager.shared.scheduleBGRefreshTask(settings: settings)
    }

    private func reloadWidget() {
        WidgetCenter.shared.reloadAllTimelines()
    }

    private func activateWCSession() {
        guard WCSession.isSupported() else { return }
        WCSession.default.activate()
    }

    private func pushSettingsToWatch() {
        guard WCSession.isSupported(),
              WCSession.default.activationState == .activated,
              WCSession.default.isWatchAppInstalled else { return }
        let info = WatchSettingsPayload.make(settings: settings)
        WCSession.default.transferUserInfo(info)
    }
}

/// The settings dictionary the phone sends to the watch via `WCSession.transferUserInfo`.
/// Pure so tests can inspect it. `appLanguage` (i18n Task 11) is the language *preference*
/// (possibly "system"); the watch validates it against its own localizations. It is pushed
/// on every `.settingsDidChange`, which `SettingsManager.appLanguage` now posts for local
/// and remote (KVS) changes alike.
enum WatchSettingsPayload {
    @MainActor
    static func make(settings: SettingsManager) -> [String: Any] {
        var info: [String: Any] = [
            "calculationMethod": settings.calculationMethod.rawValue,
            "asrMethod": settings.asrMethod.rawValue,
            "use24HourTime": settings.use24HourTime,
            SettingsManager.appLanguageDefaultsKey: settings.appLanguage,
        ]
        if let city = settings.loadCity() {
            info["selectedCityName"] = city.name
            info["selectedCityCountryCode"] = city.countryCode
            info["selectedCityLatitude"] = city.latitude
            info["selectedCityLongitude"] = city.longitude
            info["selectedCityTimezone"] = city.timezone
        }
        return info
    }
}

// MARK: - Orientation (spec §6.7)

/// Lets the iPhone Duo's inner screen (≈669×951 pt) rotate while ordinary iPhones stay
/// portrait-only. Info.plist lists landscape left/right for iPhone; this narrows it at runtime.
final class IqamahAppDelegate: NSObject, UIApplicationDelegate {
    func application(_: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        // The window's own size; before the first layout pass it can be zero, so fall back to its screen.
        let windowSize = window.map(\.bounds.size).flatMap { $0 == .zero ? nil : $0 }
        return OrientationPolicy.mask(idiom: UIDevice.current.userInterfaceIdiom,
                                      windowSize: windowSize ?? window?.windowScene?.screen.bounds.size)
    }
}

/// Pure so tests can check it without a window.
enum OrientationPolicy {
    /// Shorter side (points) at or above which a phone-idiom screen may rotate to landscape.
    static let landscapeMinShortSide: CGFloat = 600

    static func mask(idiom: UIUserInterfaceIdiom, windowSize: CGSize?) -> UIInterfaceOrientationMask {
        // iPad (and the visionOS iPad-compat window) keeps its Info.plist `~ipad` set.
        guard idiom == .phone else { return .all }
        guard let size = windowSize, min(size.width, size.height) >= landscapeMinShortSide else {
            return .portrait
        }
        return [.portrait, .landscapeLeft, .landscapeRight]
    }
}
