import Foundation

/// A planned notification — fire date plus the body text the scheduler should attach.
public struct FastingNotificationPlan: Equatable, Sendable {
    public let fireDate: Date
    public let title: String
    public let body: String
    public let identifier: String
}

/// Pure helpers for computing notification fire dates for Fasting Mode reminders.
/// Per-platform schedulers wrap these with UNUserNotificationCenter calls.
public enum FastingNotificationPlanner {

    /// When should the Suhoor reminder fire for a given Fajr time?
    public static func suhoorFireDate(fajr: Date, settings: FastingModeSettings) -> Date {
        fajr.addingTimeInterval(-Double(settings.suhoorLeadMinutes) * 60)
    }

    /// When should the Iftar reminder fire for a given Maghrib time?
    public static func iftarFireDate(maghrib: Date, settings: FastingModeSettings) -> Date {
        maghrib.addingTimeInterval(-Double(settings.iftarLeadMinutes) * 60)
    }

    /// Plan the day-before reminder for `tomorrow`. Returns nil when the reminder should be skipped:
    /// - dayBeforeEnabled is false
    /// - notificationsEnabled is false
    /// - tomorrow has a prohibition
    /// - tomorrow is Ramadan day 2–30 (day 1 is included; days 2–30 are skipped)
    /// - tomorrow is inactive (no fasting day to remind about)
    public static func dayBefore(
        tomorrow: Date,
        tomorrowState: FastingDayState,
        settings: FastingModeSettings,
        hijriCalendar: Calendar,
        timezone: TimeZone,
        language: String = "system"
    ) -> FastingNotificationPlan? {
        guard settings.notificationsEnabled, settings.dayBeforeEnabled else { return nil }
        guard tomorrowState.prohibition == nil else { return nil }
        guard tomorrowState.isActive else { return nil }

        var hCal = hijriCalendar
        hCal.timeZone = timezone
        let hijriMonth = hCal.component(.month, from: tomorrow)
        let hijriDay = hCal.component(.day, from: tomorrow)
        if hijriMonth == 9, hijriDay >= 2, hijriDay <= 30 {
            return nil
        }

        var gregCal = Calendar(identifier: .gregorian)
        gregCal.timeZone = timezone
        guard let dayBeforeDate = gregCal.date(byAdding: .day, value: -1, to: tomorrow) else { return nil }
        var components = gregCal.dateComponents([.year, .month, .day], from: dayBeforeDate)
        components.hour = settings.dayBeforeHour
        components.minute = settings.dayBeforeMinute
        guard let fireDate = gregCal.date(from: components) else { return nil }

        let isRamadanDayOne = (hijriMonth == 9 && hijriDay == 1)
        let title: String
        let body: String
        if isRamadanDayOne {
            title = L10n.string("notification.fasting.ramadanTomorrow.title", language: language, bundle: L10n.coreBundle,
                                comment: "Evening-before notification title when tomorrow is the first day of Ramadan. Keep the leading moon emoji.")
            body = L10n.string("notification.fasting.ramadanTomorrow.body", language: language, bundle: L10n.coreBundle,
                               comment: "Evening-before notification body when tomorrow is the first day of Ramadan.")
        } else {
            title = L10n.string("notification.fasting.tomorrow.title", language: language, bundle: L10n.coreBundle,
                                comment: "Evening-before notification title when tomorrow is a voluntary/scheduled fasting day. Keep the leading emoji.")
            body = L10n.string("notification.fasting.tomorrow.body", language: language, bundle: L10n.coreBundle,
                               comment: "Evening-before notification body: reminder to prepare the pre-dawn meal.")
        }

        let identifier = identifier(for: tomorrow, kind: "daybefore", timezone: timezone)
        return FastingNotificationPlan(
            fireDate: fireDate, title: title, body: body, identifier: identifier
        )
    }

    // MARK: - Suhoor / Iftar reminder text

    private static func glyph(for trigger: FastingTriggerKind?) -> String {
        trigger == .autoRamadan ? "🌙" : "🕗"
    }

    /// Title and body of the Suhoor reminder. `fajrTime` (already formatted) selects the
    /// longer variant used on macOS; iOS/watchOS pass nil.
    public static func suhoorReminder(
        trigger: FastingTriggerKind?, leadMinutes: Int, fajrTime: String? = nil, language: String = "system"
    ) -> (title: String, body: String) {
        let title = String(
            format: L10n.string("notification.fasting.suhoor.title", language: language, bundle: L10n.coreBundle,
                                comment: "Suhoor reminder notification title; %@ is a moon/clock emoji."),
            glyph(for: trigger))
        let body: String
        if let fajrTime {
            body = String(
                format: L10n.string("notification.fasting.suhoor.bodyWithTime", language: language, bundle: L10n.coreBundle,
                                    comment: "Suhoor reminder body; %1$lld is minutes of lead time, %2$@ is the localised Fajr time."),
                leadMinutes, fajrTime)
        } else {
            body = String(
                format: L10n.string("notification.fasting.suhoor.body", language: language, bundle: L10n.coreBundle,
                                    comment: "Suhoor reminder body; %lld is minutes until Suhoor ends."),
                leadMinutes)
        }
        return (title, body)
    }

    /// Title and body of the Iftar reminder; see `suhoorReminder`.
    public static func iftarReminder(
        trigger: FastingTriggerKind?, leadMinutes: Int, maghribTime: String? = nil, language: String = "system"
    ) -> (title: String, body: String) {
        let title = String(
            format: L10n.string("notification.fasting.iftar.title", language: language, bundle: L10n.coreBundle,
                                comment: "Iftar reminder notification title; %@ is a moon/clock emoji."),
            glyph(for: trigger))
        let body: String
        if let maghribTime {
            body = String(
                format: L10n.string("notification.fasting.iftar.bodyWithTime", language: language, bundle: L10n.coreBundle,
                                    comment: "Iftar reminder body; %1$lld is minutes of lead time, %2$@ is the localised Maghrib time."),
                leadMinutes, maghribTime)
        } else {
            body = String(
                format: L10n.string("notification.fasting.iftar.body", language: language, bundle: L10n.coreBundle,
                                    comment: "Iftar reminder body; %lld is minutes until Iftar."),
                leadMinutes)
        }
        return (title, body)
    }

    /// Stable per-day identifier: `fastingmode.<kind>.yyyy-MM-dd`
    public static func identifier(for date: Date, kind: String, timezone: TimeZone) -> String {
        "fastingmode.\(kind).\(MachineDateFormat.dayKey(date, timeZone: timezone))"
    }
}
