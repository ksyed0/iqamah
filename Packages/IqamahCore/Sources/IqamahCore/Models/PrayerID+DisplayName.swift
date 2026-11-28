import Foundation

/// Localised display text for a prayer (i18n Step 0, ENH-0019 §6.2).
///
/// Lives outside `PrayerID.swift` because that file is also compiled into
/// IqamahLiveActivity, which does not link IqamahCore (no `L10n` / `coreBundle`).
public extension PrayerID {
    /// The prayer's name in `language` (`"system"` or a language code).
    ///
    /// A `switch` over literal keys on purpose: String Catalog extraction only sees
    /// keys that appear as string literals at the call site.
    func displayName(language: String = "system") -> String {
        switch self {
        case .fajr:
            L10n.string("prayer.fajr", language: language, bundle: L10n.coreBundle,
                        comment: "Prayer name: Fajr, the pre-dawn prayer.")
        case .sunrise:
            L10n.string("prayer.sunrise", language: language, bundle: L10n.coreBundle,
                        comment: "Time marker: sunrise (not a prayer; the end of Fajr time).")
        case .dhuhr:
            L10n.string("prayer.dhuhr", language: language, bundle: L10n.coreBundle,
                        comment: "Prayer name: Dhuhr, the midday prayer.")
        case .asr:
            L10n.string("prayer.asr", language: language, bundle: L10n.coreBundle,
                        comment: "Prayer name: Asr, the afternoon prayer.")
        case .maghrib:
            L10n.string("prayer.maghrib", language: language, bundle: L10n.coreBundle,
                        comment: "Prayer name: Maghrib, the sunset prayer.")
        case .isha:
            L10n.string("prayer.isha", language: language, bundle: L10n.coreBundle,
                        comment: "Prayer name: Isha, the night prayer.")
        case .tahajjud:
            L10n.string("prayer.tahajjud", language: language, bundle: L10n.coreBundle,
                        comment: "Optional night prayer name: Tahajjud.")
        case .duha:
            L10n.string("prayer.duha", language: language, bundle: L10n.coreBundle,
                        comment: "Optional mid-morning prayer name: Duha.")
        }
    }
}
