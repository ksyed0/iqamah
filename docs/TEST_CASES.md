# Test Cases

Human-readable test cases (TC-XXXX) linked to user stories and acceptance criteria. Distinct from unit tests — used for verification and QA.

---

## Test Case Registry

**Total Test Cases:** 0  
**Status:** 🔴 No test cases defined yet (awaiting User Stories and Acceptance Criteria)

---

## Test Case Format

```
TC-[XXXX]: [Short descriptive title]
Related Story: US-[XXXX]
Related Task: TASK-[XXXX]
Related AC: AC-[XXXX]
Type: [Functional | Regression | Edge Case | Negative | Accessibility | Performance]
Preconditions: [System state required before the test is run]
Steps:
  1. [Action]
  2. [Action]
  3. [Action]
Expected Result: [What should happen if the system is working correctly]
Actual Result: [Filled in during test execution — leave blank until executed]
Status: [ ] Not Run / [ ] Pass / [ ] Fail
Defect Raised: [BUG-XXXX or "None"]
Notes: [Any observations, edge cases, or defects found]
```

---

# Test Cases

Human-readable test cases (TC-XXXX) linked to user stories and acceptance criteria. Distinct from unit tests — used for verification and QA.

---

## Test Case Registry

**Total Test Cases:** 122
**Status:** 🟡 EPIC-0010, EPIC-0015, EPIC-0016, and EPIC-0017 covered (TC-0001 through TC-0122); EPIC-0001 through EPIC-0009 and EPIC-0011 through EPIC-0014 still pending TC backfill

---

## Test Case Format

```
TC-[XXXX]: [Short descriptive title]
Related Story: US-[XXXX]
Related Task: TASK-[XXXX]
Related AC: AC-[XXXX]
Type: [Functional | Regression | Edge Case | Negative | Accessibility | Performance]
Preconditions: [System state required before the test is run]
Steps:
  1. [Action]
  2. [Action]
  3. [Action]
Expected Result: [What should happen if the system is working correctly]
Actual Result: [Filled in during test execution — leave blank until executed]
Status: [ ] Not Run / [ ] Pass / [ ] Fail
Defect Raised: [BUG-XXXX or "None"]
Notes: [Any observations, edge cases, or defects found]
```

---

## Test Cases by Epic

### EPIC-0010 — iOS Universal App Conversion

#### US-0040 — Extract IqamahCore Swift Package

**TC-0001 (AC-0169) — IqamahCore declares both platforms**
Type: Functional · Preconditions: Branch 1 applied
Steps:
  1. Open `Packages/IqamahCore/Package.swift`
  2. Inspect `platforms` array
Expected: Contains `.macOS(.v14)` and `.iOS(.v17)`
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0002 (AC-0170) — macOS app builds clean after extraction**
Type: Regression · Preconditions: Branch 1 applied
Steps:
  1. `xcodebuild -project iqamah.xcodeproj -scheme iqamah -configuration Debug build` (macOS; for iOS use `-scheme iqamah-iOS -destination 'generic/platform=iOS'`)
  2. Compare warning count to pre-extraction baseline
Expected: BUILD SUCCEEDED, no new warnings introduced by the move
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0003 (AC-0171) — IqamahCore tests pass**
Type: Regression
Steps:
  1. `cd Packages/IqamahCore && swift test`
  2. Verify count matches pre-extraction count (or +N for newly added tests)
Expected: All tests pass; no regressions
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0004 (AC-0172) — No AppKit imports in IqamahCore**
Type: Functional
Steps:
  1. `grep -r "import AppKit" Packages/IqamahCore/Sources/`
Expected: Zero matches
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0005 (AC-0173) — macOS app behavior identical to pre-extraction**
Type: Regression · Preconditions: Identical settings on pre- and post-extraction installs (city, method, Asr method, adjustments)
Steps:
  1. Note all six prayer times on the pre-extraction baseline build
  2. Install the post-extraction build
  3. Compare all six times for the same date
Expected: Times match to the second; UI behavior unchanged
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0006 (AC-0174) — IqamahCore builds for iOS Simulator**
Type: Functional
Steps:
  1. In Xcode, select an iOS 17 simulator destination for the IqamahCore scheme
  2. Product → Build
Expected: BUILD SUCCEEDED
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0041 — Add iOS App Target & Core Flow

**TC-0007 (AC-0175) — iOS app installs and launches**
Type: Functional
Steps:
  1. Build & run `iqamah-iOS` scheme on an iOS 17 simulator
  2. Build & run on a physical iOS device
Expected: App launches without crashes on both targets
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0008 (AC-0176) — Universal bundle ID across both targets**
Type: Functional
Steps:
  1. Inspect Bundle Identifier for both `iqamah` and `iqamah-iOS` build settings
  2. Verify App Store Connect app record lists both macOS and iOS
Expected: Both targets are `com.fablesoft.iqamah`; App Store Connect lists a single universal app
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0009 (AC-0177) — First-launch flow completes end-to-end**
Type: Functional · Preconditions: Fresh install (no prior settings)
Steps:
  1. Launch the iOS app
  2. Observe launch screen → animated splash
  3. Select Toronto, Canada in Location Setup; Continue
  4. Select ISNA in Calculation Method; Continue
Expected: App lands on Prayer Times tab; no crashes; settings persisted
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0010 (AC-0178) — iOS prayer times match macOS to the second**
Type: Functional · Preconditions: Same city, method, Asr method, date on both apps
Steps:
  1. Note all six times on macOS
  2. Note all six times on iOS
Expected: Identical to the second
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0011 (AC-0179) — Qiblah updates with device heading on physical device**
Type: Functional · Preconditions: Physical iOS device with magnetometer
Steps:
  1. Open Qiblah tab
  2. Rotate device 90° clockwise
Expected: Compass needle rotates correspondingly; points toward Mecca direction relative to current location
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0012 (AC-0180) — No AppKit references in iOS target**
Type: Functional
Steps:
  1. `grep -rn "import AppKit\|NSImage\|NSColor\|NSScreen\|NSApp" iqamah-iOS/`
Expected: Zero matches
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0042 — iCloud Settings Sync via KVS

**TC-0013 (AC-0181) — KVS entitlement present in both targets**
Type: Functional
Steps:
  1. Inspect `iqamah.entitlements` and `iqamah-iOS.entitlements`
  2. `codesign -d --entitlements - <path-to-built-binary>`
Expected: Both contain `com.apple.developer.ubiquity-kvstore-identifier`
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0014 (AC-0182) — Calculation method syncs macOS → iOS within 30s**
Type: Functional · Preconditions: Same iCloud account signed in on both devices; both apps launched
Steps:
  1. On macOS, change calculation method from MWL to ISNA
  2. Wait 30 seconds
  3. Foreground iOS app
Expected: iOS shows ISNA
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0015 (AC-0183) — All synced settings propagate bidirectionally**
Type: Functional
Steps:
  1. Repeat the TC-0014 pattern for: selected city, Asr method, per-prayer adjustment, adhaan selection per prayer
  2. Test in both directions (macOS→iOS and iOS→macOS)
Expected: Each change propagates within 30s in both directions
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0016 (AC-0184) — App functions when iCloud unavailable**
Type: Negative · Preconditions: Signed out of iCloud on test device
Steps:
  1. Launch app
  2. Change calculation method
  3. Force-quit and relaunch
Expected: App launches, setting persisted locally, no error UI surfaced
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0017 (AC-0185) — Second device populates from iCloud on first launch**
Type: Functional · Preconditions: macOS app already configured (city + method); fresh iOS install signed into same iCloud
Steps:
  1. Install and launch iOS app
  2. Wait up to 30 seconds
Expected: Settings reflect macOS state (city, method); main view shown without re-running setup flow
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0018 (AC-0186) — Round-trip preserves settings**
Type: Regression
Steps:
  1. macOS: set method to MWL → wait → verify iOS shows MWL
  2. iOS: change to ISNA → wait → verify macOS shows ISNA
  3. macOS: change back to MWL → wait → verify iOS shows MWL
Expected: No setting lost or reverted across the round trip
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0043 — iOS Local Prayer Notifications

**TC-0019 (AC-0187) — Authorization prompt appears with clear rationale; denial does not block app**
Type: Functional · Preconditions: Fresh install
Steps:
  1. Complete onboarding
  2. Reach Prayer Times view
  3. Tap "Don't Allow" on the system permission prompt
Expected: System prompt appears; denial does not crash; app remains usable
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0020 (AC-0188) — Notification fires at correct time on locked device**
Type: Functional · Preconditions: Notifications authorized; device locked; next enabled prayer within 5 minutes
Steps:
  1. Lock device
  2. Wait for prayer time
Expected: Notification appears within ±5 seconds of scheduled time
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0021 (AC-0189) — Per-prayer enable toggle controls scheduling**
Type: Functional
Steps:
  1. Open Settings tab
  2. Disable Fajr; enable Asr
  3. Inspect pending notification requests (debug build with logging, or iOS Settings → Notifications)
Expected: No pending Fajr requests; Asr requests scheduled for next 7 days
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0022 (AC-0190) — Notification sound matches user's per-prayer adhaan selection**
Type: Functional · Preconditions: User has selected `adhaan_2` for Maghrib
Steps:
  1. Lock device
  2. Trigger Maghrib notification (clock change or actual prayer time)
