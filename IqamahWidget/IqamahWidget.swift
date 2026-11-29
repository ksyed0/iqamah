import IqamahCore
import SwiftUI
import WidgetKit

// MARK: - Timeline entry

struct PrayerEntry: TimelineEntry {
    let date: Date
    let nextPrayerID: PrayerID? // nil when no upcoming prayer / no location
    let nextPrayerTime: Date
    let cityName: String
    let methodName: String // "" in stub entries
    let todaysPrayers: [(id: PrayerID, time: Date)] // excludes Sunrise
    let hijriDateString: String // "" in stub entries
    let sunriseTime: Date? // nil in stub entries
    // AC-0370: Fasting Mode state for the moment this entry becomes active.
    let fastingActive: Bool
    let fastingTriggerRaw: String?
    /// The app's `appLanguage` (App Group, via SettingsManager) when the entry was built.
    let language: String

    /// Display text for the next prayer, "—" when none.
    var nextPrayerName: String { nextPrayerID?.displayName(language: language) ?? "—" }
}

// MARK: - Timeline provider

struct PrayerTimelineProvider: TimelineProvider {
    func placeholder(in _: Context) -> PrayerEntry {
        PrayerEntry(
            date: Date(),
            nextPrayerID: .dhuhr,
            nextPrayerTime: Date().addingTimeInterval(3600),
            cityName: "Makkah",
            methodName: "MWL",
            todaysPrayers: [
                (.fajr, Date().addingTimeInterval(-7200)),
                (.dhuhr, Date().addingTimeInterval(3600)),
                (.asr, Date().addingTimeInterval(10800)),
                (.maghrib, Date().addingTimeInterval(18000)),
                (.isha, Date().addingTimeInterval(25200)),
            ],
            hijriDateString: "9 Dhu al-Hijjah 1447",
            sunriseTime: Date().addingTimeInterval(-5400),
            fastingActive: false,
            fastingTriggerRaw: nil,
            language: LanguageEnvironment.validate(SettingsManager.shared.appLanguage, supported: AppLocale.supportedLanguages(bundle: .main))
        )
    }

    func getSnapshot(in _: Context, completion: @escaping (PrayerEntry) -> Void) {
        completion(makeEntry(for: Date()))
    }

    func getTimeline(in _: Context, completion: @escaping (Timeline<PrayerEntry>) -> Void) {
        let now = Date()

        // Generate one entry per prayer transition for today + tomorrow.
        // WidgetKit reads entries from local cache at the right moment — no
        // background wake needed. Using .atEnd asks WidgetKit to call
        // getTimeline again once all entries expire (after tomorrow's last prayer).
        var entries: [PrayerEntry] = [makeEntry(for: now)] // "right now" entry

        let settings = SettingsManager.shared
        if let coord = settings.activeCoordinate,
           let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier) {
            let calc = PrayerCalculator(
                coordinate: coord, timezone: timezone,
                method: settings.calculationMethod, asrMethod: settings.asrMethod
            )
            for dayOffset in 0 ... 1 {
                guard let day = Calendar.current.date(byAdding: .day, value: dayOffset, to: now),
                      let times = try? calc.calculate(for: day)
                else { continue }
                for prayer in times.prayers where !prayer.id.isSunrise && prayer.time > now {
                    // Each entry becomes active exactly when that prayer starts.
                    entries.append(makeEntry(for: prayer.time))
                }
            }
        }

