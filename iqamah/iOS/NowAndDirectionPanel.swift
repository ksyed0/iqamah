#if os(iOS)
    import SwiftUI

    /// Panel 2 of the two-panel Times layout (spec §6.7): the existing `PrayerHeroCard`
    /// (countdown, Fasting banner, moon, Hijri date, Hilal Watch) above the Qibla compass and bearing.
    ///
    /// Owns one heading observer (started on appear, stopped on disappear) so the compass tracks
    /// physical Mecca like the Qiblah tab does. The compass is pinned left-to-right so N/E/S/W never
    /// mirror under RTL, and carries its own identifier (`panelQiblaCompass`): `qiblahCompass` stays
    /// unique to the full-screen Qiblah tab.
    struct NowAndDirectionPanel: View {
        let heroCard: PrayerHeroCard
        let latitude: Double
        let longitude: Double
        let cityName: String

        @StateObject private var headingObserver = QiblahHeadingObserver()

        static let compassIdentifier = "panelQiblaCompass"
        static let bearingIdentifier = "panelQiblaBearing"

        private var hasValidLocation: Bool { QiblaBearing.isValid(latitude: latitude, longitude: longitude) }
        private var bearing: Double { QiblaBearing.degrees(latitude: latitude, longitude: longitude) }

        var body: some View {
            VStack(spacing: 0) {
                heroCard
                if hasValidLocation {
                    directionSection
                } else {
                    Spacer(minLength: 0)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .onAppear { headingObserver.start() }
            .onDisappear { headingObserver.stop() }
        }

        private var directionSection: some View {
            VStack(spacing: 6) {
                VStack(spacing: 2) {
                    Text(String(format: "%.1f° %@", bearing, QiblaBearing.cardinalLabel(for: bearing)))
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier(Self.bearingIdentifier)
                    if !cityName.isEmpty {
                        Text("from \(cityName)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .padding(.top, 10)

                GeometryReader { geo in
                    let diameter = max(80, min(geo.size.width, geo.size.height) * 0.9)
                    QiblahCompassView(diameter: diameter, bearing: bearing)
                        .rotationEffect(.degrees(-(headingObserver.currentHeading ?? 0)))
                        .animation(.easeInOut(duration: 0.12), value: headingObserver.currentHeading)
                        .environment(\.layoutDirection, .leftToRight)
                        .accessibilityIdentifier(Self.compassIdentifier)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .frame(minHeight: 120)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
        }
    }
#endif
