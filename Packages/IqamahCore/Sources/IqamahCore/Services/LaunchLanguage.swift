import Foundation

/// A language value read once, lazily, and then fixed for the object's lifetime.
/// The read is validated against `supported` so a persisted code this build no longer ships
/// (downgrade / version skew) becomes `"system"` instead of English text laid out RTL.
public final class LanguageSnapshot: @unchecked Sendable {
    private let lock = NSLock()
    private var cached: String?
    private let source: () -> String
    private let supported: () -> [String]

    public init(source: @escaping () -> String, supported: @escaping () -> [String]) {
        self.source = source
        self.supported = supported
    }

    /// The first read evaluates `source` and caches the validated result; later reads return it.
    public var value: String {
        lock.lock()
        defer { lock.unlock() }
        if let cached { return cached }
        let resolved = LaunchLanguage.resolve(stored: source(), supported: supported())
        cached = resolved
        return resolved
    }
}

/// The in-app language for this **process**, snapshotted from `SettingsManager.appLanguage`
/// on first use (i18n Task 10, spec §6.1). Every UI root injects `\.locale` and
/// `\.layoutDirection` from it and every explicit `L10n.string` call in UI code passes it, so
/// the whole process stays in one language until restart ("Restart to apply" on macOS,
/// "next launch" on iOS). Notification schedulers and extension providers read the **live**
/// `appLanguage` instead, so a change reschedules notifications in the new language at once.
/// Foundation-only.
public enum LaunchLanguage {
    /// Same suite as `SettingsManager.shared` (falls back to `.standard` exactly like it).
    static let appGroupID = "group.com.fablesoft.iqamah"
    /// Same key as `SettingsManager.Keys.appLanguage`.
    static let key = "appLanguage"

    /// Process-wide snapshot. Validated against the IqamahCore catalog's shipped languages
    /// (the same bundle `SettingsManager.applyRemoteLanguage` validates against).
    public static let shared = LanguageSnapshot(
        source: {
            source(
                arguments: ProcessInfo.processInfo.arguments,
                stored: { stored(in: UserDefaults(suiteName: appGroupID) ?? .standard) }
            )
        },
        supported: { AppLocale.supportedLanguages(bundle: L10n.coreBundle) }
    )

    /// Launch argument that makes UI tests pick the in-app language without touching storage.
    static let uiTestingArgument = "--uitesting"
    static let uiLanguagePrefix = "--uilanguage="

    /// The `--uilanguage=<code>` value, honoured ONLY when `--uitesting` is also present
    /// (a stray flag in a production launch is ignored). Applied in memory: callers feed it to
    /// the snapshot and never write it to UserDefaults or key-value storage. The code is
    /// validated against the shipped localizations later, in `resolve`.
    public static func uiTestLanguage(arguments: [String]) -> String? {
        guard arguments.contains(uiTestingArgument) else { return nil }
        for argument in arguments where argument.hasPrefix(uiLanguagePrefix) {
            let code = String(argument.dropFirst(uiLanguagePrefix.count))
            return code.isEmpty ? nil : code
        }
        return nil
    }

    /// The unvalidated snapshot source: the UI-test override, else the persisted value, else
    /// `"system"`.
    public static func source(arguments: [String], stored: () -> String?) -> String {
        uiTestLanguage(arguments: arguments) ?? stored() ?? "system"
    }

    /// The process's launch language: `"system"` or a shipped BCP-47 code.
    public static var current: String { shared.value }

    /// The raw persisted `appLanguage`, or nil when never set.
    public static func stored(in defaults: UserDefaults) -> String? {
        defaults.string(forKey: key)
    }

    /// `"system"` for nil, `"system"`, or a code not in `supported`; otherwise the code.
    public static func resolve(stored: String?, supported: [String]) -> String {
        LanguageEnvironment.validate(stored, supported: supported)
    }
}
