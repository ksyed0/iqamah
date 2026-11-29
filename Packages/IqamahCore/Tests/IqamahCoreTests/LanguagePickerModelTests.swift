import Foundation
@testable import IqamahCore
import SwiftUI
import Testing

/// i18n Task 10 — picker model (`LanguageOptions`), Beta rule, translation-report URL and
/// the launch-time language snapshot (`LaunchLanguage`).
@Suite("Language picker model")
struct LanguageOptionsTests {
    @Test("System row comes first and is never Beta")
    func systemFirst() {
        let rows = LanguageOptions.make(supported: ["en", "ar", "tr"], nativeReviewed: [])
        #expect(rows.first?.code == LanguageOption.systemCode)
        #expect(rows.first?.isBeta == false)
        #expect(rows.map(\.code) == ["system", "en", "ar", "tr"])
    }

    @Test("empty nativeReviewed: every non-en row is Beta; English (the source language) never is")
    func emptyReviewedAllBeta() {
        let rows = LanguageOptions.make(supported: ["en", "en-GB", "ar", "tr", "ur"], nativeReviewed: [])
        for row in rows where row.code != "system" && !row.code.hasPrefix("en") {
            #expect(row.isBeta, "\(row.code) should be Beta")
        }
        #expect(rows.first { $0.code == "en" }?.isBeta == false)
        #expect(rows.first { $0.code == "en-GB" }?.isBeta == false, "base code en: not a translation")
    }

    @Test("adding ar to nativeReviewed flips only ar")
    func reviewedFlipsOnlyThatLanguage() {
        let before = LanguageOptions.make(supported: ["en", "ar", "tr"], nativeReviewed: [])
        let after = LanguageOptions.make(supported: ["en", "ar", "tr"], nativeReviewed: ["ar"])
        let changed = zip(before, after).filter { $0.isBeta != $1.isBeta }.map(\.0.code)
        #expect(changed == ["ar"])
        #expect(after.first { $0.code == "ar" }?.isBeta == false)
    }

    @Test("rows are labelled with their endonym")
    func endonyms() {
        let rows = LanguageOptions.make(supported: ["ar", "tr", "en"], nativeReviewed: [])
        #expect(rows.first { $0.code == "ar" }?.endonym == "العربية")
        #expect(rows.first { $0.code == "tr" }?.endonym == "Türkçe")
        #expect(rows.first { $0.code == "en" }?.endonym == "English")
    }

    @Test("Base and duplicates are dropped; a supported 'system' is not listed twice")
    func dropsBaseAndDuplicates() {
        let rows = LanguageOptions.make(supported: ["Base", "en", "en", "system"], nativeReviewed: [])
        #expect(rows.map(\.code) == ["system", "en"])
    }

    @Test("supportedCodes is the core catalog's languages that the app bundle also ships")
    func supportedIntersection() {
        // Fixture bundle has en + ar; the xctest runner's main bundle has neither → only codes
        // present in both survive; with the fixture on both sides, both survive.
        let fixture = Bundle.module
        #expect(Set(LanguageOptions.supportedCodes(core: fixture, app: fixture)) == ["en", "ar"])
        // Core and app are the same bundle here, so the intersection is the bundle's own set.
        #expect(Set(LanguageOptions.supportedCodes(core: L10n.coreBundle, app: L10n.coreBundle))
            == Set(AppLocale.supportedLanguages(bundle: L10n.coreBundle)))
    }

    @Test("the checked-in native-reviewed.json is empty (Step 0)")
    func checkedInReviewedSet() {
        #expect(L10n.coreBundle.url(forResource: "native-reviewed", withExtension: "json") != nil)
        #expect(LanguageOptions.nativeReviewed(bundle: L10n.coreBundle) == [])
        #expect(LanguageOptions.nativeReviewed(json: Data(#"["ar","tr"]"#.utf8)) == ["ar", "tr"])
        #expect(LanguageOptions.nativeReviewed(json: Data("not json".utf8)) == [])
    }

    @Test("production picker lists System plus every language the core bundle ships, in plan order; all but English are Beta")
    func productionRows() {
        let rows = LanguageOptions.make(
            supported: LanguageOptions.supportedCodes(core: L10n.coreBundle, app: L10n.coreBundle),
            nativeReviewed: LanguageOptions.nativeReviewed(bundle: L10n.coreBundle)
        )
        let shipped = Set(AppLocale.supportedLanguages(bundle: L10n.coreBundle))
        #expect(rows.first?.code == "system")
        #expect(Set(rows.map(\.code)) == shipped.union(["system"]))
        #expect(shipped.isSuperset(of: ["en", "ar"]))
        let known = LanguageOptions.pickerOrder.filter(shipped.contains)
        #expect(rows.dropFirst().map(\.code).prefix(known.count).elementsEqual(known), "plan order")
        // native-reviewed.json is empty (Step 0), so everything except the English source is Beta.
        #expect(Set(rows.filter(\.isBeta).map(\.code)) == shipped.subtracting(["en"]))
    }
}

