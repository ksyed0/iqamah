import Foundation

/// Launch-argument builder shared by every UI-test target (macOS, iOS, watchOS, visionOS).
///
/// - `--uitesting` seeds the Toronto/ISNA fixture and is the only switch that makes the app
///   honour `--uilanguage=` (applied in memory, never persisted).
/// - `-AppleLanguages` takes ONE argument-vector element for the key and ONE for the
///   parenthesised value, so it is emitted as two elements.
/// - Until a language ships in the bundle, `-AppleLanguages (ar)` stays LTR English, so RTL and
///   pseudo-localisation checks also force the layout direction and double/accentuate strings.
enum UILaunch {
    static func arguments(language: String?, forceRTL: Bool, pseudo: Bool) -> [String] {
        var args = ["--uitesting"]
        if let language {
            args.append("--uilanguage=\(language)")
            args.append(contentsOf: ["-AppleLanguages", "(\(language))"])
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
}
