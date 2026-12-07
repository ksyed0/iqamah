// swiftlint:disable file_length
import SwiftUI
import CoreLocation
import Combine
import IqamahCore

struct PrayerTimesView: View {
    let city: City
    let calculationMethod: CalculationMethod
    let asrMethod: AsrJuristicMethod
    let onSettingsSaved: (City, CalculationMethod, AsrJuristicMethod) -> Void

    @State private var currentDate = Date()
    @State private var prayerTimes: PrayerTimes?
    @State private var tomorrowPrayerTimes: PrayerTimes? = nil
    @State private var showQiblah = false
    @State private var showSettings = false
    @State private var showAbout = false
    @State private var timerSubscription: Cancellable?
    @State private var expandedRowID: PrayerRowID? = nil
    #if os(iOS)
        /// Last resolved panel arrangement — the `previous` that gives `PanelArrangement` its hysteresis.
        @State private var lastArrangement: PanelArrangement?
        /// Scroll position, lifted here so it survives a switch between the one-column and
        /// two-panel bodies (both scroll views bind to it; section ids are shared where they exist).
        @State private var scrollAnchor: String?
    #endif
    @ObservedObject private var settingsStore = SettingsManager.shared
    @ObservedObject private var player = AdhaaanPlayer.shared

    // AC-0064: scale the serif title with the user's Dynamic Type size preference
    @ScaledMetric(relativeTo: .title3) private var titleFontSize: CGFloat = 28

    /// GPS locality name when active, otherwise the nearest mapped city name.
    private var displayCityName: String {
        let name = settingsStore.activeCityName
        return name.isEmpty ? city.name : name
    }

    private let timer = Timer.publish(every: 60, on: .main, in: .common)

    // MARK: - Body

    var body: some View {
        #if os(iOS)
            GeometryReader { geo in
                // Resolve from the window size (content + safe-area insets such as the tab bar),
                // not size class: the phone-idiom iPhone Duo is compact in portrait (spec §6.7).
                let windowSize = CGSize(
                    width: geo.size.width + geo.safeAreaInsets.leading + geo.safeAreaInsets.trailing,
                    height: geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
                )
                let arrangement = PanelArrangement.resolve(size: windowSize, previous: lastArrangement)
                Group {
                    if arrangement == .single {
                        portraitBody
                    } else {
                        twoPanelBody(arrangement: arrangement, width: geo.size.width)
                    }
                }
                .onChange(of: arrangement, initial: true) { _, new in lastArrangement = new }
                .onChange(of: windowSize) { _, _ in refreshSupportedOrientations() }
            }
            .sheet(isPresented: $showAbout) {
                AboutView()
            }
            .onAppear {
                calculatePrayerTimes()
                calculateTomorrowPrayerTimes()
                timerSubscription = timer.connect()
            }
            .onDisappear { timerSubscription?.cancel(); timerSubscription = nil }
            .onReceive(timer) { _ in updateDate() }
        #else
            macOSBody
        #endif
    }

    // MARK: - iOS Portrait Layout

