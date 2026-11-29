# EPIC-0015 XCUITest traceability (TC-0091 – TC-0122)

Task 17 (ENH-0019 spec §6.5). Every UI query is by accessibility identifier (keyed on
`PrayerID.storageKey`) or by element type. None uses visible text. Where a TC is worded in terms
of text or colour, the row gives the identifier that stands in for it.

Paths are relative to the repository root. `IqamahiOSUITests` skips on the iPhone Duo (`iPhone19,4`), whose layout `IqamahAdaptiveLayoutUITests` covers. The meanings of **Kind**:
- **existing**: the test was already there before Task 17.
- **added**: Task 17 wrote the test.
- **strengthened**: the test existed, and Task 17 added assertions the TC requires.
- **workflow property**: checked statically by `scripts/check_workflow_properties.py`, which runs in the CI `Catalog gates` job.

The macOS UI runner hangs on the development machine before it connects. The macOS rows were
therefore only checked with `build-for-testing` and never run locally. Their first real run is
the nightly.

## US-0066 — macOS (`iqamahUITests/IqamahUITests.swift`, class `IqamahUITests`)

| TC | AC | Test | Kind | Identifier mapping / notes |
|---|---|---|---|---|
| TC-0091 | AC-0317 | target `iqamahUITests` in `project.pbxproj` and the `iqamah` scheme | static | Built by the `iqamah` scheme (BuildAction). Its TestableReference is `skipped = "YES"`, which keeps it off PR `test` runs and Cmd-U. The nightly un-skips it in the CI checkout (`scripts/enable_scheme_testable.py`). |
| TC-0092 | AC-0318 | `testStatusBarLeftClickOpensPopover` | existing | `statusItems.firstMatch` (element type) |
| TC-0093 | AC-0319 | `testStatusBarRightClickShowsMenu` | existing | Menu titles map to `NSMenuItem.identifier`: `menuOpenMainWindow`, `menuMoonSighting`, `menuSettings`, `menuQuit` |
| TC-0094 | AC-0320 | `testOpenMainWindowFromMenu` | strengthened | `menuOpenMainWindow`, then `prayerRow-Fajr` visible and no window whose identifier starts with `hilalWatch` |
| TC-0095 | AC-0321 | `testHilalWatchOpensFromMenu` | existing | `menuMoonSighting` opens a window whose identifier starts with `hilalWatch` (SwiftUI `Window(id:)`) |
| TC-0096 | AC-0322 | `testHilalWatchOpensFromDetailsButton` | existing | The "Hilal Watch ›" button is `hilalWatchButton` |
| TC-0097 | AC-0323 | `testAdhaanPickerOpenAndClose` | strengthened | `adhaanPill-Fajr` opens `adhaanOption-*` inside `prayerRow-Fajr`. `adhaanPill-Dhuhr` then opens them in `prayerRow-Dhuhr`, and `prayerRow-Fajr` has none (was `isSelected`). |
| TC-0098 | AC-0324 | `testSettingsSheetOpensAndCloses` | strengthened | `menuSettings` opens the sheet and `settingsCancelButton` closes it. The `locationLabel` label is the same before and after (the "city unchanged" check). |
| TC-0099 | AC-0325 | budget: nightly job `ui-tests-macos`; "nightly only": workflow property | partly static | The wall-clock budget under 60 s has not been measured, because the runner hangs locally. "Not in ci.yml" is checked: no UI-test `-only-testing` in ci.yml, and `iqamahUITests` stays skipped in `iqamah.xcscheme`. |
| (RTL) | spec §6.5 | `testPrayerRowMirrorsUnderForcedRTL` | existing (Task 12) | `prayerName-Fajr` / `prayerTime-Fajr` minX inside `prayerRow-Fajr` |
| (ar) | US-0069 | `testArabicLaunchShowsArabicAndMirrors` | added | `UILaunch.arguments(language: "ar")`. Asserts that `prayerName-Fajr` reads "الفجر" and the row is mirrored. Skips if the catalog does not ship `ar`. |

## US-0067 — iPhone / iPad (`iqamahiOSUITests/`)

The new file is `iqamahiOSUITests/IqamahiOSUITests.swift`, class `IqamahiOSUITests`. It is a
member of the `iqamahiOSUITests` target only (pbxproj `UT17…01/02`). The suite skips on the
Vision Pro iPad-compat window.