Expected: Notification plays `adhaan_2_notif.caf` (≤30s clip), not the system default
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0023 (AC-0191) — Notification tap launches Prayer Times tab**
Type: Functional · Preconditions: App backgrounded; notification delivered
Steps:
  1. Tap delivered notification on Lock Screen
Expected: App opens directly to the Prayer Times tab (not Settings or Qiblah)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0024 (AC-0192) — Notifications survive day boundaries and settings changes**
Type: Regression
Steps:
  1. Authorize notifications on day N
  2. Leave device locked for 24+ hours
  3. Verify notifications fire on day N+1
  4. Change calculation method
  5. Verify newly scheduled notifications use the new method
Expected: All boundaries handled; method change propagates to schedule
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0044 — iOS Widget Extension

**TC-0025 (AC-0193) — Widget appears in gallery**
Type: Functional
Steps:
  1. Long-press Home Screen → + → search "Iqamah"
Expected: Widget listed as "Iqamah — Next Prayer"
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0026 (AC-0194) — Small/medium families render correctly**
Type: Functional
Steps:
  1. Add small widget to Home Screen; observe
  2. Add medium widget; observe
Expected: Both show next prayer name and accurate countdown; no truncation or visual glitches
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0027 (AC-0195) — Lock Screen rectangular widget renders in light/dark modes**
Type: Functional
Steps:
  1. Customize Lock Screen → add Iqamah accessory rectangular widget
  2. Switch to a light wallpaper; verify legibility
  3. Switch to a dark wallpaper; verify legibility
Expected: Widget legible and correctly themed in both wallpaper variants
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0028 (AC-0196) — Widget transitions to next prayer within 1 minute of elapse**
Type: Functional · Preconditions: Widget installed; next prayer within 2 minutes
Steps:
  1. Wait until prayer time elapses
  2. Observe widget within 60 seconds after the elapse
Expected: Widget shows the *next* prayer (e.g. switches from Dhuhr to Asr)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0029 (AC-0197) — Widget reflects settings changes within 1 minute**
Type: Functional
Steps:
  1. Change calculation method in iOS app
  2. Wait up to 60 seconds
  3. Observe widget
Expected: Widget displays times derived from the new method
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0045 — iOS Live Activity / Dynamic Island

**TC-0030 (AC-0198) — Live Activity starts at the 60-minute-before mark (foreground timer path)**
Type: Functional · Preconditions: Physical device with Dynamic Island; Live Activity enabled; next enabled prayer N+1 is >65 min away
Steps:
  1. Open the app and verify a Live Activity starts for prayer N (the imminent prayer)
  2. Note the time of prayer N+1 (the following prayer shown in the LA)
  3. Background the app (leave it running, not force-quit)
  4. Wait until 60 minutes before prayer N+1
  5. Observe the Dynamic Island without reopening the app
Expected: Dynamic Island updates to show prayer N+1 within ~1 minute of the T-1h mark, driven by the foreground `preLaunchTimer` in `PrayerActivityManager.schedulePreLaunch()`
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None
Notes: Implementation complete 2026-07-24. Cannot be automated — Live Activity is System UI, not reachable by XCUITest. Force-quitting the app before the timer fires tests the BGTask path instead (see TC-0138).

**TC-0031 (AC-0199) — Compact, expanded, and minimal Dynamic Island layouts render**
Type: Functional · Preconditions: Live Activity active
Steps:
  1. View compact (default) state
  2. Long-press the island to expand
  3. Open another app to put activity in minimal state
Expected: All three layouts show prayer name and live countdown without truncation
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None
Notes: Implementation complete 2026-07-24 (AC-0199 was already implemented; no new code needed for this TC). Cannot be automated — System UI.

**TC-0032 (AC-0200) — Lock Screen Live Activity card renders correctly**
Type: Functional · Preconditions: Live Activity active; device locked
Steps:
  1. Wake screen by tapping power button
Expected: Lock Screen card shows prayer name + accurate live countdown
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None
Notes: Implementation complete 2026-07-24. Cannot be automated — System UI.

**TC-0033 (AC-0201) — Live Activity ends at prayer time without stale state**
Type: Functional · Preconditions: Live Activity active and within minutes of prayer time
Steps:
  1. Wait for prayer time to elapse
  2. Foreground the app
Expected: Live Activity dimmed at scheduled time (staleDate +1 min); removed entirely on next foreground sweep via rollover timer
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None
Notes: Implementation complete 2026-07-24. `scheduleRollover` fires +1s after prayer time and calls `startOrUpdateActivity` which rebuilds the LA for the next prayer.

**TC-0034 (AC-0202) — Disabled prayer does not start a Live Activity**
Type: Negative · Preconditions: Asr disabled in Settings > Prayer toggles
Steps:
  1. Disable Asr in Settings
  2. Open the app within 60 minutes of Asr — or wait for the foreground pre-launch timer to fire
  3. Observe Dynamic Island
Expected: No Live Activity appears for Asr; LA remains on the prior enabled prayer (or absent if none)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None
Notes: Implementation complete 2026-07-24. Both `schedulePreLaunch` and `scheduleBGRefreshTask` guard on `isPrayerEnabled(prayer.name)`.

**TC-0035 (AC-0203) — No duplicate Live Activities for the same prayer**
Type: Edge Case
Steps:
  1. Foreground the app within 60 min of prayer — LA starts
  2. Background the app
  3. Foreground again rapidly (5× in 30 seconds)
  4. Check Dynamic Island
Expected: Exactly one Live Activity visible; no duplicate Lock Screen banners
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None
Notes: Implementation complete 2026-07-24. Dedup guard in `startOrUpdateActivity`: `Activity.activities.count > 1` ends all but the first.

**TC-0138 (AC-0198) — Live Activity starts via BGAppRefreshTask (background path)**
Type: Functional · Preconditions: Physical device; Xcode + LLDB attached; app backgrounded (not force-quit); Dynamic Island present
Steps:
  1. Open the app and verify Live Activity is running for prayer N
  2. Background the app (do not force-quit)
  3. In Xcode LLDB console, run:
     `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"com.fablesoft.iqamah.prayerLARefresh"]`
  4. Observe Dynamic Island within 5 seconds
Expected: App wakes via BGTask; `startOrUpdateActivity` runs; LA updates to reflect next prayer state
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None
Notes: Implementation complete 2026-07-24. BGTask identifier: `com.fablesoft.iqamah.prayerLARefresh`. Registered in `IqamahiOSApp.init()`. Cannot be automated in XCUITest — requires LLDB. In production (no LLDB), iOS fires the task opportunistically around T-55min.

### EPIC-0016 — ENH-0001 GPS Accuracy Finish-Up

#### US-0070 — Finish ENH-0001 across watchOS + Legacy Migration + Structural Cleanup

**TC-0036 (AC-0349) — Watch CLGeocoder refines locality and timezone**
Type: Functional · Preconditions: Apple Watch Series 11 simulator; Custom location set to Brampton (43.685, -79.759); fresh watch app install
Steps:
  1. Launch IqamahWatch app
  2. Allow location permission
  3. Wait ~3 seconds for CLGeocoder to resolve
  4. Inspect `SettingsManager.shared.gpsLocality` and `.gpsTimezone`
Expected: `gpsLocality` is "Brampton" (or nearest reverse-geocoded locality name); `gpsTimezone` is "America/Toronto"
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0037 (AC-0349) — Watch 5 km cache short-circuit suppresses redundant geocoding**
Type: Edge Case · Preconditions: Watch app already has `gpsLocality` populated; new GPS fix within 5 km of cached coordinate
Steps:
  1. Trigger a new location fix (e.g. tap "Update via GPS" in Settings)
  2. Inspect debug logs for `[ENH-0001]` CLGeocoder invocations
Expected: No new CLGeocoder request is made; existing `gpsLocality`/`gpsTimezone` values remain unchanged
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0038 (AC-0350) — Watch CLGeocoder failure retains Option-A values**
Type: Negative · Preconditions: Watch simulator with airplane mode (no network)
Steps:
  1. Launch IqamahWatch app
  2. Allow location permission
  3. Wait 5 seconds
  4. Inspect `gpsTimezone` and confirm no error UI displayed
Expected: `gpsTimezone` equals `TimeZone.current.identifier` (Option A fallback); no alert/banner shown to user; failure logged with `[ENH-0001]` tag
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0039 (AC-0351, AC-0352) — Legacy v1.5 user sees prompt once on macOS v1.6**
Type: Functional · Preconditions: macOS app UserDefaults with `hasCompletedSetup=true` but `locationSource` key absent; `didShowGPSReDetectPromptV16=false`
Steps:
  1. Reset state via `defaults delete com.fablesoft.iqamah locationSource && defaults delete com.fablesoft.iqamah didShowGPSReDetectPromptV16 && defaults write com.fablesoft.iqamah hasCompletedSetup -bool YES`
  2. Launch macOS app
  3. Observe alert
  4. Click "Keep current"
  5. Close and relaunch app
