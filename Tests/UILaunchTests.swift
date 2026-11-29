// Tests/UILaunchTests.swift
// Logic test for the launch-argument builder shared by every UI-test target
// (Tests/Shared/UILaunch.swift is compiled into iqamahTests by file reference).

import XCTest

final class UILaunchTests: XCTestCase {
    func testPlainLaunchIsJustUITesting() {
        XCTAssertEqual(UILaunch.arguments(language: nil, forceRTL: false, pseudo: false), ["--uitesting"])
    }

    func testLanguageEmitsInAppAndSystemPathsAsSeparateElements() {
        let args = UILaunch.arguments(language: "ar", forceRTL: false, pseudo: false)
        XCTAssertEqual(args, ["--uitesting", "--uilanguage=ar", "-AppleLanguages", "(ar)"])
        // -AppleLanguages must be two argv elements, not one "-AppleLanguages (ar)" string.
        XCTAssertFalse(args.contains("-AppleLanguages (ar)"))
    }

    func testForceRTLAddsOnlyTheDirectionFlag() {
        let args = UILaunch.arguments(language: nil, forceRTL: true, pseudo: false)
        XCTAssertEqual(args, ["--uitesting", "-NSForceRightToLeftWritingDirection", "YES"])
    }

    func testPseudoAddsDoubleAndAccentuate() {
        let args = UILaunch.arguments(language: nil, forceRTL: false, pseudo: true)
        XCTAssertEqual(args, ["--uitesting", "-NSDoubleLocalizedStrings", "YES", "-NSAccentuateLocalizedStrings", "YES"])
    }

    func testAllFlagsCombine() {
        let args = UILaunch.arguments(language: "ar", forceRTL: true, pseudo: true)
        XCTAssertEqual(args.first, "--uitesting")
        for flag in ["--uilanguage=ar", "-AppleLanguages", "(ar)",
                     "-NSForceRightToLeftWritingDirection", "-NSDoubleLocalizedStrings", "-NSAccentuateLocalizedStrings"] {
            XCTAssertTrue(args.contains(flag), flag)
        }
        XCTAssertEqual(args.filter { $0 == "YES" }.count, 3)
    }

    func testShowBetaNoticeAddsOnlyItsFlag() {
        XCTAssertEqual(UILaunch.arguments(language: "ar", forceRTL: false, pseudo: false, showBetaNotice: true),
                       ["--uitesting", "--uilanguage=ar", "-AppleLanguages", "(ar)", "--show-beta-notice"])
        XCTAssertFalse(UILaunch.arguments(language: "ar", forceRTL: false, pseudo: false).contains("--show-beta-notice"))
    }

    func testCatalogShipsReadsTheRepositoryCatalog() {
        // Tests/ is one folder below the repository root, like every UI-test target's sources.
        XCTAssertEqual(UILaunch.catalogShips(language: "ar"), true, "ar ships in the IqamahCore catalog")
        XCTAssertEqual(UILaunch.catalogShips(language: "xx"), false, "an unknown language does not")
        XCTAssertNil(UILaunch.catalogShips(language: "ar", testFile: "/nonexistent/dir/File.swift"))
    }

    // MARK: - Wave smoke helpers

    func testWaveLanguageDefaultsToEnglishAndReadsTheEnvironment() {
        XCTAssertEqual(UILaunch.waveLanguage(environment: [:]), "en")
        XCTAssertEqual(UILaunch.waveLanguage(environment: ["WAVE_LANGUAGE": ""]), "en")
        XCTAssertEqual(UILaunch.waveLanguage(environment: ["WAVE_LANGUAGE": "ur"]), "ur")
        XCTAssertEqual(UILaunch.waveLanguage(environment: ["WAVE_LANGUAGE": " zh-Hans "]), "zh-Hans")
    }

    func testRTLLanguagesAreArUrFaPs() {
        for code in ["ar", "ur", "fa", "ps", "ar-EG", "fa-IR"] {
            XCTAssertTrue(UILaunch.isRTL(code), code)
        }
        for code in ["en", "tr", "hi", "zh-Hans", "pt-BR", "id", "ja"] {
            XCTAssertFalse(UILaunch.isRTL(code), code)
        }
    }

    func testCatalogValueReadsTheLanguageValueAndFallsBackToTheKeyForEnglish() {
        XCTAssertEqual(UILaunch.catalogValue(.core, key: "prayer.fajr", language: "en"), "Fajr")
        XCTAssertEqual(UILaunch.catalogValue(.core, key: "prayer.fajr", language: "ar"), "الفجر")
        XCTAssertEqual(UILaunch.catalogValue(.app, key: "Times", language: "en"), "Times", "app keys are the English text")
        XCTAssertEqual(UILaunch.catalogValue(.app, key: "Times", language: "ar"), "المواقيت")
        XCTAssertNil(UILaunch.catalogValue(.app, key: "Times", language: "xx"))
        XCTAssertNil(UILaunch.catalogValue(.app, key: "no such key", language: "ar"))
        XCTAssertNil(UILaunch.catalogValue(.app, key: "Times", language: "ar", testFile: "/nonexistent/dir/File.swift"))
    }
}
