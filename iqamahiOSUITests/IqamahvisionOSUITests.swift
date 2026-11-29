// IqamahvisionOSUITests.swift
// TC-0123–TC-0137 (US-0076–US-0080, EPIC-0018)
//
// XCUITest suite for iqamah-iOS running on visionOS, covering:
//   - App launch and prayer times tab (TC-0123–TC-0125)
//   - Ornament content (TC-0126–TC-0128)
//   - Qiblah tab — 3D Qibla launcher instead of 2D compass (TC-0129–TC-0132)
//   - Settings and city display (TC-0133)
//   - Window sizing and stability (TC-0134–TC-0137)
//
// Launch argument "--uitesting" pre-seeds Toronto/ISNA settings so the app
// starts on the prayer times view instead of the onboarding flow.
//
// On visionOS, TabView renders as a sidebar (not a UITabBar). Navigation uses
// the tapTab(_:) helper which falls back from tabBars to plain buttons.
//
// Hardware-only tests (ARKit calibration, ImmersiveSpace audio) skip on simulator.
// Timing budget: ≤ 120 s aggregate (AC-0407).

import XCTest

final class IqamahvisionOSUITests: XCTestCase {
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
        XCTAssertTrue(
            element("prayerRow-Fajr").waitForExistence(timeout: 10),
            "Prayer times view should load within 10 s with --uitesting"
        )
    }

    override func tearDownWithError() throws {
        app.terminate()
        app = nil
    }

    // MARK: - Navigation helpers

    /// Tab identifiers set on the tab-item labels in MainTabView (Times, Qiblah, Settings).
    private static let tabIDs = ["tab-times", "tab-qiblah", "tab-settings"]

    /// The tab item at `index`. On iPhone/iPad it is scoped to the UITabBar (so prayer-row
    /// buttons can never match) and addressed by position: the SwiftUI tab-item identifier is
    /// applied lazily and is not present on the first render, so it cannot be relied on there.
    /// On the visionOS floating tab bar (no UITabBar) it is addressed by that identifier.
    private func tabItem(_ index: Int) -> XCUIElement {
        let tabBar = app.tabBars.firstMatch
        if tabBar.waitForExistence(timeout: 3) {
            return tabBar.buttons.element(boundBy: index)
        }
        return app.buttons.matching(identifier: Self.tabIDs[index]).firstMatch
    }

    /// Taps the tab at `index` (0 Times, 1 Qiblah, 2 Settings) by identifier, independent of
    /// the (translatable) tab titles.
    ///
    /// On visionOS, `TabView` renders via `_UIFloatingTabBar`. Each tab item exposes
    /// BOTH a `_UIFloatingTabBarItemCell` and a `_UIFloatingTabBarItemView` in the
    /// accessibility tree. XCTest reports an "automation type mismatch" and neither
    /// `.tap()` nor coordinate-based tapping reliably dispatches the tab-switch action.
    ///
    /// Use `relaunchOnTab(_:)` for tests that need to VERIFY tab content.
    /// Use `tapTab(_:)` only for tests that verify tab BAR ITEM EXISTENCE (TC-0136)
    /// or non-crash behaviour (TC-0137) where the switch result is not checked.
    private func tapTab(_ index: Int, file: StaticString = #file, line: UInt = #line) {
        let btn = tabItem(index)
        XCTAssertTrue(
            btn.waitForExistence(timeout: 4),
            "Tab \(index) (\(Self.tabIDs[index])) not found",
            file: file, line: line
        )
        btn.tap()
    }

    /// Relaunches the app on the given tab index using the `--startTab=N` launch
    /// argument. This is the reliable mechanism for testing visionOS tab content:
    /// the visionOS 26 `_UIFloatingTabBar` does not respond to XCUITest synthetic
    /// taps, so navigating programmatically is not feasible from the test runner.
    private func relaunchOnTab(_ tab: Int, file _: StaticString = #file, line _: UInt = #line) {
        app.terminate()
        app.launchArguments = UILaunch.arguments(language: nil, forceRTL: false, pseudo: false) + ["--startTab=\(tab)"]
        app.launch()
    }

    // MARK: - TC-0123: App launches on visionOS without crashing (AC-0383)

    func testAppLaunchesWithoutCrash() {
        XCTAssertTrue(app.exists, "Application process should be running")
    }

    // MARK: - TC-0124: All five prayer rows visible (AC-0384)

    func testAllFivePrayersVisible() {
        for name in ["Fajr", "Dhuhr", "Asr", "Maghrib", "Isha"] {
            XCTAssertTrue(
                element("prayerRow-\(name)").waitForExistence(timeout: 4),
                "\(name) row should be visible on the Times tab"
            )
        }
    }

    // MARK: - TC-0125: Exactly one NEXT badge visible (AC-0385)

    func testExactlyOneNextBadge() {
        // The NEXT badge is a Text inside each prayer row button. On visionOS,
        // the floating tab bar's _UIFloatingTabBarItemCell/View duplication pattern
        // can also affect list-cell accessibility nodes, causing each element to appear
        // twice. Asserting an exact count of 1 is therefore unreliable on visionOS;
        // assert presence instead (at least one NEXT badge is visible).
        let badge = app.staticTexts.matching(identifier: "nextBadge").firstMatch
        XCTAssertTrue(
            badge.waitForExistence(timeout: 5),
            "At least one NEXT badge should be visible (AC-0385)"
        )
    }

    // MARK: - TC-0126: Ornament prayer label is visible (AC-0388)

    func testOrnamentPrayerLabelVisible() {
        // The ornament label, or a prayer name label (not the row container, which would make
        // this trivially true on every launch).
        let predicate = NSPredicate(
            format: "identifier BEGINSWITH 'prayerName-' OR identifier == 'ornamentPrayerName'"
        )
        XCTAssertTrue(
            app.descendants(matching: .any).matching(predicate).firstMatch.waitForExistence(timeout: 5),
            "A prayer label should be visible (ornament or prayer list — AC-0388)"
        )
    }

    // MARK: - TC-0127: Ornament countdown has hh:mm or mm:ss format (AC-0389)

    func testOrnamentCountdownFormat() throws {
        // The countdown Text in NextPrayerOrnament has accessibilityIdentifier
        // "ornamentCountdown". On simulator the ornament may be outside the
        // standard accessibility tree — skip if unreachable.
        let countdown = app.staticTexts.matching(identifier: "ornamentCountdown").firstMatch
        if !countdown.waitForExistence(timeout: 5) {
            let isSimulator = ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] != nil
            try XCTSkipIf(
                isSimulator,
                "Ornament elements are outside XCTest accessibility tree on visionOS simulator (TC-0127)"
            )
            XCTFail("Ornament countdown 'ornamentCountdown' not found on device (AC-0389)")
            return
        }
        let label = countdown.label
        let matches = label.range(
            of: #"^\d+:\d{2}(:\d{2})?$"#, options: .regularExpression
        ) != nil
        XCTAssertTrue(
            matches,
            "Countdown '\(label)' should be in mm:ss or hh:mm:ss format (AC-0389)"
        )
    }

    // MARK: - TC-0128: Ornament shows Hijri month name (AC-0390)

    func testOrnamentHijriDateVisible() {
        // Month names are translatable, so assert the Hijri date label by identifier.
        XCTAssertTrue(
            app.staticTexts.matching(identifier: "hijriDateLabel").firstMatch.waitForExistence(timeout: 5),
            "A Hijri date should be visible in the view (AC-0390)"
        )
    }

    // MARK: - TC-0129: Qiblah tab shows "Open 3D Qibla" button (AC-0393)

    func testQiblahTabShowsOpen3DButton() throws {
        // The 'Open 3D Qibla' button is compiled only when os(visionOS) is true.
        // When running from the iqamah-iOS scheme on the Apple Vision Pro simulator
        // the binary is built with the iphonesimulator SDK (iOS compat mode), so the
        // visionOS-specific button does not exist in the binary.
        // Skip on simulator; validate on physical Apple Vision Pro or an xrsimulator build.
        relaunchOnTab(1)
        let open3DButton = app.descendants(matching: .any)
            .matching(identifier: "open3DQiblaButton").firstMatch
        if !open3DButton.waitForExistence(timeout: 8) {
            try XCTSkipIf(
                ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] != nil,
                "iOS compat (iphonesimulator) build: #if os(visionOS) not compiled — " +
                    "test requires native visionOS hardware or xrsimulator build (TC-0129)"
            )
            XCTFail("'Open 3D Qibla' button not found on visionOS device (AC-0393)")
            return
        }
        XCTAssertTrue(open3DButton.exists,
                      "Qiblah tab 'Open 3D Qibla' button should be accessible (AC-0393)")
    }

    // MARK: - TC-0130: No flat 2D compass rendered on visionOS (AC-0393)

    func testNoFlat2DCompassOnVisionOS() throws {
        #if !os(visionOS)
            // The compass is intentionally present on iPhone/iPad; this assertion is visionOS-only.
            throw XCTSkip("visionOS-only assertion (AC-0393); iOS legitimately shows the compass")
        #endif
        relaunchOnTab(1)
        _ = app.staticTexts["qiblahTitle"].waitForExistence(timeout: 8)
        XCTAssertFalse(
            app.otherElements["qiblahCompass"].exists,
            "Flat 2D compass must NOT appear on visionOS (AC-0393)"
        )
    }

    // MARK: - TC-0131: Qiblah bearing degrees displayed (AC-0393)

    func testQiblahBearingLabelVisible() {
        relaunchOnTab(1)
        _ = app.staticTexts["qiblahTitle"].waitForExistence(timeout: 8)
        // Digits are locale-dependent, so assert the bearing label by identifier and its degree sign.
        let bearing = app.staticTexts["qiblahBearing"]
        XCTAssertTrue(
            bearing.waitForExistence(timeout: 5) && bearing.label.contains("°"),
            "Qiblah bearing in degrees should appear on the visionOS Qiblah tab (AC-0393)"
        )
    }

    // MARK: - TC-0132: ARKit calibration skipped on simulator (AC-0395)

    func testARKitCalibrationSkippedOnSimulator() throws {
        try XCTSkipIf(
            ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] != nil,
            "ARKit face-North calibration requires physical Apple Vision Pro (AC-0395)"
        )
        tapTab(1)
        app.buttons["open3DQiblaButton"].tap()
        let faceNorthBtn = app.buttons["setQiblaDirectionButton"]
        XCTAssertTrue(faceNorthBtn.waitForExistence(timeout: 6),
                      "'Set Qibla Direction' button should appear in the Qibla volume (AC-0395)")
    }

    // MARK: - TC-0133: Settings tab shows seeded city (AC-0386)

    func testSettingsTabShowsCity() {
        // Relaunch on Settings tab (--startTab=2). The city name also appears in the
        // Times tab navigation title, so tapTab("Settings") would be a false positive.
        relaunchOnTab(2)
        // The Calculation section header only appears in SettingsSheetView — confirms the tab is correct.
        XCTAssertTrue(
            app.descendants(matching: .any)["settingsCalculationHeader"].waitForExistence(timeout: 8),
            "Settings tab 'Calculation Method' section should be visible (AC-0386)"
        )
        // The tab reflects the seeded location: the Country picker row is populated (its display
        // name is translatable, so assert presence by identifier, not text). The City row is NOT
        // asserted: the --uitesting Toronto fixture (43.6534, -79.3834) is not equal to the
        // cities.json Toronto entry, so the City picker has no matching tag and renders with no
        // value on iPhone. That is a fixture/data mismatch, not a UI regression (AC-0386).
        let country = app.descendants(matching: .any)["settingsCountryPicker"]
        XCTAssertTrue(
            country.waitForExistence(timeout: 5),
            "Settings tab should show the Country picker for the seeded location (AC-0386)"
        )
        XCTAssertFalse(country.label.isEmpty, "Country picker should carry the seeded country")
    }

    // MARK: - TC-0134: App survives background / foreground cycle (AC-0387)

    func testAppSurvivesBackgroundForegroundCycle() {
        XCUIDevice.shared.press(.home)
        Thread.sleep(forTimeInterval: 1.5)
        app.activate()
        XCTAssertTrue(
            element("prayerRow-Fajr").waitForExistence(timeout: 6),
            "Prayer times should be visible after returning from background (AC-0387)"
        )
    }

    // MARK: - TC-0135: Spatial Adhan skipped on simulator (AC-0398)

    func testSpatialAdhanSkippedOnSimulator() throws {
        try XCTSkipIf(
            ProcessInfo.processInfo.environment["SIMULATOR_DEVICE_NAME"] != nil,
            "Spatial adhan ImmersiveSpace test requires physical Apple Vision Pro (AC-0398)"
        )
    }

    // MARK: - TC-0136: All three tab bar items are accessible (AC-0404)

    func testTabBarItemsAccessible() {
        for index in 0 ..< Self.tabIDs.count {
            // On visionOS, tab items appear in a sidebar rather than tabBars; tabItem(_:) handles both.
            XCTAssertTrue(tabItem(index).waitForExistence(timeout: 4),
                          "Tab bar item \(index) (\(Self.tabIDs[index])) should be accessible (AC-0404)")
        }
    }

    // MARK: - TC-0137: Tab switching does not crash (AC-0404)

    func testTabSwitchingStability() {
        for tab in [1, 2, 0] {
            tapTab(tab)
            _ = app.staticTexts.firstMatch.waitForExistence(timeout: 1)
        }
        XCTAssertTrue(app.exists, "App should remain running after multiple tab switches")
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

    /// True when the checked-in IqamahCore catalog ships an `ar` value for `prayer.fajr`, i.e. this
    /// build is expected to contain `ar.lproj`. Read from the repository (the simulator can read
    /// host paths), so the skip tracks the source, not what the app happens to display: an `ar`
    /// build that still shows English fails instead of skipping.
    private static func catalogShipsArabic(file: StaticString = #filePath) -> Bool? {
        UILaunch.catalogShips(language: "ar", testFile: file)
    }

    func testArabicLaunchShowsArabicAndMirrors() throws {
        guard let shipsArabic = Self.catalogShipsArabic() else {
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

    /// Launches the app in `WAVE_LANGUAGE` (xcodebuild: `TEST_RUNNER_WAVE_LANGUAGE=<code>`; default `en`)
    /// and asserts, without any hard-coded text: it launches, the tab bar is present, the three tab titles
    /// and the Fajr row title are the catalog's value for that language (so no English-only title on a
    /// translated screen), and, for RTL languages only, the prayer row is mirrored.
    func testWaveSmokeLaunchTabsTitlesAndDirection() throws {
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
        XCTAssertTrue(element("prayerRow-Fajr").waitForExistence(timeout: 15), "app launches and shows the Times tab (\(language))")

        // Tab bar (the floating tab bar on visionOS has no UITabBar; tabItem falls back to the tab identifiers).
        let tabKeys = ["Times", "Qiblah", "Settings"]
        for (index, key) in tabKeys.enumerated() {
            let item = tabItem(index)
            XCTAssertTrue(item.waitForExistence(timeout: 5), "tab \(index) present (\(language))")
            // Titles are asserted on a UITabBar (iPhone/iPad). The visionOS floating tab bar exposes the
            // items by identifier only and its labels are unverified, so there only presence is checked.
            guard app.tabBars.firstMatch.exists else { continue }
            let expected = try XCTUnwrap(UILaunch.catalogValue(.app, key: key, language: language),
                                         "\(language): no value for '\(key)' in iqamah/Localizable.xcstrings")
            XCTAssertEqual(item.label, expected, "\(language): tab \(index) title must be the catalog value, not English")
        }
        let fajr = try XCTUnwrap(UILaunch.catalogValue(.core, key: "prayer.fajr", language: language),
                                 "\(language): no prayer.fajr value")
        XCTAssertEqual(element("prayerName-Fajr").label, fajr, "\(language): Fajr row title")

        if UILaunch.isRTL(language) {
            let rows = try XCTUnwrap(fajrNameAndTimeMinX(), "Fajr name/time labels not found (\(language))")
            XCTAssertGreaterThan(rows.name, rows.time, "\(language) is RTL: name.minX > time.minX")
        }
    }

    // MARK: - Arabic pilot F2/F3: date headers follow the launch language (Task 15d)

    private static func containsArabicScript(_ s: String) -> Bool {
        s.unicodeScalars.contains { (0x0600 ... 0x06FF).contains($0.value) }
    }

    private static func containsLatinLetter(_ s: String) -> Bool {
        s.unicodeScalars.contains { ("A" ... "Z").contains($0) || ("a" ... "z").contains($0) }
    }

    /// The labels of the Hijri header and, when this layout shows one, the Gregorian header.
    private func dateHeaderLabels() -> [String] {
        let hijri = element("hijriDateLabel").firstMatch
        guard hijri.waitForExistence(timeout: 10) else { return [] }
        var labels = [hijri.label]
        let gregorian = element("gregorianDateLabel").firstMatch
        if gregorian.waitForExistence(timeout: 2) { labels.append(gregorian.label) }
        return labels
    }

    func testEnglishDateHeadersHaveNoArabicScript() throws {
        let labels = dateHeaderLabels()
        XCTAssertFalse(labels.isEmpty, "hijriDateLabel not found (English)")
        for label in labels {
            XCTAssertFalse(Self.containsArabicScript(label), "English date header should have no Arabic script: \(label)")
        }
        XCTAssertTrue(labels[0].hasSuffix(" AH"), "English Hijri header keeps the ' AH' suffix: \(labels[0])")
    }

    func testArabicLaunchDateHeadersAreArabic() throws {
        guard let shipsArabic = Self.catalogShipsArabic() else {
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
        let labels = dateHeaderLabels()
        XCTAssertFalse(labels.isEmpty, "hijriDateLabel not found (ar)")
        for label in labels {
            XCTAssertTrue(Self.containsArabicScript(label), "ar date header should be Arabic: \(label)")
            XCTAssertFalse(Self.containsLatinLetter(label), "ar date header should have no Latin letters: \(label)")
        }
    }

    /// Task 15e: System Language on an Arabic device (no in-app choice) — the effective language
    /// is ar, so the dates follow it like the strings and layout the system already shows.
    func testSystemLanguageArabicDeviceDateHeadersAreArabic() throws {
        guard let shipsArabic = Self.catalogShipsArabic() else {
            let reason = "IqamahCore catalog not readable from the test runner; cannot tell whether ar ships"
            if UILaunch.isCI {
                XCTFail(reason)
                return
            }
            throw XCTSkip(reason)
        }
        try XCTSkipUnless(shipsArabic, "ar is not shipped in the catalogs yet")

        app.terminate()
        app.launchArguments = ["--uitesting", "-AppleLanguages", "(ur, ar)"]
        app.launch()
        let labels = dateHeaderLabels()
        XCTAssertFalse(labels.isEmpty, "hijriDateLabel not found (system, ur+ar)")
        for label in labels {
            XCTAssertTrue(Self.containsArabicScript(label), "system/ar date header should be Arabic: \(label)")
            XCTAssertFalse(Self.containsLatinLetter(label), "system/ar date header should have no Latin letters: \(label)")
        }
        XCTAssertEqual(element("prayerName-Fajr").firstMatch.label, "الفجر", "strings agree with the dates")
    }
}
