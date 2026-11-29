import Foundation
import IqamahCore
import Testing
@testable import iqamah_iOS

/// i18n Task 11 - Live Activity `ContentState` gains an optional stable `nextPrayerID`.
/// ActivityKit persists encoded states across app versions, so a state encoded by the previous
/// shape must still decode.
@Suite("Live Activity ContentState (i18n Task 11)")
@MainActor
struct LiveActivityStateTests {
    // Hand-built from the Codable keys of the shape shipped before this task (no nextPrayerID).
    // Dates use JSONDecoder's default strategy: seconds since the 2001 reference date.
    private let legacyJSON = Data("""
    {"nextPrayerName":"Fajr","nextPrayerTime":788000000,"followingPrayerName":"Dhuhr",\
    "moonPhase":0.5,"hijriDateString":"1 Muharram 1448"}
    """.utf8)

    private let legacyFastingJSON = Data("""
    {"nextPrayerName":"Maghrib","nextPrayerTime":788000000,"followingPrayerName":"Isha",\
    "moonPhase":0.25,"hijriDateString":"9 Ramadan 1447","fastingActive":true,"fastingTriggerRaw":"autoRamadan"}
    """.utf8)

    @Test("JSON from the previous ContentState shape (no nextPrayerID) still decodes")
    func decodesLegacyShape() throws {
        let state = try JSONDecoder().decode(PrayerActivityAttributes.ContentState.self, from: legacyJSON)
        #expect(state.nextPrayerName == "Fajr")
        #expect(state.followingPrayerName == "Dhuhr")
        #expect(state.hijriDateString == "1 Muharram 1448")
        #expect(state.nextPrayerID == nil)
        #expect(state.fastingActive == nil)
    }

    @Test("v1.6-shaped JSON (fasting fields, no nextPrayerID) still decodes")
    func decodesLegacyFastingShape() throws {
        let state = try JSONDecoder().decode(PrayerActivityAttributes.ContentState.self, from: legacyFastingJSON)
        #expect(state.nextPrayerName == "Maghrib")
        #expect(state.fastingActive == true)
        #expect(state.fastingTriggerRaw == "autoRamadan")
        #expect(state.nextPrayerID == nil)
    }

    @Test("a state with nextPrayerID round-trips and keeps the legacy fields")
    func roundTrips() throws {
        let state = PrayerActivityAttributes.ContentState(
            nextPrayerName: "Asr", nextPrayerTime: Date(timeIntervalSinceReferenceDate: 788_000_000),
            followingPrayerName: "Maghrib", moonPhase: 0.75, hijriDateString: "2 Safar 1448",
            fastingActive: false, fastingTriggerRaw: nil, nextPrayerID: "asr")
        let decoded = try JSONDecoder().decode(
            PrayerActivityAttributes.ContentState.self, from: JSONEncoder().encode(state))
        #expect(decoded == state)
        #expect(decoded.nextPrayerID == "asr")
        #expect(decoded.nextPrayerName == "Asr")
    }

    @Test("a state without nextPrayerID round-trips as nil")
    func roundTripsNil() throws {
        let state = PrayerActivityAttributes.ContentState(
            nextPrayerName: "Isha", nextPrayerTime: Date(timeIntervalSinceReferenceDate: 788_000_000),
            followingPrayerName: "Fajr", moonPhase: 0.1, hijriDateString: "3 Safar 1448")
        let decoded = try JSONDecoder().decode(
            PrayerActivityAttributes.ContentState.self, from: JSONEncoder().encode(state))
        #expect(decoded == state)
        #expect(decoded.nextPrayerID == nil)
    }

    @Test("PrayerActivityManager fills nextPrayerID with the PrayerID raw value of the next prayer")
    func managerFillsNextPrayerID() throws {
        let settings = SettingsManager.iOSStub()
        let state = try #require(PrayerActivityManager.shared.buildContentState(settings: settings))
        let id = try #require(state.nextPrayerID)
        #expect(PrayerID(rawValue: id) != nil)
        #expect(PrayerID(legacyName: state.nextPrayerName)?.rawValue == id)
    }

    @Test("hijriDateString: an unshipped language (tr) reads as system, so it cannot alter the text")
    func hijriStringIgnoresUnshippedLanguage() throws {
        let settings = SettingsManager.iOSStub()
        settings.appLanguage = "system"
        let before = try #require(PrayerActivityManager.shared.buildContentState(settings: settings))
        settings.appLanguage = "xx" // a code no catalog ships ("tr" ships since the ENH-0019 waves)
        let after = try #require(PrayerActivityManager.shared.buildContentState(settings: settings))
        #expect(before.hijriDateString == after.hijriDateString)
    }

    @Test("hijriDateString follows the live language when it is ar (i18n Task 15d, F3)")
    func hijriStringFollowsArabic() throws {
        let settings = SettingsManager.iOSStub()
        settings.appLanguage = "system"
        let english = try #require(PrayerActivityManager.shared.buildContentState(settings: settings))
        settings.appLanguage = "ar"
        let arabic = try #require(PrayerActivityManager.shared.buildContentState(settings: settings))
        #expect(!english.hijriDateString.unicodeScalars.contains { (0x0600 ... 0x06FF).contains($0.value) })
        #expect(arabic.hijriDateString.unicodeScalars.contains { (0x0600 ... 0x06FF).contains($0.value) })
    }
}

@Suite("Watch settings payload (i18n Task 11)")
@MainActor
struct WatchSettingsPayloadTests {
    @Test("the payload carries appLanguage under SettingsManager's appLanguage key")
    func payloadHasAppLanguage() {
        let settings = SettingsManager.iOSStub()
        #expect(SettingsManager.appLanguageDefaultsKey == "appLanguage")
        let defaultPayload = WatchSettingsPayload.make(settings: settings)
        #expect(defaultPayload[SettingsManager.appLanguageDefaultsKey] as? String == "system")
        settings.appLanguage = "tr"
        let payload = WatchSettingsPayload.make(settings: settings)
        #expect(payload[SettingsManager.appLanguageDefaultsKey] as? String == "tr")
        // The pre-existing keys are untouched.
        #expect(payload["calculationMethod"] as? String == settings.calculationMethod.rawValue)
        #expect(payload["use24HourTime"] as? Bool == settings.use24HourTime)
        #expect(payload["selectedCityTimezone"] as? String == "America/Toronto")
    }
}
