import Combine
import IqamahCore
import UserNotifications

// MARK: - Protocol for dependency injection (enables unit testing without live UNUserNotificationCenter)

protocol WatchNotificationCenterProtocol {
    func requestAuthorization(options: UNAuthorizationOptions) async throws -> Bool
    func add(_ request: UNNotificationRequest) async throws
    func removeAllPendingNotificationRequests()
    func removePendingNotificationRequests(withIdentifiers identifiers: [String])
    func pendingNotificationRequests() async -> [UNNotificationRequest]
}

extension UNUserNotificationCenter: WatchNotificationCenterProtocol {}

@MainActor
final class WatchNotificationScheduler {
    static let shared = WatchNotificationScheduler()
    let center: any WatchNotificationCenterProtocol

    init(center: any WatchNotificationCenterProtocol = UNUserNotificationCenter.current()) {
        self.center = center
    }

    /// - Returns: `true` when authorization was granted and the window was rebuilt.
    @discardableResult
    func rescheduleAll(settings: SettingsManager) async -> Bool {
        let granted = await (try? center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        center.removeAllPendingNotificationRequests()

        guard let coord = settings.activeCoordinate,
              let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier) else { return true }

        let calc = PrayerCalculator(
            coordinate: coord,
            timezone: timezone,
            method: settings.calculationMethod,
            asrMethod: settings.asrMethod
        )
        let now = Date()
        let calendar = Calendar(identifier: .gregorian)

        for dayOffset in 0 ..< 7 {
            guard let day = calendar.date(byAdding: .day, value: dayOffset, to: now),
                  let times = try? calc.calculate(for: day) else { continue }

            for prayer in times.prayers {
                guard settings.isPrayerEnabled(prayer.id),
                      !prayer.id.isSunrise,
                      prayer.time > now else { continue }

                let content = UNMutableNotificationContent()
                // Validated: a stale, unshipped code reads as "system".
                let language = LanguageEnvironment.validate(settings.appLanguage, supported: AppLocale.supportedLanguages(bundle: L10n.coreBundle))
                content.title = String(
                    format: L10n.string(
                        "notification.prayerTime.watchTitle", language: language, bundle: L10n.coreBundle,
                        comment: "Watch prayer-time notification title; %@ is the localised prayer name, e.g. 'Time for Fajr'."),
                    prayer.id.displayName(language: language))
                content.subtitle = settings.activeCityName
                content.sound = .default
                content.interruptionLevel = .timeSensitive

                let id = notificationIdentifier(
                    prayer.id, dayKey: MachineDateFormat.dayKey(day, timeZone: .current), platform: "watch."
                )
                let comps = calendar.dateComponents(
                    [.year, .month, .day, .hour, .minute], from: prayer.time
                )
                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                try? await center.add(
                    UNNotificationRequest(identifier: id, content: content, trigger: trigger)
                )
            }
        }
        return true
    }

    /// One-time launch hook (i18n Task 7): identifiers moved from the English name
    /// (`watch.prayer.Fajr.<date>`) to `PrayerID.rawValue`.
    ///
    /// The watch only ever scheduled prayer notifications from the hilal toggle, so this must
    /// not introduce notifications (or a permission prompt) for users who had none:
    /// - no legacy pending requests: set the flag and do nothing else;
    /// - legacy pending + `hilalNotificationEnabled`: `rescheduleAll` (clears all pending, re-adds
    ///   under the new IDs); the flag is set only after a granted run so a denial retries;
    /// - legacy pending + hilal off: just remove the legacy requests and set the flag.
    func migrateLegacyIdentifiersIfNeeded(settings: SettingsManager) async {
        guard !settings.didMigratePrayerIDs else { return }
        let legacy = await center.pendingNotificationRequests()
            .map(\.identifier)
            .filter { $0.hasPrefix("watch.") && isLegacyPrayerNotificationIdentifier($0) }
        guard !legacy.isEmpty else {
            settings.didMigratePrayerIDs = true
            return
        }
        guard settings.hilalNotificationEnabled else {
            center.removePendingNotificationRequests(withIdentifiers: legacy)
            settings.didMigratePrayerIDs = true
            return
        }
        if await rescheduleAll(settings: settings) {
            settings.didMigratePrayerIDs = true
        }
    }

