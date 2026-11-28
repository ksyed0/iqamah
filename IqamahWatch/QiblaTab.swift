import CoreLocation
import IqamahCore
import SwiftUI

struct QiblaTab: View {
    @EnvironmentObject private var settings: SettingsManager
    @StateObject private var headingObserver = HeadingObserver()

    private let gold = Color(red: 1.0, green: 0.839, blue: 0.039)

    var body: some View {
        VStack(spacing: 8) {
            if let coord = settings.activeCoordinate {
                let bearing = qiblaBearing(from: coord)
                let distance = distanceToMakkahKm(from: coord)

                ZStack {
                    Circle()
                        .strokeBorder(Color.secondary.opacity(0.2), lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: 0.12)
                        .stroke(gold, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(bearing - 90))
                        .animation(.easeInOut(duration: 0.3), value: bearing)
                    RoundedRectangle(cornerRadius: 3)
                        .strokeBorder(gold, lineWidth: 1.5)
                        .frame(width: 18, height: 18)
                        .overlay(
                            RoundedRectangle(cornerRadius: 2)
                                .fill(gold.opacity(0.2))
                        )
                }
                .frame(width: 80, height: 80)
                // XCUITest identifier (AC-0341, US-0068)
                .accessibilityIdentifier("qiblahCompass")

                Text(faceText(bearing: bearing))
                    .font(.system(size: 13, weight: .semibold))

                if let currentHeading = headingObserver.currentHeading {
                    Text(turnText(current: currentHeading, target: bearing))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                } else {
                    Text("Heading unavailable")
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                }

                Text(String(
                    format: L10n.string("watch.qibla.distance", language: LaunchLanguage.current, bundle: .main,
                                        comment: "Watch Qibla tab: distance to Makkah, %.0f is whole kilometres, e.g. 'Makkah · 5821 km'."),
                    distance
                ))
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary.opacity(0.6))
            } else {
                Image(systemName: "location.slash")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Text("Location needed\nfor Qibla")
                    .font(.caption2)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
        }
        .onAppear { headingObserver.start() }
        .onDisappear { headingObserver.stop() }
    }

    private func faceText(bearing: Double) -> String {
        let language = LaunchLanguage.current
        let idx = Int((bearing + 22.5) / 45) % 8
        return String(
            format: L10n.string("watch.qibla.face", language: language, bundle: .main,
                                comment: "Watch Qibla tab: direction to face. %1$.0f is the bearing in whole degrees, %2$@ a compass point abbreviation (N, NE, …), e.g. 'Face 58° NE'."),
            bearing, compassPoint(idx, language: language)
        )
    }

    /// Abbreviated compass point for 45° sector `index` (0 = N, clockwise).
    private func compassPoint(_ index: Int, language: String) -> String {
        switch index {
        case 0: L10n.string("compass.N", language: language, bundle: .main, comment: "Compass point abbreviation: North.")
        case 1: L10n.string("compass.NE", language: language, bundle: .main, comment: "Compass point abbreviation: North-East.")
        case 2: L10n.string("compass.E", language: language, bundle: .main, comment: "Compass point abbreviation: East.")
        case 3: L10n.string("compass.SE", language: language, bundle: .main, comment: "Compass point abbreviation: South-East.")
        case 4: L10n.string("compass.S", language: language, bundle: .main, comment: "Compass point abbreviation: South.")
        case 5: L10n.string("compass.SW", language: language, bundle: .main, comment: "Compass point abbreviation: South-West.")
        case 6: L10n.string("compass.W", language: language, bundle: .main, comment: "Compass point abbreviation: West.")
        default: L10n.string("compass.NW", language: language, bundle: .main, comment: "Compass point abbreviation: North-West.")
        }
    }

    private func turnText(current: Double, target: Double) -> String {
        var delta = target - current
        if delta > 180 { delta -= 360 }
        if delta < -180 { delta += 360 }
        let absD = abs(delta)
        let language = LaunchLanguage.current
        if absD < 5 {
            return L10n.string("watch.qibla.facing", language: language, bundle: .main,
                               comment: "Watch Qibla tab: the watch is pointing at the Qibla (within 5°). Keep the check mark.")
        }
        let format = delta > 0
            ? L10n.string("watch.qibla.turnRight", language: language, bundle: .main,
                          comment: "Watch Qibla tab: turn clockwise by %.0f whole degrees to face the Qibla, e.g. 'Turn 12° right'.")
            : L10n.string("watch.qibla.turnLeft", language: language, bundle: .main,
                          comment: "Watch Qibla tab: turn anticlockwise by %.0f whole degrees to face the Qibla, e.g. 'Turn 12° left'.")
        return String(format: format, absD)
    }
}

@MainActor
final class HeadingObserver: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var currentHeading: Double?
    private let manager = CLLocationManager()

    func start() {
        manager.delegate = self
        manager.headingFilter = 2.0
        manager.startUpdatingHeading()
    }

    func stop() {
        manager.stopUpdatingHeading()
    }

    nonisolated func locationManager(_: CLLocationManager, didUpdateHeading heading: CLHeading) {
        guard heading.headingAccuracy >= 0 else { return }
        Task { @MainActor in self.currentHeading = heading.trueHeading }
    }
}