@Suite("Translation report URL")
struct TranslationReportTests {
    @Test("mailto URL carries the support recipient, language code and version")
    func basicURL() throws {
        let url = TranslationReport.mailtoURL(language: "ar", version: "1.7.0", key: nil)
        #expect(url.scheme == "mailto")
        #expect(url.absoluteString.hasPrefix("mailto:\(TranslationReport.recipient)?"))
        let s = url.absoluteString
        #expect(s.contains("ar"))
        #expect(s.contains("1.7.0"))
        #expect(!s.contains(" "), "spaces must be percent-encoded")
        #expect(s.contains("%20"))
        #expect(!s.contains("key%3A"), "no key line when the key is unknown")
    }

    @Test("key is included when known and reserved characters are percent-encoded")
    func keyAndEncoding() throws {
        let url = TranslationReport.mailtoURL(language: "zh-Hant", version: "1.7.0 (42)", key: "settings.language.title&x=+1")
        let s = url.absoluteString
        #expect(s.contains("zh-Hant"))
        #expect(s.contains("settings.language.title%26x%3D%2B1"))
        #expect(!s.contains("+"), "a literal + would decode to a space in some mail clients")
        let comps = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
        let body = try #require(comps.queryItems?.first { $0.name == "body" }?.value)
        #expect(body.contains("Language: zh-Hant"))
        #expect(body.contains("App version: 1.7.0 (42)"))
        #expect(body.contains("String key: settings.language.title&x=+1"))
        let subject = try #require(comps.queryItems?.first { $0.name == "subject" }?.value)
        #expect(subject.contains("zh-Hant"))
    }
}

@Suite("Launch language snapshot")
struct LaunchLanguageTests {
    private static func freshDefaults() -> (UserDefaults, String) {
        let name = "LaunchLanguageTests.\(UUID().uuidString)"
        return (UserDefaults(suiteName: name)!, name)
    }

