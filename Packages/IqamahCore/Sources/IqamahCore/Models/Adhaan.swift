import Foundation

/// A single audio option selectable per prayer — either a full Adhaan recording or a gentle alert tone.
public struct Adhaan: Identifiable, Codable, Hashable {
    public let id: String
    public let displayName: String
    public let filename: String // empty for .silent

    public init(id: String, displayName: String, filename: String) {
        self.id = id
        self.displayName = displayName
        self.filename = filename
    }

    public var shortName: String {
        if displayName.hasPrefix("Adhaan ") {
            return String(displayName.dropFirst("Adhaan ".count))
        }
        return displayName
    }

    // MARK: - Localized display names (BUG-0086)

    /// The display name in `language`. The stable `id` selects the catalog entry; the stored
    /// `displayName` stays the English source (it is persisted and compared). English output is
    /// byte-identical to `displayName`. An id this build does not know falls back to `displayName`.
    public func localizedName(language: String) -> String {
        if id == "silent" {
            return L10n.string("adhaan.name.silent", language: language, bundle: L10n.coreBundle,
                               comment: "Adhaan/alert picker: the choice that plays nothing. Shown on a prayer row's pill and in the picker.")
        }
        if let number = Self.number(in: id, prefix: "adhaan_fajr_") {
            let format = L10n.string("adhaan.name.fajrRecording", language: language, bundle: L10n.coreBundle,
                                     comment: "Name of a Fajr adhaan recording; %@ is its number, e.g. 'Fajr Adhaan 2'. Fajr recordings include 'prayer is better than sleep'.")
            return String(format: format, number)
        }
        if let number = Self.number(in: id, prefix: "adhaan_") {
            let format = L10n.string("adhaan.name.recording", language: language, bundle: L10n.coreBundle,
                                     comment: "Name of an adhaan recording; %@ is its number, e.g. 'Adhaan 3'.")
            return String(format: format, number)
        }
        switch id {
        case "tone_glass":
            return L10n.string("adhaan.name.tone_glass", language: language, bundle: L10n.coreBundle,
                               comment: "Alert tone name: a bright glass-bell sound.")
        case "tone_ping":
            return L10n.string("adhaan.name.tone_ping", language: language, bundle: L10n.coreBundle,
                               comment: "Alert tone name: a soft ping.")
        case "tone_tink":
            return L10n.string("adhaan.name.tone_tink", language: language, bundle: L10n.coreBundle,
                               comment: "Alert tone name: a light chime.")
        case "tone_hero":
            return L10n.string("adhaan.name.tone_hero", language: language, bundle: L10n.coreBundle,
                               comment: "Alert tone name: a fanfare-like tone, named 'Hero'.")
        case "tone_breeze":
            return L10n.string("adhaan.name.tone_breeze", language: language, bundle: L10n.coreBundle,
                               comment: "Alert tone name: a gentle, airy tone.")
        default:
            return displayName
        }
    }

    /// The pill label in `language`: a plain adhaan recording shows just its number (the
    /// "Adhaan " prefix dropped, like `shortName`); every other name is shown in full.
    public func localizedShortName(language: String) -> String {
        if let number = Self.number(in: id, prefix: "adhaan_") {
            return number
        }
        return localizedName(language: language)
    }

    /// `"adhaan_3"` with prefix `"adhaan_"` → `"3"`; nil when `id` does not match `prefix` + digits.
    private static func number(in id: String, prefix: String) -> String? {
        guard id.hasPrefix(prefix) else { return nil }
        let rest = id.dropFirst(prefix.count)
        return !rest.isEmpty && rest.allSatisfy(\.isASCII) && Int(rest) != nil ? String(rest) : nil
    }

    // MARK: - Built-in options

    public static let silent = Adhaan(id: "silent", displayName: "Silent", filename: "")

    /// All options for standard prayers: Silent → Alert Tones → Adhaan recordings
    public static var available: [Adhaan] {
        var options: [Adhaan] = [.silent]
        options += alertTones
        options += adhaanRecordings
        return options
    }

    /// All options for Fajr prayer — includes Fajr-specific adhaans (with "prayer is better than sleep").
    public static var availableForFajr: [Adhaan] {
        var options: [Adhaan] = [.silent]
        options += alertTones
        options += adhaanRecordings
        options += adhaanFajrRecordings
        return options
    }

    /// Alert tones only — suitable for Sunrise which is not a prayer.
    /// No adhaan recordings; silence is the default ("No alert").
    public static var availableForSunrise: [Adhaan] {
        var options: [Adhaan] = [.silent]
        options += alertTones
        return options
    }

    /// Bundled gentle alert tones (tone_*.aiff / tone_*.mp3)
    public static var alertTones: [Adhaan] {
        let known: [(id: String, name: String, exts: [String])] = [
            ("tone_glass", "Glass Bell", ["aiff", "mp3"]),
            ("tone_ping", "Soft Ping", ["aiff", "mp3"]),
            ("tone_tink", "Light Chime", ["aiff", "mp3"]),
            ("tone_hero", "Hero", ["aiff", "mp3"]),
            ("tone_breeze", "Gentle Breeze", ["aiff", "mp3"]),
        ]
        return known.compactMap { entry in
            for ext in entry.exts where Bundle.module.url(forResource: entry.id, withExtension: ext) != nil {
                return Adhaan(id: entry.id, displayName: entry.name, filename: "\(entry.id).\(ext)")
            }
            return nil
        }
    }

    /// Standard Adhaan recordings (adhaan_1…adhaan_10) — suitable for all prayers.
    public static var adhaanRecordings: [Adhaan] {
        (1 ... 10).compactMap { i in
            let id = "adhaan_\(i)"
            for ext in ["mp3", "m4a", "aac", "aiff"] where Bundle.module.url(forResource: id, withExtension: ext) != nil {
                return Adhaan(id: id, displayName: "Adhaan \(i)", filename: "\(id).\(ext)")
            }
            return nil
        }
    }

    /// Fajr-specific Adhaan recordings — include "As-salatu khayrun minan nawm"
    /// (Prayer is better than sleep), as prescribed for the Fajr call.
    public static var adhaanFajrRecordings: [Adhaan] {
        (1 ... 5).compactMap { i in
            let id = "adhaan_fajr_\(i)"
            for ext in ["mp3", "m4a", "aac", "aiff"] where Bundle.module.url(forResource: id, withExtension: ext) != nil {
                return Adhaan(id: id, displayName: "Fajr Adhaan \(i)", filename: "\(id).\(ext)")
            }
            return nil
        }
    }

    // MARK: - Notification sound helpers

    /// Returns the URL of the 30-second `.mp3` notification variant for this adhaan,
    /// or `nil` if the clip is not present in the bundle (silent / alert tones have no clip).
    public var notificationSoundURL: URL? {
        guard id != "silent", !filename.isEmpty else { return nil }
        let baseName = (filename as NSString).deletingPathExtension
        let notifFile = "\(baseName)_notif"
        return Bundle.module.url(forResource: notifFile, withExtension: "mp3", subdirectory: "Notifications")
    }

    /// Returns the filename of the 30-second `.mp3` notification variant (base + ext only,
    /// suitable for `UNNotificationSoundName`), or `nil` if no clip exists.
    public var notificationSoundFilename: String? {
        guard notificationSoundURL != nil else { return nil }
        let baseName = (filename as NSString).deletingPathExtension
        return "\(baseName)_notif.mp3"
    }
}