| TC | AC | Test | Kind | Identifier mapping / notes |
|---|---|---|---|---|
| TC-0100 | AC-0326 | target `iqamahiOSUITests` in `project.pbxproj` and the `iqamah-iOS` scheme (`skipped = "NO"`) | static | |
| TC-0101 | AC-0327 | `IqamahiOSUITests::testAllSixPrayersVisible` | added | `prayerRow-{Fajr,Sunrise,Dhuhr,Asr,Maghrib,Isha}` exist and `isHittable` with no scroll |
| TC-0102 | AC-0328 | `IqamahiOSUITests::testNextPrayerHighlightedInGold` | added | Exactly one `nextBadge`. Gold colour is covered by snapshots (TC-0085/0087). Also see `IqamahvisionOSUITests::testExactlyOneNextBadge`, which checks presence only on visionOS, and the iPad/Duo `assertExactlyOneNextBadge`. |
| TC-0103 | AC-0329 | `IqamahiOSUITests::testTappingPrayerRowExpandsChipTray` | added | Tap `prayerRow-Asr`. Alert-tone chip = `adhaanOption-tone_*`, adhaan chip = `adhaanOption-adhaan_*` (ids from `Adhaan.alertTones` / `adhaanRecordings`). No chip is tapped, because a tap plays a preview. |
| TC-0104 | AC-0330 | `IqamahiOSUITests::testSunriseRowShowsAmberPill` | added | "Amber pill labelled No alert" maps to `alertPill-Sunrise` (the amber alert-tone pill, new identifier) with no `adhaanPill-Sunrise`, and a non-empty label. The tray has `adhaanOption-tone_*` and zero `adhaanOption-adhaan_*`. Colour and the literal "No alert" text are covered by the TC-0087 snapshot, not XCUITest. |
| TC-0105 | AC-0331 | `IqamahiOSUITests::testHilalWatchSheetOpens` | added | Tap `hilalWatchButton`, which opens a full-screen cover (`exportHilalButton` in its toolbar, `prayerRow-Fajr` not hittable). The "Global Visibility map" is checked by element type: `app.maps` (the MapKit view). |
| TC-0106 | AC-0332 | `IqamahiOSUITests::testHilalWatchExportOpensShareSheet` | added | `exportHilalButton` leads to the system share sheet, `otherElements["ActivityListView"]` (UIKit's own non-localised identifier), with the app still `runningForeground`. The wait is 5 s, not 3 s, to leave headroom on the simulator. |
| TC-0107 | AC-0333 | `IqamahiOSUITests::testQiblaCompassVisible` | added | `--startTab=1`, then the Qiblah tab shows `qiblahCompass` (not the two-panel `panelQiblaCompass`), together with `qiblahBearing` and a usable size. The mat and Ka'bah are not in the accessibility tree: `QiblahCompassView` is one element with `children: .ignore` (one VoiceOver stop), so they are covered by the `QiblahCompassView` snapshot (TC-0084). `qiblahCompass` sits on the portrait layout only. The iPad-landscape Qiblah layout has no identifier, so the test runs in portrait. |
| TC-0108 | AC-0334 | `IqamahAdaptiveLayoutUITests::testIPadLandscapeSideBySide` | existing (Task 13) | "Today/Tomorrow two-column" (the iPad landscape layout before §6.7) is now the side-by-side two-panel layout. The test checks `panelArrangement-sideBySide`, then `panel-prayers` beside `panel-now`, with `panelQiblaCompass`, `prayerRow-Fajr-tomorrow` (the Tomorrow table) and exactly one `nextBadge`. `testIPadMiniPortraitStacksPanels` covers iPad mini. There is no separate `testIPadLandscapeTwoColumns`. |
| TC-0109 | AC-0335 | timing of `-only-testing:iqamahiOSUITests` | measured, **Fail** (BUG-0072) | Measured with `test-without-building` after `build-for-testing`: iPhone 17 took 346 s (budget 90 s) and iPad mini 383 s (budget 120 s), with 41 tests and 0 failures. The nightly iPad step's selectors (10 tests) took 135 s on iPad Pro 11 (M5), 0 failures. The 7-test US-0067 class alone takes 84 s. |
| (RTL / ar) | spec §6.5 | `IqamahvisionOSUITests::testPrayerRowMirrorsUnderForcedRTL`, `testArabicLaunchShowsArabicAndMirrors`, `testArabicLaunchDateHeadersAreArabic`, `testSystemLanguageArabicDeviceDateHeadersAreArabic` | existing (Tasks 12/15) | Run in the nightly `ar` step |

## US-0068 — watchOS (`IqamahWatchUITests/IqamahWatchUITests.swift`, class `IqamahWatchUITests`)

| TC | AC | Test | Kind | Identifier mapping / notes |
|---|---|---|---|---|
| TC-0110 | AC-0336 | target `IqamahWatchUITests` in `project.pbxproj` and the `IqamahWatch` scheme | static | Its TestableReference is `skipped = "YES"`, because ci.yml runs `-scheme IqamahWatch test` on PRs. The nightly un-skips it in the CI checkout. |
| TC-0111 | AC-0337 | `testPrayerTimesTabLoads` | existing | `prayerRow-Fajr` and a non-empty `prayerTime-Fajr` |
| TC-0112 | AC-0338 | `testAllVisiblePrayersPresent` | existing | `prayerRow-{Fajr,Dhuhr,Asr,Maghrib,Isha}` |
| TC-0113 | AC-0339 | `testSettingsTabLoads` | existing | "Location" section is `locationLabel`; "Update via GPS" is `updateViaGPSButton` |
| TC-0114 | AC-0340 | `testSetCityManuallyNavigationVisible` | existing | "Set City Manually" is `setCityManuallyButton` |
| TC-0115 | AC-0341 | `testQiblaTabLoads` | existing | `qiblahCompass` |
| TC-0116 | AC-0342 | timing of `-only-testing:IqamahWatchUITests` | measured, **Fail** (BUG-0072) | 92 s wall-clock against a 60 s budget, with 7 tests (including `ar`) and 0 failures |
| (RTL) | spec §6.5 | `testPrayerRowMirrorsUnderForcedRTL` | existing (Task 12) | |
| (ar) | US-0069 | `testArabicLaunchShowsArabicAndMirrors` | added | Same check as on macOS: `prayerName-Fajr` reads "الفجر" and the row is mirrored |

## US-0069 — nightly / PR workflows (`scripts/check_workflow_properties.py`)

| TC | AC | Check | Kind | Notes |
|---|---|---|---|---|
| TC-0117 | AC-0343 | `on.schedule` cron `'0 2 * * *'`, with no push or pull_request trigger | workflow property | |
| TC-0118 | AC-0344 | `needs` chain: every `smoke-*` → `snapshot-tests` → `ui-tests-macos` → `ui-tests-ios` → `ui-tests-watchos` | workflow property | The TC's names (smoke-test, snapshot-test, ui-test-*) map to these job ids |
| TC-0119 | AC-0345 | `fail-fast: false` on every matrix, plus `if: always()` on every downstream stage | workflow property | Also applied to ci.yml matrices |
| TC-0120 | AC-0346 | `summary`: `if: always()`, needs every job, writes `$GITHUB_STEP_SUMMARY` and names each `needs.<job>.result` | workflow property (static half) | This check caught the old summary, which indexed `needs[job]` with a shell variable and so always printed an empty result. The runtime half (a forced failure shows up in the summary) needs a real run. |
| TC-0121 | AC-0347 | ci.yml jobs = baseline {code-quality, build, test, catalog-gates, pr-title} + `snapshot-tests` only. CI declares a pull_request trigger, names no UI-test target, and the `iqamah` / `IqamahWatch` schemes keep their UI testables skipped. | workflow property (static half) | Not run: the snapshot job actually running on a PR, and its ~3 min duration, are runtime properties. |
| TC-0122 | AC-0348 | nightly wall-clock < 20 min | manual, **open** | A runtime property, not enforced. The checker prints the critical-path sum of `timeout-minutes`: the longest smoke job plus the four chained stages, 92 min now that `ui-tests-ios` has a 40-minute timeout. |
| (ledger) | — | Every piped `xcodebuild` / `swift test` step has `set -o pipefail` (or `shell: bash`, or `PIPESTATUS`). Every `-only-testing` / `-skip-testing` Target/Class/method exists. A skipped scheme testable is enabled before it runs. | workflow property | These catch the Task 12 ledger items: false-green pipes and the nonexistent iPad selector. They also catch the exit-70 failure of `-only-testing` on a skipped testable. |

## Locales in the nightly (US-0069 step 2)

- Each UI job runs its suite in `en`, the runner default (`UILaunch.arguments(language: nil)`).
- A separate step in each job, `… (ar pilot)`, runs the Arabic pilot tests. They launch with `--uilanguage=ar -AppleLanguages (ar)` through `UILaunch`.
- The ar steps use `-only-testing` for the Arabic tests, and the en steps `-skip-testing` the same tests, so no test runs twice.
- The whole suite is not multiplied by locale: the identifier tests are locale-neutral, and the forced-RTL tests already run in `en`.
- The ar steps run when the en step fails (`if: success() || failure()`), so both locales are always reported.
- watchOS stays best-effort: if the runner has no watch simulator, both watch steps are skipped.

## Time budgets: owner decision needed

The nightly critical path is long:
- `ui-tests-ios` runs a cold build, the iPhone `en` suite, the `ar` steps and the iPad step. Its `timeout-minutes` is 40, so it is not killed before the iPad step.
- The critical-path timeout sum is 92 min.

Measured suite times exceed the AC budgets (BUG-0072):
- TC-0109: iPhone 346 s against 90 s, and iPad mini 383 s.
- TC-0116: watch 92 s against 60 s.
- TC-0099 (macOS) is unmeasured.
- TC-0122 is open.

These budgets need an **owner decision**: either re-baseline them, or split the suites/jobs (for example, take the visionOS-compat suite out of the iPhone run). Task 17 did not split jobs.

