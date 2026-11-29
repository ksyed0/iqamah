import Foundation
import IqamahCore
import WidgetKit

struct PrayerTimelineProvider: TimelineProvider {
    private let defaults: UserDefaults

    /// Production init uses the live App Group store.
    init(defaults: UserDefaults = UserDefaults(suiteName: "group.com.fablesoft.iqamah") ?? .standard) {
        self.defaults = defaults
    }

    func placeholder(in _: Context) -> PrayerEntry {
        placeholder(language: LanguageEnvironment.validate(SettingsManager(userDefaults: defaults).appLanguage, supported: AppLocale.supportedLanguages(bundle: .main)))
    }

    func getSnapshot(in _: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(makeEntry(for: Date()))
    }

    func getTimeline(in _: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let entries = buildEntries(from: Date())
        completion(Timeline(entries: entries, policy: refreshPolicy(for: entries)))
    }

    // MARK: - Internal (internal for testability)

    func placeholder(language: String = "system") -> PrayerEntry {
        PrayerEntry(
            date: Date(),
            nextPrayerID: .asr,
            nextPrayerTime: Date().addingTimeInterval(3600),
            cityName: "—",
            methodName: "—",
            language: language
        )
    }

    func buildEntries(from now: Date) -> [PrayerEntry] {
        let settings = SettingsManager(userDefaults: defaults)
        guard let coord = settings.activeCoordinate,
              let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier)
        else { return [placeholder(language: LanguageEnvironment.validate(settings.appLanguage, supported: AppLocale.supportedLanguages(bundle: .main)))] }

        let calc = PrayerCalculator(
            coordinate: coord,
            timezone: timezone,
            method: settings.calculationMethod,
            asrMethod: settings.asrMethod
        )
        let cityName = settings.activeCityName.isEmpty ? "—" : settings.activeCityName
        // Validated against this extension's localizations: a stale code cannot give RTL.
        let language = LanguageEnvironment.validate(settings.appLanguage, supported: AppLocale.supportedLanguages(bundle: .main))
        let methodName = settings.calculationMethod.shortName(language: language)

        var entries: [PrayerEntry] = []
        var cursor = now

        for dayOffset in 0 ... 1 {
            guard let day = Calendar.current.date(byAdding: .day, value: dayOffset, to: now),
                  let times = try? calc.calculate(for: day)
            else { continue }

            for prayer in times.prayers where !prayer.id.isSunrise && prayer.time > cursor {
                // AC-0370: capture Fasting Mode state for the moment this entry becomes active.
                let fastingState = FastingModeEngine.evaluate(
                    for: cursor,
                    settings: settings.fastingModeSettings,
                    calculationMethod: settings.calculationMethod,
                    hijriCalendar: Calendar(identifier: .islamicUmmAlQura),
                    timezone: timezone
                )
                entries.append(PrayerEntry(
                    date: cursor,
                    nextPrayerID: prayer.id,
                    nextPrayerTime: prayer.time,
                    cityName: cityName,
                    methodName: methodName,
                    fastingActive: fastingState.isActive,
                    fastingTriggerRaw: fastingState.trigger?.rawValue,
                    language: language
                ))
                cursor = prayer.time
            }
        }

        return entries.isEmpty ? [placeholder(language: language)] : entries
    }

    func refreshPolicy(for entries: [PrayerEntry]) -> TimelineReloadPolicy {
        guard let last = entries.last else { return .after(Date().addingTimeInterval(3600)) }
        return .after(last.nextPrayerTime)
    }

    private func makeEntry(for date: Date) -> PrayerEntry {
        buildEntries(from: date).first ?? placeholder()
    }
}
