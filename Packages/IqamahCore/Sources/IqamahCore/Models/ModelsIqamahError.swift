import Foundation
import CoreLocation

/// Application-wide error types following the error taxonomy defined in architecture/ERROR_TAXONOMY.md
public enum IqamahError: Error {
    // MARK: - ValidationError

    /// Bad input from user or external system
    case invalidCoordinates(latitude: Double, longitude: Double)
    case invalidDate(String)
    case invalidCalculationMethod(String)
    case invalidTimezone(String)
    case invalidAdjustment(minutes: Int, allowedRange: ClosedRange<Int>)

    // MARK: - IntegrationError

    /// External service or system failure
    case locationServicesDenied
    case locationServicesFailed(underlyingError: Error)
    case locationServicesRestricted
    case settingsPersistenceFailed(underlyingError: Error)
    case citiesDatabaseLoadFailed(reason: String)
    case citiesDatabaseNotFound
    case citiesDatabaseCorrupted(underlyingError: Error)

    // MARK: - BusinessLogicError

    /// Domain rule or constraint violation
    case invalidPrayerTime(prayer: String, reason: String)
    case invalidQiblahAngle(angle: Double)
    case prayerTimeCalculationFailed(reason: String)
    case hijriConversionFailed(date: Date)

    // MARK: - SystemError

    /// Unexpected internal failure
    case unexpectedError(message: String)
    case serviceInitializationFailed(service: String)
    case resourceNotFound(resource: String)
}

// MARK: - LocalizedError Conformance

extension IqamahError: LocalizedError {
    /// Localized in the process's launch language (the same language the rest of the UI uses).
    public var errorDescription: String? { errorDescription(language: LaunchLanguage.current) }
    public var failureReason: String? { failureReason(language: LaunchLanguage.current) }
    public var recoverySuggestion: String? { recoverySuggestion(language: LaunchLanguage.current) }

    private static func format(_ template: String, _ args: CVarArg...) -> String {
        String(format: template, arguments: args)
    }

    /// The message in `language` (`"system"` or a code). English output is identical to the
    /// pre-localization literals; interpolated values are formatted as before (`Double`/`Int`
    /// via their `description`), then substituted into the translated sentence.
    public func errorDescription(language: String) -> String? {
        let core = L10n.coreBundle
        switch self {
        // ValidationError
        case let .invalidCoordinates(lat, lon):
            return Self.format(
                L10n.string("error.invalidCoordinates", language: language, bundle: core,
                            comment: "Error: coordinates out of range. %1$@ is the latitude and %2$@ the longitude, in degrees."),
                "\(lat)", "\(lon)"
            )
        case let .invalidDate(message):
            return Self.format(
                L10n.string("error.invalidDate", language: language, bundle: core,
                            comment: "Error: invalid date. %@ is the detail."),
                message
            )
        case let .invalidCalculationMethod(method):
            return Self.format(
                L10n.string("error.invalidCalculationMethod", language: language, bundle: core,
                            comment: "Error: unknown calculation method. %@ is the method name the app was given."),
                method
            )
        case let .invalidTimezone(timezone):
            return Self.format(
                L10n.string("error.invalidTimezone", language: language, bundle: core,
                            comment: "Error: invalid time zone. %@ is the time zone identifier."),
                timezone
            )
        case let .invalidAdjustment(minutes, range):
            return Self.format(
                L10n.string("error.invalidAdjustment", language: language, bundle: core,
                            comment: "Error: a per-prayer time adjustment is out of range. %1$@ is the adjustment in minutes, %2$@ and %3$@ the allowed minimum and maximum minutes."),
                "\(minutes)", "\(range.lowerBound)", "\(range.upperBound)"
            )
        // IntegrationError
        case .locationServicesDenied:
            return L10n.string("error.locationServicesDenied", language: language, bundle: core,
                               comment: "Error: the user denied location access. Names the System Settings path to turn it back on.")
        case let .locationServicesFailed(error):
            return Self.format(
                L10n.string("error.locationServicesFailed", language: language, bundle: core,
                            comment: "Error: location lookup failed. %@ is the system's description of the cause."),
                error.localizedDescription
            )
        case .locationServicesRestricted:
            return L10n.string("error.locationServicesRestricted", language: language, bundle: core,
                               comment: "Error: location services are restricted by parental controls or device management.")
        case let .settingsPersistenceFailed(error):
            return Self.format(
                L10n.string("error.settingsPersistenceFailed", language: language, bundle: core,
                            comment: "Error: saving settings failed. %@ is the system's description of the cause."),
                error.localizedDescription
            )
        case let .citiesDatabaseLoadFailed(reason):
            return Self.format(
                L10n.string("error.citiesDatabaseLoadFailed", language: language, bundle: core,
                            comment: "Error: the bundled cities database could not be loaded. %@ is the reason."),
                reason
            )
        case .citiesDatabaseNotFound:
            return L10n.string("error.citiesDatabaseNotFound", language: language, bundle: core,
                               comment: "Error: the bundled cities database file is missing.")
        case let .citiesDatabaseCorrupted(error):
            return Self.format(
                L10n.string("error.citiesDatabaseCorrupted", language: language, bundle: core,
                            comment: "Error: the bundled cities database is damaged. %@ is the system's description of the cause."),
                error.localizedDescription
            )
        // BusinessLogicError
        case let .invalidPrayerTime(prayer, reason):
            return Self.format(
                L10n.string("error.invalidPrayerTime", language: language, bundle: core,
                            comment: "Error: a calculated prayer time is invalid. %1$@ is the prayer name, %2$@ the reason."),
                prayer, reason
            )
        case let .invalidQiblahAngle(angle):
            return Self.format(
                L10n.string("error.invalidQiblahAngle", language: language, bundle: core,
                            comment: "Error: the computed Qibla angle is out of range. %@ is the angle in degrees."),
                "\(angle)"
            )
        case let .prayerTimeCalculationFailed(reason):
            return Self.format(
                L10n.string("error.prayerTimeCalculationFailed", language: language, bundle: core,
                            comment: "Error: prayer time calculation failed. %@ is the reason."),
                reason
            )
        case let .hijriConversionFailed(date):
            return Self.format(
                L10n.string("error.hijriConversionFailed", language: language, bundle: core,
                            comment: "Error: a date could not be converted to the Hijri calendar. %@ is the date."),
                "\(date)"
            )
        // SystemError
        case let .unexpectedError(message):
            return Self.format(
                L10n.string("error.unexpectedError", language: language, bundle: core,
                            comment: "Error: an unexpected internal error. %@ is the detail."),
                message
            )
        case let .serviceInitializationFailed(service):
            return Self.format(
                L10n.string("error.serviceInitializationFailed", language: language, bundle: core,
                            comment: "Error: an internal service failed to start. %@ is the service name."),
                service
            )
        case let .resourceNotFound(resource):
            return Self.format(
                L10n.string("error.resourceNotFound", language: language, bundle: core,
                            comment: "Error: a required bundled resource is missing. %@ is its name."),
                resource
            )
        }
    }

