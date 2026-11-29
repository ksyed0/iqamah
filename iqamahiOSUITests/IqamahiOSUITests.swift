// IqamahiOSUITests.swift
// TC-0101–TC-0107 (AC-0327–AC-0333, US-0067, EPIC-0015) — iPhone / iPad XCUITests.
//
// Every query is by accessibility identifier (keyed on `PrayerID.storageKey`, never on the
// displayed, translatable text) or by element type. Where a TC is worded in terms of text or
// colour, the identifier that encodes the same fact is asserted and the mapping is documented in
// docs/i18n/xcuitest-traceability.md:
//   - TC-0104 "amber pill labelled No alert": the Sunrise row renders `alertPill-Sunrise` (the
//     amber alert-tone pill) instead of `adhaanPill-Sunrise`; colour is covered by snapshots.
//   - TC-0105 "Global Visibility map section": the MapKit view is found by element type (`maps`).
//   - TC-0107 "mat and Ka'bah icon": the compass is ONE accessibility element (children ignored,
//     a VoiceOver design choice), so the mat and Ka'bah images are not in the tree; the test
//     asserts the compass element, its bearing label and a usable size, and the images are
//     covered by the QiblahCompassView snapshot (TC-0084).
// TC-0108 (iPad two-panel layout) lives in IqamahAdaptiveLayoutUITests.testIPadLandscapeSideBySide.
//
// The suite applies to ordinary iPhones and iPads only. It skips on the Vision Pro iPad-compat
// window (model "RealityDevice…"; IqamahvisionOSUITests covers visionOS) and on the iPhone Duo
// ("iPhone19,4"), whose lit screen decides between the one-column and two-panel layouts
// (IqamahAdaptiveLayoutUITests covers it), so the geometry assumed here does not hold.

import XCTest

final class IqamahiOSUITests: XCTestCase {
    private var app: XCUIApplication!

    private var env: [String: String] { ProcessInfo.processInfo.environment }
    private var modelIdentifier: String { env["SIMULATOR_MODEL_IDENTIFIER"] ?? "" }
    private var deviceName: String { env["SIMULATOR_DEVICE_NAME"] ?? "" }
    private static let duoModelIdentifier = "iPhone19,4"
    private var isDuo: Bool { modelIdentifier == Self.duoModelIdentifier }
    private var isIPhoneOrIPad: Bool {
        if isDuo {
            return false
        }
        // On a physical device there is no SIMULATOR_* environment: treat it as applicable.
        if modelIdentifier.isEmpty, deviceName.isEmpty {
            return true
        }
        return modelIdentifier.hasPrefix("iPhone") || modelIdentifier.hasPrefix("iPad")
            || deviceName.hasPrefix("iPhone") || deviceName.hasPrefix("iPad")
    }

    private static let allPrayerKeys = ["Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha"]

    override func setUpWithError() throws {
        continueAfterFailure = false
        try XCTSkipUnless(isIPhoneOrIPad, "iPhone/iPad suite (got \(modelIdentifier) \(deviceName))")
        XCUIDevice.shared.orientation = .portrait
    }

    override func tearDownWithError() throws {
        app?.terminate()
        app = nil
    }

    // MARK: - Helpers

    private func launch(extraArguments: [String] = []) {
        app = XCUIApplication()
        app.launchArguments = UILaunch.arguments(language: nil, forceRTL: false, pseudo: false) + extraArguments
        app.launch()
    }