Expected: Alert appears exactly once on first launch; "Keep current" sets `locationSource="manual"` and `didShowGPSReDetectPromptV16=true`; second launch shows no alert
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0040 (AC-0351, AC-0352) — Legacy v1.5 user sees prompt once on iOS v1.6**
Type: Functional · Preconditions: Same legacy state as TC-0039, on iOS simulator
Steps:
  1. Reset state via `xcrun simctl spawn booted defaults ...` (equivalent to macOS reset)
  2. Launch iOS app
  3. Tap "Re-detect"
  4. Observe iOS Settings tab is opened (selectedTab=2)
  5. Force-quit and relaunch
Expected: Alert appears once; tapping "Re-detect" switches to Settings tab where re-detect controls live; second launch shows no alert
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0041 (AC-0354) — Dead Views/ deletion does not break any build**
Type: Regression · Preconditions: ENH-0001 finish-up branch checked out
Steps:
  1. `xcodebuild -project iqamah.xcodeproj -scheme iqamah build`
  2. `xcodebuild -project iqamah.xcodeproj -scheme iqamah-iOS -destination 'platform=iOS Simulator,name=iPhone 17' build`
  3. `xcodebuild -project iqamah.xcodeproj -scheme IqamahWatch -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)' build`
  4. `ls Views/ 2>&1`
Expected: All three schemes report BUILD SUCCEEDED; `ls Views/` returns "No such file or directory"
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0042 (AC-0355) — Watch view rename compiles and is reachable**
Type: Functional · Preconditions: ENH-0001 finish-up branch checked out
Steps:
  1. `grep -rn "WatchLocationSetupView" IqamahWatch/`
  2. `grep -rn "struct LocationSetupView" IqamahWatch/` (should return nothing)
  3. Build IqamahWatch scheme
  4. Launch watch app and verify location setup screen still renders correctly
Expected: WatchLocationSetupView is referenced in IqamahWatchApp.swift line 30; no legacy struct LocationSetupView remains in IqamahWatch/; build succeeds; screen renders identically to pre-rename behavior
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0043 (AC-0353, AC-0356) — Documentation updated**
Type: Functional · Preconditions: Final commit of ENH-0001 finish-up branch
Steps:
  1. `grep "✅ Implemented (2026-05-21)" docs/ENHANCEMENTS.md`
  2. `grep "Project Structure Conventions" CLAUDE.md`
  3. `grep "AC-0356" docs/ID_REGISTRY.md`
Expected: All three greps return at least one match; ENHANCEMENTS.md ENH-0001 section includes the surface-by-surface implementation table; CLAUDE.md section explains the duplicate-filename + PrayerActivityAttributes patterns
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

---

### EPIC-0017 — Fasting Mode (ENH-0002)

#### US-0071 — FastingModeEngine + settings schema

**TC-0044 (AC-0357) — FastingModeSettings round-trip preserves all fields**
Type: Functional · Preconditions: IqamahCore tests building
Steps:
  1. `cd Packages/IqamahCore && swift test --filter FastingModeSettingsCodecTests`
Expected: All 8 codec tests pass (default round-trip, populated round-trip, forward-compat decode, both warning helpers)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0045 (AC-0357) — Forward-compat decode applies defaults for missing fields**
Type: Edge Case
Steps:
  1. Decode legacy JSON that omits midShaban/mabath/dayBeforeMinute
  2. Verify decoded struct has expected default values
Expected: Decoded struct.midShaban == false; struct.mabath == false; struct.dayBeforeMinute == 0
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0046 (AC-0358) — FastingModeEngine.evaluate is pure**
Type: Functional
Steps:
  1. Call evaluate twice with identical input
Expected: Two calls return equal FastingDayState
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0047 (AC-0359) — autoRamadan + weeklySchedule fire correctly**
Type: Functional
Steps:
  1. With autoRamadan=true, evaluate a Ramadan date → trigger should be .autoRamadan
  2. With weeklyDays=[2] (Mon), evaluate a Monday → trigger should be .weeklySchedule
Expected: Both behaviors per spec
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0048 (AC-0360) — Ayyam al-Beed + 6 Shawwal fire correctly**
Type: Functional
Steps:
  1. With ayyamAlBeed=true, evaluate 13/14/15 of a non-Ramadan Hijri month → active
  2. With sixDaysShawwal=true, evaluate 2-7 Shawwal → active; day 8 → inactive
Expected: Both behaviors per spec
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0049 (AC-0361) — Arafah priority over firstNineDhulHijjah on day 9**
Type: Edge Case
Steps:
  1. Set dayOfArafah=true and firstNineDhulHijjah=true
  2. Evaluate 9 Dhul-Hijjah
Expected: state.trigger == .dayOfArafah (Arafah wins)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0050 (AC-0362) — muharramFast Sunni fires on 9+10 Muharram**
Type: Functional
Steps:
  1. With method=.muslimWorldLeague and muharramFast=true, evaluate 9 Muharram → active
  2. Same setup, evaluate 10 Muharram → active
  3. Same setup, evaluate 11 Muharram → inactive
Expected: 9 and 10 active; 11 inactive
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0051 (AC-0362) — muharramFast Shia fires on 9 Muharram only**
Type: Functional
Steps:
  1. With method=.tehran and muharramFast=true, evaluate 9 Muharram → active
  2. Same setup, evaluate 10 Muharram → inactive
Expected: 9 active, 10 inactive
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0052 (AC-0363) — midShaban visible+active for Shia methods**
Type: Functional
Steps:
  1. With method=.tehran and midShaban=true, evaluate 15 Sha'ban
Expected: state.trigger == .midShaban
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0053 (AC-0363) — midShaban suppressed for Sunni methods even when toggle is true**
Type: Functional
Steps:
  1. With method=.muslimWorldLeague and midShaban=true (stored), evaluate 15 Sha'ban
Expected: state.isActive == false (suppressed even though toggle is true)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0054 (AC-0364) — Eid al-Fitr suppresses sixDaysShawwal**
Type: Edge Case
Steps:
  1. With sixDaysShawwal=true, evaluate 1 Shawwal
Expected: state.isActive == false; state.prohibition == .eidAlFitr
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0055 (AC-0364) — Tashriq days 11-13 suppress ayyamAlBeed**
Type: Edge Case
Steps:
  1. With ayyamAlBeed=true, evaluate 11, 12, and 13 Dhul-Hijjah
Expected: All three return prohibition matching the day; isActive=false
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0072 — UI Surfaces

**TC-0056 (AC-0365) — FastingLabelFormatter relabels within 2h, passes through outside**
Type: Functional
Steps:
  1. Active Ramadan state, Fajr 42 min away → "🌙 Suhoor"
  2. Active Ramadan state, Fajr 3 hours away → "Fajr" (passthrough)
  3. Active Nawafil state, Fajr 42 min away → "🕗 Suhoor"
Expected: All three behaviors per spec
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0057 (AC-0366) — FastingBanner renders active state with correct tinting**
Type: Functional · Preconditions: iOS or macOS app with Fasting Mode enabled
Steps:
  1. Trigger an active autoRamadan day; view PrayerHeroCard
  2. Trigger an active weeklySchedule day; view PrayerHeroCard
Expected: Ramadan day shows 🌙 + purple gradient; Nawafil day shows 🕗 + teal gradient
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0058 (AC-0367) — FastingBanner renders prohibition state in grey**
Type: Functional
Steps:
  1. Trigger a prohibition-day evaluation (Eid)
Expected: Banner shows ⚠️ + grey gradient + "Fasting is forbidden today" text
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0059 (AC-0368) — macOS menu bar relabel + popover banner**
Type: Functional · Preconditions: macOS app with Fasting Mode enabled, today is a fasting day
Steps:
  1. Verify menu bar shows "🌙 Suhoor" or "🕗 Suhoor" relabel when within 2h of Fajr
  2. Open popover; verify FastingBanner renders above prayer list
Expected: Relabel visible in menu bar; banner visible in popover
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0060 (AC-0369) — iOS hero banner + iOS row relabel + watch row relabel**
Type: Functional
Steps:
  1. iOS: verify FastingBanner above PrayerHeroCard on a fasting day
  2. iOS: verify PrayerRowMobileView shows relabel within 2h window
  3. watchOS: verify PrayerTimesTab row shows relabel within 2h window
Expected: All three surfaces behave correctly
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0061 (AC-0370) — Live Activity ContentState backward decode**
Type: Regression
Steps:
  1. Start a Live Activity on v1.5 ContentState (no fasting fields)
  2. Upgrade to v1.6
  3. Verify the in-flight activity does not crash; new fastingActive == nil
Expected: No crash; relabel does not apply (defaults to standard countdown)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0073 — Settings UI

**TC-0062 (AC-0371) — Master toggle hides sub-controls when off**
Type: Functional
Steps:
  1. Open Settings → Fasting Mode section
  2. Toggle master OFF
Expected: All sub-controls disappear; only the master toggle remains visible
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0063 (AC-0372) — Tradition gating + Muharram label adaptation**
Type: Functional
Steps:
  1. Switch to Tehran method → Settings shows "Tasu'a (9 Muharram)" + Shia subtitle; 15 Sha'ban + 27 Rajab toggles appear
  2. Switch to MWL → label changes to "Ashura (9+10 Muharram)" + Sunni subtitle; Shia toggles disappear