    #if os(iOS)
        private var portraitBody: some View {
            ScrollView {
                VStack(spacing: 0) {
                    primaryHeader.id(ScrollAnchor.header)
                    if let times = prayerTimes {
                        let tz = TimeZone(identifier: city.timezone) ?? .current
                        heroCard(times: times, timezone: tz).id(ScrollAnchor.hero)
                        Text(currentDate.formattedGregorianDate(language: LaunchLanguage.current))
                            .accessibilityIdentifier("gregorianDateLabel")
                            .font(.subheadline.bold())
                            .padding(.vertical, 8)
                            .frame(maxWidth: .infinity)
                            .background(Color.secondary.opacity(0.06))
                        PrayerTimesTable(
                            prayerTimes: times,
                            timezone: tz,
                            dayOffset: 0,
                            expandedRowID: $expandedRowID,
                            now: currentDate
                        )
                        .padding(.horizontal, 12)
                        .padding(.bottom, settingsStore.showSunnahTimes ? 8 : 16)
                        .id(ScrollAnchor.today)

                        if settingsStore.showSunnahTimes, let nextFajr = tomorrowPrayerTimes?.fajr {
                            SunnahSection(
                                sunnahTimes: times.sunnahTimes(nextFajr: nextFajr),
                                formatter: PrayerTimes.timeFormatter(
                                    for: tz,
                                    use24Hour: settingsStore.use24HourTime,
                                    language: LaunchLanguage.current
                                )
                            )
                            .padding(.horizontal, 12)
                            .padding(.bottom, 16)
                            .id(ScrollAnchor.sunnah)
                        }
                    } else {
                        ProgressView().padding(.vertical, 40)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollPosition(id: $scrollAnchor)
            .background(.regularMaterial)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(PanelArrangement.single.accessibilityID)
        }

        /// Shared by the one-column body and Panel 2 so both show the same hero.
        func heroCard(times: PrayerTimes, timezone tz: TimeZone) -> PrayerHeroCard {
            PrayerHeroCard(
                moonPhase: currentMoonPhase,
                hijriDateLabel: hijriDateLabel,
                moonPhaseSubtitle: moonPhaseSubtitle,
                isHilalWatchEvening: isHilalWatchEvening,
                nextPrayerTime: nextPrayerTime,
                onHilalWatch: openHilalWatch,
                fastingPrayerTimes: times,
                fastingSettings: SettingsManager.shared.fastingModeSettings,
                fastingCalculationMethod: calculationMethod,
                fastingTimezone: tz
            )
        }

        /// Asks UIKit to re-query `supportedInterfaceOrientationsFor` after the window changes size
        /// (e.g. the iPhone Duo moving between its outer and inner screens).
        func refreshSupportedOrientations() {
            for scene in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) {
                for window in scene.windows {
                    window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
                }
            }
        }

        private var primaryHeader: some View {
            HStack(spacing: 12) {
                if let uiImg = Self.appIconImage {
                    Image(uiImage: uiImg)
                        .resizable()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .shadow(color: Color.primary.opacity(0.10), radius: 3, x: 0, y: 1)
                }
                BrandTitle(size: titleFontSize)
                    .foregroundStyle(LinearGradient(
                        colors: [Color.appGoldDim, Color(red: 0.85, green: 0.65, blue: 0.13)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                VStack(alignment: .leading, spacing: 2) {
                    Text(displayCityName)
                        .font(.title3.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.85)
                        .accessibilityIdentifier("locationLabel")
                    Text(calculationMethod.shortName(language: LaunchLanguage.current))
                        .font(.caption.weight(.medium))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button(action: { AdhaaanPlayer.shared.toggleMute() }) {
                    Image(systemName: AdhaaanPlayer.shared.isMuted
                        ? "speaker.slash.fill" : "speaker.wave.2.fill")
                        .font(.title3)
                        .foregroundColor(AdhaaanPlayer.shared.isMuted ? .secondary : .accentColor)
                        .symbolRenderingMode(.hierarchical)
                }
                .buttonStyle(.plain)
                Button(action: { showAbout = true }) {
                    Image(systemName: "info.circle")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("About")
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background { Rectangle().fill(.ultraThinMaterial) }
        }

        /// The asset-catalog app icon is not reachable via `UIImage(named: "AppIcon")`; resolve the
        /// compiled icon file through Info.plist's CFBundleIcons instead.
        static var appIconImage: UIImage? {
            guard let icons = Bundle.main.infoDictionary?["CFBundleIcons"] as? [String: Any],
                  let primary = icons["CFBundlePrimaryIcon"] as? [String: Any],
                  let files = primary["CFBundleIconFiles"] as? [String],
                  let name = files.last else { return UIImage(named: "AppIcon") }
            return UIImage(named: name)
        }

    #endif

    // MARK: - macOS Layout

    private var macOSBody: some View {
        VStack(spacing: 0) {
            // One continuous band (header, moon row, date) with a single bottom hairline, so the
            // top of the window has no stepped material edges.
            VStack(spacing: 0) {
                // ── Primary header: brand + location + actions ───────────
                // ViewThatFits keeps the city beside the brand when there is room and drops it
                // under the brand when the window is narrow, Display Size is large, or a
                // translation is long, so the title never collides with the action buttons.
                ViewThatFits(in: .horizontal) {
                    headerRow(cityBesideBrand: true)
                    headerRow(cityBesideBrand: false)
                }
                .padding(.horizontal, 22)
                #if os(macOS)
                    // Clears the traffic-light controls of the hidden-title-bar window. Measured on
                    // macOS 27: the window centres its content vertically, so only about half of this
                    // inset shows up as space above the icon (56 -> icon starts ~30 pt below the top).
                    .padding(.top, 56)
                #else
                    .padding(.top, 16)
                #endif
                .padding(.bottom, 10)

                // Moon phase preview + Hilal Watch entry
                HStack(spacing: 12) {
                    MoonPhaseView(phase: currentMoonPhase, size: 56)
                        .accessibilityLabel(moonPhaseAccessibilityLabel)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(hijriDateLabel).font(.subheadline)
                            .accessibilityIdentifier("hijriDateLabel")
                        Text(isHilalWatchEvening
                            ? L10n.string("main.hilalWatchTonight", language: LaunchLanguage.current, bundle: .main,
                                          comment: "Main window moon row subtitle: tonight is a Hilal Watch (new crescent sighting) evening.")
                            : moonPhaseSubtitle)
                            .font(.caption)
                            .foregroundStyle(isHilalWatchEvening ? .orange : .secondary)
                    }
                    Spacer()
                    Button("Hilal Watch ›") { openHilalWatch() }
                        .buttonStyle(.borderless)
                        .font(.caption.weight(.medium))
                        .foregroundStyle(Color.appGold)
                        // XCUITest identifier (AC-0322, US-0066)
                        .accessibilityIdentifier("hilalWatchButton")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                // Date display — Gregorian only, now cleaner
                Text(currentDate.formattedGregorianDate(language: LaunchLanguage.current))
                    .accessibilityIdentifier("gregorianDateLabel")
                    .font(.subheadline.bold())
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
            }
            .background { Rectangle().fill(.ultraThinMaterial) }
            .overlay(alignment: .bottom) { Divider() }

            // Prayer times table — pass the shared expandedRowID so the adhaan
            // picker can open/close on macOS (was using .constant(nil) default).
            if let prayerTimes {
                let tz = TimeZone(identifier: city.timezone) ?? .current
                PrayerTimesTable(
                    prayerTimes: prayerTimes,
                    timezone: tz,
                    expandedRowID: $expandedRowID,
                    now: currentDate
                )
                .padding(.horizontal, 24)
                .padding(.bottom, settingsStore.showSunnahTimes ? 8 : 24)

                if settingsStore.showSunnahTimes, let nextFajr = tomorrowPrayerTimes?.fajr {
                    SunnahSection(
                        sunnahTimes: prayerTimes.sunnahTimes(nextFajr: nextFajr),
                        formatter: PrayerTimes.timeFormatter(
                            for: tz,
                            use24Hour: settingsStore.use24HourTime,
                            language: LaunchLanguage.current
                        )
                    )
                    .padding(.horizontal, 24)
                    .padding(.bottom, 16)
                }
            } else {
                ProgressView()
                    .padding(.vertical, 40)
            }

            Spacer(minLength: 0)
        }
        .frame(minWidth: 580, idealWidth: 620, minHeight: 700, idealHeight: 760)
        .sheet(isPresented: $showQiblah) {
            QiblahView(latitude: city.latitude, longitude: city.longitude, cityName: displayCityName)
        }
        .sheet(isPresented: $showSettings) {
            SettingsSheetView(
                currentCity: city,
                currentMethod: calculationMethod,
                currentAsrMethod: asrMethod,
                onSave: { newCity, newMethod, newAsr in
                    showSettings = false
                    onSettingsSaved(newCity, newMethod, newAsr)
                },
                onCancel: { showSettings = false }
            )
        }
        .sheet(isPresented: $showAbout) {
            AboutView()
        }
        .onAppear {
            calculatePrayerTimes()
            calculateTomorrowPrayerTimes()
            timerSubscription = timer.connect()
        }
        .onDisappear {
            // Cancel timer to prevent memory leak
            timerSubscription?.cancel()
            timerSubscription = nil
        }
        .onReceive(timer) { _ in
            updateDate()
            // Keep Live Activity / Dynamic Island in sync with the timer
            // so it advances to the next prayer without requiring a foreground → background cycle.
            #if os(iOS)
                if settingsStore.liveActivityEnabled {
                    Task { await PrayerActivityManager.shared.startOrUpdateActivity(settings: settingsStore) }
                }
            #endif
        }
        .onReceive(NotificationCenter.default.publisher(for: .openSettings)) { _ in
            showSettings = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .openSettingsForReDetect)) { _ in
            showSettings = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .openAbout)) { _ in
            showAbout = true
        }
        // Recalculate when the app returns to foreground so "NEXT" label
        // reflects the current time even after a long background session.
        .onReceive(NotificationCenter.default.publisher(for: .refreshPrayerTimes)) { _ in
            currentDate = Date()
            calculatePrayerTimes()
            calculateTomorrowPrayerTimes()
            timerSubscription?.cancel()
            timerSubscription = timer.connect()
        }
    }

    // MARK: - Next Prayer Helpers (iOS)

    #if os(iOS)
        private var nextPrayerTime: Date? {
            prayerTimes?.prayers
                .first(where: { adjustedPrayerTime($0) > Date() && !$0.id.isSunrise })
                .map { adjustedPrayerTime($0) }
        }

        private func adjustedPrayerTime(_ prayer: (id: PrayerID, time: Date)) -> Date {
            let adj = settingsStore.getAdjustment(for: prayer.id)
            return Calendar.current.date(byAdding: .minute, value: adj, to: prayer.time) ?? prayer.time
        }
    #endif

    // MARK: - Moon phase + Hijri computed properties

    private var currentMoonPhase: Double {
        // Synodic phase fraction 0–1
        let now = Date()
        let prev = NewMoon.previous(before: now)
        let elapsed = now.timeIntervalSince(prev)
        let synodicMonth = 29.530588 * 86400.0
        return (elapsed / synodicMonth).truncatingRemainder(dividingBy: 1.0)
    }

    private var isHilalWatchEvening: Bool {
        // True on the 29th or 30th day of the current Hijri month
        let cal = Calendar(identifier: .islamicUmmAlQura)
        let day = cal.component(.day, from: Date())
        return day == 29 || day == 30
    }

    private var moonPhaseSubtitle: String {
        switch currentMoonPhase {
        case 0 ..< 0.03, 0.97...:
            L10n.string("moon.phase.newMoon", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: new moon.")
        case 0.03 ..< 0.25:
            L10n.string("moon.phase.waxingCrescent", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: waxing crescent.")
        case 0.25 ..< 0.27:
            L10n.string("moon.phase.firstQuarter", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: first quarter.")
        case 0.27 ..< 0.48:
            L10n.string("moon.phase.waxingGibbous", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: waxing gibbous.")
        case 0.48 ..< 0.52:
            L10n.string("moon.phase.fullMoon", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: full moon.")
        case 0.52 ..< 0.73:
            L10n.string("moon.phase.waningGibbous", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: waning gibbous.")
        case 0.73 ..< 0.75:
            L10n.string("moon.phase.lastQuarter", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: last quarter.")
        default:
            L10n.string("moon.phase.waningCrescent", language: LaunchLanguage.current, bundle: .main,
                        comment: "Moon phase name shown under the Hijri date: waning crescent.")
        }
    }

    private var moonPhaseAccessibilityLabel: String {
        let format = L10n.string("moon.phase.a11y", language: LaunchLanguage.current, bundle: .main,
                                 comment: "VoiceOver label for the moon icon: %1$@ is the moon phase name, %2$lld the moon's age in days.")
        // Locale-aware for an explicit language so Arabic plural forms apply (F1).
        return L10n.format(format, language: LaunchLanguage.current,
                           arguments: [moonPhaseSubtitle, Int(currentMoonPhase * 29.5)])
    }

    private var hijriDateLabel: String {
        // English: "18 Jumada al-Thani 1448 AH" exactly as before; an explicit language uses
        // Foundation's Hijri month names and pattern (i18n Task 15d, F3).
        HijriDateText.string(for: Date(), offset: settingsStore.hijriDayOffset,
                             language: LaunchLanguage.current, withEra: true)
    }

    private func openHilalWatch() {
        NotificationCenter.default.post(name: .openHilalWatch, object: nil)
    }

    private func calculateTomorrowPrayerTimes() {
        let timezone = TimeZone(identifier: city.timezone) ?? .current
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
        let calculator = PrayerCalculator(
            coordinate: city.coordinate,
            timezone: timezone,
            method: calculationMethod,
            asrMethod: asrMethod
        )
        tomorrowPrayerTimes = try? calculator.calculate(for: tomorrow)
    }

    private func calculatePrayerTimes() {
        let timezone = TimeZone(identifier: city.timezone) ?? .current
        let calculator = PrayerCalculator(
            coordinate: city.coordinate, timezone: timezone,
            method: calculationMethod, asrMethod: asrMethod
        )
        do {
            prayerTimes = try calculator.calculate(for: currentDate)
        } catch {
            // Log error; in production, show alert to user
            print("Prayer calculation error: \(error.localizedDescription)")
        }
    }

    private func updateDate() {
        let newDate = Date()
        // Check if day has changed
        if !Calendar.current.isDate(newDate, inSameDayAs: currentDate) {
            expandedRowID = nil
            currentDate = newDate
            calculatePrayerTimes()
            calculateTomorrowPrayerTimes()
        } else {
            currentDate = newDate
        }
        #if os(iOS)
            // Mirror macOS AppDelegate.triggerAdhaanIfNeeded: play the selected adhaan
            // when a prayer time arrives while the app is in the foreground.
            triggerAdhaanIfNeeded(now: newDate)
        #endif
    }
}

// MARK: - PrayerTimesView+Header

private extension PrayerTimesView {
    /// One header row. `cityBesideBrand == false` stacks the city and method under the brand.
    func headerRow(cityBesideBrand: Bool) -> some View {
        HStack(spacing: 14) {
            #if os(macOS)
                Image(nsImage: NSApplication.shared.applicationIconImage)
                    .resizable()
                    .frame(width: 44, height: 44)
                    .shadow(color: Color.primary.opacity(0.10), radius: 3, x: 0, y: 1)
            #endif
            if cityBesideBrand {
                headerBrand
                Divider().frame(height: 28)
                headerCity(stacked: false)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    headerBrand
                    headerCity(stacked: true)
                }
            }
            Spacer(minLength: 12)
            headerActions
        }
    }

    /// Brand title is never compressed: layout gives way around it instead.
    var headerBrand: some View {
        BrandTitle(size: titleFontSize)
            .foregroundStyle(LinearGradient(
                colors: [Color.appGoldDim, Color(red: 0.85, green: 0.65, blue: 0.13)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            ))
            .fixedSize(horizontal: true, vertical: false)
            .layoutPriority(2)
    }

    @ViewBuilder
    func headerCity(stacked: Bool) -> some View {
        let method = Text(calculationMethod.shortName(language: LaunchLanguage.current))
            .font(.caption.weight(.medium))
            .foregroundColor(.secondary)
            .lineLimit(1)
        let city = Text(displayCityName)
            .font(stacked ? .subheadline.weight(.semibold) : .title3.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.85)
            .accessibilityIdentifier("locationLabel")
        if stacked {
            HStack(spacing: 6) { city; method }
        } else {
            VStack(alignment: .leading, spacing: 2) { city; method }
        }
    }

    @ViewBuilder
    var headerActions: some View {
        #if os(macOS)
            HStack(spacing: 0) {
                topBarIconButton(
                    systemImage: "location.north.line.fill",
                    label: "Qiblah",
                    help: "Qiblah direction",
                    accessibilityLabel: "Show Qiblah direction"
                ) { showQiblah = true }
                topBarIconButton(
                    systemImage: "gearshape",
                    label: "Settings",
                    help: "Settings",
                    accessibilityLabel: "Open settings",
                    keyboardShortcut: ","
                ) { showSettings = true }
                    .accessibilityIdentifier("settingsButton")
                topBarIconButton(
                    systemImage: "info.circle",
                    label: "About",
                    help: "About Iqamah",
                    accessibilityLabel: "About Iqamah"
                ) { showAbout = true }
                Divider().frame(height: 28).padding(.horizontal, 2)
                muteButton
            }
            .padding(4)
            .modifier(HeaderActionGroupBackground())
        #else
            muteButton
        #endif
    }

    var muteButton: some View {
        let muted = AdhaaanPlayer.shared.isMuted
        return Button(action: { AdhaaanPlayer.shared.toggleMute() }) {
            #if os(macOS)
                HeaderIconLabel(
                    systemImage: muted ? "speaker.slash.fill" : "speaker.wave.2.fill",
                    label: muted ? "Unmute" : "Mute",
                    tint: muted ? .secondary : .accentColor
                )
            #else
                Image(systemName: muted ? "speaker.slash.fill" : "speaker.wave.2.fill")
                    .font(.title3)
                    .foregroundColor(muted ? .secondary : .accentColor)
                    .symbolRenderingMode(.hierarchical)
            #endif
        }
        .buttonStyle(.plain)
        .help(muted ? "Unmute Adhaan" : "Mute Adhaan")
        .accessibilityLabel(muted ? "Adhaan muted — tap to unmute" : "Adhaan on — tap to mute")
    }
}

// MARK: - PrayerTimesView+TopBar (macOS only)

#if os(macOS)
    private extension PrayerTimesView {
        @ViewBuilder
        func topBarIconButton(
            systemImage: String,
            label: LocalizedStringKey,
            help: LocalizedStringKey,
            accessibilityLabel: LocalizedStringKey,
            keyboardShortcut: KeyEquivalent? = nil,
            action: @escaping () -> Void
        ) -> some View {
            let button = Button(action: action) {
                HeaderIconLabel(systemImage: systemImage, label: label, tint: .primary)
            }
            .buttonStyle(.plain)
            .help(help)
            .accessibilityLabel(accessibilityLabel)
            if let key = keyboardShortcut {
                button.keyboardShortcut(key, modifiers: .command)
            } else {
                button
            }
        }
    }

    /// Fixed-size icon + one-line caption so every header action aligns and never wraps.
    private struct HeaderIconLabel: View {
        let systemImage: String
        let label: LocalizedStringKey
        let tint: Color

        var body: some View {
            VStack(spacing: 2) {
                Image(systemName: systemImage)
                    .font(.title3)
                    .frame(width: 24, height: 24)
                Text(label)
                    .font(.caption2)
                    .lineLimit(1)
                    .fixedSize()
            }
            .foregroundStyle(tint)
            .frame(minWidth: 52, minHeight: 46)
            .contentShape(Rectangle())
        }
    }

    /// Liquid Glass on macOS 26+, regular material with a hairline on earlier systems.
    /// Both adapt to light and dark automatically.
    private struct HeaderActionGroupBackground: ViewModifier {
        func body(content: Content) -> some View {
            if #available(macOS 26.0, *) {
                GlassEffectContainer {
                    content.glassEffect(.regular, in: .rect(cornerRadius: 16))
                }
            } else {
                content
                    .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5)
                    )
            }
        }
    }
#endif

// MARK: - PrayerTimesView+AdhaanTrigger (iOS only)

#if os(iOS)
    private extension PrayerTimesView {
        /// Set of "PrayerName-yyyy-MM-dd" keys already played today; reset at midnight.
        static var announcedPrayers: Set<String> = []
        static var announcedDate: Date = Date()

        func triggerAdhaanIfNeeded(now: Date) {
            guard let times = prayerTimes else { return }
            let calendar = Calendar.current
            if !calendar.isDate(now, inSameDayAs: Self.announcedDate) {
                Self.announcedPrayers.removeAll()
                Self.announcedDate = now
            }
            let tz = TimeZone(identifier: city.timezone) ?? .current
            for prayer in times.prayers where !prayer.id.isSunrise {
                let adj = settingsStore.getAdjustment(for: prayer.id)
                let adjusted = calendar.date(byAdding: .minute, value: adj, to: prayer.time) ?? prayer.time
                let elapsed = now.timeIntervalSince(adjusted)
                guard elapsed >= 0, elapsed < 90 else { continue }
                let key = "\(prayer.id.storageKey)-\(MachineDateFormat.dayKey(now, timeZone: tz))"
                guard !Self.announcedPrayers.contains(key) else { continue }
                Self.announcedPrayers.insert(key)
                guard !settingsStore.isPrayerMuted(prayer.id) else { continue }
                let adhaan = settingsStore.getAdhaan(for: prayer.id)
                guard adhaan.id != "silent" else { continue }
                AdhaaanPlayer.shared.play(adhaan)
            }
        }
    }
#endif

// MARK: - PrayerTimesView+Two-Panel (iPad, iPhone Duo inner screen, visionOS compat)

#if os(iOS)
    extension PrayerTimesView {
        /// Section ids for the lifted scroll position (`.scrollPosition(id:)`).
        enum ScrollAnchor {
            static let header = "header"
            static let hero = "hero"
            static let today = "today"
            static let tomorrow = "tomorrow"
            static let sunnah = "sunnah"
        }
    }

    private extension PrayerTimesView {
        /// Replaces the old regular-width-landscape Today|Tomorrow body (EPIC-0014). Panel 1 keeps
        /// Tomorrow and the Sunnah section; Panel 2 adds Qibla to the hero card (spec §6.7).
        @ViewBuilder
        func twoPanelBody(arrangement: PanelArrangement, width: CGFloat) -> some View {
            let tz = TimeZone(identifier: city.timezone) ?? .current
            // Panel 1 is the full width when stacked, about half when side by side. Today and
            // Tomorrow sit in two columns only when that leaves each column room for a row.
            let listWidth = arrangement == .sideBySide ? width / 2 : width
            VStack(spacing: 0) {
                primaryHeader
                if let times = prayerTimes {
                    TwoPanelPrayerLayout(
                        arrangement: arrangement,
                        nowPanel: NowAndDirectionPanel(
                            heroCard: heroCard(times: times, timezone: tz),
                            latitude: city.latitude,
                            longitude: city.longitude,
                            cityName: displayCityName
                        )
                    ) {
                        prayerListPanel(times: times, timezone: tz, twoColumns: listWidth >= 700)
                    }
                } else {
                    ProgressView().padding(.vertical, 40)
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.regularMaterial)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier(arrangement.accessibilityID)
        }

        func prayerListPanel(times: PrayerTimes, timezone tz: TimeZone, twoColumns: Bool) -> some View {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if twoColumns {
                        HStack(alignment: .top, spacing: 0) {
                            todayColumn(times: times, timezone: tz).frame(maxWidth: .infinity)
                            Divider()
                            tomorrowColumn(timezone: tz).frame(maxWidth: .infinity)
                        }
                        .id(ScrollAnchor.today)
                    } else {
                        todayColumn(times: times, timezone: tz).id(ScrollAnchor.today)
                        tomorrowColumn(timezone: tz).id(ScrollAnchor.tomorrow)
                    }
                    if settingsStore.showSunnahTimes, let nextFajr = tomorrowPrayerTimes?.fajr {
                        SunnahSection(
                            sunnahTimes: times.sunnahTimes(nextFajr: nextFajr),
                            formatter: PrayerTimes.timeFormatter(
                                for: tz,
                                use24Hour: settingsStore.use24HourTime,
                                language: LaunchLanguage.current
                            )
                        )
                        .padding(.horizontal, 12)
                        .padding(.bottom, 16)
                        .id(ScrollAnchor.sunnah)
                    }
                }
                .scrollTargetLayout()
                .background(GeometryReader { geo in
                    Color.clear.preference(key: PanelContentHeightKey.self, value: geo.size.height)
                })
            }
            .scrollPosition(id: $scrollAnchor)
        }

        func todayColumn(times: PrayerTimes, timezone tz: TimeZone) -> some View {
            VStack(alignment: .leading, spacing: 0) {
                sectionHeader("Today · \(currentDate.formattedGregorianDate(language: LaunchLanguage.current))")
                PrayerTimesTable(
                    prayerTimes: times,
                    timezone: tz,
                    dayOffset: 0,
                    expandedRowID: $expandedRowID,
                    now: currentDate
                )
                .padding(.horizontal, 12).padding(.bottom, 12)
            }
        }

        func tomorrowColumn(timezone tz: TimeZone) -> some View {
            VStack(alignment: .leading, spacing: 0) {
                let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: currentDate) ?? currentDate
                sectionHeader("Tomorrow · \(tomorrow.formattedGregorianDate(language: LaunchLanguage.current))")
                if let times = tomorrowPrayerTimes {
                    PrayerTimesTable(
                        prayerTimes: times,
                        timezone: tz,
                        dayOffset: 1,
                        expandedRowID: $expandedRowID,
                        now: currentDate
                    )
                    .padding(.horizontal, 12).padding(.bottom, 12)
                } else {
                    ProgressView().padding(.vertical, 20)
                }
            }
        }

        func sectionHeader(_ text: LocalizedStringKey) -> some View {
            Text(text)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 4)
        }
    }
#endif
