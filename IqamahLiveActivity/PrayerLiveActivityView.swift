#if canImport(ActivityKit)
    import ActivityKit
    import SwiftUI
    import WidgetKit

    // MARK: - App gold colour (can't import macOS app targets from extension)

    private let activityGold = Color(red: 1.0, green: 0.839, blue: 0.039)

    // MARK: - Fasting Mode relabel helper (AC-0370)

//
    // IqamahCore is intentionally not linked into the Live Activity extension to
    // keep the extension binary small. The relabel logic is tiny — mirror it here
    // rather than pull in the framework. Stays in sync with
    // FastingLabelFormatter.relabel(...) in IqamahCore. `PrayerID` and `L10n` are
    // available here because PrayerID.swift and L10n.swift (Foundation-only) are
    // compiled directly into this extension via multi-target membership in
    // iqamah.xcodeproj.
    private let liveActivityRelabelWindow: TimeInterval = 2 * 60 * 60

    // MARK: - Localisation (i18n Task 9d)

    /// The in-app language chosen in the app: the `appLanguage` key that SettingsManager
    /// writes to the App Group, `"system"` when unset. Read on every render, so a running
    /// activity follows a language change on its next update. Validated against this
    /// extension's own localizations (`LanguageEnvironment.validate`), so a stale code the
    /// build no longer ships reads as `"system"`.
    private var liveActivityLanguage: String {
        let raw = UserDefaults(suiteName: "group.com.fablesoft.iqamah")?.string(forKey: "appLanguage")
        return LanguageEnvironment.validate(raw, supported: AppLocale.supportedLanguages(bundle: .main))
    }

    /// The app's 24-hour setting only if the user set it (same App Group key SettingsManager
    /// writes), else nil so the system hour cycle is kept.
    private var liveActivityExplicitUse24HourTime: Bool? {
        guard let defaults = UserDefaults(suiteName: "group.com.fablesoft.iqamah"),
              defaults.object(forKey: "use24HourTime") != nil else { return nil }
        return defaults.bool(forKey: "use24HourTime")
    }

    /// i18n Task 10: the in-app language for Live Activity views, decided by
    /// `LanguageEnvironment.resolve` (compiled into this extension with AppLocale.swift and
    /// L10n.swift). `"system"` injects nothing: the views inherit the system locale and
    /// direction exactly as before.
    private struct LiveActivityLanguageEnvironment: ViewModifier {
        @Environment(\.locale) private var inheritedLocale
        @Environment(\.layoutDirection) private var inheritedDirection

        func body(content: Content) -> some View {
            let resolution = LanguageEnvironment.resolve(
                launchLanguage: liveActivityLanguage,
                supported: AppLocale.supportedLanguages(bundle: .main),
                explicitUse24HourTime: liveActivityExplicitUse24HourTime
            )
            content
                .environment(\.locale, resolution.locale ?? inheritedLocale)
                .environment(\.layoutDirection,
                             resolution.isRightToLeft.map { $0 ? .rightToLeft : .leftToRight } ?? inheritedDirection)
        }
    }

    /// Localised prayer name for the English `storageKey` that ContentState carries.
    /// Strings come from this extension's own catalog (IqamahLiveActivity/Localizable.xcstrings).
    /// Unknown names are shown as received.
    private func localizedPrayerName(_ storageKey: String, language: String) -> String {
        guard let id = PrayerID(legacyName: storageKey) else { return storageKey }
        return localizedPrayerName(id, language: language)
    }

    /// The next prayer's ID: the stable `nextPrayerID` when the app sent it (i18n Task 11), else
    /// the legacy English `nextPrayerName` an older app version or in-flight activity carries.
    private func nextPrayer(_ state: PrayerActivityAttributes.ContentState) -> PrayerID? {
        state.nextPrayerID.flatMap { PrayerID(rawValue: $0) } ?? PrayerID(legacyName: state.nextPrayerName)
    }

    private func localizedNextPrayerName(_ state: PrayerActivityAttributes.ContentState, language: String) -> String {
        guard let id = nextPrayer(state) else { return state.nextPrayerName }
        return localizedPrayerName(id, language: language)
    }

    private func localizedPrayerName(_ id: PrayerID, language: String) -> String {
        switch id {
        case .fajr:
            return L10n.string("prayer.fajr", language: language, bundle: .main,
                               comment: "Prayer name: Fajr, the pre-dawn prayer.")
        case .sunrise:
            return L10n.string("prayer.sunrise", language: language, bundle: .main,
                               comment: "Time marker: sunrise (not a prayer; the end of Fajr time).")
        case .dhuhr:
            return L10n.string("prayer.dhuhr", language: language, bundle: .main,
                               comment: "Prayer name: Dhuhr, the midday prayer.")
        case .asr:
            return L10n.string("prayer.asr", language: language, bundle: .main,
                               comment: "Prayer name: Asr, the afternoon prayer.")
        case .maghrib:
            return L10n.string("prayer.maghrib", language: language, bundle: .main,
                               comment: "Prayer name: Maghrib, the sunset prayer.")
        case .isha:
            return L10n.string("prayer.isha", language: language, bundle: .main,
                               comment: "Prayer name: Isha, the night prayer.")
        case .tahajjud:
            return L10n.string("prayer.tahajjud", language: language, bundle: .main,
                               comment: "Optional night prayer name: Tahajjud.")
        case .duha:
            return L10n.string("prayer.duha", language: language, bundle: .main,
                               comment: "Optional mid-morning prayer name: Duha.")
        }
    }

    private func displayedNextPrayerName(
        _ context: ActivityViewContext<PrayerActivityAttributes>
    ) -> String {
        let language = liveActivityLanguage
        let prayerName = localizedNextPrayerName(context.state, language: language)
        guard context.state.fastingActive == true,
              let triggerRaw = context.state.fastingTriggerRaw,
              !triggerRaw.isEmpty else {
            return prayerName
        }
        let newLabel: String
        // ContentState carries the legacy English name (PrayerID.storageKey).
        switch nextPrayer(context.state) {
        case .fajr:
            newLabel = L10n.string("fasting.label.suhoor", language: language, bundle: .main,
                                   comment: "Short label replacing 'Fajr' within 2h of it while fasting: the pre-dawn meal.")
        case .maghrib:
            newLabel = L10n.string("fasting.label.iftar", language: language, bundle: .main,
                                   comment: "Short label replacing 'Maghrib' within 2h of it while fasting: the fast-breaking meal.")
        default: return prayerName
        }
        let secondsUntil = context.state.nextPrayerTime.timeIntervalSinceNow
        guard (0 ... liveActivityRelabelWindow).contains(secondsUntil) else {
            return prayerName
        }
        let glyph = triggerRaw == "autoRamadan" ? "🌙" : "🕗"
        return "\(glyph) \(newLabel)"
    }

    // MARK: - Inline crescent (MoonPhaseView lives in macOS target; can't import it here)

    private struct CrescentView: View {
        let phase: Double
        let size: CGFloat

        var body: some View {
            Canvas { ctx, sz in
                let r = min(sz.width, sz.height) / 2 - 1
                let cx = sz.width / 2, cy = sz.height / 2
                // Dark disc
                ctx.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)),
                         with: .color(Color(red: 0.04, green: 0.04, blue: 0.13)))
                guard phase > 0.02 else { return }
                if phase > 0.48, phase < 0.52 {
                    ctx.fill(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)),
                             with: .color(activityGold.opacity(0.92)))
                    return
                }
                let waxing = phase < 0.5
                let innerRx = abs(r * (waxing ? 1 - phase * 2 : phase * 2 - 1))
                var path = Path()
                path.move(to: CGPoint(x: cx, y: cy - r))
                path.addArc(center: CGPoint(x: cx, y: cy), radius: r,
                            startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: !waxing)
                path.addArc(center: CGPoint(x: cx, y: cy), radius: innerRx,
                            startAngle: .degrees(90), endAngle: .degrees(-90), clockwise: waxing)
                path.closeSubpath()
                ctx.fill(path, with: .color(activityGold.opacity(0.90)))
            }
            .frame(width: size, height: size)
        }
    }

    // MARK: - Widget entry point

    @main
    struct PrayerLiveActivityView: Widget {
        var body: some WidgetConfiguration {
            ActivityConfiguration(for: PrayerActivityAttributes.self) { context in
                LockScreenLiveActivityView(context: context)
                    .modifier(LiveActivityLanguageEnvironment())
                    .activityBackgroundTint(.clear)
                    .activitySystemActionForegroundColor(activityGold)
            } dynamicIsland: { context in
                DynamicIsland {
                    DynamicIslandExpandedRegion(.leading) {
                        ExpandedLeadingView(context: context)
                            .modifier(LiveActivityLanguageEnvironment())
                    }
                    DynamicIslandExpandedRegion(.trailing) {
                        ExpandedTrailingView(context: context)
                            .modifier(LiveActivityLanguageEnvironment())
                    }
                    DynamicIslandExpandedRegion(.bottom) {
                        ExpandedBottomView(context: context)
                            .modifier(LiveActivityLanguageEnvironment())
                    }
                } compactLeading: {
                    HStack(spacing: 4) {
                        Circle().fill(activityGold).frame(width: 7, height: 7)
                        Text(displayedNextPrayerName(context))
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(activityGold)
                    }
                    .modifier(LiveActivityLanguageEnvironment())
                } compactTrailing: {
                    Text(context.state.nextPrayerTime, style: .timer)
                        .font(.system(size: 13, weight: .semibold).monospacedDigit())
                        .foregroundStyle(.white)
                        // H:MM:SS (an hour or more away) needs ~56 pt at 13 pt; the old 44 pt cap
                        // truncated it to "2:11…". Shrink rather than truncate if it still doesn't fit.
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: 58)
                        .modifier(LiveActivityLanguageEnvironment())
                } minimal: {
                    Text(String(localizedNextPrayerName(context.state, language: liveActivityLanguage).prefix(1)))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(activityGold)
                }
            }
        }
    }

    // MARK: - Expanded sub-views

    private struct ExpandedLeadingView: View {
        let context: ActivityViewContext<PrayerActivityAttributes>
        var body: some View {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    CrescentView(phase: context.state.moonPhase, size: 16)
                    // The leading region is squeezed by the camera cutout and the 28 pt timer on the
                    // other side, so a long Hijri date ("29 Jumada al-Akhirah 1448") was truncated.
                    // Shrink to fit instead of cutting it off.
                    Text(context.state.hijriDateString)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                Text(context.attributes.cityName)
                    .font(.system(size: 10))
                    .foregroundStyle(.tertiary)
            }
            .padding(.leading, 4)
        }
    }

    private struct ExpandedTrailingView: View {
        let context: ActivityViewContext<PrayerActivityAttributes>
        var body: some View {
            VStack(alignment: .trailing, spacing: 2) {
                Text(displayedNextPrayerName(context))
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(activityGold)
                Text(context.state.nextPrayerTime, style: .timer)
                    .font(.system(size: 28, weight: .bold).monospacedDigit())
                    .foregroundStyle(.white)
                    // H:MM:SS at 28 pt is wider than the old 90 pt cap and wrapped to two lines.
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
            .padding(.trailing, 4)
        }
    }

    private struct ExpandedBottomView: View {
        let context: ActivityViewContext<PrayerActivityAttributes>
        var body: some View {
            HStack {
                Text(
                    "at \(context.state.nextPrayerTime.formatted(.dateTime.hour().minute())) · \(context.attributes.cityName)"
                )
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
                Spacer()
                Label("Open Iqamah", systemImage: "arrow.up.right")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .labelStyle(.titleAndIcon)
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 4)
        }
    }

    // MARK: - Lock Screen

    private struct LockScreenLiveActivityView: View {
        let context: ActivityViewContext<PrayerActivityAttributes>

        var body: some View {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(activityGold.opacity(0.16))
                        .frame(width: 40, height: 40)
                    Image(systemName: "clock")
                        .foregroundStyle(activityGold)
                        .font(.system(size: 18, weight: .semibold))
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(displayedNextPrayerName(context))
                            .font(.system(size: 15, weight: .bold))
                            .foregroundStyle(activityGold)
                        Text(context.state.nextPrayerTime.formatted(.dateTime.hour().minute()))
                            .font(.system(size: 14))
                            .foregroundStyle(.primary)
                    }
                    Text(context.state.nextPrayerTime, style: .relative)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .center, spacing: 4) {
                    CrescentView(phase: context.state.moonPhase, size: 24)
                    Text(shortHijri(context.state.hijriDateString))
                        .font(.system(size: 9))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(width: 50)
                .padding(.leading, 4)
                .overlay(alignment: .leading) {
                    Rectangle()
                        .fill(Color.secondary.opacity(0.25))
                        .frame(width: 0.5)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }

        private func shortHijri(_ full: String) -> String {
            let parts = full.split(separator: " ")
            guard parts.count >= 3 else { return full }
            return "\(parts[0]) \(parts[1])\n\(parts[2])"
        }
    }
#endif