Expected: Both adaptations per spec
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0064 (AC-0373) — Friday-alone + Saturday-alone warnings**
Type: Functional
Steps:
  1. Select only Friday in weekly picker → warning appears
  2. Add Thursday → warning clears
  3. Remove Thursday, add Saturday → warning clears
  4. Select only Saturday → Saturday-alone warning appears
  5. Add Friday → warning clears
Expected: All warning transitions per spec
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0065 (AC-0374) — Toggle persistence across method changes**
Type: Regression
Steps:
  1. With Tehran method, enable midShaban
  2. Switch to MWL → midShaban toggle hidden
  3. Inspect SettingsManager.fastingModeSettings.midShaban → still true
  4. Switch back to Tehran → midShaban toggle reappears, still on
Expected: Stored value preserved through method swap
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0066 (AC-0375) — watch Settings minimal UI**
Type: Functional
Steps:
  1. Open IqamahWatch Settings tab
Expected: Fasting Mode section shows master toggle + "Configure on iPhone/Mac" hint only; no sub-controls
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0074 — Notifications

**TC-0067 (AC-0376) — Suhoor + Iftar lead-time arithmetic + range**
Type: Functional
Steps:
  1. Set suhoorLeadMinutes=30, schedule for Fajr=05:12 → notification fires at 04:42
  2. Set suhoorLeadMinutes=120 → notification fires at 03:12
  3. Set iftarLeadMinutes=15, Maghrib=20:32 → notification fires at 20:17
Expected: Fire dates match arithmetic
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0068 (AC-0377) — Day-before logic per Ramadan/Nawafil/prohibition**
Type: Functional
Steps:
  1. Tomorrow is 1 Ramadan → plan != nil
  2. Tomorrow is 2 Ramadan → plan == nil (skipped)
  3. Tomorrow is a scheduled Nawafil Monday → plan != nil
  4. Tomorrow is Eid → plan == nil
Expected: All four cases per spec
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0069 (AC-0378) — 7-day rolling window + 500ms debounce**
Type: Functional
Steps:
  1. Enable Fasting Mode + weekly = [2,5]
  2. Rapidly toggle additional weekdays (5 changes in 1 second)
  3. Wait 1 second
  4. Inspect pending notifications
Expected: Notifications reflect final state only (one reschedule occurred, not 5)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0070 (AC-0380) — Permission-denied deep link UI**
Type: Negative · Preconditions: Notifications denied in System Settings
Steps:
  1. Open Settings → Fasting Mode → Send system notifications row
  2. Tap "Enable in System Settings" link
Expected: Deep link opens Notifications preferences on the appropriate platform (iOS: Iqamah notification settings; macOS: System Settings Notifications pane)
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0075 — Ja'fari calculation method

**TC-0071 (AC-0381) — Ja'fari Maghrib timing matches reference**
Type: Functional
Steps:
  1. With method=.jafari, compute prayer times for Toronto on 2026-06-21 (summer solstice)
  2. Compare Maghrib to PrayTimes.org Ja'fari reference output for same coordinates/date
Expected: Maghrib time within ±1 minute of reference
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0072 (AC-0382) — isShiaMethod returns expected for all 7 methods**
Type: Functional
Steps:
  1. `cd Packages/IqamahCore && swift test --filter CalculationMethodJafariTests`
Expected: All Jafari tests pass — only .tehran and .jafari return true; all other methods return false
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### Multi-platform smoke

**TC-0073 — All schemes build clean after Fasting Mode merge**
Type: Regression
Steps:
  1. `cd Packages/IqamahCore && swift test`
  2. `xcodebuild -project iqamah.xcodeproj -scheme iqamah build`
  3. `xcodebuild -project iqamah.xcodeproj -scheme iqamah-iOS -destination 'generic/platform=iOS' build`
  4. `xcodebuild -project iqamah.xcodeproj -scheme IqamahWatch -destination 'generic/platform=watchOS' build`
  5. `xcodebuild -project iqamah.xcodeproj -scheme IqamahLiveActivity -destination 'generic/platform=iOS' build`
  6. `xcodebuild -project iqamah.xcodeproj -scheme IqamahWidget -destination 'generic/platform=iOS' build`
Expected: All commands succeed with BUILD SUCCEEDED / Test Suite passed
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

---

### EPIC-0015 — Test Automation (Incremental)

#### US-0064 — Platform Smoke Tests

**TC-0074 (AC-0300) — smoke-test.sh exists and is executable**
Type: Functional · Preconditions: Repo root checkout
Steps:
  1. `test -x scripts/smoke-test.sh && echo OK`
Expected: Prints `OK`; file is present with executable bit set
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0075 (AC-0301) — Platform argument parsing**
Type: Functional · Preconditions: smoke-test.sh present
Steps:
  1. `scripts/smoke-test.sh ios`
  2. `scripts/smoke-test.sh ipad`
  3. `scripts/smoke-test.sh watch`
  4. `scripts/smoke-test.sh macos`
  5. `scripts/smoke-test.sh` (no args)
Expected: Each argument restricts the run to the named platform; the no-arg invocation runs all four
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0076 (AC-0302) — xcodebuild invocation uses correct signing flags**
Type: Functional · Preconditions: smoke-test.sh present
Steps:
  1. Run smoke-test with `set -x` enabled
  2. Inspect xcodebuild invocations
Expected: macOS build line includes `CODE_SIGNING_ALLOWED=NO`; iOS/watchOS build lines include `-allowProvisioningUpdates`
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0077 (AC-0303) — App process verified alive 5s post-launch**
Type: Functional · Preconditions: iOS simulator booted, app installed via smoke script
Steps:
  1. Run `scripts/smoke-test.sh ios`
  2. Observe `xcrun simctl listapps` or `ps` PID check 5s after launch
Expected: Non-zero PID detected; script reports the platform as alive
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0078 (AC-0304) — Failure exits non-zero with platform identified**
Type: Negative · Preconditions: Deliberately break one platform (e.g. invalid scheme)
Steps:
  1. Run `scripts/smoke-test.sh all`
  2. Check exit code and stdout
Expected: Exit code is non-zero; output names the failing platform and the reason
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0079 (AC-0305) — DiagnosticReports scanned for new crashes**
Type: Functional · Preconditions: Empty `~/Library/Logs/DiagnosticReports/`; smoke-test.sh present
Steps:
  1. Plant a synthetic crash report file matching the iOS bundle ID
  2. Run smoke-test
Expected: Script exits non-zero and lists the bundle ID whose crash report it detected
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0080 (AC-0306) — Nightly workflow scheduled, not per-PR**
Type: Functional · Preconditions: `.github/workflows/` checked out
Steps:
  1. Inspect `.github/workflows/nightly.yml`
Expected: File exists with `on: schedule: cron: '0 2 * * *'`; no `pull_request:` or `push:` trigger
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0081 (AC-0307) — Smoke completes under 10 minutes**
Type: Performance · Preconditions: Fresh simulator boot
Steps:
  1. `time scripts/smoke-test.sh all`
Expected: Wall-clock time < 600 seconds
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0065 — Snapshot Tests for Key Views

**TC-0082 (AC-0308) — swift-snapshot-testing dependency declared**
Type: Functional · Preconditions: Repo root
Steps:
  1. `grep -n "swift-snapshot-testing" Packages/IqamahCore/Package.swift`
Expected: Match exists; dependency declared as test-only
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0083 (AC-0309) — MoonPhaseView snapshots for three phases × two appearances**
Type: Functional · Preconditions: Snapshot test target builds
Steps:
  1. Run MoonPhaseView snapshot tests
  2. Inspect generated reference images
Expected: Six images exist (phases 0.05, 0.5, 0.82 × light/dark); all tests pass
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0084 (AC-0310) — QiblahCompassView snapshot at Toronto→Makkah bearing**
Type: Functional · Preconditions: Snapshot test target builds
Steps:
  1. Run QiblahCompassView snapshot tests at 320pt and 600pt
Expected: Both reference images exist; bearing rendered at 58.3°; tests pass
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0085 (AC-0311) — PrayerTimesView macOS snapshot**
Type: Functional · Preconditions: Snapshot test target on macOS
Steps:
  1. Run PrayerTimesView snapshot test
Expected: Reference image shows all six prayer rows with exactly one row carrying the "NEXT" badge
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0086 (AC-0312) — HilalExportCard snapshot**
Type: Functional · Preconditions: Snapshot test target builds
Steps:
  1. Run HilalExportCard snapshot test
Expected: Reference image contains title, four visibility category bars, and matches stored reference
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0087 (AC-0313) — PrayerRowMobileView collapsed and expanded snapshots**
Type: Functional · Preconditions: iOS snapshot test target
Steps:
  1. Run PrayerRowMobileView snapshot tests for collapsed and expanded states
Expected: Two reference images exist; collapsed shows pill only, expanded shows chip tray
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0088 (AC-0314) — Snapshot artefacts stored in repo**
Type: Functional · Preconditions: Branch with snapshot tests committed
Steps:
  1. `ls Tests/__Snapshots__/`
  2. `git ls-files Tests/__Snapshots__/ | wc -l`
Expected: Directory exists; image count > 0; files tracked by git
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0089 (AC-0315) — CI fails on unexpected diff**
Type: Regression · Preconditions: PR that intentionally mutates one snapshotted view without re-recording
Steps:
  1. Push branch to GitHub
  2. Observe CI Test & Coverage step
