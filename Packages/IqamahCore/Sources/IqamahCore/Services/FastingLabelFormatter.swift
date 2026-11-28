import Foundation

/// Pure helpers for relabeling prayer-name strings when Fasting Mode is active.
/// Consumed by every narrow surface (menu bar, watch, widgets, Live Activity).
public enum FastingLabelFormatter {

    /// Window (in seconds) before a prayer time during which the Suhoor/Iftar
    /// relabel applies. 2 hours per spec.
    private static let relabelWindow: TimeInterval = 2 * 60 * 60

    /// Relabel a prayer name when Fasting Mode is active and the prayer is within 2h.
    /// Returns the original name if any precondition fails (inactive, prohibition,
    /// outside window, or non-Fajr/non-Maghrib prayer).
    public static func relabel(
        prayerName: String,
        prayerTime: Date,
        currentTime: Date,
        state: FastingDayState,
        language: String = "system"
    ) -> String {
        relabel(
            prayerName: prayerName, id: PrayerID(legacyName: prayerName),
            prayerTime: prayerTime, currentTime: currentTime, state: state, language: language
        )
    }

    /// `PrayerID`-keyed variant; the un-relabeled text is the prayer's localised name.
    public static func relabel(
        prayer id: PrayerID,
        prayerTime: Date,
        currentTime: Date,
        state: FastingDayState,
        language: String = "system"
    ) -> String {
        relabel(prayerName: id.displayName(language: language), id: id, prayerTime: prayerTime,
                currentTime: currentTime, state: state, language: language)
    }

    private static func relabel(
        prayerName: String,
        id: PrayerID?,
        prayerTime: Date,
        currentTime: Date,
        state: FastingDayState,
        language: String
    ) -> String {
        guard state.isActive, state.trigger != nil else { return prayerName }

        let newLabel: String
        switch id {
        case .fajr:
            newLabel = L10n.string("fasting.label.suhoor", language: language, bundle: L10n.coreBundle,
                                   comment: "Short label replacing 'Fajr' within 2h of it while fasting: the pre-dawn meal.")
        case .maghrib:
            newLabel = L10n.string("fasting.label.iftar", language: language, bundle: L10n.coreBundle,
                                   comment: "Short label replacing 'Maghrib' within 2h of it while fasting: the fast-breaking meal.")
        default: return prayerName
        }

        let secondsUntil = prayerTime.timeIntervalSince(currentTime)
        guard (0...Self.relabelWindow).contains(secondsUntil) else { return prayerName }

        let glyph: String = state.trigger == .autoRamadan ? "🌙" : "🕗"

        return "\(glyph) \(newLabel)"
    }
}
