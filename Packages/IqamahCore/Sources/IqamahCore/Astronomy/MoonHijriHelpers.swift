import Foundation

// MARK: - Moon phase

/// Synodic phase fraction: 0.0 = new moon, 0.5 = full moon, 1.0 = new moon again.
/// Uses NewMoon.previous(before:) as the reference epoch.
public func moonPhase(for date: Date) -> Double {
    let previousNewMoon = NewMoon.previous(before: date)
    let elapsed = date.timeIntervalSince(previousNewMoon)
    let synodicMonth = 29.530588853 * 86400.0
    return (elapsed / synodicMonth).truncatingRemainder(dividingBy: 1.0)
}

// MARK: - Hijri date string

/// Returns a formatted Hijri date string, e.g. "9 Dhu al-Hijjah 1447".
/// The `offset` parameter shifts the displayed day without affecting astronomy —
/// matches SettingsManager.hijriDayOffset. `language` (validated) follows i18n Task 15d (F3):
/// `"system"`/English keep this exact English text; an explicit language gets its own.
public func hijriDateString(
    for date: Date,
    offset: Int = 0,
    language: String = "system",
    supported: [String] = L10n.hostSupportedLanguages,
    preferred: [String] = Locale.preferredLanguages,
    systemLocale: Locale = .current
) -> String {
    HijriDateText.string(for: date, offset: offset, language: language, withEra: false,
                         supported: supported, preferred: preferred, systemLocale: systemLocale)
}