Expected: Job fails with descriptive diff message naming the affected view
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

**TC-0090 (AC-0316) — update-snapshots.sh re-records references**
Type: Functional · Preconditions: scripts/update-snapshots.sh present
Steps:
  1. `scripts/update-snapshots.sh`
  2. `git status Tests/__Snapshots__/`
Expected: Script runs the snapshot suite with `record: true`; updated reference images appear in git status
Status: [ ] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes:

#### US-0066 — XCUITest Suite: macOS

**TC-0091 (AC-0317) — iqamahUITests target exists**
Type: Functional · Preconditions: Repo checkout
Steps:
  1. `grep -n "iqamahUITests" iqamah.xcodeproj/project.pbxproj`
Expected: Target reference present and linked to the `iqamah` macOS scheme
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Static check: target `iqamahUITests` (UITESTS000000000000000A) is in project.pbxproj and built by the `iqamah` scheme; its TestableReference is `skipped = "YES"` (keeps UI tests off PR `test` runs and Cmd-U), and the nightly enables it in the CI checkout via `scripts/enable_scheme_testable.py`. (Task 17)

**TC-0092 (AC-0318) — Status bar left-click opens popover**
Type: Functional · Preconditions: macOS UI test target runs
Steps:
  1. Run `testStatusBarLeftClickOpensPopover`
Expected: Popover appears within 2 seconds; test passes
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahUITests/IqamahUITests.swift::testStatusBarLeftClickOpensPopover`. Compiled and built (build-for-testing) only, not run locally: the macOS UI runner hangs before connecting on the dev machine. First runtime check is the nightly `ui-tests-macos` job. (Task 17, 2026-11-28)

**TC-0093 (AC-0319) — Status bar right-click menu items present**
Type: Functional · Preconditions: macOS UI test target runs
Steps:
  1. Run `testStatusBarRightClickShowsMenu`
Expected: Menu contains "Open Main Window", "Moon Sighting…", "Settings", "Quit Iqamah"
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahUITests/IqamahUITests.swift::testStatusBarRightClickShowsMenu`. Compiled and built (build-for-testing) only, not run locally: the macOS UI runner hangs before connecting on the dev machine. First runtime check is the nightly `ui-tests-macos` job. (Task 17, 2026-11-28) Menu titles asserted via NSMenuItem identifiers `menuOpenMainWindow`/`menuMoonSighting`/`menuSettings`/`menuQuit`.

**TC-0094 (AC-0320) — Open Main Window opens prayer times only**
Type: Functional · Preconditions: macOS UI test target runs
Steps:
  1. Run `testOpenMainWindowFromMenu`
Expected: Prayer times window becomes key and visible; Hilal Watch window remains hidden
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahUITests/IqamahUITests.swift::testOpenMainWindowFromMenu`. Compiled and built (build-for-testing) only, not run locally: the macOS UI runner hangs before connecting on the dev machine. First runtime check is the nightly `ui-tests-macos` job. (Task 17, 2026-11-28) Now also asserts `prayerRow-Fajr` and that no `hilalWatch*` window exists.

**TC-0095 (AC-0321) — Hilal Watch opens from menu**
Type: Functional · Preconditions: macOS UI test target runs
Steps:
  1. Run `testHilalWatchOpensFromMenu`
Expected: Hilal Watch window is foregrounded
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahUITests/IqamahUITests.swift::testHilalWatchOpensFromMenu`. Compiled and built (build-for-testing) only, not run locally: the macOS UI runner hangs before connecting on the dev machine. First runtime check is the nightly `ui-tests-macos` job. (Task 17, 2026-11-28)

**TC-0096 (AC-0322) — Hilal Watch opens from details button**
Type: Functional · Preconditions: macOS UI test target runs
Steps:
  1. Run `testHilalWatchOpensFromDetailsButton`
Expected: Clicking "Hilal Watch ›" in the moon phase row opens the Hilal Watch window
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahUITests/IqamahUITests.swift::testHilalWatchOpensFromDetailsButton`. Compiled and built (build-for-testing) only, not run locally: the macOS UI runner hangs before connecting on the dev machine. First runtime check is the nightly `ui-tests-macos` job. (Task 17, 2026-11-28) "Hilal Watch ›" = `hilalWatchButton`.

**TC-0097 (AC-0323) — Adhaan picker open and collapse**
Type: Functional · Preconditions: macOS UI test target runs
Steps:
  1. Run `testAdhaanPickerOpenAndClose`
Expected: Clicking adhaan pill expands picker; clicking another row collapses it
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahUITests/IqamahUITests.swift::testAdhaanPickerOpenAndClose`. Compiled and built (build-for-testing) only, not run locally: the macOS UI runner hangs before connecting on the dev machine. First runtime check is the nightly `ui-tests-macos` job. (Task 17, 2026-11-28) Collapse now asserted as zero `adhaanOption-*` inside `prayerRow-Fajr` once Dhuhr's picker is open.

**TC-0098 (AC-0324) — Settings sheet open/cancel preserves city**
Type: Functional · Preconditions: macOS UI test target runs
Steps:
  1. Run `testSettingsSheetOpensAndCloses`
Expected: Sheet opens; Cancel closes it; current city unchanged
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahUITests/IqamahUITests.swift::testSettingsSheetOpensAndCloses`. Compiled and built (build-for-testing) only, not run locally: the macOS UI runner hangs before connecting on the dev machine. First runtime check is the nightly `ui-tests-macos` job. (Task 17, 2026-11-28) City preserved = `locationLabel` label equal before/after Cancel.

**TC-0099 (AC-0325) — macOS UI tests complete under 60s, nightly only**
Type: Performance · Preconditions: Nightly workflow run
Steps:
  1. `time xcodebuild test -scheme iqamah -only-testing:iqamahUITests`
  2. Inspect `.github/workflows/ci.yml` for absence of UI test job
Expected: Wall-clock < 60 seconds; UI tests run only in nightly workflow
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Nightly-only part verified statically by `scripts/check_workflow_properties.py` (no UI-test target in ci.yml; `iqamahUITests` skipped in iqamah.xcscheme). The < 60 s wall-clock budget is not measured: the macOS UI runner hangs locally. (Task 17)

#### US-0067 — XCUITest Suite: iPhone and iPad

**TC-0100 (AC-0326) — iqamahiOSUITests target exists**
Type: Functional · Preconditions: Repo checkout
Steps:
  1. `grep -n "iqamahiOSUITests" iqamah.xcodeproj/project.pbxproj`
Expected: Target reference present and linked to the `iqamah-iOS` scheme
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Static check: target `iqamahiOSUITests` in project.pbxproj, `skipped = "NO"` in the `iqamah-iOS` scheme. (Task 17)

**TC-0101 (AC-0327) — All six prayer rows visible without scrolling on iPhone 17**
Type: Functional · Preconditions: iPhone 17 simulator
Steps:
  1. Run `testAllSixPrayersVisible`
Expected: Rows Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha all hittable without scrolling
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahiOSUITests/IqamahiOSUITests.swift::testAllSixPrayersVisible` (`prayerRow-<key>` exists and isHittable). Passed on iPhone 17 (57093A00) and iPad mini (ACFD06D4), 2026-11-28. (Task 17)

**TC-0102 (AC-0328) — Exactly one row highlighted as NEXT**
Type: Functional · Preconditions: iOS UI test target runs
Steps:
  1. Run `testNextPrayerHighlightedInGold`
Expected: Exactly one row carries the gold "NEXT" badge
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahiOSUITests::testNextPrayerHighlightedInGold` (exactly one `nextBadge`; gold colour covered by snapshots TC-0085/0087). Passed on iPhone 17 (57093A00) and iPad mini (ACFD06D4), 2026-11-28. (Task 17)

**TC-0103 (AC-0329) — Asr row expands to chip tray with adhaan + alert chips**
Type: Functional · Preconditions: iOS UI test target runs
Steps:
  1. Run `testTappingPrayerRowExpandsChipTray`
Expected: Chip tray contains at least one adhaan chip and one alert tone chip
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahiOSUITests::testTappingPrayerRowExpandsChipTray` (tap `prayerRow-Asr`; `adhaanOption-tone_*` and `adhaanOption-adhaan_*` present). Passed on iPhone 17 (57093A00) and iPad mini (ACFD06D4), 2026-11-28. (Task 17)

**TC-0104 (AC-0330) — Sunrise row shows amber pill with alert-only tray**
Type: Functional · Preconditions: iOS UI test target runs
Steps:
  1. Run `testSunriseRowShowsAmberPill`
Expected: Pill is amber and labelled "No alert"; tray contains alert tones only, no adhaan chips
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahiOSUITests::testSunriseRowShowsAmberPill`. Identifier mapping: amber "No alert" pill = new `alertPill-Sunrise` (no `adhaanPill-Sunrise`); tray has `adhaanOption-tone_*`, zero `adhaanOption-adhaan_*`. Colour/literal text covered by the TC-0087 snapshot. RED verified (fails with the identifier removed). Passed on iPhone 17 (57093A00) and iPad mini (ACFD06D4), 2026-11-28. (Task 17)

**TC-0105 (AC-0331) — Hilal Watch sheet opens with map**
Type: Functional · Preconditions: iOS UI test target runs
Steps:
  1. Run `testHilalWatchSheetOpens`
Expected: Full-screen Hilal Watch sheet appears; "Global Visibility" map section visible after compute
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahiOSUITests::testHilalWatchSheetOpens` (`hilalWatchButton` → full-screen cover with `exportHilalButton`; map by element type `app.maps`). Passed on iPhone 17 (57093A00) and iPad mini (ACFD06D4), 2026-11-28. (Task 17)

