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

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {
        XCUIDevice.shared.orientation = .portrait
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

    // MARK: - iPad

    func testIPadMiniPortraitStacksPanels() throws {
        try XCTSkipUnless(deviceName.hasPrefix("iPad mini"), "Needs an iPad mini simulator (got \(deviceName))")
        XCUIDevice.shared.orientation = .portrait
        launch()
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 5),
                      "iPad mini portrait (\(windowSize)) should stack the two panels")
        assertStacked()
        assertNowPanelContent()
    }

    func testIPadLandscapeSideBySide() throws {
        try XCTSkipUnless(isIPad, "Needs an iPad simulator (got \(deviceName))")
        launch()
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(arrangement("sideBySide").waitForExistence(timeout: 8),
                      "iPad landscape (\(windowSize)) should place the panels side by side")
        assertSideBySide()
        assertNowPanelContent()
        // Rotating back keeps the app on the Times tab, now stacked.
        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 8),
                      "iPad portrait (\(windowSize)) should stack after rotating back")
        XCTAssertTrue(element("prayerRow-Fajr").exists)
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
        XCUIDevice.shared.orientation = .portrait
        XCTAssertTrue(arrangement("stacked").waitForExistence(timeout: 8),
                      "Duo inner screen portrait (\(windowSize)) should stack the panels")
        assertStacked()
        assertNowPanelContent()
        // The inner screen may rotate (shorter side ≥ 600 pt) and then goes side by side, full-screen.
        XCUIDevice.shared.orientation = .landscapeLeft
        XCTAssertTrue(arrangement("sideBySide").waitForExistence(timeout: 8),
                      "Duo inner screen landscape (\(windowSize)) should place the panels side by side")
        XCTAssertGreaterThan(windowSize.width, windowSize.height, "Inner screen should rotate to landscape")
        assertSideBySide()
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
        try XCTSkipIf(isIPad || isDuo, "Ordinary-iPhone check (got \(deviceName))")
        launch()
        XCTAssertTrue(arrangement("single").exists, "iPhone keeps the one-column layout")
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(2)
        XCTAssertLessThan(windowSize.width, windowSize.height, "Ordinary iPhones stay portrait-only")
        XCUIDevice.shared.orientation = .portrait
    }
}
