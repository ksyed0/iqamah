// swiftlint:disable file_length
import IqamahCore
import SwiftUI

// MARK: - Prayer Row Identifier

/// Identifies a unique row across two columns; `dayOffset` 0=today, 1=tomorrow.
struct PrayerRowID: Hashable {
    let dayOffset: Int
    let id: PrayerID
}

// MARK: - Prayer Times Table

/// Public so snapshot tests can reach it without @testable import.
public struct PrayerTimesTable: View {
    public let prayerTimes: PrayerTimes
    public let timezone: TimeZone
    /// 0 = today, 1 = tomorrow. Used in iPad landscape two-column layout.
    var dayOffset: Int = 0
    /// Shared across columns in iPad landscape so only one row is open at a time.
    @Binding var expandedRowID: PrayerRowID?
    /// Passed from parent's 60 s timer — forces re-render so NEXT badge advances.
    var now: Date = Date()

    @State private var adjustments: [PrayerID: Int] = [:]
    @State private var adhaanSelections: [PrayerID: Adhaan] = [:]
    @State private var prayerMuted: [PrayerID: Bool] = [:]
    @ObservedObject private var settingsManager = SettingsManager.shared
    @ObservedObject private var player = AdhaaanPlayer.shared

    /// Snapshot-test entry point — no shared expand state.
    public init(prayerTimes: PrayerTimes, timezone: TimeZone) {
        self.init(prayerTimes: prayerTimes, timezone: timezone, dayOffset: 0, expandedRowID: .constant(nil))
    }

    /// Full initialiser.
    init(prayerTimes: PrayerTimes, timezone: TimeZone, dayOffset: Int = 0,
         expandedRowID: Binding<PrayerRowID?> = .constant(nil), now: Date = Date()) {
        self.prayerTimes = prayerTimes; self.timezone = timezone
        self.dayOffset = dayOffset; _expandedRowID = expandedRowID; self.now = now
    }

    private var timeFormatter: DateFormatter {
        PrayerTimes.timeFormatter(for: timezone, use24Hour: settingsManager.use24HourTime,
                                  language: LaunchLanguage.current)
    }

    public var body: some View {
        VStack(spacing: 1) {
            ForEach(prayerTimes.prayers, id: \.id) { prayer in
                let adjusted = adjustedTime(for: prayer)
                let rowID = PrayerRowID(dayOffset: dayOffset, id: prayer.id)

                #if os(iOS)
                    PrayerRowMobileView(
                        id: prayer.id,
                        time: adjusted,
                        formatter: timeFormatter,
                        isPast: adjusted < now,
                        isNext: isNextPrayer(adjustedTime: adjusted),
                        selectedAdhaan: adhaanSelections[prayer.id] ?? .silent,
                        isMuted: prayerMuted[prayer.id] ?? false,
                        isExpanded: expandedRowID == rowID,
                        onTap: {
                            withAnimation(.spring(duration: 0.25)) {
                                expandedRowID = expandedRowID == rowID ? nil : rowID
                            }
                        },
                        onSelectAdhaan: { adhaan in
                            adhaanSelections[prayer.id] = adhaan
                            settingsManager.setAdhaan(adhaan, for: prayer.id)
                            withAnimation(.spring(duration: 0.2)) { expandedRowID = nil }
                        },
                        onToggleMute: {
                            let muted = !(prayerMuted[prayer.id] ?? false)
                            prayerMuted[prayer.id] = muted
                            settingsManager.setPrayerMuted(muted, for: prayer.id)
                            withAnimation(.spring(duration: 0.2)) { expandedRowID = nil }
                        },
                        identifierSuffix: dayOffset == 0 ? "" : "-tomorrow"
                    )
                #else
                    let isSunrise = prayer.id.isSunrise
                    if isSunrise {
                        SunriseRow(
                            time: adjusted,
                            formatter: timeFormatter,
                            selectedAlert: Binding(
                                get: { adhaanSelections[.sunrise] ?? .silent },
                                set: { alert in
                                    adhaanSelections[.sunrise] = alert
                                    settingsManager.setAdhaan(alert, for: .sunrise)
                                }
                            )
                        )
                    } else {
                        PrayerTimeRow(
                            id: prayer.id,
                            time: adjusted,
                            formatter: timeFormatter,
                            adjustment: adjustments[prayer.id] ?? 0,
                            selectedAdhaan: Binding(
                                get: { adhaanSelections[prayer.id] ?? .silent },
                                set: { newAdhaan in
                                    adhaanSelections[prayer.id] = newAdhaan
                                    settingsManager.setAdhaan(newAdhaan, for: prayer.id)
                                }
                            ),
                            isPrayerMuted: Binding(
                                get: { prayerMuted[prayer.id] ?? false },
                                set: { muted in
                                    prayerMuted[prayer.id] = muted
                                    settingsManager.setPrayerMuted(muted, for: prayer.id)
                                }
                            ),
                            isHighlighted: isNextPrayer(adjustedTime: adjusted),
                            isPickerExpanded: expandedRowID == rowID,
                            onTogglePicker: {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    expandedRowID = expandedRowID == rowID ? nil : rowID
                                }
                            },
                            onAdjust: { delta in adjustPrayerTime(for: prayer.id, delta: delta) }
                        )
                    }
                #endif
            }
        }
        .onAppear { loadAdjustments() }

