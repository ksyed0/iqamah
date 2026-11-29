import Foundation

/// "Report a translation issue" (spec §6.4 item 7): a prefilled `mailto:` link. No analytics,
/// no network — the user's mail client sends it, or not.
public enum TranslationReport {
    /// The support address published in support.html / privacy-policy.html.
    public static let recipient = "ksyed0@gmail.com"

    /// RFC 3986 unreserved characters only, so `+`, `&`, `=`, spaces and non-ASCII are all
    /// percent-encoded (`URLComponents.queryItems` would leave `+`, which some clients read as a space).
    private static let unreserved = CharacterSet.alphanumerics.intersection(.init(charactersIn: "\u{0}"..."\u{7F}"))
        .union(CharacterSet(charactersIn: "-._~"))

    /// - Parameters:
    ///   - language: the app language code (`"system"` resolves to the actual language upstream if wanted).
    ///   - version: `CFBundleShortVersionString` (optionally with the build number).
    ///   - key: the catalog key the user is reporting, when known.
    public static func mailtoURL(language: String, version: String, key: String?) -> URL {
        let subject = "Iqamah translation issue (\(language))"
        var lines = [
            "Language: \(language)",
            "App version: \(version)",
        ]
        if let key, !key.isEmpty { lines.append("String key: \(key)") }
        lines += ["", "What is wrong, and what should it say?", ""]
        let body = lines.joined(separator: "\n")
        let query = [("subject", subject), ("body", body)]
            .map { "\($0.0)=\(encode($0.1))" }
            .joined(separator: "&")
        // Every component is ASCII after encoding, so this cannot fail.
        return URL(string: "mailto:\(recipient)?\(query)")!
    }

    private static func encode(_ value: String) -> String {
        value.addingPercentEncoding(withAllowedCharacters: unreserved) ?? value
    }
}