**TC-0106 (AC-0332) — Hilal Watch export opens share sheet**
Type: Functional · Preconditions: iOS UI test target runs
Steps:
  1. Run `testHilalWatchExportOpensShareSheet`
Expected: Share sheet appears within 3 seconds; no crash recorded
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahiOSUITests::testHilalWatchExportOpensShareSheet` (`exportHilalButton` → system `ActivityListView`, app still foreground; wait 5 s for simulator headroom vs the 3 s in the AC). Passed on iPhone 17 (57093A00) and iPad mini (ACFD06D4), 2026-11-28. (Task 17)

**TC-0107 (AC-0333) — Qibla compass visible with mat and Ka'bah icon**
Type: Functional · Preconditions: iOS UI test target runs
Steps:
  1. Run `testQiblaCompassVisible`
Expected: Compass renders with prayer mat at centre and Ka'bah marker on ring
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahiOSUITests::testQiblaCompassVisible` (Qiblah tab `qiblahCompass` + `qiblahBearing`). The mat and Ka'bah are not separate accessibility elements (the compass is one VoiceOver element), so they are covered by the QiblahCompassView snapshot (TC-0084). Passed on iPhone 17 (57093A00) and iPad mini (ACFD06D4), 2026-11-28. (Task 17)

**TC-0108 (AC-0334) — iPad landscape shows Today/Tomorrow two-column layout**
Type: Functional · Preconditions: iPad Pro 11" simulator
Steps:
  1. Run `testIPadLandscapeTwoColumns`
Expected: Two columns visible labelled "Today" and "Tomorrow"
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `iqamahiOSUITests/IqamahAdaptiveLayoutUITests.swift::testIPadLandscapeSideBySide` (spec §6.7 replaced the Today/Tomorrow columns with the side-by-side two-panel layout: `panelArrangement-sideBySide`, `panel-prayers`/`panel-now`, `prayerRow-Fajr-tomorrow`, one `nextBadge`). Passed on iPad mini (ACFD06D4) and iPad Pro 11-inch (M5) (5D39B913) 2026-11-28. Nightly iPad step now points at it. (Task 17)

**TC-0109 (AC-0335) — iOS UI tests within budget**
Type: Performance · Preconditions: iOS UI test suite passes
Steps:
  1. `time xcodebuild test -scheme iqamah-iOS -only-testing:iqamahiOSUITests -destination 'platform=iOS Simulator,name=iPhone 17'`
  2. Repeat with iPad Pro 11" destination
Expected: iPhone wall-clock < 90s; iPad wall-clock < 120s
Status: [ ] Not Run / [ ] Pass / [x] Fail · Defect: BUG-0072 · Notes: Measured 2026-11-28 with `test-without-building` after `build-for-testing` (whole `iqamahiOSUITests` target, 41 tests incl. the visionOS-compat and Arabic suites): iPhone 17 346 s wall (330 s test time, 0 failures), iPad mini 383 s wall. Budget 90 s / 120 s exceeded. iPad Pro 11-inch (M5) (5D39B913) was run only with the nightly iPad step's selectors (US-0067 class + testIPadLandscapeSideBySide + RTL + ar, 10 tests): 135 s wall, 0 failures, also over 120 s. The US-0067 class alone (`IqamahiOSUITests`, 7 tests) takes 84 s wall on iPhone 17. (Task 17)

#### US-0068 — XCUITest Suite: watchOS

**TC-0110 (AC-0336) — IqamahWatchUITests target exists**
Type: Functional · Preconditions: Repo checkout
Steps:
  1. `grep -n "IqamahWatchUITests" iqamah.xcodeproj/project.pbxproj`
Expected: Target reference present and linked to the `IqamahWatch` scheme
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Static check: target `IqamahWatchUITests` in project.pbxproj and built by the `IqamahWatch` scheme; TestableReference `skipped = "YES"` (ci.yml runs `-scheme IqamahWatch test` on PRs); the nightly enables it in the CI checkout. (Task 17)

**TC-0111 (AC-0337) — Times tab shows at least one prayer row**
Type: Functional · Preconditions: watchOS UI test target runs
Steps:
  1. Run `testPrayerTimesTabLoads`
Expected: At least one prayer row visible with a non-empty time string
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahWatchUITests::testPrayerTimesTabLoads` (`prayerRow-Fajr`, non-empty `prayerTime-Fajr`). Passed on Apple Watch Series 11 46mm (C63C5698) 2026-11-28. (Task 17)

**TC-0112 (AC-0338) — Five core prayer rows accessible**
Type: Functional · Preconditions: watchOS UI test target runs
Steps:
  1. Run `testAllVisiblePrayersPresent`
Expected: Rows for Fajr, Dhuhr, Asr, Maghrib, Isha all reachable via accessibility query (Sunrise tolerated either way)
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahWatchUITests::testAllVisiblePrayersPresent` (`prayerRow-<key>` x5). Passed on Watch 46mm 2026-11-28. (Task 17)

**TC-0113 (AC-0339) — Settings tab shows Location section and Update via GPS**
Type: Functional · Preconditions: watchOS UI test target runs
Steps:
  1. Run `testSettingsTabLoads`
Expected: Settings tab displays a "Location" section header and an "Update via GPS" button
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahWatchUITests::testSettingsTabLoads` ("Location" = `locationLabel`, "Update via GPS" = `updateViaGPSButton`). Passed on Watch 46mm 2026-11-28. (Task 17)

**TC-0114 (AC-0340) — Set City Manually navigation link visible**
Type: Functional · Preconditions: watchOS UI test target with city DB loaded
Steps:
  1. Run `testSetCityManuallyNavigationVisible`
Expected: "Set City Manually" navigation link is present in the Settings Location section
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahWatchUITests::testSetCityManuallyNavigationVisible` (`setCityManuallyButton`). Passed on Watch 46mm 2026-11-28. (Task 17)

**TC-0115 (AC-0341) — Qibla tab shows compass element**
Type: Functional · Preconditions: watchOS UI test target runs
Steps:
  1. Run `testQiblaTabLoads`
Expected: Qiblah tab displays a compass element
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `IqamahWatchUITests::testQiblaTabLoads` (`qiblahCompass`). Passed on Watch 46mm 2026-11-28. (Task 17)

**TC-0116 (AC-0342) — watchOS UI tests complete under 60s**
Type: Performance · Preconditions: watchOS UI test suite passes
Steps:
  1. `time xcodebuild test -scheme IqamahWatch -only-testing:IqamahWatchUITests -destination 'platform=watchOS Simulator,name=Apple Watch Series 11 (46mm)'`
Expected: Wall-clock < 60 seconds
Status: [ ] Not Run / [ ] Pass / [x] Fail · Defect: BUG-0072 · Notes: Measured 2026-11-28 (`test-without-building`, Watch 46mm): 7 tests incl. the new Arabic pilot test, 92 s wall / 70 s test time, 0 failures; the 6 en tests alone 51 s test time. Budget < 60 s wall exceeded. (Task 17)

#### US-0069 — CI Integration: Nightly Multi-Platform Gate

**TC-0117 (AC-0343) — Nightly workflow scheduled at 02:00 UTC**
Type: Functional · Preconditions: Repo checkout
Steps:
  1. `grep -n "cron: '0 2 \* \* \*'" .github/workflows/nightly.yml`
Expected: Match exists
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `scripts/check_workflow_properties.py` (cron `'0 2 * * *'`, no push/pull_request trigger), run in the CI `Catalog gates` job; tests in scripts/tests/test_check_workflow_properties.py. (Task 17)

**TC-0118 (AC-0344) — Nightly job order honoured**
Type: Functional · Preconditions: nightly.yml present
Steps:
  1. Inspect job `needs:` dependencies in nightly.yml
Expected: Order is smoke-test → snapshot-test → ui-test-macos → ui-test-ios → ui-test-watchos
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `check_workflow_properties.py` checks the `needs` chain smoke-* → snapshot-tests → ui-tests-macos → ui-tests-ios → ui-tests-watchos (TC names map to these job ids). (Task 17)

**TC-0119 (AC-0345) — fail-fast disabled across nightly matrix**
Type: Functional · Preconditions: nightly.yml present
Steps:
  1. `grep -n "fail-fast: false" .github/workflows/nightly.yml`
Expected: Match exists at the matrix or job-strategy level
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated: `check_workflow_properties.py` checks `fail-fast: false` on every matrix (nightly and ci) and `if: always()` on each downstream stage. (Task 17)

**TC-0120 (AC-0346) — Failure posts platform summary**
Type: Negative · Preconditions: Force one nightly job to fail
Steps:
  1. Re-run the workflow with a deliberately broken UI test
  2. Inspect the GitHub Actions job summary