        // Reset button — only shown when at least one adjustment is non-zero
        if adjustments.values.contains(where: { $0 != 0 }) {
            HStack {
                Spacer()
                Button(action: resetAllAdjustments) {
                    Label("Reset adjustments", systemImage: "arrow.counterclockwise")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .help("Clear all ± minute adjustments and return to calculated times")
            }
            .padding(.horizontal, 4)
            .padding(.top, 6)
        }
    }

    private func loadAdjustments() {
        for prayer in prayerTimes.prayers {
            adjustments[prayer.id] = settingsManager.getAdjustment(for: prayer.id)
            adhaanSelections[prayer.id] = settingsManager.getAdhaan(for: prayer.id)
            prayerMuted[prayer.id] = settingsManager.isPrayerMuted(prayer.id)
        }
    }

    private func adjustedTime(for prayer: (id: PrayerID, time: Date)) -> Date {
        let adjustmentMinutes = adjustments[prayer.id] ?? 0
        return Calendar.current.date(byAdding: .minute, value: adjustmentMinutes, to: prayer.time) ?? prayer.time
    }

    private func resetAllAdjustments() {
        settingsManager.resetAdjustments()
        for prayer in prayerTimes.prayers {
            adjustments[prayer.id] = 0
        }
    }

    private func adjustPrayerTime(for id: PrayerID, delta: Int) {
        let currentAdjustment = adjustments[id] ?? 0
        let newAdjustment = currentAdjustment + delta
        adjustments[id] = newAdjustment
        settingsManager.setAdjustment(newAdjustment, for: id)
    }

    /// Only today's table may mark a prayer as next. The two-panel Tomorrow table would otherwise
    /// highlight tomorrow's Fajr all day beside today's real next prayer (i18n Task 13).
    static func canMarkNext(dayOffset: Int) -> Bool {
        dayOffset == 0
    }

    // BUG-0015: use `now` (parent timer) so NEXT badge advances automatically.
    private func isNextPrayer(adjustedTime: Date) -> Bool {
        guard Self.canMarkNext(dayOffset: dayOffset) else { return false }
        for prayer in prayerTimes.prayers {
            guard !prayer.id.isSunrise else { continue } // Sunrise is not a prayer
            let adj = self.adjustedTime(for: prayer)
            if adj > now {
                return adj == adjustedTime
            }
        }
        return adjustedTime == self.adjustedTime(for: (id: .fajr, time: prayerTimes.fajr))
    }
}