    public func failureReason(language: String) -> String? {
        switch self {
        case .locationServicesDenied, .locationServicesRestricted:
            L10n.string("error.reason.locationPermission", language: language, bundle: L10n.coreBundle,
                        comment: "Why an error happened: prayer times for the current location need location permission.")
        case .citiesDatabaseNotFound, .citiesDatabaseCorrupted:
            L10n.string("error.reason.citiesDatabase", language: language, bundle: L10n.coreBundle,
                        comment: "Why an error happened: the bundled cities database is missing or damaged.")
        default:
            nil
        }
    }

    public func recoverySuggestion(language: String) -> String? {
        switch self {
        case .locationServicesDenied:
            L10n.string("error.recovery.locationDenied", language: language, bundle: L10n.coreBundle,
                        comment: "Recovery hint: how to turn location access back on in System Settings for Iqamah.")
        case .locationServicesRestricted:
            L10n.string("error.recovery.locationRestricted", language: language, bundle: L10n.coreBundle,
                        comment: "Recovery hint: location services are restricted; ask the device administrator.")
        case .citiesDatabaseNotFound, .citiesDatabaseCorrupted:
            L10n.string("error.recovery.reinstall", language: language, bundle: L10n.coreBundle,
                        comment: "Recovery hint: reinstall the app, then contact support if it persists.")
        case .invalidCoordinates:
            L10n.string("error.recovery.invalidCoordinates", language: language, bundle: L10n.coreBundle,
                        comment: "Recovery hint: pick a valid city or check the GPS location.")
        default:
            nil
        }
    }
}

// MARK: - Error Category Helpers

extension IqamahError {
    /// Returns true if this is a user-recoverable error
    public var isRecoverable: Bool {
        switch self {
        case .locationServicesDenied, .locationServicesRestricted,
             .citiesDatabaseNotFound, .invalidCoordinates:
            true
        default:
            false
        }
    }

    /// Returns the logging level this error should use
    public var logLevel: String {
        switch self {
        case .invalidCoordinates, .invalidDate, .invalidCalculationMethod,
             .invalidTimezone, .invalidAdjustment:
            "WARN"

        case .locationServicesDenied, .locationServicesRestricted,
             .locationServicesFailed, .settingsPersistenceFailed,
             .citiesDatabaseLoadFailed, .citiesDatabaseNotFound,
             .citiesDatabaseCorrupted:
            "ERROR"

        case .invalidPrayerTime, .invalidQiblahAngle,
             .prayerTimeCalculationFailed, .hijriConversionFailed:
            "ERROR"

        case .unexpectedError, .serviceInitializationFailed, .resourceNotFound:
            "CRITICAL"
        }
    }
}
