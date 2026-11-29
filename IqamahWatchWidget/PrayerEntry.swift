import Foundation
import IqamahCore
import WidgetKit

struct PrayerEntry: TimelineEntry {
    let date: Date
    let nextPrayerID: PrayerID
    let nextPrayerTime: Date
    let cityName: String
    let methodName: String
    // AC-0370: Fasting Mode state captured for this entry's `date`. Defaults
    // keep existing call sites (and TimelineTests) compiling unchanged.
    let fastingActive: Bool
    let fastingTriggerRaw: String?
    /// The watch's `appLanguage` (its own App Group, via SettingsManager) when the entry was built.
    let language: String

    init(
        date: Date,
        nextPrayerID: PrayerID,
        nextPrayerTime: Date,
        cityName: String,
        methodName: String,
        fastingActive: Bool = false,
        fastingTriggerRaw: String? = nil,
        language: String = "system"
    ) {
        self.date = date
        self.nextPrayerID = nextPrayerID
        self.nextPrayerTime = nextPrayerTime
        self.cityName = cityName
        self.methodName = methodName
        self.fastingActive = fastingActive
        self.fastingTriggerRaw = fastingTriggerRaw
        self.language = language
    }

    /// Localised name of the next prayer (IqamahCore catalog).
    var nextPrayerName: String { nextPrayerID.displayName(language: language) }

    /// Apply FastingLabelFormatter relabel when active and within 2h.
    var displayedNextPrayerName: String {
        guard fastingActive, let raw = fastingTriggerRaw,
              let trigger = FastingTriggerKind(rawValue: raw) else {
            return nextPrayerName
        }
        let state = FastingDayState(isActive: true, trigger: trigger, prohibition: nil, date: date)
        return FastingLabelFormatter.relabel(
            prayer: nextPrayerID, prayerTime: nextPrayerTime, currentTime: date, state: state, language: language
        )
    }

    /// Time left until the prayer, `nil` once it is due. The text ("2h 14m", "32m", "Now")
    /// is built in the complication views from the watch widget's catalog: this file is
    /// also compiled into the unhosted IqamahWatchTests, whose `Bundle.main` has no catalog.
    var countdownParts: (hours: Int, minutes: Int)? {
        let interval = nextPrayerTime.timeIntervalSince(date)
        guard interval > 0 else { return nil }
        return (Int(interval) / 3600, (Int(interval) % 3600) / 60)
    }
}