// MARK: - Sunrise Row (US-0028)

/// Sunrise row — shows time and an alert-tone picker (no adhaan, no adjustments).
struct SunriseRow: View {
    let time: Date
    let formatter: DateFormatter
    @Binding var selectedAlert: Adhaan

    @State private var isPickerExpanded = false
    @Environment(\.colorScheme) private var colorScheme
    private var gold: Color { colorScheme == .dark ? .appGold : .appGoldDark }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                HStack(spacing: 14) {
                    Image(systemName: "sunrise.fill")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .frame(width: 44, height: 36)
                    Text(PrayerID.sunrise.displayName(language: LaunchLanguage.current))
                        .font(.body)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Text(formatter.string(from: time))
                    .font(.title3.weight(.medium))
                    .foregroundColor(.secondary)
                    .monospacedDigit()
                    .frame(minWidth: 72, alignment: .trailing)

                // Divider matching prayer rows
                Rectangle()
                    .fill(Color.primary.opacity(0.08))
                    .frame(width: 1, height: 28)
                    .padding(.horizontal, 10)

                // Alert tone pill button
                Button(action: { isPickerExpanded.toggle() }) {
                    HStack(spacing: 3) {
                        Text(selectedAlert.id == "silent"
                            ? L10n.string("adhaan.option.noAlert", language: LaunchLanguage.current, bundle: .main,
                                          comment: "Sunrise row alert-tone pill: shown when no alert tone is selected for Sunrise.")
                            : selectedAlert.localizedShortName(language: LaunchLanguage.current))
                            .font(.caption.weight(.medium))
                            .foregroundStyle(selectedAlert.id == "silent"
                                ? Color.orange.opacity(0.55)
                                : Color.orange)
                            .lineLimit(1)
                        Image(systemName: "chevron.down")
                            .font(.system(size: 8, weight: .semibold))
                            .foregroundStyle(.tertiary)
                    }
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(Color.orange.opacity(selectedAlert.id == "silent" ? 0.07 : 0.12))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.orange.opacity(0.22), lineWidth: 0.5)
                    )
                }
                .buttonStyle(.plain)
                .frame(width: 100)
                .accessibilityLabel(selectedAlert.id == "silent"
                    ? "No alert for Sunrise. Tap to set."
                    : "Alert for Sunrise: \(selectedAlert.localizedName(language: LaunchLanguage.current)). Tap to change.")

                // Mute placeholder (keeps alignment with prayer rows)
                Color.clear.frame(width: 36)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 10)

            if isPickerExpanded {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Alert tone")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.4)
                        .padding(.leading, 80)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Adhaan.availableForSunrise) { alert in
                                let isSel = selectedAlert.id == alert.id
                                Button(action: {
                                    selectedAlert = alert
                                    isPickerExpanded = false
                                }) {
                                    Text(alert.id == "silent"
                                        ? L10n.string("adhaan.option.noAlert", language: LaunchLanguage.current, bundle: .main,
                                                      comment: "Sunrise row alert-tone pill: shown when no alert tone is selected for Sunrise.")
                                        : alert.localizedShortName(language: LaunchLanguage.current))
                                        .font(.caption.weight(.medium))
                                        .foregroundStyle(isSel ? .white : Color.orange)
                                        .padding(.horizontal, 10).padding(.vertical, 5)
                                        .background(Capsule().fill(isSel
                                                ? Color.orange : Color.orange.opacity(0.08)))
                                        .overlay(Capsule().strokeBorder(
                                            Color.orange.opacity(isSel ? 0 : 0.25), lineWidth: 0.5
                                        ))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.leading, 80)
                        .padding(.trailing, 20)
                    }
                }
                .padding(.bottom, 8)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sunrise at \(formatter.string(from: time))")
    }
}

// MARK: - Secondary Toolbar Button

