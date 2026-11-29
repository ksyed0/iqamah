import IqamahCore
import MapKit
import SwiftUI

@MainActor
struct HilalWatchView: View {
    @State private var selectedEvening: Evening = .d29
    @State private var selectedCriterion: HilalCriterionPicker.CriterionChoice = .odeh
    @State private var grid: ContiguousArray<Int8> = ContiguousArray(repeating: 1, count: HilalCalculator.cellCount)
    @State private var localCard: LocalSightingValues?
    @State private var isLoading = false
    @State private var showAbout = false
    @State private var showShareSheet = false
    @State private var newMoonDate: Date = Date()

    @EnvironmentObject private var settings: SettingsManager

    private var cityName: String { settings.activeCityName }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.regularMaterial)

            Divider()

            // Map
            ZStack {
                HilalMapView(grid: grid)
                    .ignoresSafeArea()

                if isLoading {
                    ProgressView("Computing…")
                        .padding()
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 8))
                }

                // Local card overlay (bottom-left)
                if let card = localCard {
                    VStack {
                        Spacer()
                        HStack {
                            LocalSightingCardView(values: card, criterionName: selectedCriterion.criterion.name)
                                .frame(maxWidth: 280)
                            Spacer()
                        }
                        .padding()
                    }
                }

                // About card peek-through
                if showAbout {
                    AboutHilalWatchCard(isPresented: $showAbout)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .task { await loadGrid() }
        .onChange(of: selectedEvening) { _, _ in Task { await loadGrid() } }
        .onChange(of: selectedCriterion) { _, _ in Task { await loadGrid() } }
        .sheet(isPresented: $showShareSheet) {
            HilalShareSheet(
                grid: grid,
                monthLabel: monthLabel,
                criterionName: selectedCriterion.criterion.name
            )
        }
    }

    // MARK: - Header

    private func pickerLabel(_ text: String) -> some View {
        Text(text)
            .textCase(.uppercase) // environment locale: Turkish/Azerbaijani i -> İ (ENH-0019 review)
            .font(.system(size: 9, weight: .semibold))
            .foregroundStyle(.secondary)
            .tracking(0.5)
    }

    private var header: some View {
        HStack(spacing: 16) {
            // Title block
            VStack(alignment: .leading, spacing: 3) {
                Text("Hilal Watch")
                    .font(.system(size: 24, weight: .semibold))
                Text(monthLabel)
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            // Evening picker — label above buttons
            VStack(spacing: 4) {
                pickerLabel(L10n.string("hilal.picker.evening", language: LaunchLanguage.current, bundle: .main,
                                        comment: "Hilal Watch header: small label above the 29th/30th evening picker. Shown uppercased."))
                Picker("", selection: $selectedEvening) {
                    Text("29th").tag(Evening.d29)
                    Text("30th").tag(Evening.d30)
                }
                .pickerStyle(.segmented)
                .frame(width: 120)
            }

            // Criterion picker — label above buttons
            VStack(spacing: 4) {
                pickerLabel(L10n.string("hilal.picker.criterion", language: LaunchLanguage.current, bundle: .main,
                                        comment: "Hilal Watch header: small label above the visibility-criterion picker. Shown uppercased."))
                HilalCriterionPicker(selectedCriterion: $selectedCriterion)
            }

            // Action buttons
            HStack(spacing: 10) {
                Button {
                    showShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 14))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Share Hilal Map")

                Button {
                    withAnimation { showAbout.toggle() }
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 14))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("About Hilal Watch")
            }
        }
    }

    private var monthLabel: String {
        let formatter = DateFormatter()
        // i18n Task 15d: "March 2026" in the current locale (as base) for English, the launch language otherwise.
        DisplayLocale.configureDate(formatter, englishFormat: "MMMM yyyy", template: "MMMMyyyy",
                                    language: LaunchLanguage.current)
        let format = L10n.string("hilal.monthLabel", language: LaunchLanguage.current, bundle: .main,
                                 comment: "Hilal Watch header subtitle: %@ is the Gregorian month and year of the new moon, e.g. 'March 2026 — Confirms start of next Hijri month'.")
        return String(format: format, formatter.string(from: newMoonDate))
    }

    // MARK: - Grid loading

    private func loadGrid() async {
        isLoading = true
        defer { isLoading = false }

        // Find previous new moon relative to today
        let previousNewMoon = NewMoon.previous(before: Date())
        newMoonDate = previousNewMoon
        let jd = previousNewMoon.julianDay

        let req = HilalGridRequest(
            newMoonJD: jd,
            evening: selectedEvening,
            criterion: selectedCriterion.criterion
        )
        grid = await HilalCalculator.shared.computeGrid(req)

        // Compute local card if location is available
        if let coord = settings.activeCoordinate {
            let date = Date.fromJulianDay(jd + (selectedEvening == .d29 ? 1 : 2))
            localCard = HilalCalculator.shared.computeLocalCard(
                date: date,
                latitude: coord.latitude,
                longitude: coord.longitude,
                criterion: selectedCriterion.criterion
            )
        }
    }
}