Expected: Summary lists which platforms failed using job-summary markdown
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Static half automated in `check_workflow_properties.py` (summary `if: always()`, needs every job, writes $GITHUB_STEP_SUMMARY, names each `needs.<job>.result`). It caught and Task 17 fixed the old summary's `needs[job]` lookup, which always rendered the smoke rows empty/❌. Forced-failure run on GitHub not performed (no push). (Task 17)

**TC-0121 (AC-0347) — PR workflow gains snapshot-test job only**
Type: Functional · Preconditions: ci.yml present
Steps:
  1. Inspect `.github/workflows/ci.yml` job list
Expected: A `snapshot-test` job exists and runs on PR; no UI test job on PR; snapshot job completes ≈3 minutes
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: None · Notes: Static half automated and passing in `scripts/check_workflow_properties.py`: ci.yml jobs = baseline {code-quality, build, test, catalog-gates, pr-title} + `snapshot-tests`; a pull_request trigger is declared; no UI-test target; UI testables stay skipped in the iqamah / IqamahWatch schemes. Runtime half not run (no push): the snapshot job actually running on a PR and its ≈3 min duration. (Task 17)

**TC-0122 (AC-0348) — Nightly wall-clock under 20 minutes**
Type: Performance · Preconditions: A clean nightly run
Steps:
  1. Inspect nightly workflow duration in the GitHub Actions UI
Expected: Total wall-clock time < 1200 seconds
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: BUG-0072 · Notes: OPEN. A manual/runtime property, not enforced. The checker prints the critical-path sum of `timeout-minutes`: 92 min (longest smoke job + snapshot 10 + macOS 15 + iOS 40 + watch 15). That is far above 20 min. The actual wall-clock needs a real nightly run, and the budget needs an owner decision: re-baseline, or split (BUG-0072). (Task 17)

---

### EPIC-0019 — Localisation, latest-SDK support and adaptive layout

Statuses follow the Task 17 convention:
- `[x] Pass`: ran and passed, with the date and the run.
- `[x] Not Run` plus a note: automated but not executed.
- `[x] Fail` plus a BUG: ran and failed.

The "2026-11-28 runs" are the Task 17 fix-round verification:
- `swift test` IqamahCore: 374 passed;
- `iqamahIOSTests` on iPhone 17 (57093A00): 67 passed;
- `IqamahWatchTests` on Watch 46mm (C63C5698): 33 passed;
- `python3 -m unittest discover scripts/tests`: 102 OK;
- `iqamahiOSUITests` on iPhone 17 and iPad mini: 41 tests, 0 failures each;
- `IqamahWatchUITests`: 7 tests, 0 failures.

`check_catalogs.py` and the script tests were re-run in Task 18 (exit 0 / 102 OK).

For the UI-test Pass statuses below, the per-test result was confirmed as **passed, not skipped**, in the Task 17 logs:
- iPhone 17 and iPad mini: `testArabicLaunch*`, `testSystemLanguageArabicDeviceDateHeadersAreArabic`, `testEnglishDateHeadersHaveNoArabicScript`, `testPrayerRowMirrorsUnderForcedRTL`.
- iPad mini only: `testIPadMiniPortraitStacksPanels`.
- iPad mini and iPad Pro 11: `testIPadLandscapeSideBySide`.
- iPhone 17: `testOrdinaryIPhoneStaysPortrait`.
- Watch: `testArabicLaunchShowsArabicAndMirrors`, `testPrayerRowMirrorsUnderForcedRTL`.

The Duo outer/half-open passes come from the Task 13 run. These statuses are inherited from those runs; Task 18 did not re-run the UI suites.

#### US-0084 — Adaptive two-panel layout + iPhone Duo

**TC-0139 (AC-0430) — PanelArrangement rules and hysteresis**
Type: Functional / Edge Case · Preconditions: iqamahIOSTests builds
Steps:
  1. Run `iqamahIOSTests/PanelArrangementTests`: the 11-row table, plus the width-600, aspect-1.1 and height-560 boundaries.
Expected:
- Every table row resolves as spec §6.7 and its 2026-11-28 addendum state (e.g. 900×450 → `single`).
- Within 3% of a boundary the previous arrangement is kept; 10% across switches.
- Far from any boundary, the previous arrangement is ignored.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Automated (Swift Testing). Passed 2026-11-28 in iqamahIOSTests on iPhone 17 (67 passed). Written RED-first in Task 13.

**TC-0140 (AC-0433) — Orientation policy: ordinary iPhones portrait-only, large phone windows and iPad rotate**
Type: Regression · Preconditions: iqamahIOSTests and iqamahiOSUITests build
Steps:
  1. Run `iqamahIOSTests/OrientationPolicyTests`.
  2. Run `IqamahAdaptiveLayoutUITests/testOrdinaryIPhoneStaysPortrait` on iPhone 17.
Expected:
- A phone with a shorter window side < 600 pt gets portrait only.
- A Duo inner-size window gets portrait + landscape.
- iPad gets all orientations.
- An iPhone 17 rotated to landscape stays portrait.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Both passed 2026-11-28 on iPhone 17. The UI test skips on Vision Pro and the Duo (`isOrdinaryIPhone`).

**TC-0141 (AC-0431, AC-0432) — iPad two panels with a single NEXT badge**
Type: Functional · Preconditions: iPad mini and iPad Pro 11-inch (M5) simulators
Steps:
  1. Run `iqamahIOSTests/NextHighlightGatingTests`.
  2. Run `IqamahAdaptiveLayoutUITests/testIPadMiniPortraitStacksPanels` on iPad mini.
  3. Run `testIPadLandscapeSideBySide` on iPad mini and iPad Pro 11.
Expected:
- Portrait gives `panelArrangement-stacked` and landscape gives `panelArrangement-sideBySide`.
- `panel-prayers` and `panel-now` are present.
- `prayerRow-Fajr-tomorrow` is present.
- There is exactly one `nextBadge` and no `nextBadge-tomorrow`.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28: iPad mini (whole target, 0 failures) and iPad Pro 11 (M5) 5D39B913 (nightly iPad selectors, 10 tests, 0 failures).

**TC-0142 (AC-0434, AC-0435) — iPhone Duo outer, inner and half-open postures**
Type: Functional · Preconditions: iPhone Duo simulator (`iPhone19,4`, iOS 27.1+ runtime), with interactive posture control
Steps:
  1. Run `bash scripts/duo-smoke.sh` interactively, or with `DUO_POSTURE_CMD` set.
  2. Phase closed: `testDuoOuterScreenSingle`.
  3. Phase open: `testDuoInnerScreenTwoPanels`.
  4. Phase half-open: `testDuoHalfOpenArrangementMatchesLitScreen`.
Expected:
- Closed shows `panelArrangement-single`.
- Open flat shows two panels with no black bars, and the inner screen rotates.
- Half-open shows the arrangement for the lit screen.
- A skipped required test counts as a failure.
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: BUG-0082 · Notes: Closed phase only. `testDuoOuterScreenSingle` and the half-open test passed with the outer screen lit (2026-11-28). The inner screen was never lit, because simulator posture access was not granted, so `testDuoInnerScreenTwoPanels` has never run. The owner must run duo-smoke.sh interactively.

#### US-0083 — Localisation plumbing

**TC-0143 (AC-0421) — L10n string resolution and RTL detection**
Type: Functional · Preconditions: IqamahCore package
Steps:
  1. `cd Packages/IqamahCore && swift test --filter L10nTests`
Expected:
- `ar` resolves the Arabic fixture value while the process language is English.
- `ar-SA`/script codes fall back to `ar.lproj`.
- Unsupported codes and missing keys fall back to English.
- `coreBundle` holds the production catalog.
- RTL is true only for `ar`, `ur`, `fa` and `ps`, including suffixes.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28 (swift test, 374 passed).

**TC-0144 (AC-0422) — AppLocale keeps the system region, digits, hour cycle and calendar**
Type: Edge Case · Preconditions: IqamahCore package
Steps:
  1. `swift test --filter AppLocaleTests`
Expected:
- `ar` + `ar_MA` and `ur` + `ur_PK` give Latin digits.
- `fa` + `fa_IR` gives extended Arabic-Indic digits.
- `ar` + `en_US` gives Latin digits, and `ar` + `ar_EG` gives Arabic-Indic.
- An explicit `@numbers=` override wins.
- The app's 24-hour setting overrides the system's, and nil keeps the system's.
- Buddhist calendar, en_GB week start and measurement are kept.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28. Known weakness (Task 10 minor): the buddhist/en_GB cases do not fully discriminate.

**TC-0145 (AC-0423) — appLanguage iCloud sync and validation**
Type: Negative · Preconditions: IqamahCore package
Steps:
  1. `swift test --filter AppLanguageSyncTests`
Expected:
- The default is `system`.
- An unsupported remote code gives `system` plus the fallback notice.
- A supported remote code is applied with no notice.
- Applying the current value writes nothing (no echo loop).
- Validation uses `L10n.coreBundle`, not `Bundle.main`.
- A local change clears a stale notice.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28. The tests write the real `NSUbiquitousKeyValueStore` (Task 11 minor).