        completion(Timeline(entries: entries, policy: .atEnd))
    }

    private func makeEntry(for date: Date) -> PrayerEntry {
        let settings = SettingsManager.shared
        guard let coord = settings.activeCoordinate,
              let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier)
        else {
            return PrayerEntry(date: date, nextPrayerID: nil, nextPrayerTime: date,
                               cityName: "—", methodName: "", todaysPrayers: [], hijriDateString: "",
                               sunriseTime: nil, fastingActive: false, fastingTriggerRaw: nil,
                               language: LanguageEnvironment.validate(settings.appLanguage, supported: AppLocale.supportedLanguages(bundle: .main)))
        }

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
        let hijri = hijriDateString(for: date, offset: settings.hijriDayOffset, language: language)

        // Full day prayer list (excluding Sunrise) + capture sunrise separately
        let todayTimes = try? calc.calculate(for: date)
        let todaysPrayers: [(id: PrayerID, time: Date)] = todayTimes?.prayers
            .filter { !$0.id.isSunrise } ?? []
        let sunriseTime: Date? = todayTimes?.prayers.first { $0.id.isSunrise }?.time

        // AC-0370: evaluate Fasting Mode state once per entry date.
        let fastingState = FastingModeEngine.evaluate(
            for: date,
            settings: settings.fastingModeSettings,
            calculationMethod: settings.calculationMethod,
            hijriCalendar: Calendar(identifier: .islamicUmmAlQura),
            timezone: timezone
        )

        // Find next upcoming prayer (today or tomorrow if all past)
        for dayOffset in 0 ... 1 {
            guard let day = Calendar.current.date(byAdding: .day, value: dayOffset, to: date),
                  let times = try? calc.calculate(for: day)
            else { continue }
            if let next = times.prayers.first(where: { $0.time > date && !$0.id.isSunrise }) {
                return PrayerEntry(
                    date: date,
                    nextPrayerID: next.id,
                    nextPrayerTime: next.time,
                    cityName: cityName,
                    methodName: methodName,
                    todaysPrayers: todaysPrayers,
                    hijriDateString: hijri,
                    sunriseTime: sunriseTime,
                    fastingActive: fastingState.isActive,
                    fastingTriggerRaw: fastingState.trigger?.rawValue,
                    language: language
                )
            }
        }

        return PrayerEntry(date: date, nextPrayerID: nil, nextPrayerTime: date,
                           cityName: cityName, methodName: methodName,
                           todaysPrayers: todaysPrayers, hijriDateString: hijri,
                           sunriseTime: sunriseTime,
                           fastingActive: fastingState.isActive,
                           fastingTriggerRaw: fastingState.trigger?.rawValue,
                           language: language)
    }
}

// MARK: - Fasting Mode relabel helper (AC-0370)

//
// Widgets carry PrayerIDs plus the entry's fasting state; the relabel itself
// (Fajr→Suhoor / Maghrib→Iftar within 2h while fasting) is
// FastingLabelFormatter's, so the localised names come from the IqamahCore catalog.

/// `id == nil` renders "—" (no upcoming prayer).
func displayedPrayerName(
    _ id: PrayerID?,
    prayerTime: Date,
    referenceDate: Date,
    fastingActive: Bool,
    fastingTriggerRaw: String?,
    language: String
) -> String {
    guard let id else { return "—" }
    guard fastingActive, let raw = fastingTriggerRaw,
          let trigger = FastingTriggerKind(rawValue: raw) else {
        return id.displayName(language: language)
    }
    let state = FastingDayState(isActive: true, trigger: trigger, prohibition: nil, date: referenceDate)
    return FastingLabelFormatter.relabel(
        prayer: id, prayerTime: prayerTime, currentTime: referenceDate, state: state, language: language
    )
}

// MARK: - Widget views