    /// i18n Task 11: a language change rebuilds the watch prayer notifications only when they are
    /// active - the prayer-notification toggle is on, or watch prayer requests are pending - so it
    /// never causes a permission prompt or new notifications for a user who had none.
    /// - Returns: `true` when the window was rebuilt.
    @discardableResult
    func rescheduleForLanguageChange(settings: SettingsManager) async -> Bool {
        let hasPendingPrayerRequests = await center.pendingNotificationRequests()
            .contains { $0.identifier.hasPrefix("watch.") }
        guard settings.hilalNotificationEnabled || hasPendingPrayerRequests else { return false }
        return await rescheduleAll(settings: settings)
    }

    func cancel() {
        center.removeAllPendingNotificationRequests()
    }

    // MARK: - Fasting Mode reminders

    private var fastingDebounce: DispatchWorkItem?

    /// Debounced entry point — coalesces rapid settings changes into one reschedule.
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
    ///
    /// watchOS caps pending notifications at ~64 system-wide. With at most 3
    /// Fasting Mode notifications per day (Suhoor + Iftar + day-before) the
    /// worst-case 7-day footprint is ~21 — comfortably under quota — but we
    /// iterate dayOffset=0 first so the immediate next-day window always wins
    /// if the system rejects later additions.
    func rescheduleFastingNow() async {
        let pending = await center.pendingNotificationRequests()
        let ids = pending.map(\.identifier).filter { $0.hasPrefix("fastingmode.") }
        if !ids.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }

        let settings = SettingsManager.shared
        let fasting = settings.fastingModeSettings
        guard fasting.enabled, fasting.notificationsEnabled else { return }
        guard let coord = settings.activeCoordinate else { return }
        let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier) ?? .current
        let granted = await (try? center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return }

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

        // Soonest-first: dayOffset 0..<7 prioritizes today/tomorrow under watchOS's quota.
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
        let language = LanguageEnvironment.validate(SettingsManager.shared.appLanguage, supported: AppLocale.supportedLanguages(bundle: L10n.coreBundle))
        let suhoorText = FastingNotificationPlanner.suhoorReminder(
            trigger: state.trigger, leadMinutes: ctx.fasting.suhoorLeadMinutes, language: language)
        let iftarText = FastingNotificationPlanner.iftarReminder(
            trigger: state.trigger, leadMinutes: ctx.fasting.iftarLeadMinutes, language: language)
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
            language: LanguageEnvironment.validate(SettingsManager.shared.appLanguage, supported: AppLocale.supportedLanguages(bundle: L10n.coreBundle))
        ), plan.fireDate > ctx.now else { return }
        await scheduleFasting(at: plan.fireDate, title: plan.title, body: plan.body, identifier: plan.identifier)
    }

    private func scheduleFasting(at date: Date, title: String, body: String, identifier: String) async {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.interruptionLevel = .timeSensitive
        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute], from: date
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        try? await center.add(
            UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        )
    }
}

/// i18n Task 11: reacts to every `appLanguage` change on the watch (WCSession, or KVS) by rebuilding
/// the watch's own notifications in the new language - guarded, see
/// `WatchNotificationScheduler.rescheduleForLanguageChange` - re-queuing fasting reminders (a
/// rebuild clears every pending request) and reloading the complications.
@MainActor
final class WatchLanguageChangeCoordinator {
    private var cancellable: AnyCancellable?
    /// The most recent triggered rebuild; tests await it.
    private(set) var lastReschedule: Task<Void, Never>?

    init(
        settings: SettingsManager,
        scheduler: WatchNotificationScheduler,
        reloadWidgets: @escaping @MainActor () -> Void,
        requestFastingReschedule: @escaping @MainActor () -> Void
    ) {
        cancellable = settings.$appLanguage
            .dropFirst()
            .removeDuplicates()
            .sink { [weak self] _ in
                // `@Published` emits in willSet; the Task makes the scheduler read the new value.
                self?.lastReschedule = Task { @MainActor in
                    await scheduler.rescheduleForLanguageChange(settings: settings)
                    requestFastingReschedule()
                    reloadWidgets()
                }
            }
    }
}