**TC-0146 (AC-0429) — "system" uses one effective-language resolver**
Type: Regression · Preconditions: IqamahCore package; iOS UI on iPhone 17
Steps:
  1. `swift test --filter "EffectiveLanguageTests|SystemStringTests|SystemDisplayTests"` (three suites in `EffectiveLanguageTests.swift`).
  2. Run `IqamahvisionOSUITests/testSystemLanguageArabicDeviceDateHeadersAreArabic` (in `iqamahiOSUITests`) on iPhone 17.
Expected:
- English preferences resolve to `en`, with byte-identical dates, times, Hijri and plurals.
- Arabic preferences (including `["ur-PK","ar-SA"]`) resolve to `ar`, giving Arabic strings, dates, months and six-form plurals.
- `LanguageEnvironment.resolve` agrees with `L10n.effectiveLanguage`.
- An English-only bundle keeps system users on `en`.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28 (swift test; iqamahiOSUITests on iPhone 17, 0 failures). Task 15e fix `a170c1f`.

#### US-0082 — Prayer identity and notification migration

**TC-0147 (AC-0415, AC-0416, AC-0417) — Notification identifiers and the iOS migration**
Type: Regression · Preconditions: IqamahCore package; iqamahIOSTests
Steps:
  1. `swift test --filter "PrayerIDTests|NotificationIdentifierTests"`
  2. Run `iqamahIOSTests/NotificationMigrationTests`.
Expected:
- Identifiers are lowercase `PrayerID.rawValue` with the platform prefixes, distinct from the legacy English forms.
- The first launch removes legacy pending IDs and reschedules exactly once.
- The English body is unchanged ("It is time for <Prayer>").
- A second launch changes nothing.
- The flag stays unset when authorization is denied, and `didMigratePrayerIDs` is device-local.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28 (swift test; iqamahIOSTests 67 passed).

**TC-0148 (AC-0417) — Watch notification migration does not prompt hilal-off users**
Type: Edge Case · Preconditions: IqamahWatchTests on Watch 46mm
Steps:
  1. Run `IqamahWatchTests/WatchNotificationMigrationTests`.
Expected:
- The first launch removes legacy IDs and reschedules once, and a second launch changes nothing.
- When authorization is denied, the flag stays unset.
- Hilal off with no legacy pending gives no auth request and sets the flag.
- Legacy pending with hilal off removes the legacy requests, adds nothing and makes no auth request.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28 (IqamahWatchTests 33 passed). These cases come from the Task 7 fix round.

#### US-0085 — Translation pipeline and gates

**TC-0149 (AC-0439, AC-0440, AC-0444) — Catalog gates and the NEEDS_REVIEW generator**
Type: Negative · Preconditions: Repo checkout; Python 3
Steps:
  1. `python3 -m unittest discover scripts/tests`
  2. `python3 scripts/check_catalogs.py`
  3. `swift test --filter CatalogGateTests`
Expected:
- The unit tests prove that each gate fails on a bad fixture:
  - a missing key;
  - placeholder drift, including positional;
  - missing CLDR plural categories, and plural-needed;
  - empty or untranslated values;
  - a glossary miss;
  - the wrong script.
- The gate exits 0 on the real six catalogs, Arabic included.
- `gen_needs_review.py` output is derived from `.xcstrings` state.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Re-run 2026-11-28 in Task 18: 102 OK, and check_catalogs exit 0. The CI `Catalog gates` job has not run on GitHub (BUG-0082).

#### US-0086 — Arabic pilot (Beta)

**TC-0150 (AC-0445) — Arabic launch on iPhone and iPad: Arabic text, mirroring, Arabic dates**
Type: Functional · Preconditions: iPhone 17 and iPad mini simulators; the app catalog ships `ar`
Steps:
  1. Run, in `iqamahiOSUITests` (class `IqamahvisionOSUITests`):
     - `testArabicLaunchShowsArabicAndMirrors`;
     - `testArabicLaunchDateHeadersAreArabic`;
     - `testEnglishDateHeadersHaveNoArabicScript`;
     - `testSystemLanguageArabicDeviceDateHeadersAreArabic`.
  2. Run `iqamahIOSTests/ArabicPilotFormattingTests`.
Expected:
- `prayerName-Fajr` reads "الفجر", and the row is mirrored.
- The date headers contain Arabic script and no Latin; English headers contain no Arabic.
- For n = 1, 2, 3 and 11, VoiceOver plurals select one/two/few/many.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28 on iPhone 17 and iPad mini (whole target, 0 failures). Screenshots are in `docs/i18n/ar-pilot/`. Under CI the ar tests fail rather than skip if the catalog is unreadable (`UILaunch.isCI`).

**TC-0151 (AC-0445, AC-0447) — Arabic launch on watchOS**
Type: Functional · Preconditions: Watch 46mm simulator; the watch catalog ships `ar`
Steps:
  1. Run `IqamahWatchUITests/testArabicLaunchShowsArabicAndMirrors`.
Expected: The Fajr name is Arabic and the row is mirrored.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Passed 2026-11-28 on Watch 46mm (ar selector, 1 test). The watch header and layout were not reviewed visually (AC-0447 stays open).

**TC-0152 (AC-0447, AC-0456) — Arabic launch on macOS**
Type: Functional · Preconditions: A macOS UI runner that can connect
Steps:
  1. Run `iqamahUITests/IqamahUITests/testArabicLaunchShowsArabicAndMirrors` via the nightly `ui-tests-macos` "(ar pilot)" step.
Expected: `prayerName-Fajr` reads "الفجر" and the row is mirrored.
Status: [x] Not Run / [ ] Pass / [ ] Fail · Defect: BUG-0082 · Notes: Build-for-testing only (MacUI scheme: TEST BUILD SUCCEEDED). The macOS UI runner hangs before connecting on the development machine. Its first execution will be the hosted nightly.

#### US-0088 — Locale-aware UI test harness

**TC-0153 (AC-0454, AC-0455) — UILaunch arguments and forced-RTL row mirroring**
Type: Regression · Preconditions: iqamahTests (macOS), iOS and watch UI targets
Steps:
  1. Run `iqamahTests/UILaunchTests`.
  2. Run `testPrayerRowMirrorsUnderForcedRTL` on iPhone 17, iPad mini and Watch 46mm.
  3. Run it on macOS.
Expected:
- `UILaunch.arguments` emits `--uitesting`, `--uilanguage=<c>`, `-AppleLanguages` `(<c>)` as two elements, the RTL flag and the pseudo flags.
- `prayerName-Fajr.minX < prayerTime-Fajr.minX` in LTR, and the reverse under `-NSForceRightToLeftWritingDirection YES`.
Status: [ ] Not Run / [x] Pass / [ ] Fail · Defect: None · Notes: Steps 1–2 passed on 2026-11-28 (UILaunchTests TEST SUCCEEDED; iPhone, iPad mini and watch UI runs had 0 failures). Step 3 (macOS) has **not run** because the runner hangs (BUG-0082, AC-0456).

---

---

## Test Cases by Type

### Functional Tests
TC-0001, 0006, 0007, 0008, 0009, 0010, 0011, 0012, 0013, 0014, 0015, 0017, 0019, 0020, 0021, 0022, 0023, 0025, 0026, 0027, 0028, 0029, 0030, 0031, 0032, 0033, 0036, 0039, 0040, 0042, 0043, 0044, 0046, 0047, 0048, 0050, 0051, 0052, 0053, 0056, 0057, 0058, 0059, 0060, 0062, 0063, 0064, 0066, 0067, 0068, 0069, 0071, 0072, 0139, 0141, 0142, 0150, 0151, 0152 *(EPIC-0019; TC-0074–0138 are not yet classified here)*

### Regression Tests
TC-0002, 0003, 0005, 0018, 0024, 0041, 0061, 0065, 0073, 0140, 0146, 0147, 0153

### Edge Case Tests
TC-0035, 0037, 0045, 0049, 0054, 0055, 0139, 0144, 0148

### Negative Tests
TC-0016, 0034, 0038, 0070, 0145, 0149

### Accessibility Tests
*[To be created — recommend covering VoiceOver labels for new iOS surfaces in a follow-up]*

### Performance Tests
*[To be created — recommend covering widget timeline build time and Live Activity request latency in a follow-up]*

---

## Rules (AGENTS.md §10)

- Every user story must have at least one test case covering its primary acceptance criterion
- Every acceptance criterion (AC-XXXX) must have a corresponding test case (TC-XXXX)
- Edge cases and negative paths must have their own uniquely identified test cases
- Test cases must be reviewed and updated whenever acceptance criteria change
- Failed test cases must raise a BUG-XXXX entry and be logged in `progress.md`
- Test case IDs are permanent — never reuse or renumber a TC-XXXX, even if deleted
- Mark deleted cases as `Status: Retired`

---

**Last Updated:** 2026-11-28 (Task 18: TC-0139–TC-0153 added for EPIC-0019 US-0082–US-0088, with the same status convention). Earlier the same day: (TC-0091–TC-0122 executed/automated for EPIC-0015 US-0066–US-0069, Task 17; see docs/i18n/xcuitest-traceability.md. Status convention: `[x] Pass` = ran and passed; `[x] Not Run` + note = automated but not executed locally; `[x] Fail` + BUG = ran and failed)