/// Flat toolbar-style button used in the secondary bar below the primary header.
/// Matches macOS convention: no border, subtle background on hover only.
struct SecondaryToolbarButton: View {
    let label: LocalizedStringKey
    let systemImage: String
    let action: () -> Void

    @State private var isHovering = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: systemImage)
                    .font(.system(size: 12, weight: .medium))
                Text(label)
                    .font(.system(size: 12, weight: .medium))
            }
            .foregroundColor(isHovering ? .primary : .secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(isHovering
                        ? Color.secondary.opacity(0.15)
                        : Color.clear)
            )
        }
        .buttonStyle(.plain)
        #if os(macOS)
            .onHover { isHovering = $0 }
        #endif
    }
}

// MARK: - Prayer Time Row

struct PrayerTimeRow: View {
    let id: PrayerID
    let time: Date
    let formatter: DateFormatter
    let adjustment: Int
    @Binding var selectedAdhaan: Adhaan
    @Binding var isPrayerMuted: Bool
    let isHighlighted: Bool
    let isPickerExpanded: Bool
    let onTogglePicker: () -> Void
    let onAdjust: (Int) -> Void

    @ObservedObject private var player = AdhaaanPlayer.shared
    @Environment(\.colorScheme) private var colorScheme

    /// Localised display text in the app language.
    private var name: String { id.displayName(language: LaunchLanguage.current) }

    private var adhaanOptions: [Adhaan] {
        id == .fajr ? Adhaan.availableForFajr : Adhaan.available
    }

    private var effectiveGold: Color {
        colorScheme == .dark ? .appGold : .appGoldDark
    }

    private var accessibilityDescription: String {
        let language = LaunchLanguage.current
        let atTime = L10n.string("prayerRow.a11y.atTime", language: language, bundle: .main,
                                 comment: "Prayer row VoiceOver label, first part: %1$@ is the prayer name, %2$@ its time, e.g. 'Fajr at 5:12 AM'.")
        var parts = [String(format: atTime, name, formatter.string(from: time))]
        if adjustment != 0 {
            let adjusted = L10n.string("prayerRow.a11y.adjusted", language: language, bundle: .main,
                                       comment: "Prayer row VoiceOver label part: %lld is the signed minute adjustment, e.g. 'adjusted -2 min'.")
            // Locale-aware for an explicit language so Arabic plural forms apply (F1);
            // "system"/English is the old String(format:) call.
            parts.append(L10n.format(adjusted, language: language, arguments: [adjustment]))
        }
        if isPrayerMuted {
            parts.append(L10n.string("prayerRow.a11y.muted", language: language, bundle: .main,
                                     comment: "Prayer row VoiceOver label part: this prayer's adhaan is muted."))
        }
        if isHighlighted {
            parts.append(L10n.string("prayerRow.a11y.nextPrayer", language: language, bundle: .main,
                                     comment: "Prayer row VoiceOver label part: this is the next upcoming prayer."))
        }
        // F5: ", " in English (unchanged), "، " in Arabic. A catalog key rather than
        // ListFormatter, which would turn English into "a, b, and c".
        let separator = L10n.string("a11y.listSeparator", language: language, bundle: .main,
                                    // swiftlint:disable:next line_length
                                    comment: "Separator between the parts of an assembled VoiceOver label, e.g. 'Fajr at 5:12 AM, muted, next prayer'. Keep the trailing space; use the language's own comma (Arabic '، ').")
        return parts.joined(separator: separator)
    }

