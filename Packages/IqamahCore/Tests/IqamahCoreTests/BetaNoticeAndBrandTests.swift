import Foundation
@testable import IqamahCore
import Testing

@Suite("Beta notice")
struct BetaNoticeTests {
    private let reviewed: Set<String> = ["tr"]

    @Test("shows once for a Beta language")
    func showsForBeta() {
        #expect(BetaNotice.shouldShowNotice(language: "ar", seen: [], nativeReviewed: reviewed))
        #expect(!BetaNotice.shouldShowNotice(language: "ar", seen: ["ar"], nativeReviewed: reviewed))
    }

    @Test("seen is per language code")
    func perLanguage() {
        #expect(BetaNotice.shouldShowNotice(language: "ur", seen: ["ar"], nativeReviewed: reviewed))
    }

    @Test("never for English, a natively reviewed language, or an unresolved system value")
    func neverFor() {
        #expect(!BetaNotice.shouldShowNotice(language: "en", seen: [], nativeReviewed: reviewed))
        #expect(!BetaNotice.shouldShowNotice(language: "en-GB", seen: [], nativeReviewed: reviewed))
        #expect(!BetaNotice.shouldShowNotice(language: "tr", seen: [], nativeReviewed: reviewed))
        #expect(!BetaNotice.shouldShowNotice(language: "system", seen: [], nativeReviewed: reviewed))
        #expect(!BetaNotice.shouldShowNotice(language: "", seen: [], nativeReviewed: reviewed))
    }

    @Test("UI-test launches suppress the notice unless the flag is passed")
    func uiTestGating() {
        #expect(BetaNotice.isSuppressed(arguments: ["--uitesting", "--uilanguage=ar"]))
        #expect(!BetaNotice.isSuppressed(arguments: ["--uitesting", "--show-beta-notice"]))
        #expect(!BetaNotice.isSuppressed(arguments: []))
        // The flag alone (production launch) changes nothing.
        #expect(!BetaNotice.isSuppressed(arguments: ["--show-beta-notice"]))
        #expect(!BetaNotice.isForced(arguments: ["--show-beta-notice"]))
        #expect(BetaNotice.isForced(arguments: ["--uitesting", "--show-beta-notice"]))
    }

    @Test("store records seen languages locally and drives shouldPresent")
    func storeRoundTrip() throws {
        let suite = "BetaNoticeTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = BetaNoticeStore(defaults: defaults)
        #expect(store.seenLanguages.isEmpty)
        #expect(BetaNotice.shouldPresent(language: "ar", arguments: [], store: store, nativeReviewed: reviewed))
        store.markSeen("ar")
        store.markSeen("ar")
        #expect(store.seenLanguages == ["ar"])
        #expect(!BetaNotice.shouldPresent(language: "ar", arguments: [], store: store, nativeReviewed: reviewed))
        #expect(BetaNotice.shouldPresent(language: "ur", arguments: [], store: store, nativeReviewed: reviewed))
        // Forced UI-test launch ignores what was recorded.
        #expect(BetaNotice.shouldPresent(language: "ar", arguments: ["--uitesting", "--show-beta-notice"],
                                         store: store, nativeReviewed: reviewed))
        // Plain UI-test launch never shows it.
        #expect(!BetaNotice.shouldPresent(language: "ur", arguments: ["--uitesting"], store: store, nativeReviewed: reviewed))
    }

    @Test("English-effective users are never prompted, whatever the real review list says")
    func englishNeverPrompted() {
        #expect(!BetaNotice.shouldShowNotice(language: "en", seen: []))
    }
}

@Suite("Brand")
struct BrandTests {
    @Test("names and combined title")
    func names() {
        #expect(Brand.displayName == "Iqamah")
        #expect(Brand.arabicName == "إقامة")
        #expect(Brand.combined == "Iqamah · إقامة")
        #expect(Brand.combined.hasPrefix(Brand.displayName), "Latin brand first, so the title stays LTR")
        #expect(Brand.leftToRightMark == "\u{200E}")
    }
}
