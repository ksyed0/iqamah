// swiftlint:disable file_length
import SwiftUI
#if os(macOS)
    import ServiceManagement
#endif
import CoreLocation
import IqamahCore

/// Settings tabs on macOS. Titles are the existing section titles.
private enum SettingsTab: CaseIterable {
    case location, calculation, display, fasting, hilal

    var title: LocalizedStringKey {
        switch self {
        case .location: "Location"
        case .calculation: "Calculation"
        case .display: "Display"
        case .fasting: "Fasting Mode"
        case .hilal: "Hilal Watch"
        }
    }
}

// Non-destructive settings sheet (US-0020).
// All changes are held in local draft state until the user taps Save.
// Cancel discards without touching UserDefaults or prayer adjustments.
// swiftlint:disable:next type_body_length
struct SettingsSheetView: View {
    // MARK: - Inputs

    let currentCity: City
    let currentMethod: CalculationMethod
    let currentAsrMethod: AsrJuristicMethod

    // MARK: - Callbacks

    let onSave: (City, CalculationMethod, AsrJuristicMethod) -> Void
    let onCancel: () -> Void

    // MARK: - Draft state

    @State private var database: CitiesDatabase?
    @State private var selectedCountry: Country?
    @State private var selectedCity: City?
    @State private var selectedMethod: CalculationMethod
    @State private var selectedAsrMethod: AsrJuristicMethod
    @State private var use24Hour: Bool
    @State private var selectedAppearance: AppAppearance
    /// Draft in-app language (i18n Task 10); committed on Save, applies after restart.
    @State private var selectedLanguage: String
    /// The draft's seed. Save writes `appLanguage` only when the user moved the picker away from
    /// it, so a stale draft (long-lived iOS tab after a KVS change, or a "system" seed for an
    /// unoffered stored code) never overwrites the synced preference.
    @State private var languageAtOpen: String
    // Scale is applied live; originalUiScale lets Cancel restore it
    private let originalUiScale = SettingsManager.shared.uiScale
    @ObservedObject private var settings = SettingsManager.shared
    #if os(macOS)
        @State private var launchAtLogin = false
        @State private var loginItemError: String?
        @State private var loginItemInfo: String?
    #endif
    @State private var isDetectingLocation = false
    /// Transient highlight pulse on the Detect button when the user arrives
    /// from the v1.6 legacy GPS re-detect alert (ENH-001 finish-up).
    @State private var highlightReDetect = false
    @StateObject private var locationService = LocationService()
    @State private var detectedLocationInfo: String? = nil // inline result text

    // US-0031: track whether the user has manually changed the method
    @State private var userOverrodeMethod = false
    /// macOS tab selection (the iOS form is one scroll).
    @State private var selectedTab: SettingsTab = .location
    @State private var recommendationLabel: String? = nil

    // MARK: - Derived

    private var cities: [City] {
        guard let db = database, let country = selectedCountry else { return [] }
        return db.cities(forCountryCode: country.code)
    }

    private var canSave: Bool { selectedCity != nil }

    // MARK: - Init

    init(
        currentCity: City,
        currentMethod: CalculationMethod,
        currentAsrMethod: AsrJuristicMethod,
        onSave: @escaping (City, CalculationMethod, AsrJuristicMethod) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.currentCity = currentCity
        self.currentMethod = currentMethod
        self.currentAsrMethod = currentAsrMethod
        self.onSave = onSave
        self.onCancel = onCancel
        _selectedMethod = State(initialValue: currentMethod)
        _selectedAsrMethod = State(initialValue: currentAsrMethod)
        _use24Hour = State(initialValue: SettingsManager.shared.use24HourTime)
        _selectedAppearance = State(initialValue: SettingsManager.shared.appearance)
        let stored = SettingsManager.shared.appLanguage
        let offered = LanguagePickerView.productionOptions.contains { $0.code == stored }
        let seed = offered ? stored : LanguageOption.systemCode
        _selectedLanguage = State(initialValue: seed)
        _languageAtOpen = State(initialValue: seed)
    }

    // MARK: - Body

