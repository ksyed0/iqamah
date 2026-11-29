import Combine
import Foundation
@testable import IqamahCore
import Testing

/// i18n Task 8 — `SettingsManager.appLanguage` is persisted, KVS-synced and validated on
/// receipt. Unsupported remote codes fall back to "system" with a notice; applying the
/// current value performs no write (no KVS echo loop).
@Suite("App language sync", .serialized)
struct AppLanguageSyncTests {
    private static let key = "appLanguage"

    private static func freshDefaults() -> (UserDefaults, String) {
        let name = "AppLanguageSyncTests.\(UUID().uuidString)"
        return (UserDefaults(suiteName: name)!, name)
    }

    @Test("defaults to system and persists local changes")
    func defaultAndPersist() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        #expect(s.appLanguage == "system")
        #expect(s.languageFallbackNotice == false)
        s.appLanguage = "ar"
        #expect(d.string(forKey: Self.key) == "ar")
        #expect(SettingsManager(userDefaults: d).appLanguage == "ar")
    }

    @Test("unsupported remote code -> system + fallback notice")
    func unsupportedFallsBack() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        s.applyRemoteLanguage("zz")
        #expect(s.appLanguage == "system")
        #expect(s.languageFallbackNotice == true)
    }

    @Test("unsupported remote code replaces a previously selected language with system")
    func unsupportedReplacesSelection() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        s.applyRemoteLanguage("ar", bundle: Bundle.module)
        #expect(s.appLanguage == "ar")
        s.applyRemoteLanguage("zz", bundle: Bundle.module)
        #expect(s.appLanguage == "system")
        #expect(s.languageFallbackNotice == true)
    }

    @Test("supported remote code is applied and persisted without a notice")
    func supportedApplies() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        s.applyRemoteLanguage("ar", bundle: Bundle.module)
        #expect(s.appLanguage == "ar")
        #expect(s.languageFallbackNotice == false)
        #expect(d.string(forKey: Self.key) == "ar")
    }

    @Test("applying the current value performs no write")
    func equalValueNoWrite() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)

        var publishes = 0
        let sub = s.$appLanguage.dropFirst().sink { _ in publishes += 1 }
        defer { sub.cancel() }

        // Default "system" -> applying "system" must not assign or persist anything.
        s.applyRemoteLanguage("system")
        #expect(publishes == 0)
        #expect(d.object(forKey: Self.key) == nil)

        s.applyRemoteLanguage("ar", bundle: Bundle.module)
        #expect(publishes == 1)
        let writesBefore = s.appLanguageWriteCount
        s.applyRemoteLanguage("ar", bundle: Bundle.module)
        #expect(publishes == 1)
        #expect(s.appLanguageWriteCount == writesBefore)
    }

    @Test("default validation bundle is coreBundle, not Bundle.main")
    func defaultBundleIsCoreBundle() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        #expect(AppLocale.supportedLanguages(bundle: L10n.coreBundle).contains("en"))
        let s = SettingsManager(userDefaults: d)
        s.applyRemoteLanguage("en") // no bundle argument -> production default
        #expect(s.appLanguage == "en")
        #expect(s.languageFallbackNotice == false)
        s.applyRemoteLanguage("zz")
        #expect(s.appLanguage == "system")
        #expect(s.languageFallbackNotice == true)
    }

    @Test("a local appLanguage change clears a stale fallback notice")
    func localChangeClearsNotice() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        s.applyRemoteLanguage("zz")
        #expect(s.languageFallbackNotice == true)
        s.appLanguage = "en"
        #expect(s.languageFallbackNotice == false)
    }

    @Test("local assignment equal to the current value writes nothing")
    func localEqualAssignmentNoWrite() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        s.appLanguage = "system"
        #expect(s.appLanguageWriteCount == 0)
        #expect(d.object(forKey: Self.key) == nil)
        s.appLanguage = "ar"
        #expect(s.appLanguageWriteCount == 1)
        s.appLanguage = "ar"
        #expect(s.appLanguageWriteCount == 1)
    }

    @Test("system is always accepted")
    func systemAccepted() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let s = SettingsManager(userDefaults: d)
        s.applyRemoteLanguage("ar", bundle: Bundle.module)
        s.applyRemoteLanguage("system", bundle: Bundle.module)
        #expect(s.appLanguage == "system")
        #expect(s.languageFallbackNotice == false)
    }
}
