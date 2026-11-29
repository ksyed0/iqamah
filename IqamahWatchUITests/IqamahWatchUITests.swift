// IqamahWatchUITests.swift
// AC-0336–AC-0342 (US-0068, EPIC-0015)
//
// watchOS XCUITest suite — tab navigation, prayer list, settings, Qibla.
//
// Note on Digital Crown: XCUITest cannot programmatically rotate the Crown;
// tests are limited to verifying views load and key elements are accessible.
// Tab switching uses swipeLeft() / swipeRight() (page-style TabView).
//
// Launch argument "--uitesting" pre-seeds Toronto/ISNA and marks location
// setup as ready so the app starts directly on the Times tab.
// Total timing budget: ≤ 60 seconds aggregate (AC-0342).

import XCTest

// MARK: - IqamahWatchUITests

final class IqamahWatchUITests: XCTestCase {
    var app: XCUIApplication!

    /// Locale-independent lookup by accessibility identifier (keyed on `PrayerID.storageKey`,
    /// never on displayed text).
    private func element(_ identifier: String) -> XCUIElement {
        app.descendants(matching: .any)[identifier]
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = UILaunch.arguments(language: nil, forceRTL: false, pseudo: false)
        app.launch()
        // Give the app time to reach the prayer times tab
        _ = element("prayerRow-Fajr").waitForExistence(timeout: 10)
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    // MARK: - AC-0337: Times tab shows at least one prayer row

    func testPrayerTimesTabLoads() {
        // The first tab is PrayerTimesTab — verify at least one prayer name and a time
        XCTAssertTrue(
            element("prayerRow-Fajr").waitForExistence(timeout: 5),
            "Times tab should show Fajr after launch with --uitesting"
        )
        // The time label exists and is non-empty (digits/format are locale-dependent, so no regex).
        let time = element("prayerTime-Fajr")
        XCTAssertTrue(
            time.waitForExistence(timeout: 3),
            "A time string should be visible on the Times tab"
        )
        XCTAssertFalse(time.label.isEmpty, "Fajr time label should not be empty")
    }

    // MARK: - AC-0338: All visible prayers present (Sunrise may be off-screen)

    func testAllVisiblePrayersPresent() {
        let requiredPrayers = ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"]
        for prayer in requiredPrayers {
            XCTAssertTrue(
                element("prayerRow-\(prayer)").waitForExistence(timeout: 4),
                "\(prayer) should be accessible on the Times tab"
            )
        }
    }

    // MARK: - AC-0339: Settings tab has Location section and GPS button

    func testSettingsTabLoads() {
        // Navigate to the third tab (Settings) with two left-swipes
        app.swipeLeft()
        app.swipeLeft()

        XCTAssertTrue(
            element("locationLabel").waitForExistence(timeout: 4),
            "Settings tab should show the Location section (current location label)"
        )
        XCTAssertTrue(
            element("updateViaGPSButton").waitForExistence(timeout: 3),
            "'Update via GPS' button should be present in the Settings tab"
        )
    }

    // MARK: - AC-0340: Set City Manually navigation link visible when DB loaded

    func testSetCityManuallyNavigationVisible() {
        app.swipeLeft()
        app.swipeLeft()

        XCTAssertTrue(
            element("setCityManuallyButton").waitForExistence(timeout: 5),
            "'Set City Manually' navigation link should appear once city database is loaded"
        )
    }

    // MARK: - AC-0341: Qibla tab shows a compass element

    func testQiblaTabLoads() {
        // Navigate to the second tab (Qibla) with one left-swipe
        app.swipeLeft()

        // The compass ZStack has the accessibility identifier "qiblahCompass"
        // In watchOS XCUITest, it appears as an "other" element.
        let compass = app.otherElements["qiblahCompass"]
        XCTAssertTrue(
            compass.waitForExistence(timeout: 5),
            "Qiblah compass should be visible on the Qibla tab"
        )
    }

    // MARK: - Mirroring: prayer row is laid out right-to-left when RTL is forced

    /// Name vs time leading edge inside the same `prayerRow-Fajr` row (not the row's own frame).
    private func fajrNameAndTimeMinX() -> (name: CGFloat, time: CGFloat)? {
        guard element("prayerRow-Fajr").waitForExistence(timeout: 10) else { return nil }
        let name = element("prayerName-Fajr")
        let time = element("prayerTime-Fajr")
        guard name.waitForExistence(timeout: 4), time.exists else { return nil }
        return (name.frame.minX, time.frame.minX)
    }

    func testPrayerRowMirrorsUnderForcedRTL() throws {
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
}
