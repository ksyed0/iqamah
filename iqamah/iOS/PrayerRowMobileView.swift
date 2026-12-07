#if os(iOS)
    import IqamahCore
    import SwiftUI

    /// Compact prayer row for iOS: icon · name · adhaan pill · time.
    /// Tapping the row signals the parent to toggle the chip tray.
    /// `isPast` dims the row; `isNext` applies gold highlight.
    struct PrayerRowMobileView: View {
        let id: PrayerID
        let time: Date
        let formatter: DateFormatter
        let isPast: Bool
        let isNext: Bool
        let selectedAdhaan: Adhaan
        let isMuted: Bool
        let isExpanded: Bool
        let onTap: () -> Void
        let onSelectAdhaan: (Adhaan) -> Void
        let onToggleMute: () -> Void
        /// Appended to every XCUITest identifier in the row. Empty for today (identifiers stay
        /// `prayerRow-<storageKey>` etc.); the two-panel layout's Tomorrow table passes "-tomorrow"
        /// so today's identifiers stay unique.
        var identifierSuffix: String = ""

        @Environment(\.colorScheme) private var colorScheme
        @ObservedObject private var settings = SettingsManager.shared
        private var gold: Color { colorScheme == .dark ? .appGold : .appGoldDark }
        private var isSunrise: Bool { id.isSunrise }

        /// Apply Fasting Mode relabel (Fajr→Suhoor, Maghrib→Iftar with glyph)
        /// when state.isActive and the prayer is within the 2h window.
        /// AC-0369 (iOS portion).
        private var displayedName: String {
            let timezone = TimeZone(identifier: settings.activeTimezoneIdentifier) ?? .current
            let state = FastingModeEngine.evaluate(
                for: Date(),
                settings: settings.fastingModeSettings,
                calculationMethod: settings.calculationMethod,
                hijriCalendar: Calendar(identifier: .islamicUmmAlQura),
                timezone: timezone
            )
            return FastingLabelFormatter.relabel(
                prayer: id,
                prayerTime: time,
                currentTime: Date(),
                state: state,
                language: LaunchLanguage.current
            )
        }

        var body: some View {
            VStack(spacing: 0) {
                rowContent
                if isExpanded {
                    AdhaanChipTray(
                        id: id,
                        selectedAdhaan: selectedAdhaan,
                        isMuted: isMuted,
                        onSelectAdhaan: onSelectAdhaan,
                        onToggleMute: onToggleMute
                    )
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: isExpanded)
        }

        private var rowContent: some View {
            Button(action: onTap) {
                HStack(spacing: 8) {
                    // Icon circle
                    ZStack {
                        Circle()
                            .fill(isNext ? gold.opacity(0.15) : Color.secondary.opacity(0.08))
                            .frame(width: 36, height: 36)
                        Image(systemName: iconName)
                            .font(.body.weight(.medium))
                            .foregroundStyle(isNext ? gold : .secondary)
                    }

                    // Prayer name
                    VStack(alignment: .leading, spacing: 1) {
                        Text(displayedName)
                            .font(isNext ? .body.bold() : .body)
                            .foregroundStyle(isNext ? gold : .primary)
                            .accessibilityIdentifier("prayerName-\(id.storageKey)\(identifierSuffix)")
                        if isNext {
                            Text("NEXT")
                                .font(.system(size: 8, weight: .heavy))
                                .foregroundStyle(gold.opacity(0.85))
                                .tracking(1.0)
                                .accessibilityIdentifier("nextBadge\(identifierSuffix)")
                        }
                    }

                    Spacer()

                    // Adhaan / alert pill (between name and time)
                    if isSunrise {
                        alertPill
                    } else {
                        adhaanPill
                    }

                    // Time
                    Text(formatter.string(from: time))
                        .font(isNext ? .body.bold() : .body)
                        .foregroundStyle(isNext ? gold : .primary)
                        .monospacedDigit()
                        .accessibilityIdentifier("prayerTime-\(id.storageKey)\(identifierSuffix)")
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            // XCUITest identifier — buttons always create accessibility nodes (AC-0327/0329/0330, US-0067)
            .accessibilityIdentifier("prayerRow-\(id.storageKey)\(identifierSuffix)")
            .opacity(isPast ? 0.28 : 1.0)
            .background {
                if isNext {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(gold.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(gold.opacity(0.20), lineWidth: 1)
                        )
                } else if #available(iOS 26.0, *) {
                    // Liquid Glass on iOS 26+; older systems keep the plain list look.
                    Color.clear.glassEffect(.regular, in: .rect(cornerRadius: 10))
                } else {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(.ultraThinMaterial)
                }
            }
        }

        private var adhaanPill: some View {
            let isSet = selectedAdhaan.id != "silent"
            return Text(isSet ? selectedAdhaan.localizedShortName(language: LaunchLanguage.current) : L10n.string(
                "adhaan.option.noAdhaan", language: LaunchLanguage.current, bundle: .main,
                comment: "Prayer row adhaan pill: shown when no adhaan sound is selected for this prayer."
            ))
            .font(.caption.weight(.medium))
            .foregroundStyle(isSet ? gold : Color.secondary.opacity(0.6))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(
                Capsule()
                    .fill(isSet ? gold.opacity(0.12) : Color.secondary.opacity(0.08))
            )
            .overlay(
                Capsule()
                    .strokeBorder(isSet ? gold.opacity(0.30) : Color.secondary.opacity(0.15),
                                  lineWidth: 0.5)
            )
            .accessibilityLabel(adhaanPillAccessibilityLabel(isSet: isSet))
            // XCUITest identifier (AC-0330, US-0067): adhaan pill vs Sunrise alert pill
            .accessibilityIdentifier("adhaanPill-\(id.storageKey)\(identifierSuffix)")
        }

        // LocalizedStringKey return types keep these literals visible to string extraction.
        private func adhaanPillAccessibilityLabel(isSet: Bool) -> LocalizedStringKey {
            isSet ? "Adhaan: \(selectedAdhaan.localizedName(language: LaunchLanguage.current)). Tap to change." : "No adhaan set. Tap to set."
        }

        private func alertPillAccessibilityLabel(isSet: Bool) -> LocalizedStringKey {
            isSet ? "Alert: \(selectedAdhaan.localizedName(language: LaunchLanguage.current)). Tap to change." : "No alert set. Tap to set."
        }

        private var alertPill: some View {
            let isSet = selectedAdhaan.id != "silent"
            return Text(isSet ? selectedAdhaan.localizedShortName(language: LaunchLanguage.current) : L10n.string(
                "adhaan.option.noAlert", language: LaunchLanguage.current, bundle: .main,
                comment: "Sunrise row alert-tone pill: shown when no alert tone is selected for Sunrise."
            ))
            .font(.caption.weight(.medium))
            .foregroundStyle(isSet ? Color.orange : Color.orange.opacity(0.5))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(Color.orange.opacity(0.08)))
            .overlay(Capsule().strokeBorder(Color.orange.opacity(0.20), lineWidth: 0.5))
            .accessibilityLabel(alertPillAccessibilityLabel(isSet: isSet))
            .accessibilityIdentifier("alertPill-\(id.storageKey)\(identifierSuffix)")
        }

        private var iconName: String {
            switch id {
            case .fajr: "moon.stars.fill"
            case .sunrise: "sunrise.fill"
            case .dhuhr: "sun.max.fill"
            case .asr: "sun.haze.fill"
            case .maghrib: "sunset.fill"
            case .isha: "moon.fill"
            case .tahajjud, .duha: "clock"
            }
        }
    }

    // MARK: - Adhaan Chip Tray

    /// Inline chip picker that expands below a prayer row.
    /// Standard prayers: alert tones + adhaan recordings + Mute.
    /// Sunrise: alert tones only, no adhaan recordings, no Mute.
    /// Fajr: alert tones + Fajr adhaan recordings + standard adhaan recordings.
    struct AdhaanChipTray: View {
        let id: PrayerID
        let selectedAdhaan: Adhaan
        let isMuted: Bool
        let onSelectAdhaan: (Adhaan) -> Void
        let onToggleMute: () -> Void

        @Environment(\.colorScheme) private var colorScheme
        @ObservedObject private var player = AdhaaanPlayer.shared
        @ObservedObject private var settings = SettingsManager.shared
        private var gold: Color { colorScheme == .dark ? .appGold : .appGoldDark }

        private var isSunrise: Bool { id.isSunrise }

        /// Delegates to IqamahCore canonical lists so AdhaanChipTray stays in sync with
        /// Adhaan.availableForSunrise / availableForFajr / available automatically.
        private var allOptions: [Adhaan] {
            if isSunrise {
                return Adhaan.availableForSunrise
            }
            if id == .fajr {
                return Adhaan.availableForFajr
            }
            return Adhaan.available
        }

        private var alertTones: [Adhaan] {
            allOptions.filter { $0.filename.hasPrefix("tone_") || $0.id == "silent" }
        }

        private var adhaanRecordings: [Adhaan] {
            allOptions.filter { !$0.filename.hasPrefix("tone_") && $0.id != "silent" }
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                // Stop preview button — shown while a sound is playing
                if player.isPlaying {
                    Button(action: { player.stop() }) {
                        HStack(spacing: 6) {
                            Image(systemName: "stop.circle.fill")
                                .font(.caption)
                            Text("Stop preview")
                                .font(.caption.weight(.semibold))
                        }
                        .foregroundStyle(gold)
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(Capsule().fill(gold.opacity(0.10)))
                        .overlay(Capsule().strokeBorder(gold.opacity(0.25), lineWidth: 0.5))
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity.combined(with: .scale))
                }

                // Alert tones section
                chipSection(
                    label: "🔔 Alert tones",
                    chips: alertTones,
                    accent: .orange,
                    silentLabel: isSunrise
                        ? L10n.string("adhaan.option.noAlert", language: LaunchLanguage.current, bundle: .main,
                                      comment: "Sunrise row alert-tone pill: shown when no alert tone is selected for Sunrise.")
                        : L10n.string("adhaan.option.noAdhaan", language: LaunchLanguage.current, bundle: .main,
                                      comment: "Prayer row adhaan pill: shown when no adhaan sound is selected for this prayer.")
                )

                // Adhaan recordings section (prayers only)
                if !adhaanRecordings.isEmpty {
                    chipSection(
                        label: "🕌 Adhaan",
                        chips: adhaanRecordings,
                        accent: gold,
                        silentLabel: nil
                    )

                    // Mute chip
                    Button(action: onToggleMute) {
                        Label(isMuted ? "Unmute" : "Mute",
                              systemImage: isMuted ? "speaker.slash.fill" : "speaker.slash")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(isMuted ? .white : Color.red.opacity(0.8))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(isMuted ? Color.red.opacity(0.8) : Color.red.opacity(0.08)))
                            .overlay(Capsule().strokeBorder(Color.red.opacity(isMuted ? 0 : 0.2), lineWidth: 0.5))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(isMuted ? "Unmute this prayer" : "Mute this prayer")
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.secondary.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 4)
            .padding(.bottom, 4)
        }

        private func chipSelectedLabel(_ name: String) -> String {
            String(format: L10n.string(
                "adhaanChip.a11y.selected",
                language: LaunchLanguage.current,
                bundle: .main,
                comment: "Adhaan chip VoiceOver label when the chip is the current selection: %@ is the adhaan or alert tone name, e.g. 'Makkah, selected'."
            ), name)
        }

        private func chipSection(
            label: LocalizedStringKey,
            chips: [Adhaan],
            accent: Color,
            silentLabel: String?
        ) -> some View {
            VStack(alignment: .leading, spacing: 5) {
                Text(label)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Color.secondary)
                    .textCase(.uppercase)
                    .tracking(0.4)

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 78, maximum: 120))],
                          alignment: .leading, spacing: 5) {
                    ForEach(chips) { adhaan in
                        let isSelected = selectedAdhaan.id == adhaan.id
                        let displayName: String = {
                            if adhaan.id == "silent" {
                                return silentLabel ?? L10n.string(
                                    "adhaan.option.noAdhaan", language: LaunchLanguage.current, bundle: .main,
                                    comment: "Prayer row adhaan pill: shown when no adhaan sound is selected for this prayer."
                                )
                            }
                            return adhaan.localizedShortName(language: LaunchLanguage.current)
                        }()
                        Button(action: {
                            // Play a preview so the user can hear before committing.
                            // preview() ignores isMuted so it always sounds.
                            AdhaaanPlayer.shared.preview(adhaan)
                            onSelectAdhaan(adhaan)
                        }) {
                            Text(displayName)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(isSelected ? .white : accent)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .frame(maxWidth: .infinity)
                                .background(Capsule().fill(isSelected ? accent : accent.opacity(0.08)))
                                .overlay(Capsule().strokeBorder(
                                    accent.opacity(isSelected ? 0 : 0.25), lineWidth: 0.5
                                ))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isSelected ? chipSelectedLabel(displayName) : displayName)
                        // XCUITest identifier (AC-0329/0330, US-0067)
                        .accessibilityIdentifier("adhaanOption-\(adhaan.id)")
                    }
                }
            }
        }
    }
#endif
