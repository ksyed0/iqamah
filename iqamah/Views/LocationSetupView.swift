import SwiftUI
import CoreLocation
import IqamahCore

struct LocationSetupView: View {
    @StateObject private var locationService = LocationService()
    @State private var database: CitiesDatabase?
    @State private var selectedCountry: Country?
    @State private var selectedCity: City?
    @State private var hasDetectedLocation = false
    @State private var showDetectedBadge = false // US-0026
    @State private var rawGPSCoordinate: CLLocationCoordinate2D? // ENH-001: raw GPS coordinate

    let onLocationConfirmed: (City) -> Void
    let onBack: (() -> Void)? // US-0027 — nil when used in first-run flow

    init(onLocationConfirmed: @escaping (City) -> Void, onBack: (() -> Void)? = nil) {
        self.onLocationConfirmed = onLocationConfirmed
        self.onBack = onBack
    }

    var body: some View {
        VStack(spacing: 0) {
            // ── Step indicator (US-0027) ────────────────────────────
            StepIndicator(current: 1, total: 2)
                .padding(.top, 28)
                .padding(.bottom, 4)

            // BUG-0028: Spacer above content centres it vertically — eliminates 200pt dead zone
            Spacer(minLength: 16)

            VStack(spacing: 20) {
                Text("Select Your Location")
                    .font(.title2)
                    .fontWeight(.semibold)

                Text("We'll use your location to calculate accurate prayer times.")
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .font(.subheadline)

                // ── GPS status (US-0026): primary card ──────────────
                if locationService.isLoading {
                    HStack(spacing: 8) {
                        ProgressView().controlSize(.small)
                        Text("Detecting location…")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: 340, minHeight: 56)
                    .background(locationCardBackground)
                } else if showDetectedBadge {
                    let locality = SettingsManager.shared.gpsLocality
                    let coord = rawGPSCoordinate
                    HStack(spacing: 12) {
                        Image(systemName: "location.fill")
                            .font(.title3)
                            .foregroundColor(.accentColor)
                            .frame(width: 28)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(locality.isEmpty ? "Location detected" : locality)
                                .font(.headline)
                            if let c = coord {
                                Text(String(format: "%.4f°%@, %.4f°%@",
                                            abs(c.latitude), c.latitude >= 0 ? "N" : "S",
                                            abs(c.longitude), c.longitude >= 0 ? "E" : "W"))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(maxWidth: 340)
                    .background(locationCardBackground)
                    .transition(.scale(scale: 0.8).combined(with: .opacity))
                } else if let error = locationService.locationError {
                    VStack(spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "location.slash")
                                .foregroundColor(.orange)
                            Text(error)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        Button("Try Again") { locationService.requestLocation() }
                            .font(.subheadline)
                    }
                    .padding(.vertical, 4)
                }

                // ── Country / City pickers: one grouped card ─────────
                if let database {
                    VStack(alignment: .leading, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Country").font(.subheadline.weight(.semibold))
                            Picker("Country", selection: $selectedCountry) {
                                Text("Select a country").tag(nil as Country?)
                                ForEach(database.countries.sorted { $0.name < $1.name }) { country in
                                    Text(country.displayName(language: LaunchLanguage.current)).tag(country as Country?)
                                }
                            }
                            .labelsHidden()
                            .frame(maxWidth: .infinity)
                        }

                        if selectedCountry != nil {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("City").font(.subheadline.weight(.semibold))
                                Picker("City", selection: $selectedCity) {
                                    Text("Select a city").tag(nil as City?)
                                    // BUG-0069: surface the GPS-detected (and CLGeocoder-refined)
                                    // city at the top of the picker so the user can confirm the
                                    // exact locality (e.g. "Airdrie") instead of a nearest-catalog
                                    // snap (e.g. "Calgary").
                                    if let gpsCity = SettingsManager.shared.gpsDetectedCity,
                                       gpsCity.countryCode == selectedCountry?.code {
                                        Label(
                                            "Current Location: \(gpsCity.name)",
                                            systemImage: "location.fill"
                                        )
                                        .tag(gpsCity as City?)
                                        Divider()
                                    }
                                    ForEach(database.cities(forCountryCode: selectedCountry?.code ?? "")) { city in
                                        Text(city.name).tag(city as City?)
                                    }
                                }
                                .labelsHidden()
                                .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .padding(14)
                    .frame(maxWidth: 340)
                    .background(locationCardBackground)
                }
            }
            .padding(.horizontal, 32)
            .padding(.top, 16)

            Spacer()

            // ── Navigation buttons ──────────────────────────────────
            HStack {
                if let onBack {
                    Button(action: onBack) {
                        Label("Back", systemImage: "chevron.left")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .keyboardShortcut(.escape, modifiers: [])
                }
                Spacer()
                Button(action: {
                    guard let city = selectedCity else { return }
                    // BUG-0069: if the user selected the "Current Location" row (which is
                    // the cached gpsDetectedCity), treat it as GPS source. Otherwise this
                    // is a manual selection from the catalog.
                    let isGPSChoice = hasDetectedLocation
                        && SettingsManager.shared.gpsDetectedCity?.name == city.name
                    if isGPSChoice, let coord = rawGPSCoordinate {
                        SettingsManager.shared.locationSource = "gps"
                        SettingsManager.shared.saveGPSCoordinates(coord)
                        // Use the geocoded timezone if available, else fall back to system.
                        let tz = SettingsManager.shared.gpsTimezone.isEmpty
                            ? TimeZone.current.identifier
                            : SettingsManager.shared.gpsTimezone
                        SettingsManager.shared.gpsTimezone = tz
                        let gpsCity = (try? City(
                            name: city.name,
                            countryCode: city.countryCode,
                            latitude: coord.latitude,
                            longitude: coord.longitude,
                            timezone: tz
                        )) ?? city
                        SettingsManager.shared.gpsDetectedCity = gpsCity
                        onLocationConfirmed(gpsCity)
                    } else {
                        // Manual catalog selection — clear GPS source.
                        SettingsManager.shared.locationSource = "manual"
                        onLocationConfirmed(city)
                    }
                }) {
                    Text("Continue")
                        .frame(minWidth: 100)
                }
                .buttonStyle(.borderedProminent)
                .tint(.appGold)
                .controlSize(.large)
                .disabled(selectedCity == nil)
                .keyboardShortcut(.defaultAction)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 28)
        }
        .frame(minWidth: 420, minHeight: 420)
        .onAppear {
            loadDatabase()
            locationService.requestLocation()
            // Simulator / denied permission can silently stall. After 15s synthesise a
            // "Location unavailable" error so the user can fall back to manual city selection.
            Task {
                try? await Task.sleep(for: .seconds(15))
                await MainActor.run {
                    guard locationService.isLoading else { return }
                    locationService.simulateTimeout()
                }
            }
        }
        .onChange(of: locationService.currentLocation) { _, newLocation in
            if let coordinate = newLocation, !hasDetectedLocation {
                detectClosestCity(to: coordinate)
            }
        }
        .onChange(of: selectedCountry) { oldValue, _ in
            if oldValue != nil {
                selectedCity = nil
                // Hide GPS badge when user manually changes country; treat as manual selection
                if hasDetectedLocation {
                    hasDetectedLocation = false
                    rawGPSCoordinate = nil
                    withAnimation { showDetectedBadge = false }
                }
            }
        }
    }

    /// Rounded card used for the GPS result and the pickers. Material adapts to light and dark;
    /// Liquid Glass on macOS 26+.
    @ViewBuilder private var locationCardBackground: some View {
        if #available(macOS 26.0, iOS 26.0, *) {
            Color.clear.glassEffect(.regular, in: .rect(cornerRadius: 12))
        } else {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(.regularMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.10), lineWidth: 0.5)
                )
        }
    }

