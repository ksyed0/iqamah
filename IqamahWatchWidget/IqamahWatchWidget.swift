import IqamahCore
import SwiftUI
import WidgetKit

// MARK: - Countdown text

/// "2h 14m" / "32m" / "Now" for `entry`, from this extension's catalog
/// (IqamahWatchWidget/Localizable.xcstrings) in the entry's language.
func countdownText(_ entry: PrayerEntry) -> String {
    guard let parts = entry.countdownParts else {
        return L10n.string("complication.countdown.now", language: entry.language, bundle: .main,
                           comment: "Watch complication countdown once the prayer time has arrived.")
    }
    if parts.hours > 0 {
        return String(
            format: L10n.string("complication.countdown.hoursMinutes", language: entry.language, bundle: .main,
                                comment: "Watch complication countdown to the next prayer, e.g. '2h 14m': %1$lld hours, %2$lld minutes. Keep it very short."),
            Int64(parts.hours), Int64(parts.minutes) // %lld is 64-bit; Int is 32-bit on arm64_32 watches
        )
    }
    return String(
        format: L10n.string("complication.countdown.minutes", language: entry.language, bundle: .main,
                            comment: "Watch complication countdown under one hour, e.g. '32m': %lld minutes. Keep it very short."),
        Int64(parts.minutes)
    )
}

// MARK: - Rectangular

struct RectangularComplicationView: View {
    let entry: PrayerEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("IQAMAH")
                .font(.system(size: 8, weight: .semibold))
                .foregroundStyle(.secondary)
                .widgetAccentable()
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(entry.displayedNextPrayerName)
                    .font(.system(size: 15, weight: .bold))
                Text(countdownText(entry))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Color(red: 1.0, green: 0.839, blue: 0.039))
                    .widgetAccentable()
            }
            Text("\(entry.cityName) · \(entry.methodName)")
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Circular

struct CircularComplicationView: View {
    let entry: PrayerEntry

    var body: some View {
        ZStack {
            ProgressView(value: dayProgress)
                .progressViewStyle(.circular)
                .tint(Color(red: 1.0, green: 0.839, blue: 0.039))
                .widgetAccentable()
            VStack(spacing: 0) {
                Text(String(entry.nextPrayerName.prefix(3)))
                    .font(.system(size: 11, weight: .semibold))
                Text(countdownText(entry))
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var dayProgress: Double {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: entry.date)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return 0 }
        let total = end.timeIntervalSince(start)
        let elapsed = entry.nextPrayerTime.timeIntervalSince(start)
        return min(max(elapsed / total, 0), 1)
    }
}

// MARK: - Corner

struct CornerComplicationView: View {
    let entry: PrayerEntry

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(
                    Color(red: 1.0, green: 0.839, blue: 0.039),
                    lineWidth: 2
                )
                .widgetAccentable()
            VStack(spacing: 0) {
                Text(String(entry.nextPrayerName.prefix(1)))
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color(red: 1.0, green: 0.839, blue: 0.039))
                    .widgetAccentable()
                Text(countdownText(entry))
                    .font(.system(size: 8))
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Inline

struct InlineComplicationView: View {
    let entry: PrayerEntry

    var body: some View {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        // i18n Task 15d: the entry's (validated) language when explicit and non-English;
        // otherwise the user's current locale, unchanged.
        if let locale = DisplayLocale.explicitLocale(language: entry.language) {
            formatter.locale = locale
        }
        return Text("\(entry.displayedNextPrayerName) at \(formatter.string(from: entry.nextPrayerTime))")
            .widgetAccentable()
    }
}

// MARK: - Dispatcher

struct IqamahWatchWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: PrayerEntry

    var body: some View {
        switch family {
        #if !os(visionOS)
            case .accessoryRectangular:
                RectangularComplicationView(entry: entry)
            case .accessoryCircular:
                CircularComplicationView(entry: entry)
            case .accessoryCorner:
                CornerComplicationView(entry: entry)
            case .accessoryInline:
                InlineComplicationView(entry: entry)
        #endif
        default:
            RectangularComplicationView(entry: entry)
        }
    }
}

// MARK: - Widget + Bundle

struct IqamahWatchComplicationWidget: Widget {
    let kind = "IqamahWatchComplication"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PrayerTimelineProvider()) { entry in
            IqamahWatchWidgetView(entry: entry)
                .containerBackground(.background, for: .widget)
                // i18n Task 10: the entry's watch language (watch App Group); nothing injected for "system".
                .appLanguageEnvironment(
                    entry.language,
                    supported: AppLocale.supportedLanguages(bundle: .main),
                    explicitUse24HourTime: SettingsManager.explicitUse24HourTime(
                        in: UserDefaults(suiteName: "group.com.fablesoft.iqamah") ?? .standard)
                )
        }
        .configurationDisplayName("Iqamah")
        .description("Next prayer countdown on your watch face.")
        #if os(visionOS)
            .supportedFamilies([.systemSmall])
        #else
            .supportedFamilies([
                .accessoryRectangular,
                .accessoryCircular,
                .accessoryCorner,
                .accessoryInline,
            ])
        #endif
    }
}

@main
struct IqamahWatchWidgetBundle: WidgetBundle {
    var body: some Widget {
        IqamahWatchComplicationWidget()
    }
}
