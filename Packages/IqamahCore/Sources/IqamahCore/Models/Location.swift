import Foundation
import CoreLocation

public struct Country: Codable, Identifiable, Hashable {
    public let name: String
    public let code: String

    public init(name: String, code: String) {
        self.name = name
        self.code = code
    }

    public var id: String { code }

    /// Country name for display in `language` (`"system"` or a language code), i18n spec §6.2.
    ///
    /// Follows the catalog: the language is matched against the localizations the app
    /// actually ships (`L10n.coreBundle`), so with English-only catalogs a French system
    /// still sees English names. When the match is English, the `cities.json` name is kept
    /// (Foundation's English names differ for some codes, e.g. `TR` → "Türkiye"); otherwise
    /// `Locale.localizedString(forRegionCode:)`, falling back to the data name.
    public func displayName(language: String) -> String {
        displayName(language: language, shipped: L10n.coreBundle.localizations)
    }

    /// Testable core of `displayName(language:)` with an injectable shipped-localization set.
    func displayName(language: String, shipped: [String]) -> String {
        let available = shipped.filter { $0 != "Base" }
        // "system" resolves against the same shipped list (i18n Task 15e), not the raw first preference.
        let resolved = L10n.resolvedLanguage(language, supported: available)
        guard let match = Bundle.preferredLocalizations(from: available, forPreferences: [resolved]).first,
              L10n.baseLanguageCode(match) != "en" else { return name }
        return Locale(identifier: resolved).localizedString(forRegionCode: code) ?? name
    }
}

public struct City: Codable, Identifiable, Hashable {
    public let name: String
    public let countryCode: String
    public let latitude: Double
    public let longitude: Double
    public let timezone: String

    public var id: String { "\(countryCode)-\(name)" }

    public var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    // Custom initializer with validation
    public init(name: String, countryCode: String, latitude: Double, longitude: Double, timezone: String) throws {
        // Validate coordinates
        guard latitude >= -90, latitude <= 90 else {
            throw IqamahError.invalidCoordinates(latitude: latitude, longitude: longitude)
        }
        guard longitude >= -180, longitude <= 180 else {
            throw IqamahError.invalidCoordinates(latitude: latitude, longitude: longitude)
        }

        // Validate timezone
        guard TimeZone(identifier: timezone) != nil else {
            throw IqamahError.invalidTimezone(timezone)
        }

        self.name = name
        self.countryCode = countryCode
        self.latitude = latitude
        self.longitude = longitude
        self.timezone = timezone
    }

    // Codable conformance (for JSON decoding)
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let name = try container.decode(String.self, forKey: .name)
        let countryCode = try container.decode(String.self, forKey: .countryCode)
        let latitude = try container.decode(Double.self, forKey: .latitude)
        let longitude = try container.decode(Double.self, forKey: .longitude)
        let timezone = try container.decode(String.self, forKey: .timezone)

        // Use the throwing initializer for validation
        try self.init(name: name, countryCode: countryCode, latitude: latitude, longitude: longitude, timezone: timezone)
    }

    public func distance(from coordinate: CLLocationCoordinate2D) -> CLLocationDistance {
        let cityLocation = CLLocation(latitude: latitude, longitude: longitude)
        let otherLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)
        return cityLocation.distance(from: otherLocation)
    }
}

public struct CitiesDatabase: Codable {
    public let countries: [Country]
    public let cities: [City]

    public init(countries: [Country], cities: [City]) {
        self.countries = countries
        self.cities = cities
    }

    public func country(forCode code: String) -> Country? {
        countries.first { $0.code == code }
    }

    public func cities(forCountryCode code: String) -> [City] {
        cities.filter { $0.countryCode == code }.sorted { $0.name < $1.name }
    }

    public func closestCity(to coordinate: CLLocationCoordinate2D) -> City? {
        cities.min { $0.distance(from: coordinate) < $1.distance(from: coordinate) }
    }
}

public class CitiesLoader {
    public static let shared = CitiesLoader()

    private var database: CitiesDatabase?
    private var loadError: IqamahError?

    // Public init allows test targets to create isolated instances (avoiding shared-cache races)
    public init() {}

    public func load() -> Result<CitiesDatabase, IqamahError> {
        // Return cached database if already loaded successfully
        if let database {
            return .success(database)
        }

        // Return cached error if previous load failed
        if let error = loadError {
            return .failure(error)
        }

        // Bundle.module resolves to the IqamahCore package bundle in both app and test targets
        guard let url = Bundle.module.url(forResource: "cities", withExtension: "json") else {
            let error = IqamahError.citiesDatabaseNotFound
            loadError = error
            logError(error, context: "CitiesLoader.load()")
            return .failure(error)
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let loadedDatabase = try decoder.decode(CitiesDatabase.self, from: data)

            // Validate database has content
            guard !loadedDatabase.cities.isEmpty else {
                let error = IqamahError.citiesDatabaseLoadFailed(reason: "Database contains no cities")
                loadError = error
                logError(error, context: "CitiesLoader.load()")
                return .failure(error)
            }

            database = loadedDatabase
            return .success(loadedDatabase)
        } catch let decodingError as DecodingError {
            let error = IqamahError.citiesDatabaseCorrupted(underlyingError: decodingError)
            loadError = error
            logError(error, context: "CitiesLoader.load()")
            return .failure(error)
        } catch {
            let wrappedError = IqamahError.citiesDatabaseLoadFailed(reason: error.localizedDescription)
            loadError = wrappedError
            logError(wrappedError, context: "CitiesLoader.load()")
            return .failure(wrappedError)
        }
    }

    private func logError(_ error: IqamahError, context: String) {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        print("""
        [\(timestamp)] \(error.logLevel)
        Type: IqamahError
        Context: \(context)
        Message: \(error.localizedDescription)
        Recoverable: \(error.isRecoverable)
        ---
        """)
    }
} // end CitiesLoader
