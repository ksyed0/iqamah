import Foundation

public enum CalculationMethod: String, CaseIterable, Identifiable {
    case muslimWorldLeague = "mwl"
    case isna
    case egypt
    case ummAlQura = "umm_al_qura"
    case karachi
    case tehran
    case jafari

    public var id: String { rawValue }

    /// Full method name; `displayName` is the system-language convenience.
    public var displayName: String { displayName(language: "system") }

    public func displayName(language: String) -> String {
        switch self {
        case .muslimWorldLeague:
            L10n.string("calc.method.mwl.name", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method full name: Muslim World League.")
        case .isna:
            L10n.string("calc.method.isna.name", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method full name: Islamic Society of North America (ISNA).")
        case .egypt:
            L10n.string("calc.method.egypt.name", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method full name: Egyptian General Authority of Survey.")
        case .ummAlQura:
            L10n.string("calc.method.ummAlQura.name", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method full name: Umm Al-Qura University, Makkah.")
        case .karachi:
            L10n.string("calc.method.karachi.name", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method full name: University of Islamic Sciences, Karachi.")
        case .tehran:
            L10n.string("calc.method.tehran.name", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method full name: Institute of Geophysics, University of Tehran.")
        case .jafari:
            L10n.string("calc.method.jafari.name", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method full name: Ja'fari (Shia outside Iran).")
        }
    }

    /// Abbreviated name suitable for constrained UI (header toolbar).
    public var shortName: String { shortName(language: "system") }

    public func shortName(language: String) -> String {
        switch self {
        case .muslimWorldLeague:
            L10n.string("calc.method.mwl.short", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method abbreviated name (toolbar/status item) for Muslim World League.")
        case .isna:
            L10n.string("calc.method.isna.short", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method abbreviated name (toolbar/status item) for Islamic Society of North America (ISNA).")
        case .egypt:
            L10n.string("calc.method.egypt.short", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method abbreviated name (toolbar/status item) for Egyptian General Authority of Survey.")
        case .ummAlQura:
            L10n.string("calc.method.ummAlQura.short", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method abbreviated name (toolbar/status item) for Umm Al-Qura University, Makkah.")
        case .karachi:
            L10n.string("calc.method.karachi.short", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method abbreviated name (toolbar/status item) for University of Islamic Sciences, Karachi.")
        case .tehran:
            L10n.string("calc.method.tehran.short", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method abbreviated name (toolbar/status item) for Institute of Geophysics, University of Tehran.")
        case .jafari:
            L10n.string("calc.method.jafari.short", language: language, bundle: L10n.coreBundle,
                        comment: "Calculation method abbreviated name (toolbar/status item) for Ja'fari (Shia outside Iran).")
        }
    }

    public var fajrAngle: Double {
        switch self {
        case .muslimWorldLeague:
            18.0
        case .isna:
            15.0
        case .egypt:
            19.5
        case .ummAlQura:
            18.5
        case .karachi:
            18.0
        case .tehran:
            17.7
        case .jafari:
            16.0
        }
    }

    public var ishaAngle: Double {
        switch self {
        case .muslimWorldLeague:
            17.0
        case .isna:
            15.0
        case .egypt:
            17.5
        case .ummAlQura:
            0.0 // Umm Al-Qura uses fixed interval
        case .karachi:
            18.0
        case .tehran:
            14.0
        case .jafari:
            14.0
        }
    }

    public var ishaInterval: Int? {
        switch self {
        case .ummAlQura:
            90 // 90 minutes after Maghrib
        default:
            nil
        }
    }

    public var maghribAngle: Double? {
        switch self {
        case .tehran:
            4.5
        case .jafari:
            4.0
        default:
            nil
        }
    }
}

// MARK: - Country Mapping (US-0031)

extension CalculationMethod {
    /// Returns the calculation method most commonly used in a given ISO 3166-1 alpha-2 country.
    public static func suggested(forCountryCode code: String) -> CalculationMethod {
        switch code.uppercased() {
        case "US", "CA":
            .isna
        case "EG", "LY", "SD", "MA", "DZ", "TN", "JO", "PS", "LB", "SY", "IQ", "KM":
            .egypt
        case "SA", "AE", "QA", "BH", "KW", "YE", "OM":
            .ummAlQura
        case "PK", "AF", "BD", "IN", "LK", "NP", "MV":
            .karachi
        case "IR":
            .tehran
        default:
            .muslimWorldLeague
        }
    }

    /// Human-readable region label used in the "Recommended for…" badge.
    public static func recommendationLabel(forCountryCode code: String, language: String = "system") -> String? {
        let name = Locale.current.localizedString(forRegionCode: code)
        return name.map {
            String(
                format: L10n.string(
                    "calc.recommendedFor", language: language, bundle: L10n.coreBundle,
                    comment: "Badge text in method settings; %@ is the localised country name, e.g. 'Recommended for Canada'."),
                $0)
        }
    }

    /// True for methods rooted in Ja'fari (Shia) jurisprudence.
    /// Drives tradition-aware UI gating in Fasting Mode.
    public var isShiaMethod: Bool {
        self == .tehran || self == .jafari
    }
}

public enum AsrJuristicMethod: String, CaseIterable, Identifiable {
    case standard
    case hanafi

    public var id: String { rawValue }

    public var displayName: String { displayName(language: "system") }

    public func displayName(language: String) -> String {
        switch self {
        case .standard:
            L10n.string("asr.method.standard", language: language, bundle: L10n.coreBundle,
                        comment: "Asr juristic method: standard shadow factor (Shafi'i/Maliki/Hanbali schools).")
        case .hanafi:
            L10n.string("asr.method.hanafi", language: language, bundle: L10n.coreBundle,
                        comment: "Asr juristic method: Hanafi school (double shadow length).")
        }
    }

    public var shadowFactor: Double {
        switch self {
        case .standard:
            1.0
        case .hanafi:
            2.0
        }
    }
}
