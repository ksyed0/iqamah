# SDK / OS Compatibility Results

Run date: 2026-11-27. Xcode 27.2 (27B52), macOS 27.2 host, branch `feat/enh-0028-0029-test-coverage`.
All xcodebuild runs used `CODE_SIGNING_ALLOWED=NO` and a scratch `-derivedDataPath`.

## Installed runtimes (only these were used)

`xcrun simctl list runtimes`: iOS 27.2 (`iOS-27-2`), iOS 27.2 Duo-specific (`iOS-27-2-iPhone19-4`), watchOS 27.2, visionOS 27.2.

## Results

| Suite | Platform | OS / runtime | Command | Result | Notes |
|---|---|---|---|---|---|
| IqamahCore package tests | macOS (SwiftPM) | macOS 27.2 | `cd Packages/IqamahCore && swift test` | PASS | 258 tests, 45 suites |
| macOS unit tests | macOS | macOS 27.2 | `xcodebuild test -project iqamah.xcodeproj -scheme iqamah -destination 'platform=macOS' -only-testing:iqamahTests` | PASS | TEST SUCCEEDED |
| iOS unit tests | iPhone 17 simulator | iOS 27.2 | `xcodebuild test -project iqamah.xcodeproj -scheme iqamah-iOS -destination 'platform=iOS Simulator,id=57093A00-4A83-41B5-973C-0B6A7925BB6A' -only-testing:iqamahIOSTests` | PASS | TEST SUCCEEDED |
| Watch unit tests | Apple Watch Series 12 (46mm) | watchOS 27.2 | `xcodebuild test -project iqamah.xcodeproj -scheme IqamahWatch -destination 'platform=watchOS Simulator,id=C63C5698-C149-4D8F-9D90-67633D5100F7' -only-testing:IqamahWatchTests` | PASS | TEST SUCCEEDED |
| Snapshot tests (CI "snapshot-tests" job set) | macOS | macOS 27.2 | `xcodebuild test -project iqamah.xcodeproj -scheme iqamah -configuration Debug -destination 'platform=macOS' -only-testing:iqamahTests/{MoonPhase,QiblahCompass,PrayerTimesTable,FastingBanner,FastingModeSection}SnapshotTests` | PASS | Same five classes as ci.yml |
| Smoke test (iOS) | iPhone | iOS 27.2 | `bash scripts/smoke-test.sh ios` | BUILD OK, LAUNCH NOT RUN | Script exited 0 ("all 0 platform(s)") because it found no simulator; see Finding 1 |
| Smoke test (macOS) | macOS | macOS 27.2 | `bash scripts/smoke-test.sh macos` | PASS | Built, launched, alive after 5 s, no crash report |

Not run: iPad / watch smoke (not requested); any visionOS run (Vision Pro simulator deliberately not booted); UI tests (XCUITest / Duo) belong to other tasks.

## Gaps

- No iOS 26.x, 18 or 17 runtimes are installed, so nothing was verified on older OS releases. Downloading was not approved (disk and owner approval). Whether Xcode 27.2 can still install an iOS 17 runtime is unverified; the deployment target is the practical floor.
- Command the owner can run later (needs owner approval and free disk space):
  `xcodebuild -downloadPlatform iOS -buildVersion 26.5` (or Xcode Settings > Components, which lists what is installable). Then repeat the iOS rows above with a `-destination` for the new simulator. Re-run `xcrun simctl list runtimes` first to confirm it is available (26.5 previously showed unavailable).
- The iPhone Duo runtime (`iOS-27-2-iPhone19-4`) is installed but was not exercised here.

## Findings (not fixed; IDs to be assigned by the controller)

1. `scripts/smoke-test.sh`: `MODEL_IPHONE="iPhone 17[^P]"` requires a character after "17", so the plain "iPhone 17" simulator (the only iPhone 17 installed) never matches. The iOS smoke test builds, prints a warning, skips, and still reports PASSED with exit 0 ("all 0 platform(s)"). This is a false-green in the nightly smoke test. Suggested fix: pattern `iPhone 17( |$)` (excluding Pro/Air), and treat zero platforms run as failure.
2. `MODEL_WATCH="Apple Watch Series 11"` likely has the same problem: only Apple Watch Series 12 (46mm) is installed. Not run here, but the watch smoke would skip the same way.
3. No product or test failures were observed in any suite run.