    @Test("value is fixed after the first read even if appLanguage changes")
    func snapshotIsFixed() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let settings = SettingsManager(userDefaults: d)
        settings.appLanguage = "ar"
        let snapshot = LanguageSnapshot(
            source: { settings.appLanguage },
            supported: { AppLocale.supportedLanguages(bundle: .module) }
        )
        #expect(snapshot.value == "ar")
        settings.appLanguage = "en"
        #expect(settings.appLanguage == "en")
        #expect(snapshot.value == "ar", "the snapshot must not follow later changes")
    }

    @Test("source is read once, lazily")
    func sourceReadOnce() {
        var reads = 0
        let snapshot = LanguageSnapshot(source: { reads += 1; return "en" }, supported: { ["en"] })
        #expect(reads == 0)
        _ = snapshot.value
        _ = snapshot.value
        #expect(reads == 1)
    }

    @Test("an unsupported stored code resolves to system (no RTL English after a downgrade)")
    func unsupportedResolvesToSystem() {
        #expect(LaunchLanguage.resolve(stored: "ar", supported: ["en"]) == "system")
        #expect(LaunchLanguage.resolve(stored: "ar", supported: ["en", "ar"]) == "ar")
        #expect(LaunchLanguage.resolve(stored: "system", supported: ["en"]) == "system")
        #expect(LaunchLanguage.resolve(stored: nil, supported: ["en"]) == "system")
    }

    @Test("--uilanguage is honoured only with --uitesting, and never writes defaults")
    func uiTestLanguageOverride() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let supported = ["en", "ar"]

        let withFlag = LanguageSnapshot(
            source: { LaunchLanguage.source(arguments: ["--uitesting", "--uilanguage=ar"], stored: { LaunchLanguage.stored(in: d) }) },
            supported: { supported }
        )
        #expect(withFlag.value == "ar")
        #expect(LaunchLanguage.stored(in: d) == nil, "the override is in memory only")

        let withoutTesting = LanguageSnapshot(
            source: { LaunchLanguage.source(arguments: ["--uilanguage=ar"], stored: { LaunchLanguage.stored(in: d) }) },
            supported: { supported }
        )
        #expect(withoutTesting.value == "system", "--uilanguage without --uitesting is ignored")

        // Stored value still wins when there is no override.
        SettingsManager(userDefaults: d).appLanguage = "en"
        #expect(LaunchLanguage.source(arguments: ["--uitesting"], stored: { LaunchLanguage.stored(in: d) }) == "en")

        // An unsupported override is validated like any other code.
        let unsupported = LanguageSnapshot(
            source: { LaunchLanguage.source(arguments: ["--uitesting", "--uilanguage=xx"], stored: { nil }) },
            supported: { supported }
        )
        #expect(unsupported.value == "system")
        #expect(LaunchLanguage.uiTestLanguage(arguments: ["--uitesting", "--uilanguage="]) == nil)
    }

    @Test("stored() reads the appLanguage key SettingsManager persists")
    func storedReadsSettingsKey() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        #expect(LaunchLanguage.stored(in: d) == nil)
        SettingsManager(userDefaults: d).appLanguage = "tr"
        #expect(LaunchLanguage.stored(in: d) == "tr")
    }

    /// The Step 0 fixture check (brief Step 3): a launch with `appLanguage = ar` against a bundle
    /// that ships `ar` yields RTL and the Arabic fixture string; the environment locale is Arabic.
    @Test("launch with fixture ar → RTL, Arabic fixture string, Arabic locale")
    func fixtureArabicLaunch() {
        let (d, name) = Self.freshDefaults()
        defer { UserDefaults().removePersistentDomain(forName: name) }
        SettingsManager(userDefaults: d).appLanguage = "ar"
        let fixture = Bundle.module
        let snapshot = LanguageSnapshot(
            source: { LaunchLanguage.stored(in: d) ?? "system" },
            supported: { AppLocale.supportedLanguages(bundle: fixture) }
        )
        let launch = snapshot.value
        #expect(launch == "ar")
        #expect(L10n.layoutDirection(for: launch) == .rightToLeft)
        #expect(L10n.string("greeting", language: launch, bundle: fixture, comment: "test") == "مرحبا")
        let locale = AppLocale.make(language: launch, systemLocale: Locale(identifier: "en_US"), use24HourTime: false)
        #expect(locale.language.languageCode == .arabic)
    }

    @Test("the same ar launch against the production bundle (Arabic pilot shipped) → RTL Arabic")
    func productionArabicLaunch() {
        let snapshot = LanguageSnapshot(
            source: { "ar" },
            supported: { AppLocale.supportedLanguages(bundle: L10n.coreBundle) }
        )
        #expect(snapshot.value == "ar")
        #expect(L10n.layoutDirection(for: snapshot.value) == .rightToLeft)
        #expect(L10n.string("settings.language.title", language: snapshot.value, bundle: L10n.coreBundle,
                            comment: "test") == "اللغة")
    }

    @Test("a launch in a language the production bundle does not ship falls back to system")
    func productionUnshippedLaunchFallsBack() {
        let shipped = AppLocale.supportedLanguages(bundle: L10n.coreBundle)
        let unshipped = LanguageOptions.pickerOrder.first { !shipped.contains($0) } ?? "xx"
        let snapshot = LanguageSnapshot(
            source: { unshipped },
            supported: { shipped }
        )
        #expect(snapshot.value == "system")
    }
}

@Suite("appLanguage change notification", .serialized)
struct AppLanguageChangeNotificationTests {
    /// Observes with `object: settings` so other suites' posts (run in parallel) are not counted.
    @Test("a local appLanguage change posts settingsDidChange; an equal assignment does not")
    func postsSettingsDidChange() {
        let name = "AppLanguageChangeNotificationTests.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let settings = SettingsManager(userDefaults: UserDefaults(suiteName: name)!)
        var posts = 0
        let token = NotificationCenter.default.addObserver(forName: .settingsDidChange, object: settings, queue: nil) { _ in
            posts += 1
        }
        defer { NotificationCenter.default.removeObserver(token) }
        settings.appLanguage = "en"
        let afterChange = posts
        settings.appLanguage = "en"
        #expect(afterChange >= 1)
        #expect(posts == afterChange)
    }
}