    private func launchOnTimes(file: StaticString = #filePath, line: UInt = #line) {
        launch()
        XCTAssertTrue(element("prayerRow-Fajr").waitForExistence(timeout: 15),
                      "Times tab should load with --uitesting", file: file, line: line)
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier].firstMatch
    }

    private func elements(withIdentifierPrefix prefix: String) -> XCUIElementQuery {
        app.descendants(matching: .any).matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix))
    }

    private func openHilalWatch(file: StaticString = #filePath, line: UInt = #line) {
        launchOnTimes(file: file, line: line)
        let button = app.buttons["hilalWatchButton"].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 5), "hilalWatchButton missing", file: file, line: line)
        button.tap()
        XCTAssertTrue(app.buttons["exportHilalButton"].waitForExistence(timeout: 10),
                      "Hilal Watch sheet should open (exportHilalButton in its toolbar)", file: file, line: line)
    }

    // MARK: - TC-0101 (AC-0327): all six prayer rows visible without scrolling

    func testAllSixPrayersVisible() {
        launchOnTimes()
        for key in Self.allPrayerKeys {
            let row = element("prayerRow-\(key)")
            XCTAssertTrue(row.waitForExistence(timeout: 4), "prayerRow-\(key) should exist")
            XCTAssertTrue(row.isHittable, "prayerRow-\(key) should be on screen without scrolling")
        }
    }

    // MARK: - TC-0102 (AC-0328): exactly one row carries the NEXT badge

    func testNextPrayerHighlightedInGold() {
        launchOnTimes()
        XCTAssertTrue(app.staticTexts["nextBadge"].firstMatch.waitForExistence(timeout: 5),
                      "Today's next prayer should carry the NEXT badge")
        XCTAssertEqual(app.staticTexts.matching(identifier: "nextBadge").count, 1,
                       "Exactly one row carries the NEXT badge")
    }

    // MARK: - TC-0103 (AC-0329): tapping Asr expands the chip tray (alert tones + adhaan)

    func testTappingPrayerRowExpandsChipTray() {
        launchOnTimes()
        XCTAssertEqual(elements(withIdentifierPrefix: "adhaanOption-").count, 0,
                       "No chip tray is open at launch")
        let asr = element("prayerRow-Asr")
        XCTAssertTrue(asr.waitForExistence(timeout: 4))
        asr.tap()
        XCTAssertTrue(elements(withIdentifierPrefix: "adhaanOption-tone_").firstMatch.waitForExistence(timeout: 4),
                      "Asr tray should offer at least one alert-tone chip")
        XCTAssertTrue(elements(withIdentifierPrefix: "adhaanOption-adhaan_").firstMatch.exists,
                      "Asr tray should offer at least one adhaan chip")
    }

    // MARK: - TC-0104 (AC-0330): Sunrise shows the alert pill and an alert-only tray

    func testSunriseRowShowsAmberPill() {
        launchOnTimes()
        let pill = element("alertPill-Sunrise")
        XCTAssertTrue(pill.waitForExistence(timeout: 4),
                      "Sunrise should show the (amber) alert-tone pill")
        // Positive control: prayer rows do render `adhaanPill-<key>`, so its absence on Sunrise is real.
        XCTAssertTrue(element("adhaanPill-Fajr").waitForExistence(timeout: 4),
                      "Prayer rows should show an adhaan pill (control for the Sunrise check)")
        XCTAssertFalse(element("adhaanPill-Sunrise").exists, "Sunrise must not show an adhaan pill")
        XCTAssertFalse(pill.label.isEmpty, "The alert pill should carry a label")

        element("prayerRow-Sunrise").tap()
        XCTAssertTrue(elements(withIdentifierPrefix: "adhaanOption-tone_").firstMatch.waitForExistence(timeout: 4),
                      "Sunrise tray should offer alert tones")
        XCTAssertEqual(elements(withIdentifierPrefix: "adhaanOption-adhaan_").count, 0,
                       "Sunrise tray must offer no adhaan recordings")
    }

    // MARK: - TC-0105 (AC-0331): Hilal Watch sheet opens with the map

    func testHilalWatchSheetOpens() {
        openHilalWatch()
        XCTAssertTrue(app.maps.firstMatch.waitForExistence(timeout: 20),
                      "Hilal Watch should show the global visibility map")
        XCTAssertFalse(element("prayerRow-Fajr").isHittable,
                       "The Hilal Watch cover should be full screen over the Times tab")
    }

    // MARK: - TC-0106 (AC-0332): Export opens the share sheet

    func testHilalWatchExportOpensShareSheet() {
        openHilalWatch()
        // Let the map settle before exporting (the sheet hides the live map while exporting).
        _ = app.maps.firstMatch.waitForExistence(timeout: 20)
        app.buttons["exportHilalButton"].tap()
        // UIActivityViewController's own (system, non-localised) identifier.
        let share = app.otherElements["ActivityListView"].firstMatch
        XCTAssertTrue(share.waitForExistence(timeout: 5),
                      "The share sheet should appear after Export (TC budget 3 s; 2 s simulator headroom)")
        XCTAssertEqual(app.state, .runningForeground, "The app should not crash while sharing")
    }

    // MARK: - TC-0107 (AC-0333): Qiblah tab compass

    func testQiblaCompassVisible() {
        launch(extraArguments: ["--startTab=1"])
        let compass = element("qiblahCompass")
        XCTAssertTrue(compass.waitForExistence(timeout: 10), "Qiblah tab should show the compass")
        XCTAssertTrue(element("qiblahBearing").exists, "The bearing label accompanies the compass")
        let frame = compass.frame
        XCTAssertGreaterThan(min(frame.width, frame.height), 150, "Compass should be drawn at a usable size")
        XCTAssertFalse(compass.label.isEmpty, "Compass is one labelled accessibility element")
    }

    // MARK: - F7 / B2: one-time Beta notice and the brand title

    /// `ar` is a Beta language (no native review). Skips until the catalogs ship it, like the other Arabic tests.
    private func requireArabicShipped(file: StaticString = #filePath) throws {
        guard let ships = UILaunch.catalogShips(language: "ar", testFile: file) else {
            let reason = "IqamahCore catalog not readable from the test runner; cannot tell whether ar ships"
            if UILaunch.isCI {
                XCTFail(reason)
                return
            }
            throw XCTSkip(reason)
        }
        try XCTSkipUnless(ships, "ar is not shipped in the catalogs yet")
    }

    private func launch(language: String?, showBetaNotice: Bool) {
        app = XCUIApplication()
        app.launchArguments = UILaunch.arguments(language: language, forceRTL: false, pseudo: false,
                                                 showBetaNotice: showBetaNotice)
        app.launch()
    }

    func testBetaNoticeAppearsForArabicWithFlagAndDismisses() throws {
        try requireArabicShipped()
        launch(language: "ar", showBetaNotice: true)
        let alert = app.alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: 15), "Beta notice should appear for a Beta language")
        XCTAssertTrue(alert.staticTexts["ترجمة تجريبية"].exists, "Notice title is the Arabic string")
        XCTAssertTrue(alert.buttons["الإبلاغ عن مشكلة في الترجمة"].exists, "Report a translation issue is offered")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "beta-notice-ar"
        attachment.lifetime = .keepAlways
        add(attachment)
        alert.buttons["حسنًا"].tap()
        XCTAssertFalse(alert.exists, "OK dismisses the notice")
        XCTAssertTrue(element("prayerRow-Fajr").waitForExistence(timeout: 10), "The app is usable behind the notice")
    }

    func testBetaNoticeIsSuppressedInUITestLaunchesByDefault() throws {
        try requireArabicShipped()
        launch(language: "ar", showBetaNotice: false)
        XCTAssertTrue(element("prayerRow-Fajr").waitForExistence(timeout: 15))
        XCTAssertFalse(app.alerts.firstMatch.waitForExistence(timeout: 2), "No notice without --show-beta-notice")
    }

    func testBetaNoticeNeverAppearsForEnglish() {
        launch(language: nil, showBetaNotice: true)
        XCTAssertTrue(element("prayerRow-Fajr").waitForExistence(timeout: 15))
        XCTAssertFalse(app.alerts.firstMatch.waitForExistence(timeout: 2), "English is never Beta")
    }

    func testBrandTitleIsOneHeaderElementInEnglishAndArabic() throws {
        launchOnTimes()
        let english = element("brandTitle")
        XCTAssertTrue(english.waitForExistence(timeout: 5), "Header shows the brand title")
        XCTAssertEqual(english.label, "Iqamah", "VoiceOver reads the Latin name only")
        app.terminate()
        try requireArabicShipped()
        launch(language: "ar", showBetaNotice: false)
        let arabic = element("brandTitle")
        XCTAssertTrue(arabic.waitForExistence(timeout: 15), "Header shows the brand title in Arabic")
        XCTAssertEqual(arabic.label, "Iqamah")
        let screenWidth = app.windows.firstMatch.frame.width
        XCTAssertGreaterThan(arabic.frame.width, 60, "The combined title has room")
        XCTAssertLessThanOrEqual(arabic.frame.maxX, screenWidth, "The title stays on screen in RTL")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "brand-title-ar"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
