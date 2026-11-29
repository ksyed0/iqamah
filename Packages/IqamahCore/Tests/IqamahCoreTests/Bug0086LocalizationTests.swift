import Foundation
@testable import IqamahCore
import Testing

/// BUG-0086: adhaan names and error messages go through L10n. English output must stay
/// byte-identical to the literals the code used before.
@Suite("BUG-0086 localization")
struct Bug0086LocalizationTests {
    // MARK: Adhaan names

    @Test("English localized names equal the old literals for every built-in option")
    func englishNamesUnchanged() {
        let legacy: [String: String] = [
            "silent": "Silent",
            "tone_glass": "Glass Bell", "tone_ping": "Soft Ping", "tone_tink": "Light Chime",
            "tone_hero": "Hero", "tone_breeze": "Gentle Breeze",
        ]
        let options = Adhaan.availableForFajr
        #expect(options.count >= 10)
        for option in options {
            #expect(option.localizedName(language: "en") == option.displayName, "\(option.id)")
            #expect(option.localizedShortName(language: "en") == option.shortName, "\(option.id)")
            if let expected = legacy[option.id] { #expect(option.displayName == expected) }
        }
        for n in 1 ... 10 {
            let adhaan = Adhaan(id: "adhaan_\(n)", displayName: "Adhaan \(n)", filename: "")
            #expect(adhaan.localizedName(language: "en") == "Adhaan \(n)")
            #expect(adhaan.localizedShortName(language: "en") == "\(n)")
        }
        for n in 1 ... 5 {
            let adhaan = Adhaan(id: "adhaan_fajr_\(n)", displayName: "Fajr Adhaan \(n)", filename: "")
            #expect(adhaan.localizedName(language: "en") == "Fajr Adhaan \(n)")
            #expect(adhaan.localizedShortName(language: "en") == "Fajr Adhaan \(n)")
        }
    }

    @Test("Arabic names differ from English and keep the stable id")
    func arabicNames() {
        for option in Adhaan.availableForFajr {
            let ar = option.localizedName(language: "ar")
            #expect(ar != option.displayName, "\(option.id) is still English: \(ar)")
            #expect(!ar.contains("Adhaan") && !ar.contains("Fajr"), "\(option.id)")
        }
        #expect(Adhaan.silent.localizedName(language: "ar") == "صامت")
        let three = Adhaan(id: "adhaan_3", displayName: "Adhaan 3", filename: "")
        #expect(three.localizedName(language: "ar") == "أذان 3")
        #expect(three.localizedShortName(language: "ar") == "3")
        #expect(three.id == "adhaan_3")
    }

    @Test("an unknown id falls back to its stored display name")
    func unknownIdFallsBack() {
        let custom = Adhaan(id: "custom_x", displayName: "My Tone", filename: "x.mp3")
        #expect(custom.localizedName(language: "ar") == "My Tone")
        #expect(custom.localizedShortName(language: "ar") == "My Tone")
        let malformed = Adhaan(id: "adhaan_x", displayName: "Adhaan x", filename: "")
        #expect(malformed.localizedName(language: "ar") == "Adhaan x")
    }

    // MARK: Errors

    private struct Cause: LocalizedError {
        var errorDescription: String? { "cause" }
    }

    private static let date = Date(timeIntervalSince1970: 0)

    /// (error, English text exactly as the old literals produced it).
    private static var legacy: [(IqamahError, String)] {
        [
            (.invalidCoordinates(latitude: 91, longitude: 0),
             "Invalid coordinates: latitude 91.0° (must be -90 to 90), longitude 0.0° (must be -180 to 180)"),
            (.invalidDate("d"), "Invalid date: d"),
            (.invalidCalculationMethod("m"), "Calculation method 'm' is not recognized"),
            (.invalidTimezone("Bad/Zone"), "Timezone 'Bad/Zone' is not valid"),
            (.invalidAdjustment(minutes: 999, allowedRange: -60 ... 60),
             "Prayer time adjustment of 999 minutes is outside allowed range (-60 to 60)"),
            (.locationServicesDenied,
             "Location access denied. Please enable location services in System Settings > Privacy & Security > Location Services."),
            (.locationServicesFailed(underlyingError: Cause()), "Failed to get location: cause"),
            (.locationServicesRestricted,
             "Location services are restricted on this device. Please check parental controls or device management settings."),
            (.settingsPersistenceFailed(underlyingError: Cause()), "Failed to save settings: cause"),
            (.citiesDatabaseLoadFailed(reason: "r"), "Unable to load cities database: r"),
            (.citiesDatabaseNotFound, "Cities database not found. Please reinstall the app or contact support."),
            (.citiesDatabaseCorrupted(underlyingError: Cause()),
             "Cities database is corrupted: cause. Please reinstall the app."),
            (.invalidPrayerTime(prayer: "Fajr", reason: "r"), "Invalid time calculated for Fajr: r"),
            (.invalidQiblahAngle(angle: -5), "Invalid Qibla angle: -5.0° (must be 0-360)"),
            (.prayerTimeCalculationFailed(reason: "r"), "Prayer time calculation failed: r"),
            (.hijriConversionFailed(date: date), "Failed to convert \(date) to Hijri calendar"),
            (.unexpectedError(message: "m"), "An unexpected error occurred: m"),
            (.serviceInitializationFailed(service: "S"), "Failed to initialize S. Please restart the app."),
            (.resourceNotFound(resource: "r.json"), "Required resource 'r.json' not found"),
        ]
    }

    @Test("English error descriptions are byte-identical to the old literals")
    func englishErrorsUnchanged() {
        for (error, expected) in Self.legacy {
            #expect(error.errorDescription(language: "en") == expected, "\(error)")
        }
    }

    @Test("English failure reasons and recovery suggestions are byte-identical")
    func englishReasonsAndRecoveryUnchanged() {
        let permission = "Location permission is required to calculate accurate prayer times for your current location."
        let database = "The app's cities database is missing or damaged."
        #expect(IqamahError.locationServicesDenied.failureReason(language: "en") == permission)
        #expect(IqamahError.locationServicesRestricted.failureReason(language: "en") == permission)
        #expect(IqamahError.citiesDatabaseNotFound.failureReason(language: "en") == database)
        #expect(IqamahError.citiesDatabaseCorrupted(underlyingError: Cause()).failureReason(language: "en") == database)
        #expect(IqamahError.invalidDate("x").failureReason(language: "en") == nil)

        #expect(IqamahError.locationServicesDenied.recoverySuggestion(language: "en")
            == "Open System Settings, go to Privacy & Security > Location Services, and enable location access for Iqamah.")
        #expect(IqamahError.locationServicesRestricted.recoverySuggestion(language: "en")
            == "Contact your device administrator to enable location services.")
        #expect(IqamahError.citiesDatabaseNotFound.recoverySuggestion(language: "en")
            == "Try reinstalling the app. If the problem persists, contact support.")
        #expect(IqamahError.citiesDatabaseCorrupted(underlyingError: Cause()).recoverySuggestion(language: "en")
            == "Try reinstalling the app. If the problem persists, contact support.")
        #expect(IqamahError.invalidCoordinates(latitude: 91, longitude: 0).recoverySuggestion(language: "en")
            == "Please select a valid city from the list or check your GPS location.")
        #expect(IqamahError.invalidDate("x").recoverySuggestion(language: "en") == nil)
    }

    @Test("Arabic error messages are translated and keep their arguments")
    func arabicErrors() throws {
        for (error, english) in Self.legacy {
            let ar = try #require(error.errorDescription(language: "ar"))
            #expect(ar != english, "\(error) is still English")
        }
        let tz = try #require(IqamahError.invalidTimezone(language: "ar", "Bad/Zone"))
        #expect(tz.contains("Bad/Zone"))
        #expect(IqamahError.locationServicesDenied.recoverySuggestion(language: "ar") != nil)
        #expect(IqamahError.locationServicesDenied.failureReason(language: "ar")
            != IqamahError.locationServicesDenied.failureReason(language: "en"))
    }
}

private extension IqamahError {
    static func invalidTimezone(language: String, _ zone: String) -> String? {
        IqamahError.invalidTimezone(zone).errorDescription(language: language)
    }
}