    private func loadDatabase() {
        if case let .success(db) = CitiesLoader.shared.load() {
            database = db
        }
    }

    private func detectClosestCity(to coordinate: CLLocationCoordinate2D) {
        guard let database else { return }
        if let closestCity = database.closestCity(to: coordinate) {
            selectedCountry = database.country(forCode: closestCity.countryCode)
            hasDetectedLocation = true
            rawGPSCoordinate = coordinate // ENH-001: capture raw GPS coordinate

            // BUG-0069: seed gpsDetectedCity immediately so the picker's "Current Location"
            // row appears (initially with the catalog name + GPS coordinates). The geocoder
            // then refines it to the actual locality (e.g. "Airdrie" instead of "Calgary").
            let seededCity = (try? City(
                name: closestCity.name,
                countryCode: closestCity.countryCode,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude,
                timezone: TimeZone.current.identifier
            )) ?? closestCity
            SettingsManager.shared.gpsDetectedCity = seededCity

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                selectedCity = seededCity
                withAnimation(.spring(response: 0.4)) {
                    showDetectedBadge = true
                }
            }

            // BUG-0069: pre-resolve geocoder right after GPS so picker shows the
            // refined locality BEFORE the user taps Continue.
            reverseGeocodeAndUpdate(coordinate: coordinate)
        }
    }

    // ENH-001 Option B / BUG-0069: CLGeocoder refines locality and timezone asynchronously.
    // Now invoked BEFORE the user taps Continue so the "Current Location" picker entry
    // displays the refined locality name (e.g. "Airdrie") rather than the nearest catalog
    // city name (e.g. "Calgary").
    private func reverseGeocodeAndUpdate(coordinate: CLLocationCoordinate2D) {
        // Skip if same location as cache (within 5 km) — BUT only if we already have a
        // gpsDetectedCity from a prior run. On first detect we always want to refine.
        if let cached = SettingsManager.shared.cachedGPSCoordinate(),
           SettingsManager.shared.gpsDetectedCity != nil {
            let cachedLoc = CLLocation(latitude: cached.latitude, longitude: cached.longitude)
            let newLoc = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
            if cachedLoc.distance(from: newLoc) < 5000,
               !SettingsManager.shared.gpsLocality.isEmpty {
                return
            }
        }

        CLGeocoder().reverseGeocodeLocation(
            CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        ) { placemarks, error in
            guard error == nil, let placemark = placemarks?.first else {
                print("[BUG-0069] CLGeocoder failed: \(error?.localizedDescription ?? "unknown")")
                return
            }
            let locality = placemark.locality ?? placemark.name ?? SettingsManager.shared.gpsLocality
            let timezone = placemark.timeZone?.identifier ?? TimeZone.current.identifier
            let countryCode = placemark.isoCountryCode
                ?? SettingsManager.shared.gpsDetectedCity?.countryCode
                ?? SettingsManager.shared.loadCity()?.countryCode
                ?? "US"

            DispatchQueue.main.async {
                // Single source of truth for the locality/timezone fields.
                SettingsManager.shared.applyGeocodingRefinement(
                    locality: locality,
                    timezoneIdentifier: timezone
                )
                // BUG-0069: update the cached GPS city with the refined locality so the
                // picker's "Current Location" row reflects the geocoder result.
                if let refined = try? City(
                    name: locality,
                    countryCode: countryCode,
                    latitude: coordinate.latitude,
                    longitude: coordinate.longitude,
                    timezone: timezone
                ) {
                    SettingsManager.shared.gpsDetectedCity = refined
                    // If the user hasn't manually overridden their selection, update
                    // the picker selection to the refined city as well.
                    if hasDetectedLocation {
                        selectedCity = refined
                    }
                }
            }
        }
    }
}
