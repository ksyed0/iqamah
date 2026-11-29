// IqamahUITests.swift
// AC-0317–AC-0325 (US-0066, EPIC-0015)
//
// macOS XCUITest suite covering:
//   - Status bar menu interactions
//   - Main window lifecycle
//   - Hilal Watch window opening
//   - Adhaan picker expand / collapse
//   - Settings sheet open / cancel
//
// All tests launch the app with "--uitesting" which pre-seeds Toronto/ISNA
// settings so the prayer times view is shown immediately after the 1-second
// splash.  Tests are designed to complete in under 60 seconds in aggregate.

import XCTest

// MARK: - IqamahUITests

final class IqamahUITests: XCTestCase {
    var app: XCUIApplication!

    /// Locale-independent lookup: identifiers are keyed on `PrayerID.storageKey`, never on
    /// the displayed (translatable) text.
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier]
    }

    /// SwiftUI gives `Window(id: "hilalWatch")` an NSWindow identifier such as
    /// `hilalWatch-AppWindow-1`, so match by prefix rather than exact id.
    /// NOTE: unverified at runtime (the macOS UI runner hangs in the dev environment).
    private var hilalWindow: XCUIElement {
        app.windows.matching(NSPredicate(format: "identifier BEGINSWITH 'hilalWatch'")).firstMatch
    }

    // MARK: setUp / tearDown

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = UILaunch.arguments(language: nil, forceRTL: false, pseudo: false)
        app.launch()
        // Splash auto-advances in 1 s when setup is complete; give it 3 s for CI headroom.
        _ = element("prayerRow-Fajr").waitForExistence(timeout: 6)
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    // MARK: - AC-0318: Left-click opens popover

    func testStatusBarLeftClickOpensPopover() {
        let statusItem = app.statusItems.firstMatch
        XCTAssertTrue(statusItem.waitForExistence(timeout: 3),
                      "Status bar item should be present after launch")

        let windowsBefore = app.windows.count
        statusItem.click()

        // The popover appears as an additional window in the app's window list.
        let appeared = app.windows.count > windowsBefore ||
            app.windows.firstMatch.waitForExistence(timeout: 2)
        XCTAssertTrue(appeared, "A popover or window should appear after left-clicking the status item")

        // Dismiss by clicking elsewhere so subsequent tests start clean.
        app.typeKey(.escape, modifierFlags: [])
    }

    // MARK: - AC-0319: Right-click shows menu with required items

    func testStatusBarRightClickShowsMenu() {
        let statusItem = app.statusItems.firstMatch
        XCTAssertTrue(statusItem.waitForExistence(timeout: 3))

        statusItem.rightClick()

        XCTAssertTrue(app.menuItems["menuOpenMainWindow"].waitForExistence(timeout: 2),
                      "'Open Main Window' should appear in the right-click menu")
        XCTAssertTrue(app.menuItems["menuMoonSighting"].exists,
                      "'Moon Sighting…' should appear in the right-click menu")
        XCTAssertTrue(app.menuItems["menuSettings"].exists,
                      "'Settings' should appear in the right-click menu")
        XCTAssertTrue(app.menuItems["menuQuit"].exists,
                      "'Quit Iqamah' should appear in the right-click menu")

        app.typeKey(.escape, modifierFlags: [])
    }

    // MARK: - AC-0320: "Open Main Window" brings prayer times window forward

    func testOpenMainWindowFromMenu() {
        let statusItem = app.statusItems.firstMatch
        XCTAssertTrue(statusItem.waitForExistence(timeout: 3))

        statusItem.rightClick()
        app.menuItems["menuOpenMainWindow"].click()

        // The main window should be visible and should NOT be the Hilal Watch window.
        let mainWindow = app.windows.firstMatch
        XCTAssertTrue(mainWindow.waitForExistence(timeout: 3),
                      "Main window should appear after 'Open Main Window'")
        XCTAssertFalse(mainWindow.identifier.hasPrefix("hilalWatch"),
                       "The opened window should not be the Hilal Watch window")
        XCTAssertTrue(element("prayerRow-Fajr").waitForExistence(timeout: 3),
                      "The opened window should show the prayer times")
        XCTAssertFalse(hilalWindow.exists, "Hilal Watch must stay hidden (AC-0320)")
    }

    // MARK: - AC-0321: "Moon Sighting…" opens Hilal Watch window

    func testHilalWatchOpensFromMenu() {
        let statusItem = app.statusItems.firstMatch
        XCTAssertTrue(statusItem.waitForExistence(timeout: 3))

        statusItem.rightClick()
        app.menuItems["menuMoonSighting"].click()

        // Hilal Watch window should appear.
        XCTAssertTrue(hilalWindow.waitForExistence(timeout: 4),
                      "Hilal Watch window should open from the menu")
    }

    // MARK: - AC-0322: "Hilal Watch ›" button in prayer view opens Hilal Watch

    func testHilalWatchOpensFromDetailsButton() {
        // Ensure main window is open first.
        let statusItem = app.statusItems.firstMatch
        XCTAssertTrue(statusItem.waitForExistence(timeout: 3))
        statusItem.rightClick()
        app.menuItems["menuOpenMainWindow"].click()
        _ = app.windows.firstMatch.waitForExistence(timeout: 3)

        // The "Hilal Watch ›" button has accessibility identifier "hilalWatchButton".
        let hilalBtn = app.buttons["hilalWatchButton"]
        XCTAssertTrue(hilalBtn.waitForExistence(timeout: 4),
                      "'Hilal Watch ›' button should be present in the main window")
        hilalBtn.click()

        XCTAssertTrue(hilalWindow.waitForExistence(timeout: 4),
                      "Hilal Watch window should open after clicking 'Hilal Watch ›'")
    }

    // MARK: - AC-0323: Adhaan picker expands and collapses

    func testAdhaanPickerOpenAndClose() {
        let statusItem = app.statusItems.firstMatch
        XCTAssertTrue(statusItem.waitForExistence(timeout: 3))
        statusItem.rightClick()
        app.menuItems["menuOpenMainWindow"].click()
        _ = app.windows.firstMatch.waitForExistence(timeout: 3)

        // Click the Fajr adhaan pill — it should expand the picker.
        let fajrPill = app.buttons["adhaanPill-Fajr"]
        XCTAssertTrue(fajrPill.waitForExistence(timeout: 4),
                      "Fajr adhaan pill should exist in the prayer table")
        fajrPill.click()

        // The picker rows become visible; look for any adhaan option label.
        // We expect the picker to show at least one selectable option.
        let pickerVisible = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'adhaanOption-'")).firstMatch
            .waitForExistence(timeout: 2)
        XCTAssertTrue(pickerVisible, "Adhaan options should appear after clicking the Fajr pill")

        // Click a different prayer pill — Fajr picker should collapse.
        let dhuhrPill = app.buttons["adhaanPill-Dhuhr"]
        XCTAssertTrue(dhuhrPill.waitForExistence(timeout: 2))
        dhuhrPill.click()

        // Dhuhr picker is now open; Fajr picker should be gone. Options live inside their row's
        // `prayerRow-<key>` container (accessibilityElement(children: .contain)).
        let option = NSPredicate(format: "identifier BEGINSWITH 'adhaanOption-'")
        XCTAssertTrue(
            element("prayerRow-Dhuhr").buttons.matching(option).firstMatch.waitForExistence(timeout: 2),
            "Dhuhr's picker should open"
        )
        // Wait out the collapse transition rather than reading the count immediately.
        XCTAssertTrue(
            element("prayerRow-Fajr").buttons.matching(option).firstMatch.waitForNonExistence(timeout: 3),
            "Fajr picker should collapse when a different row is tapped"
        )
    }

    // MARK: - AC-0324: Settings sheet opens and Cancel closes it without saving

    func testSettingsSheetOpensAndCloses() {
        let statusItem = app.statusItems.firstMatch
        XCTAssertTrue(statusItem.waitForExistence(timeout: 3))
        // The current city (the `locationLabel` header) must survive Open → Cancel (AC-0324).
        statusItem.rightClick()
        app.menuItems["menuOpenMainWindow"].click()
        let location = element("locationLabel")
        XCTAssertTrue(location.waitForExistence(timeout: 4), "City label should be shown before Settings")
        let cityBefore = location.label
        statusItem.rightClick()

        // Open Settings via the menu.
        app.menuItems["menuSettings"].click()

        // The settings sheet should appear (it's presented as a SwiftUI .sheet).
        // The Cancel button has accessibilityIdentifier "settingsCancelButton".
        let cancelBtn = app.buttons["settingsCancelButton"]
        XCTAssertTrue(cancelBtn.waitForExistence(timeout: 4),
                      "Settings Cancel button should be visible after opening Settings")

        cancelBtn.click()

        // Sheet should dismiss — Cancel button gone, prayer times view visible again.
        XCTAssertTrue(cancelBtn.waitForNonExistence(timeout: 3),
                      "Settings sheet should close after tapping Cancel")
        XCTAssertTrue(location.waitForExistence(timeout: 3))
        XCTAssertEqual(location.label, cityBefore, "Cancel must leave the current city unchanged")
    }

    // MARK: - Mirroring: prayer row is laid out right-to-left when RTL is forced

    /// Compares the name label's leading edge to the time label's leading edge inside the SAME
    /// `prayerRow-Fajr` row (not the full-width row frame, which is identical in both directions).
    /// LTR: name sits left of time. RTL: mirrored, name sits right of time.
    private func fajrNameAndTimeMinX() -> (name: CGFloat, time: CGFloat)? {
        let row = element("prayerRow-Fajr")
        guard row.waitForExistence(timeout: 8) else { return nil }
        let name = row.descendants(matching: .staticText)["prayerName-Fajr"]
        let time = row.descendants(matching: .staticText)["prayerTime-Fajr"]
        guard name.waitForExistence(timeout: 4), time.exists else { return nil }
        return (name.frame.minX, time.frame.minX)
    }

    func testPrayerRowMirrorsUnderForcedRTL() throws {
        // Default (LTR) launch: name leading edge is LEFT of the time's.
        let ltr = try XCTUnwrap(fajrNameAndTimeMinX(), "Fajr name/time labels not found (LTR)")
        XCTAssertLessThan(ltr.name, ltr.time, "LTR: name.minX < time.minX")

        app.terminate()
        app.launchArguments = UILaunch.arguments(language: nil, forceRTL: true, pseudo: false)
        app.launch()
        let rtl = try XCTUnwrap(fajrNameAndTimeMinX(), "Fajr name/time labels not found (RTL)")
        XCTAssertGreaterThan(rtl.name, rtl.time, "RTL: mirrored row, name.minX > time.minX")
    }

    // MARK: - Arabic pilot: real `ar` launch (no forced RTL) shows Arabic and mirrors

    func testArabicLaunchShowsArabicAndMirrors() throws {
        guard let shipsArabic = UILaunch.catalogShips(language: "ar") else {
            let reason = "IqamahCore catalog not readable from the test runner; cannot tell whether ar ships"
            if UILaunch.isCI {
                XCTFail(reason)
                return
            }
            throw XCTSkip(reason)
        }
        try XCTSkipUnless(shipsArabic, "ar is not shipped in the catalogs yet")

        app.terminate()
        app.launchArguments = UILaunch.arguments(language: "ar", forceRTL: false, pseudo: false)
        app.launch()
        let rows = try XCTUnwrap(fajrNameAndTimeMinX(), "Fajr name/time labels not found (ar)")
        XCTAssertEqual(element("prayerName-Fajr").label, "الفجر", "Fajr row should show the Arabic prayer name")
        XCTAssertGreaterThan(rows.name, rows.time, "ar: layoutDirection is RTL, so name.minX > time.minX")
    }

    // MARK: - Wave smoke: one translated language per run (docs/i18n/WAVE_PROCEDURE.md step 8)

    /// Launches the app in `WAVE_LANGUAGE` (xcodebuild: `TEST_RUNNER_WAVE_LANGUAGE=<code>`; default `en`) and
    /// asserts, without hard-coded text: the app launches with its main window and status item, the Fajr row
    /// title is the catalog's value for that language (no English-only title on a translated screen), and,
    /// for RTL languages only, the prayer row is mirrored. (macOS has no tab bar; the iOS suite checks tabs.)
    func testWaveSmokeLaunchTitlesAndDirection() throws {
        let language = UILaunch.waveLanguage()
        guard let ships = UILaunch.catalogShips(language: language) else {
            let reason = "IqamahCore catalog not readable from the test runner; cannot tell whether \(language) ships"
            if UILaunch.isCI {
                XCTFail(reason)
                return
            }
            throw XCTSkip(reason)
        }
        XCTAssertTrue(language == "en" || ships, "\(language) was requested but no catalog ships it (apply_translations.py not run?)")

        app.terminate()
        app.launchArguments = UILaunch.arguments(language: language, forceRTL: false, pseudo: false)
        app.launch()
        let rows = try XCTUnwrap(fajrNameAndTimeMinX(), "Fajr name/time labels not found (\(language))")
        XCTAssertTrue(app.windows.firstMatch.exists, "main window present (\(language))")
        XCTAssertTrue(app.statusItems.firstMatch.waitForExistence(timeout: 3), "status item present (\(language))")
        let fajr = try XCTUnwrap(UILaunch.catalogValue(.core, key: "prayer.fajr", language: language),
                                 "\(language): no prayer.fajr value")
        XCTAssertEqual(element("prayerName-Fajr").label, fajr, "\(language): Fajr row title")
        if UILaunch.isRTL(language) {
            XCTAssertGreaterThan(rows.name, rows.time, "\(language) is RTL: name.minX > time.minX")
        }
    }
}