    // Each section extracted so the type-checker handles them independently
    @ViewBuilder private var locationSection: some View {
        // GPS detect button — fixed layout so it never changes height
        HStack(spacing: 8) {
            Button(action: detectLocation) {
                HStack(spacing: 6) {
                    Image(systemName: "location.fill")
                    Text("Detect my location")
                }
            }
            .disabled(isDetectingLocation)
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.appGold, lineWidth: highlightReDetect ? 2 : 0)
                    .padding(-4)
                    .opacity(highlightReDetect ? 1 : 0)
                    .animation(.easeOut(duration: 0.4), value: highlightReDetect)
            )
            .onReceive(NotificationCenter.default.publisher(for: .openSettingsForReDetect)) { _ in
                // Pulse the gold ring for 2s to draw the user's eye after the
                // legacy GPS re-detect alert routed them here.
                highlightReDetect = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    highlightReDetect = false
                }
            }

            if isDetectingLocation {
                ProgressView().controlSize(.small)
            }
        }

        // Inline result shown after detection
        if let info = detectedLocationInfo {
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text(info)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }

        if let db = database {
            Picker("Country", selection: $selectedCountry) {
                Text("Select a country").tag(nil as Country?)
                ForEach(db.countries.sorted { $0.name < $1.name }) { c in
                    Text(c.displayName(language: LaunchLanguage.current)).tag(c as Country?)
                }
            }
            .accessibilityIdentifier("settingsCountryPicker")
            if selectedCountry != nil {
                Picker("City", selection: $selectedCity) {
                    Text("Select a city").tag(nil as City?)
                    // BUG-0069: surface the GPS-detected (geocoded) city at the top of
                    // the picker so users can always pick their actual locality even when
                    // it doesn't exist in cities.json.
                    if let gpsCity = SettingsManager.shared.gpsDetectedCity,
                       gpsCity.countryCode == selectedCountry?.code {
                        Label("Current Location: \(gpsCity.name)", systemImage: "location.fill")
                            .tag(gpsCity as City?)
                        Divider()
                    }
                    ForEach(cities) { city in
                        Text(city.name).tag(city as City?)
                    }
                }
            }
        } else {
            ProgressView("Loading cities…")
        }

        // BUG-0069: opt-in auto-detect toggle (extracted to AutoDetectMoveToggle).
        AutoDetectMoveToggle(settings: settings)
    }

    private func detectLocation() {
        detectedLocationInfo = nil
        isDetectingLocation = true
        Task {
            do {
                let coordinate = try await locationService.requestLocationAsync()
                let lat = coordinate.latitude
                let lon = coordinate.longitude
                await MainActor.run {
                    SettingsManager.shared.locationSource = "gps"
                    SettingsManager.shared.saveGPSCoordinates(coordinate)
                    SettingsManager.shared.gpsTimezone = TimeZone.current.identifier
                    var detectedCityName = "Unknown"
                    var countryCode = "CA"
                    if let db = database, let nearestCity = db.closestCity(to: coordinate) {
                        detectedCityName = nearestCity.name
                        countryCode = nearestCity.countryCode
                        selectedCountry = db.country(forCode: nearestCity.countryCode)
                        if !userOverrodeMethod {
                            selectedMethod = CalculationMethod.suggested(forCountryCode: nearestCity.countryCode)
                            recommendationLabel = CalculationMethod.recommendationLabel(
                                forCountryCode: nearestCity.countryCode,
                                language: LaunchLanguage.current
                            )
                        }
                    }
                    // Create and cache GPS city so it appears in the dropdown
                    let gpsCity = try? City(name: detectedCityName, countryCode: countryCode,
                                            latitude: lat, longitude: lon,
                                            timezone: TimeZone.current.identifier)
                    SettingsManager.shared.gpsDetectedCity = gpsCity
                    selectedCity = gpsCity
                    let latStr = String(format: "%.4f°%@", abs(lat), lat >= 0 ? "N" : "S")
                    let lonStr = String(format: "%.4f°%@", abs(lon), lon >= 0 ? "E" : "W")
                    detectedLocationInfo = "📍 \(detectedCityName) — \(latStr), \(lonStr)"
                    isDetectingLocation = false
                }
                // ENH-001 Option B: CLGeocoder refines locality name
                CLGeocoder().reverseGeocodeLocation(
                    CLLocation(latitude: lat, longitude: lon)
                ) { placemarks, _ in
                    guard let placemark = placemarks?.first else { return }
                    let locality = placemark.locality ?? placemark.name
                    let tz = placemark.timeZone?.identifier ?? TimeZone.current.identifier
                    DispatchQueue.main.async {
                        let finalName = locality ?? SettingsManager.shared.gpsLocality
                        if let locality {
                            SettingsManager.shared.gpsLocality = locality
                        }
                        SettingsManager.shared.gpsTimezone = tz
                        // Update GPS city cache with refined name and timezone
                        if let db = database,
                           let nearest = db.closestCity(to: CLLocationCoordinate2D(latitude: lat, longitude: lon)),
                           let refined = try? City(name: finalName, countryCode: nearest.countryCode,
                                                   latitude: lat, longitude: lon, timezone: tz) {
                            SettingsManager.shared.gpsDetectedCity = refined
                            selectedCity = refined
                        }
                        let latStr = String(format: "%.4f°%@", abs(lat), lat >= 0 ? "N" : "S")
                        let lonStr = String(format: "%.4f°%@", abs(lon), lon >= 0 ? "E" : "W")
                        detectedLocationInfo = "📍 \(finalName) — \(latStr), \(lonStr)"
                    }
                }
            } catch {
                await MainActor.run {
                    isDetectingLocation = false
                    detectedLocationInfo = L10n.string(
                        "settings.location.unavailable", language: LaunchLanguage.current, bundle: .main,
                        comment: "Settings > Location: inline status after GPS detection failed; the user should pick a city from the list."
                    )
                }
            }
        }
    }

    @ViewBuilder private var calculationSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            Picker("Method", selection: $selectedMethod) {
                ForEach(CalculationMethod.allCases) { method in
                    Text(method.displayName(language: LaunchLanguage.current)).tag(method)
                }
            }
            .onChange(of: selectedMethod) { _, _ in userOverrodeMethod = true }
            if let label = recommendationLabel, !userOverrodeMethod {
                Text(label).font(.caption).foregroundStyle(Color.accentColor)
            }
        }
        Picker("Asr Calculation", selection: $selectedAsrMethod) {
            ForEach(AsrJuristicMethod.allCases) { method in
                Text(method.displayName(language: LaunchLanguage.current)).tag(method)
            }
        }
        #if os(macOS)
        .pickerStyle(.radioGroup)
        #else
        .pickerStyle(.segmented)
        #endif
    }

    @ViewBuilder private var displaySection: some View {
        Toggle(isOn: $use24Hour) {
            VStack(alignment: .leading, spacing: 2) {
                Text("24-Hour Time")
                Text(use24Hour ? "e.g. 13:30" : "e.g. 1:30 PM")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .toggleStyle(.switch)
        Toggle(isOn: $settings.showSunnahTimes) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Show Sunnah Times")
                Text("Tahajjud and Duha prayer windows")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .toggleStyle(.switch)
        #if os(macOS)
            Toggle(isOn: $launchAtLogin) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Launch at Login")
                    Text("Start Iqamah automatically when you log in")
                        .font(.caption).foregroundStyle(.secondary)
                }
            }
            .toggleStyle(.switch)
            .onChange(of: launchAtLogin) { _, enabled in
                handleLaunchAtLoginChange(enabled: enabled)
            }
        #endif
        Picker("Appearance", selection: $selectedAppearance) {
            ForEach(AppAppearance.allCases, id: \.self) { mode in
                Text(mode.displayName(language: LaunchLanguage.current)).tag(mode)
            }
        }
        .pickerStyle(.segmented)
        displaySizeRow
    }

    private var displaySizeRow: some View {
        HStack {
            Text("Display Size")
            Spacer()
            Button {
                if settings.uiScale > SettingsManager.uiScaleMin {
                    settings.uiScale = (settings.uiScale - SettingsManager.uiScaleStep).rounded(toPlaces: 1)
                }
            } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(settings.uiScale > SettingsManager.uiScaleMin ? Color.accentColor : .secondary)
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)
            .disabled(settings.uiScale <= SettingsManager.uiScaleMin)
            .accessibilityLabel("Decrease display size")
            Text("\(Int(settings.uiScale * 100))%")
                .font(.body.monospacedDigit()).frame(minWidth: 42, alignment: .center)
                .accessibilityLabel("Display size \(Int(settings.uiScale * 100)) percent")
            Button {
                if settings.uiScale < SettingsManager.uiScaleMax {
                    settings.uiScale = (settings.uiScale + SettingsManager.uiScaleStep).rounded(toPlaces: 1)
                }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(settings.uiScale < SettingsManager.uiScaleMax ? Color.accentColor : .secondary)
                    .symbolRenderingMode(.hierarchical)
            }
            .buttonStyle(.plain)
            .disabled(settings.uiScale >= SettingsManager.uiScaleMax)
            .accessibilityLabel("Increase display size")
            if settings.uiScale != 1.0 {
                Button("Reset") { settings.uiScale = 1.0 }
                    .font(.caption).buttonStyle(.plain).foregroundStyle(.secondary)
                    .accessibilityLabel("Reset display size to default")
            }
        }
    }

    // Calculated prayer times using current draft city/method/asr
    private var previewTimes: PrayerTimes? {
        guard let city = selectedCity,
              let tz = TimeZone(identifier: city.timezone)
        else { return nil }
        return try? PrayerCalculator(
            coordinate: city.coordinate,
            timezone: tz,
            method: selectedMethod,
            asrMethod: selectedAsrMethod
        ).calculate(for: Date())
    }

    @ViewBuilder private var adjustmentsSection: some View {
        HStack(spacing: 0) {
            Text("Prayer").frame(maxWidth: .infinity, alignment: .leading)
            Text("Calc'd").frame(width: 66, alignment: .trailing)
            Text("Adj").frame(width: 86, alignment: .center)
            Text("Final").frame(width: 66, alignment: .trailing)
        }
        .font(.caption)
        .foregroundStyle(.secondary)

        ForEach(PrayerID.obligatory, id: \.self) { prayerID in
            let fmt = selectedCity.flatMap { TimeZone(identifier: $0.timezone) }
                .map { PrayerTimes.timeFormatter(for: $0, use24Hour: use24Hour, language: LaunchLanguage.current) }
            let baseTime: Date? = previewTimes?.time(for: prayerID)
            SettingsAdjustmentRow(prayerID: prayerID, baseTime: baseTime, formatter: fmt)
        }
    }

    /// macOS shows one tab at a time; iOS (`nil`) keeps the single long form.
    private func settingsForm(tab: SettingsTab?) -> some View {
        Form {
            if tab == nil || tab == .location {
                Section { locationSection } header: { Label("Location", systemImage: "location.fill") }
            }
            if tab == nil || tab == .calculation {
                Section { calculationSection } header: {
                    Label("Calculation", systemImage: "function").accessibilityIdentifier("settingsCalculationHeader")
                }
            }
            if tab == nil || tab == .display {
                Section { displaySection } header: { Label("Display", systemImage: "display") }
                Section {
                    LanguageSettingsSection(selection: $selectedLanguage, settings: settings)
                } header: {
                    Label(L10n.string("settings.language.title", language: LaunchLanguage.current, bundle: L10n.coreBundle,
                                      comment: "Settings: label of the in-app language picker."),
                          systemImage: "globe")
                }
            }
            if tab == nil || tab == .fasting {
                FastingModeSection(settings: SettingsManager.shared)
            }
            if tab == nil || tab == .hilal {
                Section { HilalWatchSettingsSection() } header: { Label("Hilal Watch", systemImage: "moon.haze.fill") }
            }
            // Last on iOS (the original order); directly after Calculation on the Mac tab.
            if tab == nil || tab == .calculation {
                Section {
                    adjustmentsSection
                } header: {
                    Label("Adjustments", systemImage: "timer")
                } footer: {
                    HStack {
                        Button("Reset all adjustments") {
                            SettingsManager.shared.resetAdjustments()
                        }
                        .foregroundStyle(.red)
                        .font(.footnote)
                        Spacer()
                        Text("Calc'd → adj → Final")
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    var body: some View {
        #if os(iOS)
            // On iOS the Form is its own scroll container. Wrapping it in a ScrollView collapses
            // it to zero height. Render the Form directly as the navigation content instead.
            settingsForm(tab: nil)
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") { save() }
                            .disabled(!canSave)
                            .bold()
                    }
                }
                .onAppear { loadInitialState() }
                .onChange(of: selectedCountry) { _, newCountry in
                    guard let country = newCountry else { return }
                    if selectedCity?.countryCode != country.code {
                        selectedCity = nil
                    }
                    if !userOverrodeMethod {
                        selectedMethod = CalculationMethod.suggested(forCountryCode: country.code)
                    }
                    recommendationLabel = CalculationMethod.recommendationLabel(
                        forCountryCode: country.code,
                        language: LaunchLanguage.current
                    )
                }
        #else
            VStack(alignment: .leading, spacing: 0) {
                // ── Header ──────────────────────────────────────────────
                HStack {
                    Text("Settings")
                        .font(.title3.bold())
                    Spacer()
                }
                .padding(.horizontal, 28)
                .padding(.top, 28)
                .padding(.bottom, 20)

                // Tabs reuse the existing section titles, so no new strings need translating.
                Picker("", selection: $selectedTab) {
                    ForEach(SettingsTab.allCases, id: \.self) { tab in
                        Text(tab.title).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .controlSize(.small)
                .padding(.horizontal, 28)
                .padding(.bottom, 8)

                ScrollView {
                    settingsForm(tab: selectedTab)
                }

                // ── Action buttons ───────────────────────────────────────
                HStack(spacing: 12) {
                    Button("Cancel") {
                        SettingsManager.shared.uiScale = originalUiScale
                        onCancel()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .keyboardShortcut(.escape, modifiers: [])
                    // XCUITest identifier (AC-0324, US-0066)
                    .accessibilityIdentifier("settingsCancelButton")

                    Spacer()

                    Button("Save") { save() }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.large)
                        .disabled(!canSave)
                        .keyboardShortcut(.return, modifiers: [])
                }
                .padding(.horizontal, 28)
                .padding(.vertical, 20)
            }
            .frame(width: 580, height: min((NSScreen.main?.visibleFrame.height ?? 900) - 80, 680))
            .background {
                Rectangle().fill(.regularMaterial)
            }
            .onAppear { loadInitialState() }
            .onChange(of: selectedCountry) { _, newCountry in
                guard let country = newCountry else { return }
                // Reset city when country changes
                if selectedCity?.countryCode != country.code {
                    selectedCity = nil
                }
                // US-0031: suggest method for new country (only if user hasn't overridden)
                if !userOverrodeMethod {
                    selectedMethod = CalculationMethod.suggested(forCountryCode: country.code)
                }
                recommendationLabel = CalculationMethod.recommendationLabel(forCountryCode: country.code, language: LaunchLanguage.current)
            }
            .modifier(LaunchAtLoginAlerts(
                error: $loginItemError,
                info: $loginItemInfo
            ))
        #endif
    }
}

// MARK: - SettingsSheetView helpers (extracted to stay within type body length limit)

private extension SettingsSheetView {
    func loadInitialState() {
        #if os(macOS)
            launchAtLogin = SMAppService.mainApp.status == .enabled
        #endif

        // Load cities database
        if case let .success(db) = CitiesLoader.shared.load() {
            database = db
            selectedCountry = db.country(forCode: currentCity.countryCode)
            // If the current city is the GPS-detected city, restore it
            if SettingsManager.shared.locationSource == "gps",
               let gpsCity = SettingsManager.shared.gpsDetectedCity,
               gpsCity.countryCode == currentCity.countryCode {
                selectedCity = gpsCity
            } else {
                // Picker tags are catalog values; a city whose coordinates differ slightly from the
                // catalog entry would match no tag and show blank, so prefer the catalog's copy.
                selectedCity = db.cities(forCountryCode: currentCity.countryCode)
                    .first { $0.name == currentCity.name } ?? currentCity
            }
        }
        // Restore GPS detection info banner if present
        if SettingsManager.shared.locationSource == "gps",
           !SettingsManager.shared.gpsLocality.isEmpty,
           let coord = SettingsManager.shared.cachedGPSCoordinate() {
            let lat = coord.latitude, lon = coord.longitude
            let latStr = String(format: "%.4f°%@", abs(lat), lat >= 0 ? "N" : "S")
            let lonStr = String(format: "%.4f°%@", abs(lon), lon >= 0 ? "E" : "W")
            detectedLocationInfo = "📍 \(SettingsManager.shared.gpsLocality) — \(latStr), \(lonStr)"
        }
        // Set recommendation label for current country (without treating it as override)
        recommendationLabel = CalculationMethod.recommendationLabel(
            forCountryCode: currentCity.countryCode,
            language: LaunchLanguage.current
        )
        // If the current method matches the suggestion, don't mark as overridden
        let suggested = CalculationMethod.suggested(forCountryCode: currentCity.countryCode)
        userOverrodeMethod = (currentMethod != suggested)
    }

    #if os(macOS)
        func handleLaunchAtLoginChange(enabled: Bool) {
            do {
                if enabled {
                    try SMAppService.mainApp.register()
                    // Re-read status: .requiresApproval is a success state
                    // awaiting user confirmation in System Settings → Login Items.
                    if SMAppService.mainApp.status == .requiresApproval {
                        loginItemInfo = L10n.string(
                            "settings.launchAtLogin.approvalInfo", language: LaunchLanguage.current,
                            bundle: .main,
                            comment: "macOS Settings > Launch at Login: alert message when macOS needs the user to approve the login item. Keep the System Settings path as macOS names it."
                        )
                    }
                    // Leave toggle ON regardless of approval state.
                } else {
                    try SMAppService.mainApp.unregister()
                }
            } catch {
                print("SMAppService register failed: \(error)")
                let format = L10n.string(
                    "settings.launchAtLogin.error", language: LaunchLanguage.current, bundle: .main,
                    comment: "macOS Settings > Launch at Login: alert message when registering the login item failed; %@ is the system error description."
                )
                loginItemError = String(format: format, error.localizedDescription)
                launchAtLogin = !enabled
            }
        }
    #endif

    func save() {
        guard let city = selectedCity else { return }
        // Only when changed: writing the default would make the 24-hour setting "explicit"
        // (`explicitUse24HourTime`) and override the system hour cycle in an explicit language.
        if use24Hour != SettingsManager.shared.use24HourTime {
            SettingsManager.shared.use24HourTime = use24Hour
        }
        SettingsManager.shared.appearance = selectedAppearance
        let languageChanged = selectedLanguage != languageAtOpen
        if languageChanged {
            // Posts .settingsDidChange: notifications reschedule now, widgets reload; the UI keeps
            // its launch language until restart (LaunchLanguage).
            SettingsManager.shared.appLanguage = selectedLanguage
            languageAtOpen = selectedLanguage
        }
        onSave(city, selectedMethod, selectedAsrMethod)
        #if os(macOS)
            if languageChanged, selectedLanguage != LaunchLanguage.current {
                // After the sheet is dismissed, so the alert is not tied to a closing window.
                DispatchQueue.main.async { LanguageRestartPrompt.present() }
            }
        #endif
    }
}

// MARK: - Launch at Login alerts modifier (macOS)

#if os(macOS)
    private struct LaunchAtLoginAlerts: ViewModifier {
        @Binding var error: String?
        @Binding var info: String?

        private func presentation(_ value: Binding<String?>) -> Binding<Bool> {
            Binding(get: { value.wrappedValue != nil }, set: {
                if !$0 {
                    value.wrappedValue = nil
                }
            })
        }

        func body(content: Content) -> some View {
            content
                .alert("Launch at Login", isPresented: presentation($error), presenting: error) { _ in
                    Button("OK", role: .cancel) { error = nil }
                } message: { msg in Text(msg) }
                .alert("Approve in Login Items", isPresented: presentation($info), presenting: info) { _ in
                    Button("OK", role: .cancel) { info = nil }
                } message: { msg in Text(msg) }
        }
    }
#endif

// MARK: - Hilal Watch settings (extracted to keep SettingsSheetView under line limit)

private struct HilalWatchSettingsSection: View {
    @ObservedObject private var settings = SettingsManager.shared

    var body: some View {
        Picker("Hijri Calendar", selection: $settings.hijriCalendarIdentifier) {
            Text("Umm Al-Qura").tag("islamic-umalqura")
            Text("Civil").tag("islamic-civil")
            Text("Tabular").tag("islamic-tbla")
        }

        Stepper(
            "Hijri day offset: \(settings.hijriDayOffset > 0 ? "+" : "")\(settings.hijriDayOffset)",
            value: $settings.hijriDayOffset,
            in: -2 ... 2
        )

        Toggle("Notify me on Hilal Watch evening", isOn: $settings.hilalNotificationEnabled)
            .help("Receive a notification ~30 min before sunset on the 29th of the Hijri month")

        Toggle("Live Activity (Dynamic Island)", isOn: $settings.liveActivityEnabled)
            .help("Shows prayer countdown in Dynamic Island and on the lock screen all day")
    }
}

// MARK: - Adjustment row (extracted to keep SettingsSheetView under line limit)

private struct SettingsAdjustmentRow: View {
    let prayerID: PrayerID
    let baseTime: Date?
    let formatter: DateFormatter?

    @ObservedObject private var settings = SettingsManager.shared

    /// Localised display text in the app language.
    private var prayerName: String { prayerID.displayName(language: LaunchLanguage.current) }

    /// `prayerAdjustments` is keyed by `storageKey` (persisted format).
    private var current: Int { settings.prayerAdjustments[prayerID.storageKey] ?? 0 }

    private var finalTime: Date? {
        baseTime.flatMap { Calendar.current.date(byAdding: .minute, value: current, to: $0) }
    }

    var body: some View {
        HStack(spacing: 0) {
            Text(prayerName)
                .frame(maxWidth: .infinity, alignment: .leading)

            Group {
                if let fmt = formatter, let base = baseTime {
                    Text(fmt.string(from: base)).foregroundStyle(.secondary)
                } else {
                    Text("—").foregroundStyle(.tertiary)
                }
            }
            .font(.caption.monospacedDigit())
            .frame(width: 66, alignment: .trailing)

            HStack(spacing: 4) {
                Button { SettingsManager.shared.setAdjustment(current - 1, for: prayerID) } label: {
                    Image(systemName: "minus.circle.fill").symbolRenderingMode(.hierarchical)
                        .foregroundStyle(current > -60 ? Color.accentColor : .secondary)
                }
                .buttonStyle(.plain).disabled(current <= -60)
                .accessibilityLabel("Decrease \(prayerName) adjustment")

                Text(current == 0 ? "±0" : (current > 0 ? "+\(current)" : "\(current)"))
                    .font(.body.monospacedDigit())
                    .foregroundStyle(current == 0 ? AnyShapeStyle(.secondary) : AnyShapeStyle(Color.orange))
                    .frame(width: 32, alignment: .center)
                    .accessibilityLabel("\(prayerName) adjustment: \(current) minutes")

                Button { SettingsManager.shared.setAdjustment(current + 1, for: prayerID) } label: {
                    Image(systemName: "plus.circle.fill").symbolRenderingMode(.hierarchical)
                        .foregroundStyle(current < 60 ? Color.accentColor : .secondary)
                }
                .buttonStyle(.plain).disabled(current >= 60)
                .accessibilityLabel("Increase \(prayerName) adjustment")
            }
            .frame(width: 86, alignment: .center)

            Group {
                if let fmt = formatter, let adjusted = finalTime {
                    Text(fmt.string(from: adjusted))
                        .foregroundStyle(current != 0 ? AnyShapeStyle(Color.appGold) : AnyShapeStyle(Color.primary))
                        .fontWeight(current != 0 ? .semibold : .regular)
                } else {
                    Text("—").foregroundStyle(.tertiary)
                }
            }
            .font(.callout.monospacedDigit())
            .frame(width: 66, alignment: .trailing)
        }
    }
}