    // @ViewBuilder if/else avoids ternary type ambiguity between Color and Material
    @ViewBuilder private var rowBackground: some View {
        if isHighlighted {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(effectiveGold.opacity(0.10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(effectiveGold.opacity(0.25), lineWidth: 1)
                )
        } else if #available(macOS 26.0, iOS 26.0, *) {
            // Liquid Glass on current systems; the material below is the fallback.
            Color.clear.glassEffect(.regular, in: .rect(cornerRadius: 10))
        } else {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                )
        }
    }

    // Extracted to keep body under the Swift type-checker expression limit
    private var adhaanColumnButton: some View {
        Button(action: onTogglePicker) {
            HStack(spacing: 3) {
                Text(selectedAdhaan.id == "silent"
                    ? L10n.string("adhaan.option.noAdhaan", language: LaunchLanguage.current, bundle: .main,
                                  comment: "Prayer row adhaan pill: shown when no adhaan sound is selected for this prayer.")
                    : selectedAdhaan.localizedShortName(language: LaunchLanguage.current))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(selectedAdhaan.id == "silent"
                        ? Color.secondary
                        : (isPrayerMuted
                            ? Color.secondary.opacity(0.6)
                            : effectiveGold.opacity(0.85)))
                    .lineLimit(1)
                    .strikethrough(
                        isPrayerMuted && selectedAdhaan.id != "silent",
                        color: Color.secondary.opacity(0.5)
                    )
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(selectedAdhaan.id == "silent"
                        ? Color.secondary.opacity(0.10)
                        : (isPrayerMuted
                            ? Color.secondary.opacity(0.07)
                            : effectiveGold.opacity(colorScheme == .dark ? 0.10 : 0.12)))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .strokeBorder(
                        selectedAdhaan.id == "silent"
                            ? Color.secondary.opacity(0.30)
                            : (isPrayerMuted
                                ? Color.secondary.opacity(0.18)
                                : effectiveGold.opacity(0.22)),
                        lineWidth: 0.5
                    )
            )
        }
        .buttonStyle(.plain)
        .help(selectedAdhaan.id == "silent"
            ? "Tap to set adhaan for \(name)"
            : "Adhaan: \(selectedAdhaan.localizedName(language: LaunchLanguage.current)) — tap to change")
        .accessibilityLabel(selectedAdhaan.id == "silent"
            ? "No adhaan set for \(name). Tap to set."
            : "Adhaan for \(name): \(selectedAdhaan.localizedName(language: LaunchLanguage.current)). Tap to change.")
        // XCUITest identifier (AC-0323, US-0066)
        .accessibilityIdentifier("adhaanPill-\(id.storageKey)")
    }

    private var mainRowContent: some View {
        HStack(spacing: 0) {
            // Left accent stripe
            Rectangle()
                .fill(isHighlighted ? effectiveGold : Color.clear)
                .frame(width: 4)
                .clipShape(RoundedRectangle(cornerRadius: 2, style: .continuous))
                .padding(.vertical, 8)

            HStack(spacing: 0) {
                // Icon + name
                HStack(spacing: 14) {
                    ZStack {
                        Circle()
                            .fill(isHighlighted
                                ? effectiveGold.opacity(0.20)
                                : Color.secondary.opacity(0.08))
                            .frame(width: 44, height: 44)
                        Image(systemName: iconName)
                            .font(.title3.weight(.medium))
                            .foregroundStyle(isHighlighted ? effectiveGold : .secondary)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(name)
                            .font(.body.bold())
                            .foregroundStyle(isHighlighted ? effectiveGold : .primary)
                            .accessibilityIdentifier("prayerName-\(id.storageKey)")
                        if isHighlighted {
                            Text("NEXT")
                                .font(.system(size: 9, weight: .heavy))
                                .foregroundStyle(effectiveGold.opacity(0.85))
                                .tracking(1.2)
                                .accessibilityIdentifier("nextBadge")
                        }
                    }
                }
                .padding(.leading, 16)

                Spacer()

                // Time + ± controls grouped together
                HStack(spacing: 8) {
                    Text(formatter.string(from: time))
                        .font(isHighlighted ? .title2.weight(.semibold) : .title3.weight(.medium))
                        .foregroundStyle(isHighlighted ? effectiveGold : .primary)
                        .monospacedDigit()
                        .accessibilityIdentifier("prayerTime-\(id.storageKey)")
                        .frame(minWidth: 72, alignment: .trailing)
                        .overlay(alignment: .topTrailing) {
                            if adjustment != 0 {
                                Text(adjustment > 0 ? "+\(adjustment)" : "\(adjustment)")
                                    .font(.system(size: 8, weight: .bold))
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 4)
                                    .padding(.vertical, 1)
                                    .background(Capsule().fill(Color.red.opacity(0.8)))
                                    .offset(x: 4, y: -4)
                                    .accessibilityLabel("\(abs(adjustment)) minute adjustment")
                            }
                        }

                    HStack(spacing: 6) {
                        Button(action: { onAdjust(-1) }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .symbolRenderingMode(.hierarchical)
                        }
                        .buttonStyle(.plain)
                        .help("Decrease \(name) by 1 minute")
                        .accessibilityLabel("Decrease \(name) time by 1 minute")
                        .accessibilityHint("Current adjustment: \(adjustment) minutes")

                        Button(action: { onAdjust(1) }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.secondary)
                                .symbolRenderingMode(.hierarchical)
                        }
                        .buttonStyle(.plain)
                        .help("Increase \(name) by 1 minute")
                        .accessibilityLabel("Increase \(name) time by 1 minute")
                        .accessibilityHint("Current adjustment: \(adjustment) minutes")
                    }
                }
                .padding(.trailing, 8)

                // Divider between time/± and adhaan column
                Rectangle()
                    .fill(Color.primary.opacity(0.08))
                    .frame(width: 1, height: 28)
                    .padding(.horizontal, 10)

                // Adhaan pill — always visible, fixed column
                adhaanColumnButton
                    .frame(width: 100)

                // Mute toggle — fixed column
                Button(action: { isPrayerMuted.toggle() }) {
                    Image(systemName: isPrayerMuted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.callout)
                        .foregroundStyle(isPrayerMuted ? .orange : .secondary)
                        .symbolRenderingMode(.hierarchical)
                        .padding(8)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(isPrayerMuted ? "Unmute \(name) adhaan" : "Mute \(name) adhaan")
                .accessibilityLabel(isPrayerMuted ? "Unmute \(name) adhaan" : "Mute \(name) adhaan")
                .opacity(player.isMuted ? 0.4 : 1.0)
                .frame(width: 36)
                .padding(.trailing, 16)
            }
            .padding(.vertical, isHighlighted ? 18 : 14)
        }
    }

    @ViewBuilder private var chipPickerSection: some View {
        if isPickerExpanded {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: (player.isMuted || isPrayerMuted) ? "speaker.slash" : "music.note")
                        .font(.caption)
                        .foregroundStyle((player.isMuted || isPrayerMuted)
                            ? Color.orange.opacity(0.7) : .secondary)
                    Text("Select adhaan for \(name)")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)
                    Spacer()
                    if selectedAdhaan.id != "silent", player.isPlaying {
                        Button(action: { AdhaaanPlayer.shared.stop() }) {
                            Label("Stop", systemImage: "stop.circle.fill")
                                .font(.caption)
                                .foregroundStyle(Color.accentColor)
                        }
                        .buttonStyle(.plain)
                    }
                }
                ScrollView(.horizontal) {
                    HStack(spacing: 6) {
                        ForEach(adhaanOptions) { option in
                            Button(action: {
                                selectedAdhaan = option
                                if option.id != "silent" {
                                    AdhaaanPlayer.shared.preview(option)
                                } else {
                                    onTogglePicker()
                                }
                            }) {
                                Text(option.displayName)
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(
                                        Capsule()
                                            .fill(selectedAdhaan.id == option.id
                                                ? effectiveGold.opacity(colorScheme == .dark ? 0.18 : 0.15)
                                                : Color.secondary.opacity(0.08))
                                    )
                                    .overlay(
                                        Capsule()
                                            .strokeBorder(selectedAdhaan.id == option.id
                                                ? effectiveGold.opacity(0.35)
                                                : Color.clear, lineWidth: 1)
                                    )
                                    .foregroundStyle(selectedAdhaan.id == option.id
                                        ? effectiveGold : .secondary)
                            }
                            .buttonStyle(.plain)
                            // XCUITest identifier (AC-0323, US-0066)
                            .accessibilityIdentifier("adhaanOption-\(option.id)")
                        }
                    }
                    .padding(.horizontal, 2)
                    .padding(.bottom, 4)
                }
                .frame(maxWidth: .infinity)
                .scrollIndicators(.visible)
            }
            .padding(.leading, 20)
            .padding(.trailing, 16)
            .padding(.bottom, 12)
            .transition(.opacity.combined(with: .move(edge: .top)))
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            mainRowContent
            chipPickerSection
        }
        .background { rowBackground }
        .contentShape(Rectangle())
        .onKeyPress(.escape) {
            if isPickerExpanded {
                onTogglePicker()
            }
            return isPickerExpanded ? .handled : .ignored
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityDescription)
        .accessibilityIdentifier("prayerRow-\(id.storageKey)")
    }

    private var iconName: String {
        switch id {
        case .fajr: "sun.horizon.fill"
        case .sunrise: "sunrise.fill"
        case .dhuhr: "sun.max.fill"
        case .asr: "sun.min.fill"
        case .maghrib: "sunset.fill"
        case .isha: "moon.stars.fill"
        case .tahajjud, .duha: "clock.fill"
        }
    }
}

