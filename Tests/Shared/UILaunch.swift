import Foundation

/// Launch-argument builder shared by every UI-test target (macOS, iOS, watchOS, visionOS).
///
/// - `--uitesting` seeds the Toronto/ISNA fixture and is the only switch that makes the app
///   honour `--uilanguage=` (applied in memory, never persisted). It also suppresses the one-time
///   Beta-language notice, which appears only when `--show-beta-notice` is added (`showBetaNotice`).
/// - `-AppleLanguages` takes ONE argument-vector element for the key and ONE for the
///   parenthesised value, so it is emitted as two elements.
/// - Until a language ships in the bundle, `-AppleLanguages (ar)` stays LTR English, so RTL and
///   pseudo-localisation checks also force the layout direction and double/accentuate strings.
enum UILaunch {
    static func arguments(language: String?, forceRTL: Bool, pseudo: Bool, showBetaNotice: Bool = false) -> [String] {
        var args = ["--uitesting"]
        if let language {
            args.append("--uilanguage=\(language)")
            args.append(contentsOf: ["-AppleLanguages", "(\(language))"])
        }
        if showBetaNotice {
            args.append("--show-beta-notice")
        }
        if forceRTL {
            args.append(contentsOf: ["-NSForceRightToLeftWritingDirection", "YES"])
        }
        if pseudo {
            args.append(contentsOf: [
                "-NSDoubleLocalizedStrings", "YES",
                "-NSAccentuateLocalizedStrings", "YES",
            ])
        }
        return args
    }

    /// True when the checked-in IqamahCore catalog ships a `language` value for `prayer.fajr`,
    /// i.e. the build is expected to contain `<language>.lproj`. Read from the repository (the
    /// simulator and the macOS runner can read host paths), so a skip tracks the source, not what
    /// the app happens to display: a build that ships `ar` but still shows English fails instead
    /// of skipping. `nil` when the catalog cannot be read. `testFile` must be a file one folder
    /// below the repository root (every UI-test target's sources are).
    /// True under CI. GitHub sets `CI` on the host; the nightly also sets `TEST_RUNNER_CI`, which
    /// xcodebuild forwards to simulator test runners as `CI`. Arabic pilot tests FAIL (not skip)
    /// there when the catalog cannot be read, so a broken path cannot turn the ar gate green.
    static var isCI: Bool { ProcessInfo.processInfo.environment["CI"] != nil }

    // MARK: - Wave smoke (one translated language per run)

    /// Languages laid out right to left (mirrors `L10n.rightToLeftLanguages`).
    static let rtlLanguages: Set<String> = ["ar", "ur", "fa", "ps"]

    static func isRTL(_ language: String) -> Bool {
        rtlLanguages.contains(String(language.split(separator: "-").first ?? ""))
    }

    /// The language a wave-smoke run checks: `WAVE_LANGUAGE` from the environment (pass
    /// `TEST_RUNNER_WAVE_LANGUAGE=<code>` to xcodebuild; it is forwarded to the test runner), else `en`.
    static func waveLanguage(environment: [String: String] = ProcessInfo.processInfo.environment) -> String {
        let value = environment["WAVE_LANGUAGE"]?.trimmingCharacters(in: .whitespaces) ?? ""
        return value.isEmpty ? "en" : value
    }

    /// The two catalogs the smoke test reads, relative to the repository root.
    enum Catalog: String {
        case app = "iqamah/Localizable.xcstrings"
        case core = "Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings"
    }

    /// The plain (stringUnit) value of `key` for `language` in a checked-in catalog. English falls back
    /// to the key itself (the app catalog's keys are the English text). `nil` when the catalog cannot be
    /// read or the language has no plain value for the key. Used to assert locale-independently: the
    /// expected text comes from the catalog, never from a hard-coded string.
    static func catalogValue(_ catalog: Catalog, key: String, language: String, testFile: StaticString = #filePath) -> String? {
        let repo = URL(fileURLWithPath: "\(testFile)").deletingLastPathComponent().deletingLastPathComponent()
        guard let data = try? Data(contentsOf: repo.appendingPathComponent(catalog.rawValue)),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let strings = json["strings"] as? [String: Any],
              let entry = strings[key] as? [String: Any] else { return nil }
        let locs = entry["localizations"] as? [String: Any]
        let unit = (locs?[language] as? [String: Any])?["stringUnit"] as? [String: Any]
        if let value = unit?["value"] as? String {
            return value
        }
        return language == "en" ? key : nil
    }

    static func catalogShips(language: String, testFile: StaticString = #filePath) -> Bool? {
        let repo = URL(fileURLWithPath: "\(testFile)").deletingLastPathComponent().deletingLastPathComponent()
        let url = repo.appendingPathComponent("Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings")
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let strings = json["strings"] as? [String: Any],
              let fajr = strings["prayer.fajr"] as? [String: Any],
              let locs = fajr["localizations"] as? [String: Any] else { return nil }
        return locs[language] != nil
    }
}
