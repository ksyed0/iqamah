#if os(iOS)
    import ActivityKit
    import BackgroundTasks
    import Foundation
    import IqamahCore

    /// Manages the lifecycle of the prayer-times Live Activity.
    /// Call `startOrUpdateActivity(settings:)` on every app-active event.
    @MainActor
    final class PrayerActivityManager {
        static let shared = PrayerActivityManager()
        private init() {}

        private var currentActivity: Activity<PrayerActivityAttributes>?
        private var rolloverTimer: Timer?
        private var preLaunchTimer: Timer?

        // MARK: - Public API

        func startOrUpdateActivity(settings: SettingsManager) async {
            guard ActivityAuthorizationInfo().areActivitiesEnabled,
                  settings.liveActivityEnabled else {
                await endActivity()
                return
            }
            guard let state = buildContentState(settings: settings) else { return }

            // staleDate ~1 minute after the next prayer time so iOS dims the
            // Live Activity and prompts a refresh once it's passed (avoids
            // the count-up timer issue where Text(date, style: .timer)
            // flips to count-up after the target passes).
            let staleDate = state.nextPrayerTime.addingTimeInterval(60)

            // Adopt any surviving activity from a previous session so we never run
            // two concurrent Live Activities (which causes duplicate lock-screen banners).
            if currentActivity == nil {
                let existing = Activity<PrayerActivityAttributes>.activities
                if existing.count > 1 {
                    // End all but the first to remove duplicates
                    for stale in existing.dropFirst() {
                        // iOS 16.2+ API. Pass nil content to preserve whatever
                        // the stale activity was showing at the moment we end it.
                        await stale.end(nil, dismissalPolicy: .immediate)
                    }
                }
                currentActivity = existing.first
            }

            if let activity = currentActivity {
                await activity.update(ActivityContent(state: state, staleDate: staleDate))
            } else {
                let attributes = PrayerActivityAttributes(
                    cityName: settings.activeCityName,
                    methodName: settings.calculationMethod.shortName(language: settings.appLanguage)
                )
                do {
                    currentActivity = try Activity.request(
                        attributes: attributes,
                        content: ActivityContent(state: state, staleDate: staleDate)
                    )
                } catch {
                    print("[PrayerActivityManager] Failed to start activity: \(error)")
                }
            }

            scheduleRollover(at: state.nextPrayerTime)

            // 1h-before auto-start: timer for foreground path + BGTask for background (US-0045).
            let (_, followingPrayer) = findUpcomingPrayers(settings: settings)
            if let following = followingPrayer {
                schedulePreLaunch(for: following, settings: settings)
            }
            scheduleBGRefreshTask(settings: settings)
        }

        func endActivity() async {
            rolloverTimer?.invalidate()
            rolloverTimer = nil
            preLaunchTimer?.invalidate()
            preLaunchTimer = nil
            if let activity = currentActivity {
                await activity.end(ActivityContent(state: activity.content.state, staleDate: nil), dismissalPolicy: .immediate)
            }
            currentActivity = nil
        }

        // Submits a BGAppRefreshTask to wake the app ~55 min before the following
        // prayer and start the Live Activity (best-effort; AC-0198 background path).
        func scheduleBGRefreshTask(settings: SettingsManager) {
            let (_, following) = findUpcomingPrayers(settings: settings)
            guard let target = following,
                  settings.isPrayerEnabled(target.id) else { return }
            let fireDate = target.time.addingTimeInterval(-3600 + 300) // T-55min
            guard fireDate > Date() else { return }
            let request = BGAppRefreshTaskRequest(identifier: "com.fablesoft.iqamah.prayerLARefresh")
            request.earliestBeginDate = fireDate
            try? BGTaskScheduler.shared.submit(request)
        }

        private func schedulePreLaunch(
            for prayer: (id: PrayerID, time: Date),
            settings: SettingsManager
        ) {
            preLaunchTimer?.invalidate()
            guard settings.isPrayerEnabled(prayer.id) else { return }
            let fireDate = prayer.time.addingTimeInterval(-3600)
            guard fireDate > Date() else { return } // already inside the 1h window
            let timer = Timer(fire: fireDate, interval: 0, repeats: false) { [weak self] _ in
                Task { @MainActor in
                    await self?.startOrUpdateActivity(settings: SettingsManager.shared)
                }
            }
            preLaunchTimer = timer
            RunLoop.main.add(timer, forMode: .common)
        }

        func findUpcomingPrayers(settings: SettingsManager)
            -> (next: (id: PrayerID, time: Date)?, following: (id: PrayerID, time: Date)?) {
            guard let coord = settings.activeCoordinate,
                  let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier) else {
                return (nil, nil)
            }
            let calc = PrayerCalculator(
                coordinate: coord, timezone: timezone,
                method: settings.calculationMethod, asrMethod: settings.asrMethod
            )
            let now = Date()
            var next: (id: PrayerID, time: Date)?
            var following: (id: PrayerID, time: Date)?
            for dayOffset in 0 ... 1 {
                guard let day = Calendar.current.date(byAdding: .day, value: dayOffset, to: now),
                      let times = try? calc.calculate(for: day) else { continue }
                let upcoming = times.prayers.filter { $0.time > now && !$0.id.isSunrise }
                for prayer in upcoming {
                    if next == nil {
                        next = (prayer.id, prayer.time)
                    } else if following == nil {
                        following = (prayer.id, prayer.time); break
                    }
                }
                if following != nil {
                    break
                }
            }
            return (next, following)
        }

        private func scheduleRollover(at fireDate: Date) {
            rolloverTimer?.invalidate()
            let delay = max(1, fireDate.timeIntervalSinceNow + 1)
            let timer = Timer(timeInterval: delay, repeats: false) { [weak self] _ in
                Task { @MainActor in
                    await self?.startOrUpdateActivity(settings: SettingsManager.shared)
                }
            }
            rolloverTimer = timer
            RunLoop.main.add(timer, forMode: .common)
        }

        // MARK: - Content state

        /// Internal (not private) so tests can inspect the state.
        func buildContentState(settings: SettingsManager) -> PrayerActivityAttributes.ContentState? {
            guard let coord = settings.activeCoordinate,
                  let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier) else { return nil }

            let calc = PrayerCalculator(
                coordinate: coord, timezone: timezone,
                method: settings.calculationMethod, asrMethod: settings.asrMethod
            )
            let now = Date()
            var nextPrayer: (id: PrayerID, time: Date)?
            var followingPrayer: (id: PrayerID, time: Date)?

            for dayOffset in 0 ... 1 {
                guard let day = Calendar.current.date(byAdding: .day, value: dayOffset, to: now),
                      let times = try? calc.calculate(for: day) else { continue }
                let upcoming = times.prayers.filter { $0.time > now && !$0.id.isSunrise }
                for prayer in upcoming {
                    if nextPrayer == nil {
                        nextPrayer = (prayer.id, prayer.time)
                    } else if followingPrayer == nil {
                        followingPrayer = (prayer.id, prayer.time)
                        break
                    }
                }
                if followingPrayer != nil {
                    break
                }
            }

            guard let next = nextPrayer else { return nil }

            // AC-0370: include today's Fasting Mode state so the Live Activity
            // can render the Suhoor/Iftar relabel within the 2h window.
            let fastingState = FastingModeEngine.evaluate(
                for: now,
                settings: settings.fastingModeSettings,
                calculationMethod: settings.calculationMethod,
                hijriCalendar: Calendar(identifier: .islamicUmmAlQura),
                timezone: timezone
            )

            return PrayerActivityAttributes.ContentState(
                // ContentState still carries the legacy English name (storageKey) for in-flight
                // activities; `nextPrayerID` is the stable id the Live Activity view prefers.
                nextPrayerName: next.id.storageKey,
                nextPrayerTime: next.time,
                followingPrayerName: followingPrayer?.id.storageKey ?? "",
                moonPhase: moonPhase(for: now),
                hijriDateString: hijriDateString(
                    for: now, offset: settings.hijriDayOffset,
                    // i18n Task 15d: the live language, validated like methodName's.
                    language: LanguageEnvironment.validate(settings.appLanguage,
                                                           supported: AppLocale.supportedLanguages(bundle: .main))
                ),
                fastingActive: fastingState.isActive,
                fastingTriggerRaw: fastingState.trigger?.rawValue,
                nextPrayerID: next.id.rawValue
            )
        }
    }
#endif