// MARK: - Sunnah Section (ENH-0008)

/// Collapsible disclosure section showing Tahajjud and Duha prayer windows.
struct SunnahSection: View {
    let sunnahTimes: SunnahTimes
    let formatter: DateFormatter

    @State private var isExpanded = true

    var body: some View {
        VStack(spacing: 0) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.18)) { isExpanded.toggle() }
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text("Sunnah Times")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isExpanded ? "Sunnah Times, expanded. Tap to collapse." : "Sunnah Times, collapsed. Tap to expand.")

            if isExpanded {
                VStack(spacing: 6) {
                    SunnahRow(
                        id: .tahajjud,
                        subtitle: L10n.string("sunnah.tahajjud.subtitle", language: LaunchLanguage.current,
                                              bundle: .main,
                                              comment: "Sunnah Times section: subtitle under 'Tahajjud' describing it as the night prayer."),
                        icon: "moon.zzz.fill",
                        iconColor: Color.indigo,
                        start: sunnahTimes.tahajjudStart,
                        end: sunnahTimes.tahajjudEnd,
                        formatter: formatter
                    )
                    SunnahRow(
                        id: .duha,
                        subtitle: L10n.string("sunnah.duha.subtitle", language: LaunchLanguage.current,
                                              bundle: .main,
                                              comment: "Sunnah Times section: subtitle under 'Duha' describing it as the mid-morning prayer."),
                        icon: "sun.haze.fill",
                        iconColor: Color.orange,
                        start: sunnahTimes.duhaStart,
                        end: sunnahTimes.duhaEnd,
                        formatter: formatter
                    )
                }
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }
}

struct SunnahRow: View {
    let id: PrayerID
    let subtitle: String
    let icon: String
    let iconColor: Color
    let start: Date
    let end: Date
    let formatter: DateFormatter

    private var name: String { id.displayName(language: LaunchLanguage.current) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.10))
                    .frame(width: 36, height: 36)
                Image(systemName: icon)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(iconColor.opacity(0.80))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary.opacity(0.85))
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Text("\(formatter.string(from: start)) – \(formatter.string(from: end))")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
                )
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name), \(subtitle). Window: \(formatter.string(from: start)) to \(formatter.string(from: end))")
    }
}
