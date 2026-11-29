#if os(iOS)
    import Combine
    import Foundation
    import IqamahCore
    import UserNotifications

    // MARK: - Protocol for dependency injection (enables unit testing without live UNUserNotificationCenter)

    protocol NotificationCenterProtocol {
        func currentAuthorizationStatus() async -> UNAuthorizationStatus
        func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool
        func add(_ request: UNNotificationRequest) async throws
        func removeAllPendingNotificationRequests()
        func removePendingNotificationRequests(withIdentifiers identifiers: [String])
        func pendingNotificationRequests() async -> [UNNotificationRequest]
    }

    extension UNUserNotificationCenter: NotificationCenterProtocol {
        func currentAuthorizationStatus() async -> UNAuthorizationStatus {
            await notificationSettings().authorizationStatus
        }
    }

    /// Schedules local prayer-time notifications for the next 7 days.
    ///
    /// Called whenever settings change (city, method, enabledPrayers) and on
    /// each app-active transition. At most 35 pending notifications (7 days × 5
    /// prayers) — well within iOS's 64-notification limit.
    @MainActor
    final class NotificationScheduler: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
        static let shared = NotificationScheduler()

        let center: any NotificationCenterProtocol

        init(center: any NotificationCenterProtocol = UNUserNotificationCenter.current()) {
            self.center = center
            super.init()
            (center as? UNUserNotificationCenter)?.delegate = self
        }

        // MARK: - Authorisation

        /// Requests notification authorisation if not yet determined.
        /// Returns true if authorised (or already authorised).
        func requestAuthorizationIfNeeded() async -> Bool {
            switch await center.currentAuthorizationStatus() {
            case .notDetermined:
                await (try? center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
            case .authorized, .provisional, .ephemeral:
                true
            case .denied:
                false
            @unknown default:
                false
            }
        }

        // MARK: - Scheduling

        /// Cancels all pending prayer notifications and reschedules 7 days ahead.
        /// - Returns: `true` when authorization was granted and the window was rebuilt
        ///   (even if no city is configured, so nothing was scheduled).
        @discardableResult
        func rescheduleAll(settings: SettingsManager = .shared) async -> Bool {
            guard await requestAuthorizationIfNeeded() else { return false }
            center.removeAllPendingNotificationRequests()

            guard let coord = settings.activeCoordinate else { return true }
            let timezoneId = settings.activeTimezoneIdentifier
            guard let timezone = TimeZone(identifier: timezoneId) else { return true }

            let calc = PrayerCalculator(
                coordinate: coord,
                timezone: timezone,
                method: settings.calculationMethod,
                asrMethod: settings.asrMethod
            )

            let calendar = Calendar(identifier: .gregorian)
            let now = Date()

            for dayOffset in 0 ..< 7 {
                guard let day = calendar.date(byAdding: .day, value: dayOffset, to: now),
                      let times = try? calc.calculate(for: day) else { continue }

                for prayer in times.prayers {
                    guard settings.isPrayerEnabled(prayer.id), prayer.time > now else { continue } // skip times already past today
                    let request = makeRequest(prayer: prayer.id, time: prayer.time, day: day, settings: settings)
                    try? await center.add(request)
                }
            }
            return true
        }

        /// One-time launch hook (i18n Task 7): notification identifiers moved from the
        /// English name (`prayer.Fajr.<date>`) to `PrayerID.rawValue` (`prayer.fajr.<date>`).
        /// `rescheduleAll` clears every pending request first, so a single run both removes
        /// the legacy IDs and re-adds the new ones with no duplicates. The flag is set only
        /// after a successful run, so a denied-permission launch retries next time.
        /// iOS keeps the unconditional reschedule: it already reschedules on every scenePhase
        /// `.active`, so this adds no new permission prompt or alerts (unlike the watch).
        func migrateLegacyIdentifiersIfNeeded(settings: SettingsManager = .shared) async {
            guard !settings.didMigratePrayerIDs else { return }
            if await rescheduleAll(settings: settings) {
                settings.didMigratePrayerIDs = true
            }
        }

        // MARK: - Request construction

        private func makeRequest(
            prayer: PrayerID,
            time: Date,
            day: Date,
            settings: SettingsManager
        ) -> UNNotificationRequest {
            let id = notificationIdentifier(
                prayer, dayKey: MachineDateFormat.dayKey(day, timeZone: .current), platform: ""
            )

            let content = UNMutableNotificationContent()
            content.title = "Iqamah"
            // Validated like the Live Activity and fasting paths: a stale, unshipped code reads as "system".
            let language = LanguageEnvironment.validate(
                settings.appLanguage,
                supported: AppLocale.supportedLanguages(bundle: L10n.coreBundle)
            )
            content.body = String(
                format: L10n.string(
                    "notification.prayerTime.body", language: language, bundle: L10n.coreBundle,
                    comment: "Prayer-time notification body; %@ is the localised prayer name, e.g. 'It is time for Fajr'."
                ),
                prayer.displayName(language: language)
            )
            content.sound = resolveSound(for: prayer, settings: settings)
            // userInfo keeps the legacy English name: the tap handler only checks presence,
            // and older builds / pending payloads on-device still carry this shape.
            content.userInfo = ["prayerName": prayer.storageKey]
            // Break through Focus/DND — prayer times are time-bound obligations.
            // .timeSensitive doesn't need a special Apple entitlement (unlike .critical).
            content.interruptionLevel = .timeSensitive

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute],
                from: time
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            return UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        }

        private func resolveSound(for prayer: PrayerID, settings: SettingsManager) -> UNNotificationSound {
            // Use default system sound if prayer is muted
            guard !settings.isPrayerMuted(prayer) else { return .default }

            // Resolve via the public Adhaan API — Bundle.module is internal to IqamahCore
            let adhaan = settings.getAdhaan(for: prayer)
            guard let notifFilename = adhaan.notificationSoundFilename else { return .default }

            return UNNotificationSound(named: UNNotificationSoundName(notifFilename))
        }

        // MARK: - Fasting Mode reminders

        private var fastingDebounce: DispatchWorkItem?

        /// Debounced entry point — coalesces rapid Fasting-settings changes into one reschedule.
        func requestFastingReschedule() {
            fastingDebounce?.cancel()
            let work = DispatchWorkItem { [weak self] in
                Task { @MainActor in
                    await self?.rescheduleFastingNow()
                }
            }
            fastingDebounce = work
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: work)
        }

        /// Cancels existing fastingmode.* notifications and posts a fresh 7-day window.
        func rescheduleFastingNow() async {
            let pending = await center.pendingNotificationRequests()
            let ids = pending.map(\.identifier).filter { $0.hasPrefix("fastingmode.") }
            if !ids.isEmpty {
                center.removePendingNotificationRequests(withIdentifiers: ids)
            }

            let settings = SettingsManager.shared
            let fasting = settings.fastingModeSettings
            guard fasting.enabled, fasting.notificationsEnabled, let coord = settings.activeCoordinate else { return }
            let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier) ?? .current
            guard await requestAuthorizationIfNeeded() else { return }

            let calculator = PrayerCalculator(
                coordinate: coord,
                timezone: timezone,
                method: settings.calculationMethod,
                asrMethod: settings.asrMethod
            )
            let hijriCalendar = Calendar(identifier: .islamicUmmAlQura)
            var gregCal = Calendar(identifier: .gregorian)
            gregCal.timeZone = timezone
            let now = Date()

            let ctx = FastingScheduleContext(
                calculator: calculator, fasting: fasting, method: settings.calculationMethod,
                hijriCalendar: hijriCalendar, gregCal: gregCal, timezone: timezone, now: now
            )

            for dayOffset in 0 ..< 7 {
                guard let day = gregCal.date(byAdding: .day, value: dayOffset, to: now) else { continue }
                await scheduleFastingSuhoorIftar(for: day, ctx: ctx)
                if dayOffset < 6 {
                    await scheduleFastingDayBefore(offsetFromNow: dayOffset + 1, ctx: ctx)
                }
            }
        }

        /// Bundles per-reschedule constants so per-day helpers stay below SwiftLint's parameter cap.
        private struct FastingScheduleContext {
            let calculator: PrayerCalculator
            let fasting: FastingModeSettings
            let method: CalculationMethod
            let hijriCalendar: Calendar
            let gregCal: Calendar
            let timezone: TimeZone
            let now: Date
        }

        private func scheduleFastingSuhoorIftar(for day: Date, ctx: FastingScheduleContext) async {
            let state = FastingModeEngine.evaluate(
                for: day, settings: ctx.fasting, calculationMethod: ctx.method,
                hijriCalendar: ctx.hijriCalendar, timezone: ctx.timezone
            )
            guard state.isActive, let times = try? ctx.calculator.calculate(for: day) else { return }
            let suhoor = FastingNotificationPlanner.suhoorFireDate(fajr: times.fajr, settings: ctx.fasting)
            let iftar = FastingNotificationPlanner.iftarFireDate(maghrib: times.maghrib, settings: ctx.fasting)
            let language = LanguageEnvironment.validate(
                SettingsManager.shared.appLanguage,
                supported: AppLocale.supportedLanguages(bundle: L10n.coreBundle)
            )
            let suhoorText = FastingNotificationPlanner.suhoorReminder(
                trigger: state.trigger, leadMinutes: ctx.fasting.suhoorLeadMinutes, language: language
            )
            let iftarText = FastingNotificationPlanner.iftarReminder(
                trigger: state.trigger, leadMinutes: ctx.fasting.iftarLeadMinutes, language: language
            )
            if suhoor > ctx.now {
                await scheduleFasting(
                    at: suhoor,
                    title: suhoorText.title,
                    body: suhoorText.body,
                    identifier: FastingNotificationPlanner.identifier(for: day, kind: "suhoor", timezone: ctx.timezone)
                )
            }
            if iftar > ctx.now {
                await scheduleFasting(
                    at: iftar,
                    title: iftarText.title,
                    body: iftarText.body,
                    identifier: FastingNotificationPlanner.identifier(for: day, kind: "iftar", timezone: ctx.timezone)
                )
            }
        }

        private func scheduleFastingDayBefore(offsetFromNow: Int, ctx: FastingScheduleContext) async {
            guard let tomorrow = ctx.gregCal.date(byAdding: .day, value: offsetFromNow, to: ctx.now) else { return }
            let tState = FastingModeEngine.evaluate(
                for: tomorrow, settings: ctx.fasting, calculationMethod: ctx.method,
                hijriCalendar: ctx.hijriCalendar, timezone: ctx.timezone
            )
            guard let plan = FastingNotificationPlanner.dayBefore(
                tomorrow: tomorrow, tomorrowState: tState, settings: ctx.fasting,
                hijriCalendar: ctx.hijriCalendar, timezone: ctx.timezone,
                language: LanguageEnvironment.validate(
                    SettingsManager.shared.appLanguage,
                    supported: AppLocale.supportedLanguages(bundle: L10n.coreBundle)
                )
            ), plan.fireDate > ctx.now else { return }
            await scheduleFasting(at: plan.fireDate, title: plan.title, body: plan.body, identifier: plan.identifier)
        }

        private func scheduleFasting(at date: Date, title: String, body: String, identifier: String) async {
            let content = UNMutableNotificationContent()
            content.title = title
            content.body = body
            content.sound = .default
            content.interruptionLevel = .timeSensitive
            content.userInfo = ["destination": "fasting-mode"]

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute], from: date
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
            try? await center.add(request)
        }

        // MARK: - UNUserNotificationCenterDelegate

        /// Displays the notification as a banner even while the app is in the foreground.
        nonisolated func userNotificationCenter(
            _: UNUserNotificationCenter,
            willPresent _: UNNotification,
            withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
        ) {
            completionHandler([.banner, .sound])
        }

        /// Handles a tap on a prayer notification — posts a notification to open the Times tab.
        nonisolated func userNotificationCenter(
            _: UNUserNotificationCenter,
            didReceive response: UNNotificationResponse,
            withCompletionHandler completionHandler: @escaping () -> Void
        ) {
            if response.notification.request.content.userInfo["prayerName"] != nil {
                NotificationCenter.default.post(name: .openPrayerTimesTab, object: nil)
            }
            completionHandler()
        }
    }

    // MARK: - Language change (i18n Task 10)

    /// Reacts to every `appLanguage` change (local picker or iCloud KVS): prayer notifications
    /// are rescheduled at once in the new language (the schedulers read the live setting),
    /// fasting reminders are re-queued (`rescheduleAll` clears all pending requests), and widget
    /// timelines reload. The app UI keeps its launch language until the next launch.
    @MainActor
    final class LanguageChangeCoordinator {
        private var cancellable: AnyCancellable?
        /// The most recent reschedule, exposed so tests can await it.
        private(set) var lastReschedule: Task<Void, Never>?

        init(
            settings: SettingsManager,
            scheduler: NotificationScheduler,
            reloadWidgets: @escaping @MainActor () -> Void
        ) {
            // `@Published` emits in willSet; the Task below runs after the assignment completes,
            // so `rescheduleAll` reads the new language.
            cancellable = settings.$appLanguage
                .dropFirst()
                .removeDuplicates()
                .sink { [weak self] _ in
                    self?.lastReschedule = Task { @MainActor in
                        await scheduler.rescheduleAll(settings: settings)
                        scheduler.requestFastingReschedule()
                        reloadWidgets()
                    }
                }
        }
    }

    public extension Notification.Name {
        /// Posted when a prayer notification is tapped — tells the iOS root view to switch to Times tab.
        static let openPrayerTimesTab = Notification.Name("openPrayerTimesTab")
    }
#endif