/// Fix round 1 — Step 0 must be invisible to existing users: a "system" launch never injects
/// `\.locale` / `\.layoutDirection` (the system defaults are inherited exactly as before), and
/// any direction decision for "system" uses the languages the app ships, not the raw OS list.
@Suite("Language environment decision")
struct LanguageEnvironmentTests {
    @Test("system + Arabic device + English-only bundle: no injection, LTR, effective language en")
    func systemOnArabicDeviceStaysUntouched() {
        let r = LanguageEnvironment.resolve(launchLanguage: "system", supported: ["en"], preferred: ["ar"],
                                            systemLocale: Locale(identifier: "ar_SA"), explicitUse24HourTime: nil)
        #expect(r.locale == nil)
        #expect(r.isRightToLeft == nil)
        #expect(r.effectiveLanguage == "en")
        #expect(r.effectiveIsRightToLeft == false)
    }

    @Test("system for ur, fa and ps devices with an English-only bundle: no injection, LTR")
    func systemOnOtherRTLDevices() {
        for device in ["ur-PK", "fa-IR", "ps-AF"] {
            let r = LanguageEnvironment.resolve(launchLanguage: "system", supported: ["en"], preferred: [device],
                                                systemLocale: .current, explicitUse24HourTime: true)
            #expect(r.locale == nil && r.isRightToLeft == nil, "\(device)")
            #expect(r.effectiveIsRightToLeft == false, "\(device)")
        }
    }

    @Test("system on an Arabic device when the bundle ships ar: still no injection; effective ar is RTL")
    func systemWhenArShips() {
        let r = LanguageEnvironment.resolve(launchLanguage: "system", supported: ["en", "ar"], preferred: ["ar-SA"],
                                            systemLocale: Locale(identifier: "ar_SA"), explicitUse24HourTime: nil)
        #expect(r.locale == nil && r.isRightToLeft == nil)
        #expect(r.effectiveLanguage == "ar")
        #expect(r.effectiveIsRightToLeft == true)
    }

    @Test("explicit validated ar injects an Arabic locale and RTL")
    func explicitArabic() throws {
        let r = LanguageEnvironment.resolve(launchLanguage: "ar", supported: ["en", "ar"], preferred: ["en"],
                                            systemLocale: Locale(identifier: "en_US"), explicitUse24HourTime: true)
        let locale = try #require(r.locale)
        #expect(locale.language.languageCode == .arabic)
        #expect(locale.hourCycle == .zeroToTwentyThree)
        #expect(r.isRightToLeft == true)
    }

    @Test("a stale explicit ar the bundle no longer ships is treated as system: no injection")
    func staleArabic() {
        let r = LanguageEnvironment.resolve(launchLanguage: "ar", supported: ["en"], preferred: ["en"],
                                            systemLocale: Locale(identifier: "en_US"), explicitUse24HourTime: nil)
        #expect(r.locale == nil && r.isRightToLeft == nil)
        #expect(r.effectiveIsRightToLeft == false)
    }

    @Test("explicit en injects an English locale, LTR")
    func explicitEnglish() {
        let r = LanguageEnvironment.resolve(launchLanguage: "en", supported: ["en"], preferred: ["ar"],
                                            systemLocale: Locale(identifier: "ar_SA"), explicitUse24HourTime: nil)
        #expect(r.locale?.language.languageCode == .english)
        #expect(r.isRightToLeft == false)
    }
}

@Suite("Explicit 24-hour setting")
struct ExplicitUse24HourTests {
    @Test("unset → nil; set (even to false) → the value")
    func explicitness() {
        let name = "ExplicitUse24HourTests.\(UUID().uuidString)"
        defer { UserDefaults().removePersistentDomain(forName: name) }
        let d = UserDefaults(suiteName: name)!
        #expect(SettingsManager(userDefaults: d).explicitUse24HourTime == nil)
        #expect(SettingsManager.explicitUse24HourTime(in: d) == nil)
        let s = SettingsManager(userDefaults: d)
        s.use24HourTime = true
        s.use24HourTime = false
        #expect(s.explicitUse24HourTime == false)
        #expect(SettingsManager.explicitUse24HourTime(in: d) == false)
    }
}
