import Foundation

/// One-time "this translation is a preview" notice (owner decision F7, option b).
///
/// Pure logic plus a tiny local store. The notice is for a **Beta** language (a shipped
/// non-English language without a native review in `native-reviewed.json`, the same rule as
/// the picker's Beta mark) that is the *effective* language, whether picked explicitly or
/// reached through "System Language". It is shown once per language code and never for English.
public enum BetaNotice {
    /// UI tests (`--uitesting`) never show the notice unless this flag is also passed.
    public static let showFlag = "--show-beta-notice"
    private static let uiTestingFlag = "--uitesting"

    /// True when `language` (an effective code, never `"system"`) is a Beta language whose
    /// notice has not been seen yet. `seen` holds the codes already acknowledged.
    public static func shouldShowNotice(
        language: String,
        seen: Set<String>,
        nativeReviewed: Set<String> = LanguageOptions.nativeReviewed()
    ) -> Bool {
        guard language != LanguageOption.systemCode, !language.isEmpty else { return false }
        guard LanguageOptions.isBeta(language, nativeReviewed: nativeReviewed) else { return false }
        return !seen.contains(language)
    }

    /// UI-test launches (`--uitesting`) suppress the notice unless `--show-beta-notice` is passed.
    public static func isSuppressed(arguments: [String]) -> Bool {
        arguments.contains(uiTestingFlag) && !arguments.contains(showFlag)
    }

    /// True for a UI-test launch that asked for the notice: it is shown every launch and
    /// never recorded, so the test is repeatable.
    public static func isForced(arguments: [String]) -> Bool {
        arguments.contains(uiTestingFlag) && arguments.contains(showFlag)
    }

    /// The full decision for a launch.
    public static func shouldPresent(
        language: String,
        arguments: [String],
        store: BetaNoticeStore = BetaNoticeStore(),
        nativeReviewed: Set<String> = LanguageOptions.nativeReviewed()
    ) -> Bool {
        if isSuppressed(arguments: arguments) { return false }
        let seen = isForced(arguments: arguments) ? [] : store.seenLanguages
        return shouldShowNotice(language: language, seen: seen, nativeReviewed: nativeReviewed)
    }
}

/// "Seen the preview notice for <code>", kept in local `UserDefaults` only (not iCloud, not
/// the app group: a preview notice is per install and per device).
public struct BetaNoticeStore {
    public static let key = "betaNoticeSeenLanguages"
    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var seenLanguages: Set<String> {
        Set(defaults.stringArray(forKey: Self.key) ?? [])
    }

    public func markSeen(_ language: String) {
        defaults.set(Array(seenLanguages.union([language])).sorted(), forKey: Self.key)
    }
}