struct IqamahWidgetView: View {
    var entry: PrayerEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            smallView
        case .systemMedium:
            mediumView
        case .systemLarge, .systemExtraLarge:
            #if os(macOS)
                macOSLargeWidgetView(entry: entry)
            #else
                LargeWidgetView(entry: entry)
            #endif
        #if !os(visionOS)
            case .accessoryRectangular:
                lockScreenView
            case .accessoryCircular:
                CircularWidgetView(entry: entry)
            case .accessoryInline:
                InlineWidgetView(entry: entry)
        #endif
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(entry.cityName)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            Text(displayedPrayerName(
                entry.nextPrayerID,
                prayerTime: entry.nextPrayerTime,
                referenceDate: entry.date,
                fastingActive: entry.fastingActive,
                fastingTriggerRaw: entry.fastingTriggerRaw,
                language: entry.language
            ))
            .font(.title3.bold())
            Text(entry.nextPrayerTime, style: .relative)
                .font(.caption.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumView: some View {
        let timeFmt: DateFormatter = {
            let f = DateFormatter()
            // i18n Task 15d: the current locale for an English effective language (as base), the entry's language otherwise.
            DisplayLocale.configureTime(f, format: "h:mm", language: entry.language)
            return f
        }()
        let prayers = entry.todaysPrayers.filter { !$0.id.isSunrise }
        // Parse "9 Dhu al-Hijjah 1447" → day "9" + rest
        let hijriParts = entry.hijriDateString.split(separator: " ", maxSplits: 1)
        let hijriDay = hijriParts.first.map(String.init) ?? ""
        let hijriRest = hijriParts.dropFirst().first.map(String.init) ?? ""

        return VStack(spacing: 0) {
            // ── Top row: Hijri date left, Sunrise right ──────────────────
            HStack(alignment: .top) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(hijriDay)
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(gold)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(hijriRest.isEmpty ? entry.hijriDateString : hijriRest)
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text(entry.cityName)
                            .font(.system(size: 9))
                            .foregroundStyle(.tertiary)
                            .lineLimit(1)
                    }
                }
                Spacer()
                if let sr = entry.sunriseTime {
                    VStack(alignment: .trailing, spacing: 1) {
                        HStack(spacing: 3) {
                            Image(systemName: "sunrise.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(.yellow.opacity(0.85))
                            Text(PrayerID.sunrise.displayName(language: entry.language))
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(.secondary)
                        }
                        Text(timeFmt.string(from: sr))
                            .font(.system(size: 16, weight: .bold).monospacedDigit())
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 10)
            .padding(.bottom, 6)

            Divider().opacity(0.4).padding(.horizontal, 8)

            // ── Prayer columns ────────────────────────────────────────────
            HStack(spacing: 0) {
                ForEach(prayers, id: \.id) { prayer in
                    let isNext = prayer.id == entry.nextPrayerID
                    let isPast = prayer.time < entry.date
                    let relabeled = displayedPrayerName(
                        prayer.id,
                        prayerTime: prayer.time,
                        referenceDate: entry.date,
                        fastingActive: entry.fastingActive,
                        fastingTriggerRaw: entry.fastingTriggerRaw,
                        language: entry.language
                    )
                    VStack(spacing: 2) {
                        // Dhuhr never relabels; the medium widget uses its short spelling.
                        Text(prayer.id == .dhuhr ? L10n.string(
                            "widget.prayer.dhuhrShort", language: entry.language, bundle: .main,
                            comment: "Medium widget column header for the midday prayer Dhuhr, short spelling 'Zuhr' (narrow column)."
                        ) : relabeled)
                            .font(.system(size: 9, weight: .semibold))
                            .foregroundStyle(isNext ? gold : .secondary)
                        Text(timeFmt.string(from: prayer.time))
                            .font(.system(size: 14, weight: isNext ? .bold : .medium).monospacedDigit())
                            .foregroundStyle(isNext ? gold : .primary)
                    }
                    .frame(maxWidth: .infinity)
                    .opacity(isPast && !isNext ? 0.35 : 1)
                }
            }
            .padding(.horizontal, 8)
            .padding(.top, 6)
            .padding(.bottom, 10)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var gold: Color { Color(red: 0.88, green: 0.69, blue: 0.06) }

    private var lockScreenView: some View {
        HStack {
            Text(displayedPrayerName(
                entry.nextPrayerID,
                prayerTime: entry.nextPrayerTime,
                referenceDate: entry.date,
                fastingActive: entry.fastingActive,
                fastingTriggerRaw: entry.fastingTriggerRaw,
                language: entry.language
            ))
            .font(.headline)
            Spacer()
            Text(entry.nextPrayerTime, style: .relative)
                .font(.caption.monospacedDigit())
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget configuration

struct IqamahWidget: Widget {
    let kind = "IqamahWidget"

    // macOS Notification Center supports systemSmall/Medium/Large only.
    // iOS/iPadOS also support ExtraLarge and lock-screen accessory families.
    private static var supportedFamilies: [WidgetFamily] {
        #if os(macOS) || os(visionOS)
            return [.systemSmall, .systemMedium, .systemLarge]
        #else
            return [
                .systemSmall, .systemMedium, .systemLarge, .systemExtraLarge,
                .accessoryRectangular, .accessoryCircular, .accessoryInline,
            ]
        #endif
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PrayerTimelineProvider()) { entry in
            IqamahWidgetView(entry: entry)
                // i18n Task 10: the entry's app language (App Group, read when the entry was built).
                .appLanguageEnvironment(entry.language, supported: AppLocale.supportedLanguages(bundle: .main),
                                        explicitUse24HourTime: SettingsManager.shared.explicitUse24HourTime)
        }
        .configurationDisplayName("Iqamah")
        .description("Next prayer countdown for your location.")
        .supportedFamilies(Self.supportedFamilies)
    }
}

// MARK: - Widget bundle

@main
struct IqamahWidgetBundle: WidgetBundle {
    var body: some Widget {
        IqamahWidget()
    }
}
