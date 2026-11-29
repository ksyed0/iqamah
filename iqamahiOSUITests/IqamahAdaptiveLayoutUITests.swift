// IqamahAdaptiveLayoutUITests.swift
// i18n Task 13 — spec §6.7: adaptive two-panel Times layout on iPad (incl. iPad mini) and the
// iPhone Duo, plus the iPhone portrait-only guarantee.
//
// The layout container carries `panelArrangement-<single|sideBySide|stacked>`; the two panels
// carry `panel-prayers` and `panel-now`. Each test skips (never fails) on a simulator it does not
// apply to: the Duo is detected by SIMULATOR_MODEL_IDENTIFIER == "iPhone19,4", and which Duo screen
// is lit is read from the app window's size, since posture is driven outside the test (see
// scripts/duo-smoke.sh).

import XCTest

final class IqamahAdaptiveLayoutUITests: XCTestCase {
    private var app: XCUIApplication!

    private static let duoModelIdentifier = "iPhone19,4"
    private var env: [String: String] { ProcessInfo.processInfo.environment }
    private var modelIdentifier: String { env["SIMULATOR_MODEL_IDENTIFIER"] ?? "" }
    private var deviceName: String { env["SIMULATOR_DEVICE_NAME"] ?? "" }
    private var isDuo: Bool { modelIdentifier == Self.duoModelIdentifier }
    private var isIPad: Bool { modelIdentifier.hasPrefix("iPad") || deviceName.hasPrefix("iPad") }
    /// An ordinary iPhone (not the Duo). This suite also runs in the visionOS iPad-compat window
    /// (model "RealityDevice…"), where none of these idiom- or orientation-based tests apply.
    private var isOrdinaryIPhone: Bool { modelIdentifier.hasPrefix("iPhone") && !isDuo }
    /// XCUIDevice orientation only means something on a phone or iPad.
    private var canRotate: Bool { isIPad || isDuo || isOrdinaryIPhone }

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        if canRotate { XCUIDevice.shared.orientation = .portrait }
        app?.terminate()
        app = nil
    }

    // MARK: - Helpers

    private func launch() {
        app = XCUIApplication()
        app.launchArguments = UILaunch.arguments(language: nil, forceRTL: false, pseudo: false)
        app.launch()
        XCTAssertTrue(element("prayerRow-Fajr").waitForExistence(timeout: 15),
                      "Times tab should load with --uitesting")
    }

    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier].firstMatch
    }

    private func arrangement(_ name: String) -> XCUIElement {
        element("panelArrangement-\(name)")
    }

    private var windowSize: CGSize { app.windows.firstMatch.frame.size }

    /// The strict rule from spec §6.7 (the sizes tested here sit far from every boundary, so the
    /// app's hysteresis never matters).
    private func expectedArrangement(for size: CGSize) -> String {
        let w = size.width, h = size.height
        if w < 600 { return "single" }
        if w >= 640, w >= 1.1 * h, h >= 560 { return "sideBySide" }
        return h >= 560 ? "stacked" : "single"
    }

    private func assertStacked(file: StaticString = #filePath, line: UInt = #line) {
        let prayers = element("panel-prayers"), now = element("panel-now")
        XCTAssertTrue(prayers.waitForExistence(timeout: 5), "Panel 1 missing", file: file, line: line)
        XCTAssertTrue(now.exists, "Panel 2 missing", file: file, line: line)
        XCTAssertGreaterThanOrEqual(now.frame.minY, prayers.frame.maxY - 2,
                                    "Panel 2 should sit below Panel 1 when stacked", file: file, line: line)
    }

    private func assertSideBySide(file: StaticString = #filePath, line: UInt = #line) {
        let prayers = element("panel-prayers"), now = element("panel-now")
        XCTAssertTrue(prayers.waitForExistence(timeout: 5), "Panel 1 missing", file: file, line: line)
        XCTAssertTrue(now.exists, "Panel 2 missing", file: file, line: line)
        // English (LTR): Panel 1 leading = left.
        XCTAssertGreaterThanOrEqual(now.frame.minX, prayers.frame.maxX - 2,
                                    "Panel 2 should sit beside Panel 1", file: file, line: line)
    }

    /// Panel 2 content: hero (Hijri + Hilal Watch) and its own compass/bearing; the Qiblah tab's
    /// `qiblahCompass` identifier is not reused.
    private func assertNowPanelContent(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element("panelQiblaCompass").waitForExistence(timeout: 5),
                      "Panel 2 compass missing", file: file, line: line)
        XCTAssertTrue(element("panelQiblaBearing").exists, "Panel 2 bearing missing", file: file, line: line)
        XCTAssertTrue(element("hilalWatchButton").exists, "Hero card missing", file: file, line: line)
        XCTAssertFalse(element("qiblahCompass").exists,
                       "Times tab must not reuse the Qiblah tab compass identifier", file: file, line: line)
    }

    /// Two-panel layouts show Today and Tomorrow; only today's table may carry NEXT.
    private func assertExactlyOneNextBadge(file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(app.staticTexts["nextBadge"].firstMatch.waitForExistence(timeout: 5),
                      "Today's next prayer should show NEXT", file: file, line: line)
        XCTAssertEqual(app.staticTexts.matching(identifier: "nextBadge").count, 1,
                       "Exactly one NEXT badge (today)", file: file, line: line)
        XCTAssertEqual(app.staticTexts.matching(identifier: "nextBadge-tomorrow").count, 0,
                       "Tomorrow's table must never show NEXT", file: file, line: line)
        XCTAssertTrue(element("prayerRow-Fajr-tomorrow").exists,
                      "Tomorrow's table should be present", file: file, line: line)
    }

    // MARK: - iPad

    func testIPadMiniPortraitStacksPanels() throws {
        try XCTSkipUnless(deviceName.hasPrefix("iPad mini"), "Needs an iPad mini simulator (got \(deviceName))")
        XCUIDevice.shared.orientation = .portrait
        launch()
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 5),
                      "iPad mini portrait (\(windowSize)) should stack the two panels")
        assertStacked()
        assertNowPanelContent()
        assertExactlyOneNextBadge()
    }

    func testIPadLandscapeSideBySide() throws {
        try XCTSkipUnless(isIPad, "Needs an iPad simulator (got \(deviceName))")
        launch()
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(arrangement("sideBySide").waitForExistence(timeout: 8),
                      "iPad landscape (\(windowSize)) should place the panels side by side")
        assertSideBySide()
        assertNowPanelContent()
        assertExactlyOneNextBadge()
        // Rotating back keeps the app on the Times tab, now stacked.
        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 8),
                      "iPad portrait (\(windowSize)) should stack after rotating back")
        XCTAssertTrue(element("prayerRow-Fajr").exists)
    }

    func testIPadStackedPrayerShareStaysWithinBounds() throws {
        try XCTSkipUnless(isIPad, "Needs an iPad simulator (got \(deviceName))")
        XCUIDevice.shared.orientation = .portrait
        launch()
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 8))
        let prayers = element("panel-prayers"), now = element("panel-now")
        let total = prayers.frame.height + now.frame.height
        XCTAssertGreaterThanOrEqual(prayers.frame.height, total * 0.44, "Panel 1 keeps at least ~45%")
        XCTAssertLessThanOrEqual(prayers.frame.height, total * 0.63, "Panel 1 never takes more than ~62%")
    }

    func testIPadStackedPrayerPanelScrollsToSunnah() throws {
        try XCTSkipUnless(isIPad, "Needs an iPad simulator (got \(deviceName))")
        XCUIDevice.shared.orientation = .portrait
        launch()
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 8))
        let prayers = element("panel-prayers")
        let tahajjud = app.staticTexts["Tahajjud"].firstMatch
        var swipes = 0
        while !(tahajjud.exists && tahajjud.isHittable), swipes < 4 {
            prayers.swipeUp()
            swipes += 1
        }
        XCTAssertTrue(tahajjud.exists && tahajjud.isHittable,
                      "Scrolling Panel 1 must reveal the Sunnah rows (Tahajjud)")
        XCTAssertTrue(element("panelQiblaCompass").exists, "Panel 2 stays in place while Panel 1 scrolls")
    }

    func testIPadTabsRoundTripKeepsTwoPanelArrangement() throws {
        try XCTSkipUnless(isIPad, "Needs an iPad simulator (got \(deviceName))")
        XCUIDevice.shared.orientation = .portrait
        launch()
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 8))
        app.buttons["Qiblah"].firstMatch.tap()
        XCTAssertTrue(element("qiblahCompass").waitForExistence(timeout: 8), "Qiblah tab should show its compass")
        XCTAssertFalse(arrangement("stacked").exists, "The two-panel container belongs to the Times tab only")
        app.buttons["Settings"].firstMatch.tap()
        XCTAssertFalse(element("qiblahCompass").exists)
        app.buttons["Times"].firstMatch.tap()
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 8),
                      "Returning to Times restores the two-panel arrangement")
        assertNowPanelContent()
        assertExactlyOneNextBadge()
    }

    // MARK: - iPhone Duo

    func testDuoOuterScreenSingle() throws {
        try XCTSkipUnless(isDuo, "Needs the iPhone Duo simulator (\(Self.duoModelIdentifier))")
        launch()
        try XCTSkipIf(min(windowSize.width, windowSize.height) >= 600,
                      "Inner screen is lit (window \(windowSize)); close the Duo for this test")
        XCTAssertTrue(arrangement("single").waitForExistence(timeout: 5),
                      "Duo outer screen (\(windowSize)) keeps the one-column layout")
        XCTAssertFalse(element("panel-now").exists, "No Panel 2 on the outer screen")
        // Ordinary-phone rule: the outer screen stays portrait.
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(2)
        XCTAssertLessThan(windowSize.width, windowSize.height, "Outer screen must stay portrait")
    }

    func testDuoInnerScreenTwoPanels() throws {
        try XCTSkipUnless(isDuo, "Needs the iPhone Duo simulator (\(Self.duoModelIdentifier))")
        launch()
        try XCTSkipIf(min(windowSize.width, windowSize.height) < 600,
                      "Outer screen is lit (window \(windowSize)); open the Duo flat for this test")
        // The inner screen opens in either orientation depending on the simulator's state, and
        // XCUIDevice.orientation does not rotate the Duo simulator. So the check follows the window
        // the app actually got: two panels, stacked when portrait and side by side when landscape.
        let first = expectedArrangement(for: windowSize)
        XCTAssertNotEqual(first, "single", "The inner screen (\(windowSize)) must show two panels")
        XCTAssertTrue(arrangement(first).waitForExistence(timeout: 8),
                      "Duo inner screen (\(windowSize)) should resolve to \(first)")
        first == "stacked" ? assertStacked() : assertSideBySide()
        assertNowPanelContent()
        assertExactlyOneNextBadge()
        // If the runner can rotate it, the other orientation must resolve correctly too.
        let before = windowSize
        XCUIDevice.shared.orientation = before.width > before.height ? .portrait : .landscapeLeft
        sleep(3)
        if windowSize != before {
            let second = expectedArrangement(for: windowSize)
            XCTAssertTrue(arrangement(second).waitForExistence(timeout: 8),
                          "Duo inner screen after rotating (\(windowSize)) should resolve to \(second)")
        }
    }

    func testDuoHalfOpenArrangementMatchesLitScreen() throws {
        try XCTSkipUnless(isDuo, "Needs the iPhone Duo simulator (\(Self.duoModelIdentifier))")
        launch()
        // No hinge API is assumed: whatever screen half-open lights, the layout follows its size.
        let expected = expectedArrangement(for: windowSize)
        XCTAssertTrue(arrangement(expected).waitForExistence(timeout: 8),
                      "Window \(windowSize) should resolve to \(expected)")
        if expected != "single" { assertNowPanelContent() }
    }

    // MARK: - iPhone

    func testOrdinaryIPhoneStaysPortrait() throws {
        try XCTSkipUnless(isOrdinaryIPhone, "Ordinary-iPhone check (got \(modelIdentifier) \(deviceName))")
        launch()
        XCTAssertTrue(arrangement("single").exists, "iPhone keeps the one-column layout")
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(2)
        XCTAssertLessThan(windowSize.width, windowSize.height, "Ordinary iPhones stay portrait-only")
        XCUIDevice.shared.orientation = .portrait
    }
}
