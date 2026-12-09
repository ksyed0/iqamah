# Release Plan

Detailed release plan defining MVP and subsequent milestones. Contains Epics, User Stories, Tasks, and Acceptance Criteria.

---

## Project Overview

**Project:** Iqamah — Multi-Platform Islamic Prayer Times App (macOS · iOS · iPadOS · watchOS · visionOS)
**Current Version:** 1.9.0 (build 17) — release candidate, not yet submitted
**App Store Status:** v1.6.0 (build 15) is the latest **released** version, live on the App Store. v1.9.0 (17) was uploaded to App Store Connect on 2026-12-07 (iOS incl. watch app, and macOS) for TestFlight; processing not yet confirmed and not submitted for review.

---

## Release Status

**Status:** ✅ **v1.6.0 (15) RELEASED** — develop branch has v1.7 candidates queued

| Platform | Status | Notes |
|---|---|---|
| macOS | ✅ v1.6.0 released | Build 15 |
| iOS | ✅ v1.6.0 released | Build 15 |
| iPadOS | ✅ v1.6.0 released | Same binary as iOS |
| watchOS | ✅ v1.6.0 released | Embedded in iOS binary |
| visionOS | 🔵 Pending App Store toggle | Runs the iOS build in compat mode (no separate visionOS archive exists); enable Apple Vision Pro availability in ASC on next submission |

**Last public release:** v1.6.0 build 15 — released 2026.

---

## Shipped Releases

### **v1.6.0 — Fasting Mode + Location Detect + Polish Release** *(Submitted 2026-05-25)*

**Build:** 15
**Status:** ✅ Released (submitted 2026-05-25; live on App Store)
**Platforms:** macOS 14+, iOS 17+, iPadOS 17+, watchOS 26+

**What shipped:**
- **EPIC-0017: Fasting Mode (ENH-0002)** — comprehensive Islamic fasting support across all 4 Apple platforms. 9 trigger types (autoRamadan, weeklySchedule, ayyamAlBeed, sixDaysShawwal, dayOfArafah, firstNineDhulHijjah, muharramFast, midShaban, mabath); 5 prohibition days (eidAlFitr, eidAlAdha, tashriq11/12/13). Suhoor/Iftar/day-before reminders with configurable lead times. Beautiful Live Activity / Dynamic Island treatment (🌙 Ramadan purple; 🕗 Nawafil teal). Full settings UI on macOS+iOS, simpler master toggle on watchOS. Shipped across PRs #132 (foundation, Tasks 1–9), #136 (UI wiring, Tasks 10–14), #137 (settings UI, Tasks 15–16), #138 (per-platform schedulers + close-out, Tasks 17–21), #139 (snapshot coverage).
- **BUG-0069 fix**: location detection rebuilt with "Current Location" picker row, pre-resolved CLGeocoder, opt-in 25 km auto-detect on launch (PR #140).
- **BUG-0070 fix**: AdhaanBanner panel now anchors under the menu-bar status item instead of screen-center (PR #146).
- **Live Activity rollover fix**: foreground Timer + staleDate so the LA advances past a passed prayer (PR #133, commit `405256a`). Known limitation: full background reliability requires push-driven updates (ENH-0026, deferred).
- **macOS Start-on-Login fix**: toggle now surfaces actual error messages + handles `.requiresApproval` correctly (PR #133).
- **macOS toolbar polish**: top-bar buttons (Qiblah, Settings, About, Mute) have helpful labels and 16pt spacing (PR #133).
- **iOS CFBundleVersion substitution** fix: parent app + extensions now atomic at build 15 (PR #134) — prevents App Store `ITMS-90362` rejection.
- **Privacy Manifest** declared for all 7 shipping targets (PR #149) — prevents App Store `ITMS-91070` rejection.
- **GitHub Pages publishing** restored after ~2 weeks of silent failure on every push (PR #153, `_config.yml`).
- **Git Flow restoration**: `develop` synced to `main` (PR #152). Future feature/docs PRs target develop.
- **Test infrastructure**: 195 → 258 IqamahCore tests; 9 → 23 snapshot tests. 322 tests total passing across all targets that have tests.
- **TC backfill**: 49 EPIC-0015 Test Automation test case entries cherry-picked + renumbered from orphan PR #131 into TC-0074–0122 (PR #154, develop-only).
- **App Store submission copy**: tailored iOS + macOS Promo / What's New / Description drafts saved in repo at `docs/app-store/v1.6.0-build15/` for paste into App Store Connect.

**ENHs newly logged in this cycle:**
- ENH-0025 — Per-day alert scheduling
- ENH-0026 — Background-reliable Live Activity + push-driven notifications (full design spec at `docs/superpowers/specs/2026-05-24-enh-0026-push-driven-notifications-design.md`; deferred pending backend ops commitment)
- ENH-0027 — Cross-Ecosystem Expansion: Windows, Linux, Android (5-pillar architecture; post-v2.0)
- ENH-0028 — Add watchOS test target to IqamahWatch scheme (gap surfaced by today's audit)
- ENH-0029 — Add iOS-specific unit test target to iqamah-iOS scheme (same audit)

**Known limitation in this release:** Live Activity / Dynamic Island (iOS) may briefly show a passed prayer if the app has been fully suspended for several hours. Opening the app refreshes within ~2 seconds. Documented in `docs/RELEASE_NOTES_v1.6.0.md`. Full fix tracked as ENH-0026.

---

### **v1.5.0 — Multi-Platform + Bug Fix Release** *(Accepted by App Store as v1.5 build 15)*

**Build:** 15 (last accepted)
**Status:** ✅ Released
**Platforms:** macOS, iOS, iPadOS, watchOS

**What shipped:**
- EPIC-0010: iPhone & iPad app (prayer times, Qibla, Hilal Watch, Live Activity, Lock Screen widgets, iCloud sync)
- EPIC-0011: Hilal Watch — global crescent visibility map (Odeh criterion, MapKit, d29/d30 evenings)
- EPIC-0012: Apple Watch companion app (prayer list, Qibla, WidgetKit complications, haptic alerts)
- EPIC-0013: WidgetKit platform — iOS/macOS widgets (small, medium, large, Lock Screen)
- EPIC-0014: Adaptive layout — iPad two-column landscape, macOS resize
- EPIC-0015: Test automation — smoke tests, snapshot tests, nightly CI gate
- EPIC-0016: ENH-0001 GPS prayer time accuracy finish-up
- BUG-0060–0067: App Store validation fixes, duplicate Live Activity, DND bypass, GPS city names, watchOS GPS
- BUG-0068 fix (watch icon black background) — accepted in build 15 after build 13 rejection

---

## Planned Releases

### **Release 1.7 (Next)**

**Status:** ⏸️ Deferred (2026-11-27). New features will be added before release, and work continues on develop.

**Shipped to develop (not yet PRed to main):**
- **ENH-0008 — Sunnah prayer times (Tahajjud & Duha):** PR #156, merged 2026-07-20.
- **EPIC-0018 — visionOS native UI (ENH-0021):** commit 38e1389 on develop, 2026-07-23.
  - **Path 1:** iOS compat mode on Apple Vision Pro (`UIRequiresFullScreen = NO`), verified on the visionOS 26.5 simulator.
  - **Path 2 scaffold:** NextPrayerOrnament, QiblaVolumeView, AdhanImmersiveView, SpatialAdhanPlayer, QiblaCalibrationState.
    - **Correction (2026-11-28):** no scheme compiles these files, and AdhanImmersiveView and SpatialAdhanPlayer have compile errors (BUG-0074).
  - **TC-0123–TC-0137 visionOS UI suite:** 11 pass, 4 skip. All of these ran against the **iPad-compat** binary, not Path 2.

**On branch `feat/enh-0028-0029-test-coverage` (not pushed; not yet on develop):**
- **EPIC-0019** (ENH-0019 + EPIC-0015 re-plan + SDK/26.x + iPhone Duo):
  - latest-SDK builds and the IqamahWatch project fix;
  - PrayerID and notification migration;
  - localisation plumbing for six catalogs;
  - the two-panel iPad/Duo layout;
  - the translation pipeline;
  - the Arabic pilot (Beta);
  - EPIC-0015 XCUITest suites and the nightly fixes.

  Translation waves are not started.

**Remaining candidates for v1.7:**
- **ENH-0019 / EPIC-0019:** merge the branch once it is pushed and CI is green. Translation waves W1–W4 (US-0087) wait on owner decisions.
- ✅ **BUG-0071 fix:** shipped to develop in #160.
- ✅ **ENH-0028 / ENH-0029:** watchOS and iOS unit test targets added to develop. Their local run was unblocked by the IqamahWatch fix (BUG-0080).
- **US-0045 Live Activity:** 1-hour-before auto-start.
  - Design spec: `docs/superpowers/specs/2026-07-23-us-0045-live-activity-auto-start.md`.
  - Implementation complete 2026-07-24 (TC-0030–0035, TC-0138).
  - On-device manual verification is still outstanding.

---

### **What's Next** *(updated 2026-11-28)*

**Decisions (still in force):**
- **v1.7 is deferred.** New features will be added before it is cut. `develop` keeps accumulating, and nothing is PRed to `main` yet.
- **Minimum OS stays iOS 17 / macOS 14 / watchOS 10** (spec §2, decided 2026-11-27). Only 6 dead availability checks existed, and raising the floor would exclude older devices. Revisit when install-base data exists.
- **visionOS is simulator-only.** No Vision Pro hardware is available, so the 4 hardware-gated TCs (of TC-0123–0137) stay as documented skips.
  - Path 2 is **not** sim-verified: it does not compile (BUG-0074).
- **Translation waves deferred (ruling R5, 2026-11-28).** The pipeline is proven by the Arabic pilot. Waves W1–W4 wait on the owner decisions below.

**Done since 2026-11-27 (branch `feat/enh-0028-0029-test-coverage`, local, not pushed):**
- **SDK / 26.x support (US-0081):**
  - every scheme builds on Xcode 27.2;
  - the IqamahWatch link failure is fixed (`175e0d9`, BUG-0080);
  - the test targets are lowered to iOS 17;
  - CI matrix committed.
- **iPhone Duo / two-panel layout (US-0084):** iPad, iPad mini and the Duo outer screen are verified.
- **i18n plumbing and Arabic pilot (US-0082, US-0083, US-0085, US-0086):** Arabic ships as Beta; every string is `needs_review`.
- **EPIC-0015 XCUITest suites and nightly (US-0066–0069, US-0088):**
  - TC-0091–TC-0122;
  - the nightly was a false green before this work (BUG-0079);
  - smoke false green fixed (BUG-0081).

**Open work:**

| # | Item | Effort | Notes |
|---|---|---|---|
| 1 | **Push the branch and get a hosted CI + nightly run** | S | Nothing has been pushed (81 commits ahead of origin before Task 18). It verifies the CI matrix, Catalog gates, en+ar nightly, the TC-0120 summary, and the TC-0121/0122 durations (AC-0412, AC-0441, AC-0458) |
| 2 | **Owner decisions** in `docs/i18n/OWNER_DECISIONS.md` | — | Covers:<br>• F7 Beta visibility for system-language users<br>• brand Iqamah vs إقامة<br>• whether to run waves, and their order and cost<br>• UI-test time budgets (BUG-0072)<br>• commit trailers<br>• the runtime download<br>• the Duo posture/skill export<br>• a native reviewer and the report-inbox recipient |
| 3 | **Manual verification of US-0045** on a physical iPhone (TC-0030–0035, TC-0138) | S | Live Activity is System UI and cannot be automated. This is the last step before US-0045 is marked ✅, and it needs a device with Dynamic Island |
| 4 | **Residual verification** (BUG-0082) | S–M | Needs:<br>• 26.x/18/17 simulator runtimes (download needs approval; disk is about 90% full)<br>• the Duo inner screen and half-open posture (`scripts/duo-smoke.sh`, interactive)<br>• the macOS UI runner (hangs locally)<br>• the visionOS compat two-panel view<br>• Arabic on macOS, watch, widgets and Live Activity |
| 5 | **Fix the pre-existing defects found during EPIC-0019** | S–M | BUG-0073 (adjustments lost after an iCloud apply: **High**), BUG-0074 (visionOS Path 2 does not compile), BUG-0075–0078, BUG-0084, BUG-0085 |
| 6 | **Translation waves W1 → W2** (US-0087), then the held low-resource languages | XL | After item 2. About 2 large agent runs per language |
| 6b | **New v1.7 features** | TBD | To be defined. Log each as an ENH → EPIC/US before starting |
| 7 | **v1.7 release prep** (when features land) | M | Version bump to 1.7.0; `develop` → `main`; `RELEASE_NOTES_v1.7.0.md`; `docs/app-store/v1.7.0-build*/` copy; enable the visionOS toggle in App Store Connect (Path 1 compat only, sim-verified); "Preview translation" listing wording if Arabic ships |

**Deferred / needs a product decision (not scheduled):**
- **ENH-0026** push-driven Live Activity: blocked on a backend-ops commitment; the spec is ready.
- **ENH-0020** tvOS and **ENH-0027** cross-platform: Release 2.0 / 3.0+ as above.
- **Backlog ENHs not yet in any release.** Triage these against `competitive-analysis.md` when choosing the new v1.7 features:
  - ENH-0003 Hijri events;
  - ENH-0005 DND mode;
  - ENH-0007 habit tracker;
  - ENH-0009/0023/0024 (AR Qibla, spatial adhaan, silent-switch bypass);
  - ENH-0010/0011 (voices, preview);
  - ENH-0012–0014 (Hadith, Tasbih, Zakat);
  - ENH-0022 holiday reminders;
  - ENH-0025 per-day alerts.

**Current totals (as of 2026-11-28):**

| Artefact | Count | IDs |
|---|---|---|
| Epics | 19 | EPIC-0001–0019 |
| User stories | 88 | US-0001–US-0088 |
| Acceptance criteria | 459 | AC-0001–AC-0459 |
| Test-case IDs | 153 | TC-0001–TC-0153 |
| Bugs | 85 | BUG-0001–BUG-0085 |
| Enhancements | 29 | ENH-0001–ENH-0029 |

- TC-0123–0137 are listed only in `iqamahiOSUITests/IqamahvisionOSUITests.swift`.
- Of the 85 bugs, 10 are active; see `docs/BUGS.md`.
- The older "Summary Statistics" blocks below are historical snapshots.

---

### **Release 2.0 (Future)**

**Status:** 🔴 Backlog
**Description:** Apple-platform matrix completion + push-driven notifications.
- **ENH-0020 — Apple TV (tvOS) app**: prayer times for shared family screen.
- ~~**ENH-0021 — visionOS app**~~: moved to v1.7 as EPIC-0018 (see above).
- **ENH-0026 — Background-reliable Live Activity + push notifications**: only if backend ops commitment is made; otherwise stays deferred. Full design spec already exists; ready to implement when product decision allows.

---

### **Release 3.0+ (Future)**

**Status:** 🔴 Backlog
**Description:** Cross-ecosystem expansion (ENH-0027). Rust + UniFFI shared core; native UIs for Android, Linux, Windows. Post-v2.0; prerequisite is Apple matrix complete + i18n shipped. 3–4 months of focused work. Self-contained spec lives in `docs/ENHANCEMENTS.md` under "ENH-0027 — Cross-Ecosystem Expansion: Windows, Linux, Android"; export for sharing with reviewers at `~/Downloads/ENH-0027-cross-ecosystem-expansion.md`.

---

##EPIC-0001: Location & City Selection

**Description:** Enable users to determine their location either automatically via GPS or manually by selecting from a cities database.

**Release Target:** MVP v1.0.0  
**Status:** 🟡 Planned  
**Dependencies:** None

### User Stories in EPIC-0001

---

#### US-0001 (EPIC-0001): As a user, I want to grant location permission, so that the app can automatically detect my location for prayer times.

**Description:** Request CoreLocation permission and handle all authorization states gracefully.

**Priority:** High  
**Estimate:** 3 Story Points  
**Status:** 🟡 Planned  
**Dependencies:** None

**Acceptance Criteria:**
- [x] AC-0001: App requests location permission with clear explanation on first launch
- [x] AC-0002: Permission prompt uses standard iOS/macOS authorization dialog
- [x] AC-0003: Permission state persists between sessions
- [x] AC-0004: If denied, app shows actionable message directing user to System Settings
- [x] AC-0005: App handles authorization state changes (user enables/disables later)

**Definition of Ready (DOR):**
- [x] Story is understood and estimated
- [x] Acceptance criteria are defined and agreed
- [x] Dependencies are identified (none)
- [x] Design assets not required (system permission dialog)
- [x] No blockers exist to begin work

**Definition of Done (DOD):**
- [ ] All acceptance criteria are met
- [ ] Unit tests written and passing with ≥80% coverage
- [ ] Test cases created in TEST_CASES.md
- [ ] Code reviewed and approved
- [ ] No regressions introduced
- [ ] Accessibility audit passed (VoiceOver labels)
- [ ] Error handling implemented per ERROR_TAXONOMY.md
- [ ] No secrets or PII in code
- [ ] Documentation updated
- [ ] Session Close Protocol completed

---

#### US-0002 (EPIC-0001): As a user, I want to select my city from a database, so that I can use the app even if I deny location permission.

**Description:** Provide searchable cities database with countries, cities, coordinates, and timezones.

**Priority:** High  
**Estimate:** 5 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** None

**Acceptance Criteria:**
- [x] AC-0006: Cities database loaded from bundled cities.json
- [x] AC-0007: User can browse cities by country
- [x] AC-0008: User can search cities by name
- [x] AC-0009: Selected city persists between sessions via UserDefaults
- [x] AC-0010: Selected city syncs via iCloud to other devices

**Notes:** City selection functionality already exists in `Location.swift` and `CitiesLoader`. Needs testing and validation.

---

#### US-0003 (EPIC-0001): As a user, I want the app to suggest the closest city to my GPS location, so that I don't have to search manually.

**Description:** Auto-select nearest city from database when GPS location is available.

**Priority:** Medium  
**Estimate:** 3 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** US-0001, US-0002

**Acceptance Criteria:**
- [x] AC-0011: App calculates distance from GPS to all cities in database
- [x] AC-0012: Closest city is auto-selected on first launch with location permission
- [x] AC-0013: User can override auto-selected city with manual selection
- [x] AC-0014: Manual selection preference persists

**Notes:** `CitiesDatabase.closestCity(to:)` method already exists.

---

## EPIC-0002: Prayer Time Calculation & Display

**Description:** Calculate and display accurate Islamic prayer times based on user location and selected calculation methodology.

**Release Target:** MVP v1.0.0  
**Status:** 🟡 Planned  
**Dependencies:** EPIC-0001

### User Stories in EPIC-0002

---

#### US-0004 (EPIC-0002): As a user, I want to see accurate prayer times for my location, so that I know when to pray.
**Description:** Display 5 daily prayers + sunrise using astronomical calculations.

**Priority:** High (Critical)  
**Estimate:** 8 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** US-0001 or US-0002

**Acceptance Criteria:**
- [x] AC-0015: Display Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha times
- [x] AC-0016: Times calculated using PrayerCalculator with astronomical algorithms
- [x] AC-0017: Times display in user's local timezone
- [x] AC-0018: Times formatted in 12-hour format with AM/PM
- [x] AC-0019: Prayer times recalculate at midnight (day change)
- [x] AC-0020: Next prayer is highlighted with visual indicator

**Notes:** Core functionality already implemented in `PrayerCalculator.swift` and `PrayerTimesView.swift`.

---

#### US-0005 (EPIC-0002): As a user, I want to select my preferred calculation method, so that prayer times match my local mosque or school of thought.

**Description:** Support 6 recognized Islamic calculation methods with different Fajr/Isha angles.

**Priority:** High  
**Estimate:** 3 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** US-0004

**Acceptance Criteria:**
- [x] AC-0021: User can select from 6 calculation methods: MWL, ISNA, Egyptian, Umm Al-Qura, Karachi, Tehran
- [x] AC-0022: Each method uses correct Fajr and Isha angles
- [x] AC-0023: Umm Al-Qura uses 90-minute interval for Isha (not angle)
- [x] AC-0024: Tehran method uses Maghrib angle (4.5°)
- [x] AC-0025: Selected method persists between sessions
- [x] AC-0026: Prayer times update immediately when method changes

**Notes:** `CalculationMethod.swift` already implements all 6 methods.

---

#### US-0006 (EPIC-0002): As a user, I want to select my Asr calculation method (Standard or Hanafi), so that Asr time matches my juristic preference.

**Description:** Support two Asr calculation methods with different shadow factors.

**Priority:** Medium  
**Estimate:** 2 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** US-0004

**Acceptance Criteria:**
- [x] AC-0027: User can select Standard (Shafi'i/Maliki/Hanbali) or Hanafi method
- [x] AC-0028: Standard method uses shadow factor of 1.0
- [x] AC-0029: Hanafi method uses shadow factor of 2.0
- [x] AC-0030: Selected method persists between sessions
- [x] AC-0031: Asr time updates immediately when method changes

**Notes:** `AsrJuristicMethod.swift` already implements both methods.

---

#### US-0007 (EPIC-0002): As a user, I want to adjust individual prayer times by minutes, so that I can match my local mosque's iqamah times.

**Description:** Allow ±minute adjustments per prayer that persist between sessions.

**Priority:** High  
**Estimate:** 5 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** US-0004

**Acceptance Criteria:**
- [x] AC-0032: User can adjust each prayer time in 1-minute increments (+ or -)
- [x] AC-0033: Adjustment controls appear on hover over prayer row
- [x] AC-0034: Current adjustment value displayed in red next to prayer time
- [x] AC-0035: Adjustments persist via UserDefaults with iCloud sync
- [x] AC-0036: Adjustments apply to displayed time without changing calculation base
- [x] AC-0037: Reset option available to clear all adjustments

**Notes:** Adjustment functionality exists in `SettingsManager.swift` and `PrayerTimesView.swift`.

---

#### US-0008 (EPIC-0002): As a user, I want to see both Gregorian and Hijri dates, so that I know the Islamic date for today.

**Description:** Display current date in both Gregorian and Islamic Hijri calendars.

**Priority:** Medium  
**Estimate:** 3 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** None

**Acceptance Criteria:**
- [x] AC-0038: Gregorian date displayed in format "Weekday, Month Day, Year"
- [x] AC-0039: Hijri date displayed in format "Day MonthName Year AH"
- [x] AC-0040: Hijri month names displayed in English (or user's locale)
- [x] AC-0041: Dates update at midnight
- [x] AC-0042: Hijri calendar uses Umm Al-Qura calculation

**Notes:** Date formatting implemented in `PrayerCalculator.swift` extensions.

---

## EPIC-0003: Qibla Direction Finder

**Description:** Help users determine the Qibla direction (toward Ka'bah in Makkah) from their location using compass visualization.

**Release Target:** MVP v1.0.0  
**Status:** 🟡 Planned  
**Dependencies:** EPIC-0001

### User Stories in EPIC-0003

---

#### US-0009 (EPIC-0003): As a user, I want to see the Qibla direction from my location, so that I can pray in the correct direction.

**Description:** Calculate and display bearing from user location to Ka'bah coordinates.

**Priority:** High  
**Estimate:** 5 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** US-0001 or US-0002

**Acceptance Criteria:**
- [x] AC-0043: Qibla bearing calculated from user coordinates to Ka'bah (21.4225°N, 39.8262°E)
- [x] AC-0044: Bearing displayed in degrees (0-360°)
- [x] AC-0045: Cardinal direction displayed (N, NE, E, SE, S, SW, W, NW)
- [x] AC-0046: Compass visualization shows Qibla direction with green line
- [x] AC-0047: Prayer mat icon rotated to face Qibla
- [x] AC-0048: Ka'bah icon positioned at Qibla bearing on compass ring

**Notes:** Qibla calculation and visualization implemented in `QiblahView.swift`.

---

#### US-0010 (EPIC-0003): As a user, I want an intuitive compass interface for Qibla, so that I can easily understand the direction.

**Description:** Clean compass UI with visual indicators and labels.

**Priority:** Medium  
**Estimate:** 5 Story Points  
**Status:** 🟢 Already Implemented  
**Dependencies:** US-0009

**Acceptance Criteria:**
- [x] AC-0049: Compass displays cardinal directions (N, E, S, W)
- [x] AC-0050: Tick marks every 10 degrees (major every 90 degrees)
- [x] AC-0051: North marked in red for emphasis
- [x] AC-0052: Modal sheet presentation (380×480pt window)
- [x] AC-0053: Close button (X) in top-right corner

**Notes:** Compass design implemented with custom SwiftUI shapes.

---

## EPIC-0004: Testing & Quality Assurance

**Description:** Ensure all features meet quality standards with comprehensive testing, accessibility compliance, and performance validation.

**Release Target:** MVP v1.0.0  
**Status:** 🟡 In Progress  
**Dependencies:** EPIC-0001, EPIC-0002, EPIC-0003

**CI/QA completed 2026-05-03:**
- Issue #5 — cities.json schema validation CI job with `paths:` filter (PR #37)
- Issue #6 — Release .app bundle size budget check (50 MB limit) in CI (PR #38)
- Issue #4 — Prayer time accuracy regression test suite: 5 cities × 5 prayers, ±3 min tolerance (PR #39)

### User Stories in EPIC-0004

---

#### US-0011 (EPIC-0004): As a developer, I want comprehensive unit tests, so that code changes don't introduce regressions.

**Priority:** High (Critical)  
**Estimate:** 13 Story Points  
**Status:** ✅ Implemented  
**Dependencies:** US-0001 through US-0010

**Acceptance Criteria:**
- [x] AC-0052: Test suite achieves ≥80% code coverage
- [x] AC-0053: All prayer calculation methods tested against known values
- [x] AC-0054: Location service authorization flow tested
- [x] AC-0055: Settings persistence tested (save/load)
- [x] AC-0056: Qibla bearing calculation tested for accuracy
- [x] AC-0057: Date boundary transitions tested (midnight rollover)
- [x] AC-0058: Timezone handling tested
- [x] AC-0059: Edge cases tested (high latitudes, antipodal points)

---

#### US-0012 (EPIC-0004): As a user with disabilities, I want full accessibility support, so that I can use the app with VoiceOver and other assistive technologies.

**Priority:** High  
**Estimate:** 5 Story Points  
**Status:** 🔴 Not Started  
**Dependencies:** US-0001 through US-0010

**Acceptance Criteria:**
- [ ] AC-0060: All interactive elements have VoiceOver labels
- [ ] AC-0061: Tab order is logical and complete
- [ ] AC-0062: Keyboard shortcuts available for primary actions
- [x] AC-0063: Color contrast meets WCAG 2.1 AA (4.5:1 minimum)
- [x] AC-0064: Dynamic Type supported (text scales with system settings)
- [x] AC-0065: No information conveyed by color alone

---

#### US-0013 (EPIC-0004): As a developer, I want performance benchmarks, so that the app remains fast and responsive.

**Priority:** Medium  
**Estimate:** 3 Story Points  
**Status:** 🔴 Not Started  
**Dependencies:** US-0001 through US-0010

**Acceptance Criteria:**
- [x] AC-0066: Prayer time calculation completes in <100ms
- [x] AC-0067: City database loads in <500ms
- [x] AC-0068: UI updates complete in <50ms
- [x] AC-0069: Memory usage stays below 100MB
- [x] AC-0070: App launches in <2 seconds on macOS 12.0

---

## User Stories NOT in MVP (Future Releases)

---

#### US-0014: As a user, I want adhan (call to prayer) audio alerts, so that I'm reminded when it's time to pray.

**Priority:** Medium  
**Status:** ✅ Implemented in v1.0  
**Notes:** Implemented in EPIC-0007. `AppDelegate` polls every 60s and fires `AdhaaanPlayer.shared.play()` + `AdhaanBannerController.shared.show()` within a 90s window after each prayer time. Per-prayer adhaan selection (including Fajr-specific recordings) persists via UserDefaults. Was incorrectly marked as deferred.

---

#### US-0015: As a user, I want a menu bar quick view, so that I can see next prayer time without opening the full app.

**Priority:** Medium  
**Status:** ✅ Fully implemented — `MenuBarPopoverView.swift` (385 lines): left-click popover with full prayer list, per-prayer mutes, countdown, Hijri/Gregorian dates, adhaan controls. Shipped in PRs #51-52.  
**Notes:** Menu bar status item shows countdown to next prayer (turns red < 10 min) and right-click menu with "Show Prayer Times" / Help / Privacy / Quit. A full popover showing all 6 prayer times inline from the status bar is **not** implemented — deferred to v1.1 if desired (P3).

---

#### US-0016 (Future — Release 1.2): As a user, I want to switch the app language (i18n), so that I can use the app in my preferred language.

**Priority:** Low  
**Status:** ⛔ Superseded (2026-11-28) by **EPIC-0019**: US-0083 covers the language setting and picker, and US-0086/US-0087 cover the translations. The ID is kept and never reused.

---

#### US-0017 (Future — Release 1.2): As a user, I want macOS widgets, so that I can glance at prayer times from my desktop or Notification Center.

**Priority:** Low  
**Status:** 🔴 Deferred to v1.2

---

## Summary Statistics

**Total Epics:** 4 (MVP) + future enhancements  
**Total User Stories:** 13 (MVP) + 4 (future)  
**Total Acceptance Criteria:** 70 (AC-0001 through AC-0070)

**MVP User Stories by Status:**
- 🟢 Already Implemented: 8 (US-0002, US-0003, US-0004, US-0005, US-0006, US-0007, US-0008, US-0009, US-0010)
- 🟡 Planned: 2 (US-0001, US-0011)
- 🔴 Not Started: 3 (US-0011, US-0012, US-0013)

**Next Immediate Actions:**
1. Create test suite for US-0011 (Testing & QA)
2. Conduct accessibility audit for US-0012
3. Establish performance baselines for US-0013
4. Verify all implemented features meet their acceptance criteria
5. Create test cases in TEST_CASES.md for all user stories

---

---

## EPIC-0005: App Store Submission Readiness

**Description:** All work required to prepare Iqamah for a successful first submission to the Mac App Store as a free app. Covers compilation blockers, legal requirements, UX polish, and metadata.

**Release Target:** v1.0.0  
**Status:** 🔴 In Progress  
**Dependencies:** EPIC-0001, EPIC-0002, EPIC-0003

---

### US-0018 (EPIC-0005): As a developer, I want the app to have a v1.0 release identity, so that it presents professionally on the Mac App Store.

**Priority:** Critical  
**Estimate:** 1 Story Point  
**Status:** ✅ Implemented  
**Related Bugs:** BUG-0012, BUG-0013

**Acceptance Criteria:**
- [x] AC-0071: `MARKETING_VERSION` is set to `1.0` in project build settings
- [x] AC-0072: `CURRENT_PROJECT_VERSION` (build number) is set to `1`
- [x] AC-0073: `iqamah.entitlements` contains `com.apple.security.personal-information.location = true`
- [x] AC-0074: `Info.plist` contains `NSLocationWhenInUseUsageDescription` with a user-friendly explanation string
- [ ] AC-0075: App bundle ID `com.iqamah.app` is registered in App Store Connect
- [x] AC-0076: App compiles without warnings in Release configuration targeting macOS 14.0

---

### US-0019 (EPIC-0005): As a returning user, I want the splash screen to be brief and skippable, so that I can access my prayer times quickly.

**Priority:** High  
**Estimate:** 2 Story Points  
**Status:** ✅ Implemented  
**Related Bugs:** BUG-0003 (10-second splash)

**Acceptance Criteria:**
- [x] AC-0077: Splash screen displays for no longer than 2 seconds for all users
- [x] AC-0078: Returning users (hasCompletedSetup == true) are shown splash for ≤1 second, then jump directly to PrayerTimesView
- [x] AC-0079: Splash screen is skippable by clicking anywhere on it
- [x] AC-0080: Splash-to-content transition uses a smooth cross-dissolve animation ≤300ms

---

### US-0020 (EPIC-0005): As a user, I want a Settings sheet accessible from the prayer times view, so that I can change my city or calculation method without losing my saved data.

**Priority:** High  
**Estimate:** 5 Story Points  
**Status:** ✅ Implemented  
**Note:** Previously the gear icon triggered `resetSettings()` + full re-onboarding, destroying all saved adjustments.

**Acceptance Criteria:**
- [x] AC-0081: Tapping the gear icon opens a modal Settings sheet (does not navigate away or reset data)
- [x] AC-0082: Settings sheet allows changing country/city without affecting calculation method or prayer adjustments
- [x] AC-0083: Settings sheet allows changing calculation method and Asr jurisprudence without affecting city or adjustments
- [x] AC-0084: "Save" in Settings sheet persists all changes and dismisses the sheet
- [x] AC-0085: "Cancel" in Settings sheet discards all changes
- [x] AC-0086: After saving, prayer times recalculate immediately with new settings
- [x] AC-0087: All per-prayer minute adjustments are preserved when city or method is changed

---

### US-0021 (EPIC-0005): As a developer, I want a Privacy Policy URL available, so that the App Store submission can be completed.

**Priority:** Critical  
**Estimate:** 1 Story Point  
**Status:** ✅ Complete — 2026-05-07

**URLs (live):**
- Privacy Policy: `https://www.fablesoft.biz/products/iqamah/privacy`
- Support: `https://www.fablesoft.biz/products/iqamah/support`

**Acceptance Criteria:**
- [x] AC-0088: `Privacy_Policy.md` exists in the repository with complete policy text
- [x] AC-0089: Policy hosted at `https://www.fablesoft.biz/products/iqamah/privacy`
- [x] AC-0090: Privacy policy URL entered in App Store Connect
- [x] AC-0091: Policy accurately states that no personal data is collected or transmitted

---

### US-0022 (EPIC-0005): As a user in a 24-hour time region, I want to choose between 12-hour and 24-hour time display, so that prayer times are shown in my preferred format.

**Priority:** Medium  
**Estimate:** 3 Story Points  
**Status:** ✅ Implemented

**Acceptance Criteria:**
- [x] AC-0092: A 12h/24h toggle is available in the Settings sheet (US-0020)
- [x] AC-0093: Selecting 24-hour mode changes all prayer time displays in PrayerTimesView to `HH:mm` format
- [x] AC-0094: Selecting 24-hour mode changes the status bar display to `HH:mm` format
- [x] AC-0095: The time format preference persists across app restarts via UserDefaults
- [x] AC-0096: Default format is 12-hour (`h:mm a`)

---

### US-0023 (EPIC-0005): As a developer, I want window sizing to be consistent, so that the app opens at the correct size and does not jump when transitioning from splash to prayer times.

**Priority:** Medium  
**Estimate:** 1 Story Point  
**Status:** ✅ Implemented  
**Note:** `iqamahApp.swift` declares `defaultSize(width: 450, height: 500)` but `PrayerTimesView` requires `minWidth: 580, minHeight: 640`.

**Acceptance Criteria:**
- [x] AC-0097: `iqamahApp.swift` `defaultSize` matches the `PrayerTimesView` minimum size
- [x] AC-0098: The window does not resize abruptly when `PrayerTimesView` first appears
- [x] AC-0099: Window respects the declared `maxSize` of 620×680 and cannot be enlarged beyond it

---

### US-0024 (EPIC-0005): As a developer, I want all compilation bugs fixed, so that the app builds without errors in both Debug and Release configurations.

**Priority:** Critical  
**Estimate:** 2 Story Points  
**Status:** ✅ Implemented  
**Related Bugs:** BUG-0010, BUG-0011, BUG-0014, BUG-0015, BUG-0016

**Acceptance Criteria:**
- [x] AC-0100: BUG-0010 fixed — `LocationSetupView.loadDatabase()` handles `Result<CitiesDatabase, IqamahError>` correctly
- [x] AC-0101: BUG-0011 fixed — `PrayerTimesView.timerSubscription` declared as `Cancellable?` and stores `timer.connect()` without casting
- [x] AC-0102: BUG-0014 fixed — `AppDelegate.statusBarButtonClicked` uses `guard let event = NSApp.currentEvent` 
- [x] AC-0103: BUG-0015 fixed — `isNextPrayer()` applies per-prayer adjustments before comparing against current time
- [x] AC-0104: BUG-0016 fixed — `PrayerTimeRow` uses a timezone-correct `DateFormatter` (timezone passed from parent)
- [x] AC-0105: App builds with zero errors and zero warnings in Release configuration

---

## Updated Summary Statistics

**Total Epics:** 5  
**Total User Stories:** 24  
**Total Acceptance Criteria:** 105 (AC-0001 through AC-0105)

**EPIC-0005 Stories:** 7 (US-0018 through US-0024)  
**EPIC-0005 Acceptance Criteria:** 35 (AC-0071 through AC-0105)

---

---

## EPIC-0006: Live UI Design Review Fixes

**Description:** Improvements identified during live screen-by-screen review of the running app on 2026-04-30. Covers splash text collision, window sizing, header icon, onboarding UX, and Qiblah improvements.

**Release Target:** v1.0.0  
**Status:** 🟡 In Progress (BUG-0017, BUG-0020, BUG-0021 already fixed in code)  
**Dependencies:** EPIC-0005

---

### US-0025 (EPIC-0006): As a first-time user, I want the splash screen to look polished and readable, so that my first impression of the app is positive.

**Priority:** Critical  
**Estimate:** 2 Story Points  
**Status:** ✅ Implemented  
**Related Bugs:** BUG-0017 (fixed)

**Acceptance Criteria:**
- [x] AC-0106: `splash.jpg` is generated from the high-resolution mosque photo (`splash_full.png`) — no generic placeholder
- [x] AC-0107: "Iqamah" title rendered in gold SFNS 68pt with shadow, centred in the dark top gradient zone
- [x] AC-0108: Arabic "إقامة" rendered by SwiftUI `Text()` using CoreText — correct Arabic shaping, no placeholder boxes
- [x] AC-0109: Dark translucent panel in the lower 44% of the image contains the charity message with a gold rule border
- [x] AC-0110: No text-on-text collision — image and SwiftUI overlay text occupy distinct zones
- [ ] AC-0111: Splash duration reduced to ≤2 seconds (still 10s in ContentView — see BUG-0003 / US-0019)

---

### US-0026 (EPIC-0006): As a user on Location Setup, I want clear feedback that GPS detected my city, so that I trust the auto-selected values.

**Priority:** High  
**Estimate:** 2 Story Points  
**Status:** ✅ Implemented

**Acceptance Criteria:
- [x] AC-0112: When GPS auto-detects and sets a city, a "📍 Location detected" badge appears near the Country/City pickers within 500ms of detection
- [x] AC-0113: Badge disappears if the user manually changes the Country selection
- [x] AC-0114: If GPS fails or is denied, the pickers show empty with an explanatory message (not silent empty dropdowns)
- [x] AC-0115: Country and City pickers are the same width (300pt max, full-width within their container)
- [x] AC-0116: Dead space between pickers and Continue button is filled — content block is vertically centred in the window

---

### US-0027 (EPIC-0006): As a user in onboarding, I want step indicators and a Back button, so that I can navigate the setup flow without feeling trapped.

**Priority:** High  
**Estimate:** 3 Story Points  
**Status:** ✅ Implemented

**Acceptance Criteria:
- [x] AC-0117: Both Location Setup and Calculation Settings screens show a step indicator ("Step 1 of 2", "Step 2 of 2")
- [x] AC-0118: Calculation Settings screen has a Back button that returns to Location Setup without losing the selected city
- [x] AC-0119: Calculation Settings dropdown includes a region hint for each method (e.g., "North America", "Middle East", "South Asia")
- [x] AC-0120: Asr options include a one-line description: "Earlier Asr" (Standard) and "Later Asr" (Hanafi)

---

### US-0028 (EPIC-0006): As a user, I want the Sunrise row to be visually distinct from the five prayers, so that I don't try to set an iqamah for it.

**Priority:** Medium  
**Estimate:** 1 Story Point  
**Status:** ✅ Implemented

**Acceptance Criteria:
- [x] AC-0121: The Sunrise row renders at smaller font size (14pt vs 17pt for prayers) and secondary text colour
- [x] AC-0122: The Sunrise row has no ± adjustment controls (sunrise is an astronomical event, not a prayer)
- [x] AC-0123: The Sunrise row icon uses `.sunrise.fill` at reduced opacity to further de-emphasise it

---

### US-0029 (EPIC-0006): As a user, I want the prayer times header to show the real app icon, so that the branding is consistent.

**Priority:** High  
**Estimate:** 1 Story Point  
**Status:** ✅ Implemented  
**Related Bugs:** BUG-0018

**Acceptance Criteria:**
- [x] AC-0124: The header icon uses `NSImage(named: NSImage.applicationIconName)` — the compiled asset — not the rendered `AppIconView`
- [x] AC-0125: Icon renders clearly at 36×36pt with a rounded-rect clip
- [x] AC-0126: App icon asset (`AppIcon.appiconset`) is fully populated from `app_icon_full.png` at all required sizes (✅ done)

---

### US-0030 (EPIC-0006): As a user, I want the Qiblah compass to be clear and usable with the real prayer mat and Ka'bah images, so that the direction is immediately understood.

**Priority:** High  
**Estimate:** 3 Story Points  
**Status:** ✅ Mostly Implemented  
**Related Bugs:** BUG-0020 (fixed), BUG-0021 (fixed)

**Acceptance Criteria:**
- [x] AC-0127: Prayer mat uses the real asset from `PrayerMat.imageset` (1x/2x from `prayer_mat_full.png`), not the custom `PrayerMatShape`
- [x] AC-0128: Prayer mat is 40×60pt — small enough that the compass ring is clearly readable
- [x] AC-0129: Ka'bah marker uses `KaabahIcon.imageset` (1x/2x resized from `Kaaba_full.png` at 28×28pt), replacing the programmatic `KaabahMarker` SwiftUI view
- [x] AC-0130: Compass sheet is 420×520pt (enlarged from 380×480)
- [x] AC-0131: Compass ring is 280pt diameter (enlarged from 260pt)
- [x] AC-0132: Tick marks reduced to every 30° (12 total) from every 10° (36 total) — less visual noise
- [x] AC-0133: Sheet dismissed via "Done" button at bottom, not floating X in corner
- [x] AC-0134: "From [City name]" subtitle shown below the bearing text (e.g., "From Toronto")
- [x] AC-0135: Header button in PrayerTimesView uses `Image("PrayerMat")` from asset catalogue — clearly recognisable

---

---

### US-0031 (EPIC-0006): As a user selecting my location, I want the app to pre-select the calculation method most commonly used in my country, so that I don't have to know which method applies to my region.

**Priority:** High  
**Estimate:** 2 Story Points  
**Status:** ✅ Implemented

**Background:**  
Different countries and regions use established calculation methods endorsed by local Islamic authorities. Requiring a user to pick "Umm Al-Qura University, Makkah" from a list when they simply live in Saudi Arabia creates unnecessary friction. When the user selects their country on Location Setup, the Calculation Settings screen should open with the correct method already selected.

**Country → Method Mapping (exhaustive):**

| Region / Countries | Recommended Method |
|---|---|
| USA, Canada | ISNA (Islamic Society of North America) |
| UK, Ireland, most of Western Europe | Muslim World League (MWL) |
| Egypt, Sudan, Libya, Algeria, Tunisia, Morocco, Jordan, Palestine | Egyptian General Authority of Survey |
| Saudi Arabia, UAE, Qatar, Bahrain, Kuwait, Yemen, Oman | Umm Al-Qura (Makkah) |
| Pakistan, Afghanistan, Bangladesh, India | University of Islamic Sciences, Karachi |
| Iran | Institute of Geophysics, Tehran |
| Turkey, Central Asia, most other countries | Muslim World League (MWL) — safe default |

**Acceptance Criteria:**
- [x] AC-0136: `CalculationMethod` gains a `static func suggested(forCountryCode: String) -> CalculationMethod` that returns the regionally appropriate method
- [x] AC-0137: Mapping covers at minimum: US/CA → ISNA; GB/EU → MWL; EG/MA/DZ/TN/LY/JO/PS → Egypt; SA/AE/QA/BH/KW/YE/OM → UmmAlQura; PK/AF/BD/IN → Karachi; IR → Tehran; all others → MWL
- [x] AC-0138: When the user confirms their country on Location Setup, the `calculationMethod` binding is pre-populated with the result of `suggested(forCountryCode:)` before navigating to Calculation Settings
- [x] AC-0139: The Calculation Settings screen clearly labels the pre-selected method as "Recommended for [Country Name]" in a caption below the picker
- [x] AC-0140: The user can override the pre-selected method by choosing any other option — the label disappears once they change it
- [x] AC-0141: Pre-selection only fires on first setup; changing city later (via Settings sheet) does not silently override a method the user has previously customised

---

## Updated Summary Statistics

**Total Epics:** 6  
**Total User Stories:** 31  
**Total Acceptance Criteria:** 141 (AC-0001 through AC-0141)

**EPIC-0006 Stories:** 7 (US-0025 through US-0031)  
**EPIC-0006 Acceptance Criteria:** 36 (AC-0106 through AC-0141)

---

**Last Updated:** 2026-04-30 (US-0031 added — calculation method country auto-mapping)


---

---

## EPIC-0007: Adhaan Sound Selection & Preview

**Description:** Allow users to assign a specific Adhaan recording or alert tone to each prayer, with Fajr getting its own Fajr-specific Adhaan category (which includes "As-salatu khayrun minan nawm"). Each selection can be previewed in-place before saving.

**Release Target:** v1.0.0  
**Status:** ✅ Implemented — 2026-04-30  
**Dependencies:** EPIC-0002 (Prayer Times Display)

---

### US-0032 (EPIC-0007): As a user, I want to choose an Adhaan or alert tone for each prayer and preview it before saving, so that I hear the correct call at the right time.

**Priority:** High  
**Estimate:** 5 Story Points  
**Status:** ✅ Implemented

**Background:**  
The Fajr Adhaan is liturgically distinct from the Adhaan for other prayers — it includes the additional phrase "As-salatu khayrun minan nawm" (Prayer is better than sleep), which is not said in any other Adhaan. The app therefore separates standard Adhaan recordings (valid for all 5 prayers) from Fajr-specific recordings (valid for Fajr only). Users can also choose from gentle alert tones (Glass Bell, Soft Ping, etc.) or select Silent.

**Acceptance Criteria:**
- [x] AC-0142: Each prayer row (Fajr, Dhuhr, Asr, Maghrib, Isha) shows an Adhaan picker on hover or when a non-silent Adhaan is selected
- [x] AC-0143: Picker options include: Silent → Alert Tones (5) → Adhaan 1–5 for standard prayers
- [x] AC-0144: Fajr prayer picker additionally includes "Fajr Adhaan 1–3" at the end (these include "As-salatu khayrun minan nawm")
- [x] AC-0145: A preview play/stop button appears next to the picker when a non-silent Adhaan is selected
- [x] AC-0146: Preview plays audio even when the global mute toggle is on (preview is explicitly user-initiated)
- [x] AC-0147: Tapping the preview button while audio is playing stops it (toggle behaviour)
- [x] AC-0148: Starting a new preview automatically stops any currently playing preview
- [x] AC-0149: When audio finishes naturally, the play button returns to its default state without user interaction
- [x] AC-0150: Adhaan selection persists between app launches via UserDefaults (existing `prayerAdhaanIds` key)
- [x] AC-0151: Audio files are bundled in the app: `adhaan_1–5.mp3` (standard) and `adhaan_fajr_1–3.mp3` (Fajr-specific)
- [x] AC-0152: `AdhaaanPlayer.play(_:)` respects the global mute state; `preview(_:)` ignores it

**Implementation Notes:**
- `Adhaan.swift` — `adhaanFajrRecordings` scans bundle for `adhaan_fajr_1…5`; `availableForFajr` combines all categories
- `AdhaaanPlayer.swift` — conforms to `AVAudioPlayerDelegate`; `@Published var isPlaying` updates UI reactively; `nonisolated audioPlayerDidFinishPlaying` hops back to `@MainActor` via `Task`
- `PrayerTimesView.swift` (`PrayerTimeRow`) — `adhaanOptions` computed from `name == "Fajr"` check; preview button observes `player.isPlaying`

---

## Updated Summary Statistics (as of 2026-04-30)

**Total Epics:** 7  
**Total User Stories:** 32  
**Total Acceptance Criteria:** 152 (AC-0001 through AC-0152)

**EPIC-0007 Stories:** 1 (US-0032)  
**EPIC-0007 Acceptance Criteria:** 11 (AC-0142 through AC-0152)

---

## App Store Submission Checklist (2026-04-30)

### Code Complete ✅
All features implemented and Release build succeeds with zero errors.

### Must-Do Before Submission

| Item | Status | Notes |
|------|--------|-------|
| Remove dev `.md` docs from app bundle (BUG-0031) | ❌ Open | 8 files in Copy Resources phase must be removed |
| Add `PrivacyInfo.xcprivacy` (BUG-0032) | ❌ Open | Required for UserDefaults API; ITMS-91053 rejection without it |
| Host Privacy Policy publicly (BUG-0033) | ❌ Open | Need public URL for App Store Connect |
| Register `com.iqamah.app` in App Store Connect (BUG-0034) | ❌ Open | Create app record before uploading build |
| Full VoiceOver accessibility audit (BUG-0009) | ⚠️ Partial | Many labels added; full sweep still needed |

### Already Done ✅
- Release build succeeds with zero errors and zero warnings
- App Sandbox entitlements correct (location + no network)
- Info.plist auto-generated with location usage description
- Bundle ID `com.iqamah.app` set; Team `96Y29SP9JR` set
- All prayer calculation, display, and adjustment features working
- Adhaan sound selection with 8 bundled MP3s + 5 alert tones
- Settings sheet (non-destructive), 24-hour time, Hijri date, Qiblah compass
- Status bar menu with countdown and red urgency highlight

---

**Last Updated:** 2026-04-30 (EPIC-0007 Adhaan sounds added; App Store submission checklist added)


---

## EPIC-0008: Post-MVP Bug Fixes & UX Improvements (2026-05-01 – 2026-05-03)

**Status:** 🟡 In Progress

---

### US-0033 — Menu bar agent stability

**Status:** ✅ Implemented (merged PR #35)

- **BUG:** Right-click → "Show Prayer Times" and "Quit Iqamah" had no effect — `NSMenuItem` without `.target` in a status bar menu silently discards its action selector (no responder chain in status bar context).  
- **FIX:** Set `showItem.target = self` and `quitItem.target = self` explicitly.

- **BUG:** App did not appear in Cmd+Tab switcher when main window was open — `LSUIElement = YES` in Info.plist is a process-level OS flag that prevents `setActivationPolicy(.regular)` from fully registering the app in the Cmd+Tab switcher at runtime.  
- **FIX:** Removed `INFOPLIST_KEY_LSUIElement` from both build configs; call `setActivationPolicy(.accessory)` in `applicationDidFinishLaunching` instead. App now toggles `.regular` (window open) / `.accessory` (window closed) seamlessly.

---

### US-0034 — UI Design Refresh: Option B secondary toolbar + light mode

**Status:** 🟡 In Progress (PR open, CI running)

**Acceptance Criteria:**
- [x] Primary header trimmed to: app icon + "Iqamah" wordmark + city name + abbreviated method + mute button (4 elements vs. 7)
- [x] Secondary toolbar below header contains: Qiblah / Settings / About as flat hover-highlight buttons (macOS toolbar convention)
- [x] Hijri date moved into secondary toolbar right-aligned
- [x] Gregorian date stands alone as single-line `subheadline.bold()`
- [x] `CalculationMethod.shortName` computed property for abbreviated display (ISNA, MWL, Egyptian, etc.)
- [x] `SecondaryToolbarButton` component: SF symbol + label, no border, hover background via semantic `quaternaryLabelColor`
- [x] Shadow uses `Color.primary.opacity()` — adapts light/dark automatically
- [ ] Full light mode pass on remaining hardcoded dark values (future follow-up)

---

**Last Updated:** 2026-05-03


---

## EPIC-0009: App Store Resubmission — v1.0 (2026-05-05)

**Description:** Work required following the first App Store rejection. Two separate rejection reasons must be resolved before resubmitting: a technical entitlement error (Guideline 2.4.5i) and an information request (Guideline 2.1). Additionally, UI issues identified during review must be fixed before the next archive.

**Release Target:** v1.0 (resubmission)
**Status:** 🟡 In Progress
**Dependencies:** EPIC-0005

---

### US-0035 — Fix invalid entitlement (BUG-0051) ✅

**Status:** ✅ Fixed — merged PR #47 to `develop` @ `7bb12fa`

**Rejection:** Guideline 2.4.5(i) — `com.apple.security.network.client = false` is invalid.

**What was wrong:** `iqamah.entitlements` contained `com.apple.security.network.client` set to `<false/>`. Apple's sandbox treats entitlement keys as grants — a key set to `false` is a malformed declaration. Iqamah makes no network requests so the key should not exist at all.

**Fix applied:** Removed `com.apple.security.network.client` entirely. Entitlements file now contains only:
- `com.apple.security.app-sandbox = true`
- `com.apple.security.personal-information.location = true`

**Acceptance Criteria:**
- [x] AC-0153: `iqamah.entitlements` has exactly two keys, both set to `<true/>`
- [x] AC-0154: No entitlement key is set to `<false/>`
- [x] AC-0155: Release build succeeds with updated entitlements

---

### US-0036 — Provide App Review information (Guideline 2.1) ⚠️

**Status:** ✅ Done — screen recording provided and accepted; app approved by Apple review

**Rejection:** Guideline 2.1 — Apple requested a screen recording and app details.

**Action required — fill in App Store Connect → App Review Information → Notes:**

```
APP OVERVIEW
Iqamah is a macOS menu bar prayer times app for Muslims. It calculates
the five daily Islamic prayer times using classical astronomical algorithms,
displays a countdown to the next prayer in the menu bar, and optionally
plays an adhaan sound at prayer time. No account required. Fully offline.

TESTED DEVICES & OS
- MacBook Pro 14-inch (M3, Nov 2024), macOS 26.3

SETUP INSTRUCTIONS
1. Launch the app — a brief splash screen appears
2. Select your country and city (or allow location detection)
3. Select your calculation method (MWL is the default)
4. The main window shows all six daily prayer times
5. A countdown to the next prayer appears in the menu bar
No login credentials required. No account of any kind.

CORE FEATURES
- Menu bar countdown to next prayer
- Six calculation methods (MWL, ISNA, Egypt, Umm Al-Qura, Karachi, Tehran)
- Per-prayer adhaan sound selection from bundled MP3 library
- Qiblah compass showing direction of Mecca
- Hijri (Islamic) calendar date display
- ±1 minute per-prayer adjustment
- Appearance switcher (Light/Dark/System)
- Launch at login

EXTERNAL SERVICES
None. The app is 100% offline. Prayer times are calculated on-device
using astronomical algorithms. No APIs, no data providers, no analytics,
no payment processors, no AI services.

LOCATION PERMISSION
The app requests location access only to auto-detect the nearest city.
The permission prompt appears on the Location Setup screen. Location is
optional — users may manually select their city instead.

REGIONAL DIFFERENCES
None. The app functions identically in all regions.

REGULATED CONTENT
The app is a utility for Islamic religious practice. It does not provide
religious rulings, legal advice, financial advice, or medical advice.
```

**Screen recording required (upload to App Review Information):**
Record on Mac using QuickTime Player → New Screen Recording. Show:
1. App launch → splash screen
2. Location Setup → select city
3. Calculation method selection → Continue
4. Main prayer times view — click adhaan column on a prayer
5. Open Settings sheet
6. Open Qiblah compass
7. Menu bar icon showing countdown
Keep under 3 minutes.

**Acceptance Criteria:**
- [ ] AC-0156: Notes field in App Review Information is filled with the text above
- [ ] AC-0157: Screen recording (≤3 min) uploaded to App Review Information showing full first-launch flow
- [ ] AC-0158: Notes saved in App Store Connect before resubmitting build

---

### US-0037 — Fix UI issues before resubmission (BUG-0052, 0053, 0054) ✅

**Status:** ✅ Implemented — confirmed in code; included in PR #48 (build 6)

**Issues to fix before archiving next build:**

#### Task 1 — Remove top gap above header (BUG-0054)
**File:** `iqamah/Views/PrayerTimesView.swift:72`
```swift
// Change:
.padding(.top, 46)
// To:
.padding(.top, 16)
```

#### Task 2 — Increase header icon and text sizes (BUG-0052)
**File:** `iqamah/Views/PrayerTimesView.swift`
- Icon: `.frame(width: 32, height: 32)` → `.frame(width: 64, height: 64)` (line 30)
- App name font base: `titleFontSize: CGFloat = 20` → `28` (line 20)
- City name: `.font(.subheadline.weight(.semibold))` → `.font(.title3.weight(.semibold))` (line 48)
- Method: `.font(.caption2.weight(.medium))` → `.font(.caption.weight(.medium))` (line 52)
- Hijri date: `.font(.caption)` → `.font(.subheadline)` (line 104)

#### Task 3 — Match Sunrise text size to prayer rows (BUG-0053)
**File:** `iqamah/Views/PrayerTimesComponents.swift`
```swift
// SunriseRow — change all three .callout instances:
Image → .font(.body)           // icon (line 14)
Text("Sunrise") → .font(.body) // label (line 18)
Text(time) → .font(.title3.weight(.medium)) // time (line 23)
```

**Acceptance Criteria:**
- [ ] AC-0159: No visible gap between window top edge and app icon
- [ ] AC-0160: App icon renders at 64×64pt in header
- [ ] AC-0161: App name, city, method, and Hijri date are noticeably larger than before
- [ ] AC-0162: Sunrise row text is the same size as inactive prayer row text

---

### US-0038 — Trim adhaan_4.mp3 silent lead-in (BUG-0055) ❌

**Status:** ✅ Fixed — adhaan_4.mp3 trimmed via ffmpeg (-ss 4, PR #48, Build 6)

**Issue:** `adhaan_4.mp3` has ~5 seconds of silence before the adhaan begins, making it sound broken.

**Task — trim using ffmpeg (requires ffmpeg installed via Homebrew):**
```bash
# Install if needed:
brew install ffmpeg

# Trim first 4 seconds (leaves ~1s natural lead-in):
cd iqamah/Resources
ffmpeg -i adhaan_4.mp3 -ss 4 -acodec copy adhaan_4_trimmed.mp3

# Listen to verify the result sounds correct, then replace:
mv adhaan_4.mp3 adhaan_4_original_backup.mp3
mv adhaan_4_trimmed.mp3 adhaan_4.mp3

# Remove backup once verified:
rm adhaan_4_original_backup.mp3
```

**Acceptance Criteria:**
- [ ] AC-0163: `adhaan_4.mp3` begins with ≤1 second of silence before audio
- [ ] AC-0164: Adhaan audio is not clipped or distorted after trimming
- [ ] AC-0165: File size reduced proportionally (≈ 4/213 × 2.8 MB smaller)

---

### US-0039 — Archive and resubmit to App Store ❌

**Status:** 🟡 In Progress — v1.0 live on App Store; v1.4 submitted 2026-05-08, currently in review

**Steps:**
1. Ensure `develop` is at `7bb12fa` or later (entitlement fix merged)
2. Complete US-0037 code fixes → commit → push → verify CI green
3. Complete US-0038 audio trim → commit → push
4. In Xcode: **Product → Archive**
5. Organizer → **Distribute App → App Store Connect → Upload**
   - Use **Automatically manage signing**
   - Team: KAMAL M SYED (96Y29SP9JR)
6. Wait 5–15 min for Apple to process the build
7. In App Store Connect: select new build, verify all fields, click **Submit for Review**

**Acceptance Criteria:**
- [ ] AC-0166: New build uploaded successfully (no ITMS errors)
- [ ] AC-0167: App Review Information Notes and screen recording present before submitting
- [ ] AC-0168: Submission accepted (not immediately rejected at upload)

---

## EPIC-0010: iOS Universal App Conversion (2026-05-09)

**Description:** Expand Iqamah from a macOS-only app into a universal app that also runs on iOS 17.0+. Share all calculation, model, and service code between platforms via a local Swift Package (`IqamahCore`); replace the macOS menu-bar paradigm on iOS with native equivalents (local notifications, Home/Lock Screen widget, Live Activity / Dynamic Island); sync user settings across devices via iCloud key-value storage. Ship as a universal purchase under the existing bundle ID `com.fablesoft.iqamah`.

**Release Target:** v2.0 ✅ Shipped
**Status:** ✅ Implemented — PRs #56–60 (US-0040–US-0044 shipped v1.5.0); US-0045 implemented on develop 2026-07-24, manual device verification pending
**Dependencies:** EPIC-0001, EPIC-0002, EPIC-0003 (existing macOS feature surface stable)

**Architectural Decisions:**
- **Shared code packaging:** Local Swift Package `Packages/IqamahCore/` with platforms `.macOS(.v14), .iOS(.v17)`
- **Bundle ID strategy:** Universal app — single bundle ID `com.fablesoft.iqamah` shared across macOS and iOS targets
- **iOS deployment target:** iOS 17.0 (enables Observable, modern WidgetKit, interactive widgets)
- **Cross-device sync:** `NSUbiquitousKeyValueStore` for settings (location, calculation method, Asr method, per-prayer adjustments, adhaan preferences)
- **PR strategy:** Staged across six independently reviewable PRs (US-0040 through US-0045); each lands without breaking the macOS app

**PR sequence:**
1. US-0040 — Extract IqamahCore Swift Package (no behavior change)
2. US-0041 — Add iOS app target + core flow
3. US-0042 — iCloud settings sync
4. US-0043 — Local prayer notifications (iOS)
5. US-0044 — Widget Extension (Home/Lock Screen)
6. US-0045 — Live Activity / Dynamic Island

---

### US-0040 (EPIC-0010) — Extract IqamahCore Swift Package

**Description:** Move all platform-agnostic model, service, and resource code into a local Swift Package shared between the macOS app and (later) the iOS app. macOS app behavior must be identical after the move.

**Priority:** High
**Estimate:** 5 Story Points
**Status:** ✅ Implemented — PR #56 (extracted IqamahCore Swift Package)
**Dependencies:** None

**Scope — files moved into `Packages/IqamahCore/Sources/IqamahCore/`:**
- `Models/Location.swift`, `PrayerTimes.swift`, `CalculationMethod.swift`, `Adhaan.swift`
- `Services/PrayerCalculator.swift`, `LocationService.swift`, `SettingsManager.swift`, `AdhaaanPlayer.swift`, `ModelsIqamahError.swift`
- `Resources/cities.json`, `adhaan_*.mp3`, `tone_*.aiff`

**Scope — files that stay in the macOS app target:**
- `AppDelegate.swift`, `MenuBarPopoverView.swift`, `AdhaanBannerController.swift`, `ContentView.swift` (icon-export utility), `AppIconView.swift`, `AppIconGenerator.swift`, all of `Views/`

**Required edits during the move:**
- Replace `Bundle.main` with `Bundle.module` for resource loading inside the package
- Add `#if os(iOS)` `AVAudioSession.sharedInstance().setCategory(.playback)` in `AdhaaanPlayer` (dormant on macOS)
- Audit `Color+App.swift` and any service file for `NSColor`/`AppKit` leaks; gate with `#if canImport(AppKit)` if present
- Move existing tests (`PrayerCalculatorTests`, `IqamahModelTests`, `ENH001GPSTests`, `IntegrationAndEdgeCaseTests`, `PrayerAccuracyRegressionTests`) into `Tests/IqamahCoreTests/`

**Acceptance Criteria:**
- [ ] AC-0169: `Packages/IqamahCore/Package.swift` declares `.macOS(.v14)` and `.iOS(.v17)` platforms
- [ ] AC-0170: macOS app target depends on `IqamahCore`; `xcodebuild -scheme iqamah` builds clean with zero warnings introduced by the move
- [ ] AC-0171: All existing tests pass after relocation into the package's test target
- [ ] AC-0172: No `import AppKit` statement appears anywhere under `Packages/IqamahCore/Sources/`
- [ ] AC-0173: Launching the macOS app produces identical prayer times and identical UI behavior to the pre-extraction build for the same location and method
- [ ] AC-0174: A throwaway iOS scheme that imports `IqamahCore` and instantiates `PrayerCalculator` for a known location compiles for the iOS simulator

---

### US-0041 (EPIC-0010) — Add iOS App Target & Core Flow

**Description:** Stand up a new iOS app target sharing the `com.fablesoft.iqamah` bundle ID and depending on `IqamahCore`. Port the existing user flow — Location Setup → Calculation Method → Prayer Times — plus Qiblah and Settings into native iOS UI.

**Priority:** High
**Estimate:** 8 Story Points
**Status:** ✅ Implemented — PR #57 (iOS app target added, views ported)
**Dependencies:** US-0040

**Scope:**
- New `iqamah-iOS` target, deployment target iOS 17.0, bundle ID `com.fablesoft.iqamah`, team `96Y29SP9JR`
- New iOS-only files: `iqamahApp_iOS.swift` (pure SwiftUI `App`, no `NSApplicationDelegateAdaptor`), `iOSRootView.swift` (TabView: Times / Qiblah / Settings)
- Port views with `#if os(iOS)` tweaks: `LocationSetupView`, `CalculationMethodView`, `PrayerTimesView`, `QiblahView`, `SettingsSheetView`
- Replace `NSImage(contentsOf:)` → `UIImage(contentsOfFile:)` in `SplashScreenView` and `AboutView`
- Replace `NSImage(named: NSImage.applicationIconName)` → `Image("AppIcon")` in `PrayerTimesView`
- Drop `NSScreen.main`-based frame sizing in `SettingsSheetView`
- iOS Launch Screen via Info.plist `UILaunchScreen`; existing `SplashScreenView` becomes the post-launch animated splash
- Info.plist `NSLocationWhenInUseUsageDescription` (text matching macOS)
- Add iOS app icons to `Assets.xcassets`
- App Store Connect: configure existing app record as universal (single SKU, two platforms)

**Acceptance Criteria:**
- [ ] AC-0175: `iqamah-iOS` target builds and installs on iOS 17 simulator and a physical device
- [ ] AC-0176: Bundle ID `com.fablesoft.iqamah` is shared between macOS and iOS targets; App Store Connect shows universal purchase
- [ ] AC-0177: First-launch flow completes end-to-end (location → method → main view) without crashes
- [ ] AC-0178: Prayer times displayed on iOS match macOS to the second for the same city, calculation method, Asr method, and date
- [ ] AC-0179: Qiblah view renders correctly and updates with device heading on a physical iOS device
- [ ] AC-0180: No `import AppKit` or `NS*` references appear in any file compiled by the iOS target

---

### US-0042 (EPIC-0010) — iCloud Settings Sync via Key-Value Store

**Description:** Sync user settings (selected city, calculation method, Asr method, per-prayer minute adjustments, adhaan preferences, appearance) across the user's devices via `NSUbiquitousKeyValueStore`. UserDefaults remains the local cache; KVS is the cross-device source of truth.

**Priority:** Medium
**Estimate:** 5 Story Points
**Status:** ✅ Implemented — PR #58 (iCloud KVS sync live)
**Dependencies:** US-0040, US-0041

**Scope:**
- Add iCloud Key-Value Storage entitlement (`com.apple.developer.ubiquity-kvstore-identifier`) to both macOS and iOS app targets
- Refactor `SettingsManager` to write through to `NSUbiquitousKeyValueStore` alongside `UserDefaults` on every setter
- Subscribe to `NSUbiquitousKeyValueStore.didChangeExternallyNotification`; on receipt, update the matching `@Published` properties on the main actor
- Conflict resolution: rely on KVS native last-writer-wins — no custom merge logic needed
- Graceful fallback when iCloud is unavailable or the user is signed out: continue operating from UserDefaults; do not surface error UI for this case

**Acceptance Criteria:**
- [ ] AC-0181: iCloud Key-Value Storage entitlement is present in both app targets and provisioning profiles
- [ ] AC-0182: Changing calculation method on macOS causes iOS to reflect the new method within 30 seconds (and vice versa)
- [ ] AC-0183: Changing selected city, Asr method, per-prayer adjustments, or adhaan selection syncs in both directions
- [ ] AC-0184: When iCloud is unavailable (signed-out test account), the app continues to function using UserDefaults and surfaces no error
- [ ] AC-0185: First launch on a second device populates settings from iCloud rather than showing the setup flow, when an iCloud-backed configuration already exists
- [ ] AC-0186: No setting is lost or reverted across a sync cycle of macOS → iOS → macOS

---

### US-0043 (EPIC-0010) — iOS Local Prayer Notifications

**Description:** Schedule local notifications on iOS for each enabled prayer time, replacing the macOS menu-bar countdown as the primary "next prayer awareness" mechanism. Support per-prayer enable/disable and choice between adhaan audio and a default tone.

**Priority:** High
**Estimate:** 5 Story Points
**Status:** ✅ Implemented — PR #59 (iOS local prayer notifications shipped)
**Dependencies:** US-0041

**Scope:**
- New `NotificationScheduler.swift` in iOS target
- Request `UNUserNotificationCenter` authorization on first run after main view
- Schedule `UNNotificationRequest` for each enabled prayer for the next 7 days; reschedule on settings change, on app foreground, and at midnight via background task
- Per-prayer enable/disable toggle in iOS Settings tab
- Notification sound: respect existing `SettingsManager` per-prayer adhaan selection (use bundled audio file as `UNNotificationSound`); fall back to default tone when adhaan playback is disabled
- Add `UIBackgroundModes = audio` to iOS Info.plist when adhaan-as-notification-sound is enabled
- Tapping a notification opens the app to the Prayer Times view

**Acceptance Criteria:**
- [ ] AC-0187: First-run authorization prompt appears with clear rationale; denial does not crash the app or block other functionality
- [ ] AC-0188: A notification fires at the correct prayer time on a locked device, accurate to within ±5 seconds of the scheduled time
- [ ] AC-0189: Each of the five prayers can be independently enabled or disabled from the Settings tab
- [ ] AC-0190: Notification sound matches the user's per-prayer adhaan selection from `SettingsManager`
- [ ] AC-0191: Tapping the notification launches the app and lands on the Prayer Times view
- [ ] AC-0192: Notifications continue to fire correctly across day boundaries and after settings or location changes

---

### US-0044 (EPIC-0010) — iOS Widget Extension (Home/Lock Screen)

**Description:** Provide a WidgetKit extension showing the next prayer name and a live countdown. Support small and medium Home Screen families plus the rectangular Lock Screen family.

**Priority:** Medium
**Estimate:** 5 Story Points
**Status:** ✅ Implemented — PR #60 (WidgetKit Home/Lock Screen widget shipped)
**Dependencies:** US-0040, US-0041

**Scope:**
- New `IqamahWidget` widget extension target, depending on `IqamahCore`
- Single widget kind, families: `.systemSmall`, `.systemMedium`, `.accessoryRectangular` (Lock Screen)
- `TimelineProvider` produces entries up to next prayer transition plus interim entries every minute for countdown text
- App-group container shared between iOS app and widget for reading current settings/location
- Refresh strategy: `Timeline.policy = .after(nextPrayerTime)` plus relevant `WidgetCenter.shared.reloadAllTimelines()` calls when settings change

**Acceptance Criteria:**
- [ ] AC-0193: Widget appears in Home Screen widget gallery as "Iqamah — Next Prayer"
- [ ] AC-0194: Small and medium families render the next prayer name and countdown correctly
- [ ] AC-0195: Rectangular Lock Screen widget renders correctly in light and dark wallpaper variants
- [ ] AC-0196: Widget transitions to the next prayer's name within one minute of that prayer's scheduled time
- [ ] AC-0197: Widget reflects updated calculation method or location within one minute of the change in the main app

---

### US-0045 (EPIC-0010) — iOS Live Activity / Dynamic Island

**Description:** Show a live countdown to the next prayer in the Dynamic Island and on the Lock Screen during the hour before each prayer.

**Priority:** Medium
**Estimate:** 5 Story Points
**Status:** 🟡 Implemented on develop (commit `a8c4164`, 2026-07-24) — awaiting manual device verification (TC-0030–0035, TC-0138). Spec: `docs/superpowers/specs/2026-07-23-us-0045-live-activity-auto-start.md`
**Dependencies:** US-0044

**Scope:**
- `ActivityAttributes` defining: prayer name, scheduled time, calculation context
- Dynamic Island layouts: compact leading/trailing, expanded, minimal
- Lock Screen presentation showing prayer name + countdown
- iOS app starts the activity automatically one hour before each enabled prayer; ends the activity at iqamah time (i.e. when the prayer time elapses)
- Respect per-prayer enable toggle from US-0043
- Live Activity entitlement (`NSSupportsLiveActivities = true` in Info.plist)

**Acceptance Criteria:**
- [ ] AC-0198: Activity appears in the Dynamic Island within one minute of the one-hour-before mark for each enabled prayer **when the app has been used within the preceding hour** (foreground path, exact); best-effort via BGAppRefreshTask when fully suspended (guaranteed sub-minute timing deferred to ENH-0026)
- [ ] AC-0199: Compact, expanded, and minimal Dynamic Island presentations all render correctly with live countdown
- [ ] AC-0200: Lock Screen presentation shows prayer name and accurate countdown
- [ ] AC-0201: Activity ends automatically at the prayer's scheduled time without leaving stale state
- [ ] AC-0202: Disabling a prayer via US-0043 settings prevents its Live Activity from starting
- [ ] AC-0203: No more than one Live Activity for the same prayer is ever active simultaneously

---

## EPIC-0011: Hilal Watch — Global Crescent Sighting Map (2026-05-10)

**Description:** Add a "Hilal Watch" feature that computes and visualises global crescent visibility for the two evenings (29th and 30th of each Hijri month) on which the new Islamic month is determined. Uses the Odeh (2004) visibility criterion, validated against 737 ICOP observations, with a full Meeus lunar ephemeris (±0.01°) ported to Swift. Provides both a global map showing the characteristic S-curve visibility band and a local sighting card showing precise Odeh values (ARCL, ARCV, W, V) for the user's location.

**Promoted from:** ENH-0018 (see `docs/ENHANCEMENTS.md`)

**Release Target:** v1.2 ✅ Shipped
**Status:** ✅ Implemented — PRs #61–66 (all 5 branches, 174/174 tests)
**Dependencies:** EPIC-0010 (IqamahCore extraction — astronomy code lives there for cross-platform sharing)

**Key technical decisions (locked in during brainstorm 2026-05-10):**
- Position engine: direct Swift port of astronomy-engine v2 (~500–700 LOC, no dependency)
- Map rendering: SwiftUI `Map` view (iOS 17 / macOS 14 MapKit) with `MKPolygonRenderer` overlays for the visibility cells; native pan / zoom / pinch / borders / labels for free
- Mercator projection limitation accepted: at latitudes > 60° the cells visibly stretch vs. moonsighting.com's equirectangular maps. The underlying Odeh values are still correct; only the visual representation differs. Documented in the About card.
- Performance: parallel TaskGroup over latitude bands → < 30 ms on iPhone 12+ / Apple Silicon Mac for grid compute. Polygon overlay add: ~100 ms on first render.
- Both d29 / d30 grids computed and cached together per synodic month
- Code lives in `IqamahCore/Sources/IqamahCore/Astronomy/` — shared macOS / iOS
- Chrome (cards, headers, popovers, info pill, share / criterion pickers) uses SwiftUI `Material` (`.regular` / `.thin`) so it auto-adapts to dark and light modes; on iOS 26 / macOS 26 or later, `.glassEffect()` Liquid Glass is layered on via `@available` so the chrome upgrades cleanly without bumping the project's iOS 17 / macOS 14 minimum target. See `CLAUDE.md` § UI Conventions.

---

### US-0046 (EPIC-0011): As a user, I want a moon phase preview on my prayer times screen, so that I can see tonight's crescent state at a glance and open Hilal Watch when relevant.

**Priority:** High
**Estimate:** 3 Story Points
**Status:** ✅ Implemented — PR #61–63 (moon phase preview + Hilal Watch screen)

**Acceptance Criteria:**
- [ ] AC-0204: Hijri date row in `PrayerTimesView` shows a 56×56 moon phase preview reflecting the current synodic phase
- [ ] AC-0205: Moon phase preview uses the same SwiftUI Canvas render as Hilal Watch's moon (consistent visual language)
- [ ] AC-0206: Below the moon image, a label shows the phase name and age (e.g. "Waxing Gibbous · 4d 8h old") on non-watch nights
- [ ] AC-0207: On d29 / d30 of the current Hijri month, the label changes to "Hilal Watch tonight"
- [ ] AC-0208: A `[ Details ]` button opens Hilal Watch (modal sheet on iOS, panel on macOS)
- [ ] AC-0209: macOS `NSStatusItem` right-click menu includes a "Moon Sighting…" item that opens the same Hilal Watch view

---

### US-0047 (EPIC-0011): As a user, I want to see a global crescent visibility map for the two watch evenings, so that I know whether the new Islamic month will be confirmed locally or elsewhere.

**Priority:** High
**Estimate:** 8 Story Points
**Status:** ✅ Implemented — PR #63 (global crescent visibility map)

**Acceptance Criteria:**
- [ ] AC-0210: Hilal Watch screen renders a global crescent visibility map for the d29 evening of the selected Hijri month using a SwiftUI `Map` view (MapKit) as the base layer
- [ ] AC-0211: A tab selector switches between 29th and 30th evenings; both grids are cached so switching after first load is instant
- [ ] AC-0212: Visibility cells drawn as `MKPolygon` overlays on a 2° × 2° grid (90 × 180 = 16,200 polygons), rendered via `MKPolygonRenderer` with the appropriate semi-transparent fill per Odeh category
- [ ] AC-0213: Visibility colour scheme matches OmegaHilalSighting / moonsighting.com (D = red, C = grey, B = teal, A = forest green); fill alpha tuned so country borders and labels remain legible underneath
- [ ] AC-0214: Map style is `MKMapType.mutedStandard` (light) / equivalent in dark mode; native country borders, ocean labels, and city labels provided by MapKit
- [ ] AC-0215: User's prayer-times location shown as a native `MKAnnotation` pin (system style)
- [ ] AC-0216: Native pinch / zoom / pan / two-finger rotate; double-tap to zoom in; map follows standard Apple gesture conventions
- [ ] AC-0217: Grid compute completes in under 300 ms on iPhone 12+ / Apple Silicon Mac; first polygon render adds ~100 ms; subsequent tab swaps are instant from cache
- [ ] AC-0218: Grid computation parallelised via `withTaskGroup` over latitude bands using `ProcessInfo.processInfo.activeProcessorCount`
- [ ] AC-0219: 29th map produces S-curve visibility arcs whose underlying Odeh values match moonsighting.com to within ±0.5°. Visual representation differs from moonsighting.com at latitudes > 60° due to the Mercator projection (documented in the About card per AC-0242)
- [ ] AC-0220: 30th map shows substantially wider visibility zones than the 29th
- [ ] AC-0249: Hilal Watch chrome (header, criterion picker, About card, local sighting card, share dialog) uses SwiftUI `Material` (`.regular` for primary cards, `.thin` for the floating info pill) and auto-adapts to dark and light modes
- [ ] AC-0250: All view chrome and labels meet WCAG 2.1 AA contrast in both light and dark mode; map cell colours retain their A/B/C/D distinguishability against the active map style
- [ ] AC-0251: On iOS 26 / macOS 26 or later, chrome surfaces additionally apply `.glassEffect()` (Liquid Glass) via an `@available(iOS 26.0, macOS 26.0, *)` branch; older OS versions show the Material fallback unchanged with no functional difference

---

### US-0048 (EPIC-0011): As a user, I want a local sighting card showing the precise Odeh values for my location, so that I can cross-check against published moonsighting.com tables.

**Priority:** High
**Estimate:** 3 Story Points
**Status:** ✅ Implemented — PR #63 (local sighting card (ARCL/ARCV/W/V))

**Acceptance Criteria:**
- [ ] AC-0221: When the user's location is known, the card shows ARCL (elongation), ARCV (moon altitude at sunset), W (crescent width in arcmin), and V (Odeh value)
- [ ] AC-0222: All values match moonsighting.com tables to within ±0.5° / ±0.5 arcmin / ±0.5 V units
- [ ] AC-0223: Visibility category badge (A / B / C / D / Not Visible) displayed with the matching colour from AC-0213
- [ ] AC-0224: Visibility scale bar showing position from "Optical aid" to "Easily visible naked eye"
- [ ] AC-0225: When location not yet granted, card displays a "Use GPS" button that triggers the standard `LocationService` flow

---

### US-0049 (EPIC-0011): As a user, I want to navigate between Hijri months and adjust the displayed Hijri date, so that I can check past / future months and align with my local moon-sighting committee.

**Priority:** Medium
**Estimate:** 5 Story Points
**Status:** ✅ Implemented — PR #65 (Hijri month navigation + day offset)

**Acceptance Criteria:**
- [ ] AC-0226: Left / right arrows step ±1 synodic period using the real new-moon Julian Day from the Meeus engine (not arithmetic extrapolation)
- [ ] AC-0227: Month label shows "[Month] [Year] AH" plus the contextual line "Confirms start of [Next Month] [Year]"
- [ ] AC-0228: Navigation supports past months (no lower bound) for retrospective analysis ("why did Ramadan start a day late?")
- [ ] AC-0229: Settings sheet adds a "Hijri Calendar" picker — Umm Al-Qura (default) / Islamic Civil / Islamic Tabular
- [ ] AC-0230: Settings sheet adds a "Hijri day offset" stepper (±2 days) stored in `SettingsManager`
- [ ] AC-0231: The day offset shifts displayed Hijri date labels app-wide (PrayerTimesView header, Hilal Watch month label) but does NOT affect the underlying Odeh astronomy
- [ ] AC-0232: Hijri calendar identifier and day offset persisted via `SettingsManager` and synced via iCloud KVS (per EPIC-0010 sync infrastructure)

---

### US-0050 (EPIC-0011): As a user, I want to receive a notification on the evening of the 29th, so that I don't miss the chance to look for the crescent at my location.

**Priority:** Medium
**Estimate:** 3 Story Points
**Status:** ✅ Implemented — PR #66 (d29 evening notification)

**Acceptance Criteria:**
- [ ] AC-0233: Settings sheet adds a "Notify me on Hilal Watch evening" toggle (off by default)
- [ ] AC-0234: When enabled, a `UNNotificationRequest` is scheduled for the d29 evening, ~30 min before local sunset at the user's location
- [ ] AC-0235: Notification body includes the user's local zone, e.g. "Hilal Watch — B-zone tonight at your location"
- [ ] AC-0236: Tapping the notification deep-links into Hilal Watch on the d29 tab for the current Hijri month
- [ ] AC-0237: Notification re-schedules automatically each Hijri month rollover (handled by the existing iOS notification scheduling pipeline introduced in EPIC-0010)

---

### US-0051 (EPIC-0011): As a user, I want to choose between published visibility criteria, so that I can match the criterion used by my local sighting committee.

**Priority:** Medium
**Estimate:** 3 Story Points
**Status:** ✅ Implemented — PR #63–65 (Odeh/Yallop/HMNAO criterion picker)

**Acceptance Criteria:**
- [ ] AC-0238: A criterion picker at the top of Hilal Watch offers Odeh (2004), Yallop (1997), and HMNAO Enhanced
- [ ] AC-0239: Default criterion is Odeh (2004)
- [ ] AC-0240: Switching criterion recomputes both grids using the same underlying Meeus astronomy — only the visibility threshold function differs
- [ ] AC-0241: Selected criterion persisted in `SettingsManager` (and synced via iCloud KVS)
- [ ] AC-0242: An (i) info pill in the screen header opens an "About Hilal Watch" card explaining the S-curve characteristic AND the differences between Odeh / Yallop / HMNAO criteria
- [ ] AC-0243: The About card is presented automatically once on first Hilal Watch launch; the (i) pill re-opens it any time afterward

---

### US-0052 (EPIC-0011): As a user, I want to share the global Hilal map, so that I can post it in community / family chat groups during Ramadan and Eid season.

**Priority:** Low
**Estimate:** 2 Story Points
**Status:** ✅ Implemented — PR #65 (share dialog — macOS NSSharingServicePicker; iOS UIActivityViewController)

**Acceptance Criteria:**
- [ ] AC-0244: A share button in the screen header opens the platform share sheet (`UIActivityViewController` on iOS, `NSSharingServicePicker` on macOS)
- [ ] AC-0245: Share dialog includes a resolution toggle — Standard (1024 × 768) or Hi-res (3072 × 2304)
- [ ] AC-0246: Snapshot generated via `MKMapSnapshotter` at the requested scale, with the cell overlays composited on top via `CGContext` drawing
- [ ] AC-0247: Exported PNG includes a small footer overlay: "Iqamah · Hilal Watch · [Month] [Year] · [Criterion]"
- [ ] AC-0248: Hi-res snapshot + composite completes in under 2.5 s on iPhone 12+ / Apple Silicon Mac
---

---

## EPIC-0012: Apple Watch App (2026-05-10)

**Description:** Add a native watchOS app that surfaces the next prayer time as a complication on the watch face, shows a full prayer list on-watch, and delivers a haptic tap at prayer time. Reuses `IqamahCore` for all calculation logic. Settings sync via Watch Connectivity from the iPhone companion app.

**Promoted from:** ENH-0016 (see `docs/ENHANCEMENTS.md`)

**Release Target:** v2.1 ✅ Shipped
**Status:** ✅ Implemented — PR #67 (7 tests, all targets build)
**Dependencies:** EPIC-0010 (iOS app is required as the Watch Connectivity host); EPIC-0011 (Hilal Watch) not strictly required but sharing `IqamahCore` Astronomy module is a bonus.

**Key technical decisions:**
- `IqamahCore` shared via local Swift Package — `PrayerCalculator` and all models run on watchOS with zero changes
- Settings sourced from `WCSession` (Watch Connectivity) from iPhone; on-watch fallback if iPhone unreachable
- No custom adhaan audio — watchOS system limitation. Haptic notification at prayer time only
- WidgetKit complications (watchOS 7+): `.accessoryCorner`, `.accessoryCircular`, `.accessoryRectangular`, `.accessoryInline` families
- Prayer times computed on-watch (calculator is fast enough; avoids WCSession round-trip latency)
- App Group `group.com.fablesoft.iqamah` shared with iOS + macOS for UserDefaults settings (already established in EPIC-0010)

---

### US-0053 (EPIC-0012): As a user, I want a watchOS app target so that Iqamah installs on my Apple Watch when I install it on iPhone.

**Priority:** High
**Estimate:** 3 Story Points
**Status:** ✅ Implemented — PR #67 (IqamahWatch watchOS target, prayer times list)
**Dependencies:** US-0041 (iOS app target)

**Acceptance Criteria:**
- [ ] AC-0252: A `IqamahWatch` watchOS target exists in `iqamah.xcodeproj` with deployment target watchOS 10.0+
- [ ] AC-0253: `IqamahCore` is a dependency of `IqamahWatch`; `xcodebuild -scheme IqamahWatch` builds clean
- [ ] AC-0254: Installing the iOS app on a paired iPhone installs the watch app automatically (universal purchase, same bundle ID prefix `com.fablesoft.iqamah.watch`)
- [ ] AC-0255: Watch app launches to a prayer times list showing today's 5 prayer times

---

### US-0054 (EPIC-0012): As a user, I want prayer times on my watch face as a complication so that I can see the next prayer without opening the app.

**Priority:** High
**Estimate:** 5 Story Points
**Status:** ✅ Implemented — PR #67 (WidgetKit complications — 4 families)
**Dependencies:** US-0053

**Acceptance Criteria:**
- [ ] AC-0256: `IqamahComplication` WidgetKit target provides a `TimelineProvider` that schedules entries for all prayer times today + tomorrow
- [ ] AC-0257: `.accessoryCorner` family shows next prayer name + relative time (e.g. "Asr · 2h 14m")
- [ ] AC-0258: `.accessoryCircular` family shows a circular countdown arc + prayer initial
- [ ] AC-0259: `.accessoryRectangular` family shows next prayer name + absolute time + city name
- [ ] AC-0260: `.accessoryInline` family shows "Asr at 3:42 PM"
- [ ] AC-0261: Timeline refreshes automatically at each prayer time (`.policy: .after(nextPrayerDate)`)
- [ ] AC-0262: Complication reflects the user's selected calculation method (read from App Group UserDefaults)

---

### US-0055 (EPIC-0012): As a user, I want a haptic notification at each prayer time so that my watch taps my wrist when it is time to pray.

**Priority:** High
**Estimate:** 3 Story Points
**Status:** ✅ Implemented — PR #67 (haptic prayer notifications (7-day rolling))
**Dependencies:** US-0053

**Acceptance Criteria:**
- [ ] AC-0263: A `UNUserNotificationRequest` is scheduled for each enabled prayer time (uses `enabledPrayers` from `SettingsManager`)
- [ ] AC-0264: Notification sound is `.default` (system haptic) — no custom adhaan audio (watchOS limitation)
- [ ] AC-0265: Notification body reads "Time for [Prayer]" with the city name as subtitle
- [ ] AC-0266: Tapping the notification opens the watch app to the prayer times list
- [ ] AC-0267: Notifications re-schedule automatically on app-active (same 7-day rolling window as iOS, Task 4.3)

---

### US-0056 (EPIC-0012): As a user, I want the watch app to show my prayer times correctly without needing my phone nearby.

**Priority:** Medium
**Estimate:** 3 Story Points
**Status:** ✅ Implemented — PR #67 (on-watch PrayerCalculator + WCSession sync)
**Dependencies:** US-0053

**Acceptance Criteria:**
- [ ] AC-0268: Prayer times are computed on-watch using `PrayerCalculator` from `IqamahCore` — no network or iPhone required at runtime
- [ ] AC-0269: Settings (city, calculation method) are received from iPhone via `WCSession.transferUserInfo(_:)` whenever they change in the iOS app
- [ ] AC-0270: On first launch (before any iPhone sync), the watch app shows a "Open Iqamah on iPhone to set your location" placeholder
- [ ] AC-0271: If iPhone is unreachable, the watch uses the last-received settings cached in App Group UserDefaults

---

### US-0057 (EPIC-0012): As a user, I want the watch app UI to follow Apple Watch design conventions so that it feels native on my wrist.

**Priority:** Medium
**Estimate:** 2 Story Points
**Status:** ✅ Implemented — PR #67 (SwiftUI List, Digital Crown, gold highlight)
**Dependencies:** US-0053

**Acceptance Criteria:**
- [ ] AC-0272: Watch app uses SwiftUI `List` with Digital Crown scrolling for the prayer times list
- [ ] AC-0273: The next upcoming prayer is highlighted with a green accent; past prayers are dimmed
- [ ] AC-0274: Time display uses the system clock format (12h or 24h matching watch system setting)
- [ ] AC-0275: App icon is provided in all required watchOS sizes

---

## Updated Summary Statistics (2026-05-10)

**Total Epics:** 12 (EPIC-0001 through EPIC-0012)
**Total User Stories:** 57 (US-0001 through US-0057)
**Total Acceptance Criteria:** 275 (AC-0001 through AC-0275)

> **As of 2026-05-11:** EPIC-0010 (iOS), EPIC-0011 (Hilal Watch), and EPIC-0012 (Apple Watch)
> are all fully implemented. US-0045 (Live Activity) is the only deferred story.
> All ACs for implemented EPICs have shipped; ACs below are marked [x] where code is confirmed.

**EPIC-0010 Stories:** 6 (US-0040 – US-0045)
**EPIC-0010 Acceptance Criteria:** 35 (AC-0169 – AC-0203)
**EPIC-0011 Stories:** 7 (US-0046 – US-0052)
**EPIC-0011 Acceptance Criteria:** 48 (AC-0204 – AC-0251)
**EPIC-0012 Stories:** 5 (US-0053 – US-0057)
**EPIC-0012 Acceptance Criteria:** 24 (AC-0252 – AC-0275)

**Open for resubmission (EPIC-0009):**
- ✅ US-0035 — Entitlement fix (done, merged PR #47)
- ❌ US-0036 — App Review Notes + screen recording (manual, App Store Connect)
- ❌ US-0037 — UI sizing fixes (BUG-0052/053/054)
- ❌ US-0038 — adhaan_4.mp3 trim (BUG-0055)
- ❌ US-0039 — Archive & resubmit (blocked on above)

**iOS expansion (EPIC-0010, v2.0 target):**
- 🟡 US-0040 — Extract IqamahCore Swift Package
- 🟡 US-0041 — Add iOS app target & core flow
- 🟡 US-0042 — iCloud settings sync via KVS
- 🟡 US-0043 — Local prayer notifications (iOS)
- 🟡 US-0044 — Widget Extension (Home/Lock Screen)
- 🟡 US-0045 — Live Activity / Dynamic Island

**Hilal Watch (EPIC-0011, v1.2 target):**
- 🔵 US-0046 — Moon phase preview on prayer times screen
- 🔵 US-0047 — Global crescent visibility map
- 🔵 US-0048 — Local sighting card
- 🔵 US-0049 — Hijri month navigation + offset
- 🔵 US-0050 — Hilal Watch evening notification
- 🔵 US-0051 — Visibility criterion picker
- 🔵 US-0052 — Share global Hilal map

**Apple Watch (EPIC-0012, v2.1 target):**
- 🔵 US-0053 — watchOS app target + prayer times list
- 🔵 US-0054 — WidgetKit complications (4 families)
- 🔵 US-0055 — Haptic prayer-time notifications
- 🔵 US-0056 — On-watch calculation + Watch Connectivity sync
- 🔵 US-0057 — Native watch UI (List, Digital Crown, highlight)

---

**Last Updated:** 2026-05-11 (EPIC-0010/0011/0012 all implemented. US-0040–US-0044, US-0046–US-0057 marked ✅. US-0045 deferred. ENH-0020/021 added to backlog. Compass iOS-style improvements shipped PR #69.)


---

## EPIC-0015 — Test Automation (Incremental)

**Status:** 🟡 Mostly implemented (2026-11-28). US-0064/0065 (smoke + snapshot tests) shipped. US-0066–0069 were re-planned under EPIC-0019 (US-0088, locale-aware harness) and implemented in Task 17 on branch `feat/enh-0028-0029-test-coverage` (not pushed); TC-0091–TC-0122, traceability in `docs/i18n/xcuitest-traceability.md`. **Caveats:**
- **US-0066 (macOS):** build-verified only. The macOS UI runner hangs locally, so no test has executed (TC-0092–TC-0099 Not Run).
- **US-0067 / US-0068 (iOS/iPad, watch):** pass on simulators, but exceed the time budgets (TC-0109, TC-0116 Fail → BUG-0072).
- **US-0069 (nightly):** static properties are proven by `scripts/check_workflow_properties.py`, but no hosted run has happened (TC-0120/0121 runtime halves and TC-0122 Not Run).
- The nightly was a false green before Task 17 (BUG-0079).

The budgets (TC-0099/0109/0116/0122) await an owner decision.  
**Version Target:** v1.5.x onwards (parallel to feature work)  
**Goal:** Build a cross-platform automation safety net incrementally, starting with the highest-ROI layers (smoke tests, snapshots) before investing in full UI test suites. Each user story is independently shippable and adds compounding value.

**Background:** As of v1.5.0, the test suite consists of 185 IqamahCore unit tests and 2 watchOS unit tests. There are no UI tests, no snapshot tests, and no launch-validation scripts. Several production bugs (iOS 26 `@main` crash, moon crescent rendering regression, macOS adhaan picker regression) could have been caught automatically.

---

### US-0064 — Platform Smoke Tests

**Priority:** High  
**Effort:** S (2–3 hours)  
**Description:** A shell script (`scripts/smoke-test.sh`) that builds each platform target, installs the app on its simulator, waits 5 seconds, and verifies the process is still alive. Added as an optional nightly CI job.

**Value:** Catches launch crashes (e.g. iOS 26 `@main` missing, extension XPC failures, App Group provisioning breaks) within minutes rather than being discovered manually.

**Acceptance Criteria:**

- AC-0300: `scripts/smoke-test.sh` exists and is executable
- AC-0301: Script accepts arguments `ios`, `ipad`, `watch`, `macos`, `all`; defaults to `all`
- AC-0302: For each platform, script builds the relevant scheme using `xcodebuild` with `CODE_SIGNING_ALLOWED=NO` for macOS and `-allowProvisioningUpdates` for iOS/watchOS simulators
- AC-0303: App process is verified alive 5 seconds after launch (non-zero PID check via `xcrun simctl listapps` or `ps`)
- AC-0304: Script exits non-zero if any platform fails to launch; prints which platform failed and why
- AC-0305: Script checks `~/Library/Logs/DiagnosticReports/` for new crash reports matching each bundle ID; fails if any are found
- AC-0306: A `.github/workflows/nightly.yml` GitHub Actions workflow runs `scripts/smoke-test.sh all` on a schedule (`cron: '0 2 * * *'`); does NOT run on every PR
- AC-0307: Smoke test completes in under 10 minutes for all four platforms

---

### US-0065 — Snapshot Tests for Key Views

**Priority:** High  
**Effort:** M (1 day)  
**Description:** Add `swift-snapshot-testing` (Point-Free) as a test dependency and write snapshot tests for the 5 highest-regression-risk views. Reference images are committed to the repo. CI fails if a view changes unexpectedly.

**Value:** Would have immediately caught the moon crescent rendering regression (wrong geometry formula), the Qibla mat sizing change, and the prayer row chip tray layout changes.

**Acceptance Criteria:**

- AC-0308: `swift-snapshot-testing` added to `IqamahCore/Package.swift` or the macOS test target as a test-only dependency
- AC-0309: `MoonPhaseView` snapshot tests exist for phases 0.05 (new crescent), 0.5 (full moon), and 0.82 (waning crescent), in both light and dark mode
- AC-0310: `QiblahCompassView` snapshot test exists at bearing 58.3° (Toronto → Makkah) at 320pt and 600pt diameter
- AC-0311: `PrayerTimesView` macOS snapshot test exists showing a complete prayer day (all 6 rows, one highlighted as "NEXT")
- AC-0312: `HilalExportCard` snapshot test validates the share image layout (title, bars, all four visibility categories)
- AC-0313: `PrayerRowMobileView` snapshot tests exist for the collapsed state (pill visible) and the expanded chip tray state
- AC-0314: Snapshots are stored in `Tests/__Snapshots__/` and committed to the repository
- AC-0315: CI `test` job runs snapshot tests as part of the existing Test & Coverage step; any diff causes the job to fail with a descriptive error
- AC-0316: A `scripts/update-snapshots.sh` helper script re-records all reference images with `record: true`

---

### US-0066 — XCUITest Suite: macOS

**Priority:** Medium  
**Effort:** M (1–2 days)  
**Description:** XCUITest target for the macOS `iqamah` scheme covering the status bar menu, main window lifecycle, settings sheet, Hilal Watch window, and adhaan picker. macOS is prioritised first because it requires no simulator provisioning and builds fastest.

**Acceptance Criteria:**

- AC-0317: `iqamahUITests` Xcode target exists, linked to the `iqamah` macOS scheme
- AC-0318: `testStatusBarLeftClickOpensPopover` — left-clicking the status bar button shows the popover within 2 seconds
- AC-0319: `testStatusBarRightClickShowsMenu` — right-clicking shows a menu containing "Open Main Window", "Moon Sighting…", "Settings", "Quit Iqamah"
- AC-0320: `testOpenMainWindowFromMenu` — selecting "Open Main Window" makes the prayer times window key and visible; does NOT show the Hilal Watch window
- AC-0321: `testHilalWatchOpensFromMenu` — selecting "Moon Sighting…" opens the Hilal Watch window in the foreground
- AC-0322: `testHilalWatchOpensFromDetailsButton` — clicking "Hilal Watch ›" in the moon phase row of the prayer times view opens the Hilal Watch window
- AC-0323: `testAdhaanPickerOpenAndClose` — clicking the adhaan pill on a prayer row expands the picker; clicking another row collapses it
- AC-0324: `testSettingsSheetOpensAndCloses` — selecting Settings opens the sheet; clicking Cancel closes it without changing the city
- AC-0325: All UI tests complete in under 60 seconds; they run in CI only in the nightly workflow (not on every PR)

---

### US-0067 — XCUITest Suite: iPhone and iPad

**Priority:** Medium  
**Effort:** L (2–3 days)  
**Description:** XCUITest target for the `iqamah-iOS` scheme covering prayer row interactions, Qibla tab, Hilal Watch full-screen sheet, and iPad landscape two-column layout. Must be run via Xcode ⌘R due to extension signing constraints.

**Acceptance Criteria:**

- AC-0326: `iqamahiOSUITests` Xcode target exists, linked to the `iqamah-iOS` scheme
- AC-0327: `testAllSixPrayersVisible` — all six prayer rows (Fajr, Sunrise, Dhuhr, Asr, Maghrib, Isha) are visible on the Times tab without scrolling on iPhone 17
- AC-0328: `testNextPrayerHighlightedInGold` — exactly one row has the gold "NEXT" badge; all others do not
- AC-0329: `testTappingPrayerRowExpandsChipTray` — tapping Asr row expands the chip tray; chip tray contains at least one adhaan chip and one alert tone chip
- AC-0330: `testSunriseRowShowsAmberPill` — the Sunrise row displays an amber-tinted pill ("No alert"); tapping it opens a tray containing only alert tones (no adhaan chips)
- AC-0331: `testHilalWatchSheetOpens` — tapping "Hilal Watch ›" in the hero card opens the full-screen Hilal Watch; the "Global Visibility" map section is visible after computing
- AC-0332: `testHilalWatchExportOpensShareSheet` — tapping the export button in Hilal Watch presents the system share sheet within 3 seconds and does NOT crash
- AC-0333: `testQiblaCompassVisible` — the Qiblah tab shows a compass with a prayer mat at the centre and a Ka'bah icon on the ring edge
- AC-0334: `testIPadLandscapeTwoColumns` — rotating iPad Pro 11" to landscape shows two columns labelled "Today" and "Tomorrow"
- AC-0335: All iPhone tests complete in under 90 seconds; all iPad tests complete in under 120 seconds

---

### US-0068 — XCUITest Suite: watchOS

**Priority:** Low  
**Effort:** S (1 day)  
**Description:** XCUITest target for the `IqamahWatch` scheme covering tab navigation, prayer times list visibility, and the city picker drill-down added in EPIC-0015/US-0064.

**Note:** watchOS XCUITest cannot interact with the Digital Crown programmatically; tests are limited to verifying views load and key elements are accessible.

**Acceptance Criteria:**

- AC-0336: `IqamahWatchUITests` Xcode target exists, linked to the `IqamahWatch` scheme
- AC-0337: `testPrayerTimesTabLoads` — the Times tab shows at least one prayer row with a non-empty time string
- AC-0338: `testAllVisiblePrayersPresent` — rows for Fajr, Dhuhr, Asr, Maghrib, Isha are all accessible (Sunrise may or may not be visible depending on scroll position)
- AC-0339: `testSettingsTabLoads` — navigating to the Settings tab shows a "Location" section and an "Update via GPS" button
- AC-0340: `testSetCityManuallyNavigationVisible` — when the city database has loaded, a "Set City Manually" navigation link is present in the Settings tab Location section
- AC-0341: `testQiblaTabLoads` — navigating to the Qiblah tab shows a compass element
- AC-0342: All watchOS UI tests complete in under 60 seconds

---

### US-0069 — CI Integration: Nightly Multi-Platform Gate

**Priority:** Medium  
**Effort:** S (2–3 hours)  
**Description:** Integrate all automation tiers into a nightly GitHub Actions workflow that runs on a schedule (not on every PR) and posts a status summary. The PR workflow retains only the fast unit + snapshot tests.

**Acceptance Criteria:**

- AC-0343: `.github/workflows/nightly.yml` exists and triggers on `schedule: cron: '0 2 * * *'` UTC
- AC-0344: Nightly workflow runs in this order: smoke-test → snapshot-test → ui-test-macos → ui-test-ios → ui-test-watchos
- AC-0345: Each nightly job runs independently with `fail-fast: false` so a watchOS failure does not block the macOS results
- AC-0346: On failure, the nightly workflow posts a summary to the PR or commit using GitHub Actions job summaries listing which platforms failed
- AC-0347: The existing PR workflow (`ci.yml`) gains a `snapshot-test` job that runs the Phase 2 snapshot tests on every PR (fast, ~3 min); macOS/iOS/watchOS UI tests remain nightly-only
- AC-0348: Total nightly workflow wall-clock time is under 20 minutes

---

**EPIC-0015 Summary:**

| Story | Platform | Effort | AC count |
|---|---|---|---|
| US-0064 — Smoke Tests | All | S | 8 |
| US-0065 — Snapshot Tests | macOS + iOS | M | 9 |
| US-0066 — XCUITest macOS | macOS | M | 9 |
| US-0067 — XCUITest iOS/iPad | iOS/iPadOS | L | 10 |
| US-0068 — XCUITest watchOS | watchOS | S | 7 |
| US-0069 — CI Nightly Gate | CI | S | 6 |

**Total:** 49 acceptance criteria (AC-0300 – AC-0348)  
**Estimated effort:** 7–10 developer-days  
## EPIC-0016 — ENH-0001 GPS Accuracy Finish-Up

**Status:** ✅ Done (shipped v1.6.0)
**Version Target:** v1.6
**Cross-references:** ENH-0001 in `docs/ENHANCEMENTS.md`; spec at `docs/superpowers/specs/2026-05-21-enh-001-finish-up-design.md`; plan at `docs/superpowers/plans/2026-05-21-enh-001-finish-up.md`

**Goal:** Close out ENH-0001 by adding watchOS CLGeocoder parity (Option B), a one-time v1.6 re-detect prompt for legacy users whose `locationSource` UserDefaults key was never written (i.e. setup completed pre-ENH-0001), and two structural cleanups (dead repo-root `Views/` directory deletion + watch view rename for filename disambiguation).

**Background:** ENH-0001 A+B shipped during v1.5.0 across macOS first-launch, iOS first-launch, and macOS/iOS Settings re-detect. The watchOS path implemented Option A only, and legacy v1.5.0 users never had their stored timezone migrated to the authoritative value. This epic delivers parity and migration.

---

### US-0070 — Finish ENH-0001 across watchOS + Legacy Migration + Structural Cleanup

**Priority:** Medium
**Effort:** S (½ day)
**Description:** Extend the CLGeocoder refinement to watchOS, present a one-time re-detect alert to legacy users on first launch of v1.6, and clean up the dead `Views/` directory + watch view filename ambiguity. Also documents the new project-structure convention in `CLAUDE.md`.

**Acceptance Criteria:**

- AC-0349: watchOS `IqamahWatchApp.locationManager(_:didUpdateLocations:)` invokes `CLGeocoder().reverseGeocodeLocation(...)` after saving raw GPS coordinates; on success writes `placemark.locality` to `SettingsManager.gpsLocality` and `placemark.timeZone?.identifier` to `SettingsManager.gpsTimezone`. CLGeocoder is short-circuited when the cached coordinate is within 5 km of the new fix and `gpsLocality` is non-empty (mirrors macOS).
- AC-0350: On CLGeocoder failure or no network, watchOS retains the Option-A values (raw coords + `TimeZone.current`). Failure is logged with the `[ENH-0001]` tag. No UI degradation.
- AC-0351: First launch of v1.6 on a device with `hasCompletedSetup && locationSource UserDefaults key absent` presents the re-detect `.alert()` exactly once on macOS and on iOS. Watch app does not present a prompt.
- AC-0352: Either alert action sets `SettingsManager.didShowGPSReDetectPromptV16 = true`. "Keep current" also sets `locationSource = "manual"`. The alert never re-presents on subsequent launches.
- AC-0353: `docs/ENHANCEMENTS.md` ENH-0001 entry is updated to ✅ Implemented (2026-05-21) with PR references and a surface-by-surface table.
- AC-0354: Repo-root `Views/` directory no longer exists; `LocationSetupView`, `CalculationMethodView`, and `SplashScreenView` exist only in their target-specific locations. Both `iqamah` and `iqamah-iOS` schemes build clean.
- AC-0355: `IqamahWatch/WatchLocationSetupView.swift` exists; the struct is renamed to `WatchLocationSetupView`; the pbxproj path is updated; `IqamahWatchApp.swift` references the new type. `IqamahWatch` scheme builds clean.
- AC-0356: `CLAUDE.md` contains a "Project Structure Conventions" section explaining that filenames recur across targets and pbxproj is authoritative for target membership; also documents the consolidated PrayerActivityAttributes single-source-of-truth pattern.

---

**EPIC-0016 Summary:**

| Story | Surfaces | Effort | AC count |
|---|---|---|---|
| US-0070 — Finish ENH-0001 | watchOS, macOS, iOS, repo hygiene | S | 8 |

**Total:** 8 acceptance criteria (AC-0349 – AC-0356), mapped 1:1 to TC-0036 – TC-0043.
**Estimated effort:** ½ developer-day.

---

## EPIC-0017 — Fasting Mode (ENH-0002)

**Status:** ✅ Done
**Version Target:** v1.6
**Cross-references:** ENH-0002 in `docs/ENHANCEMENTS.md`; spec at `docs/superpowers/specs/2026-05-21-fasting-mode-design.md`; plan at `docs/superpowers/plans/2026-05-21-fasting-mode.md`

**Goal:** Generalize Ramadan Mode into a year-round Fasting Mode covering auto-Ramadan + 7 Nawafil triggers with method-gated visibility, dedicated banner + relabel display across all surfaces, configurable Suhoor/Iftar/day-before notifications, and a new Ja'fari calculation method.

---

### US-0071 — FastingModeEngine + settings schema (IqamahCore foundation) ✅ Done

**Acceptance Criteria:**
- [x] AC-0357: FastingModeSettings struct with 16 default-valued fields; Codable round-trip preserves all; legacy JSON missing fields decodes with defaults
- [x] AC-0358: FastingModeEngine.evaluate is pure-functional and returns FastingDayState
- [x] AC-0359: autoRamadan + weeklySchedule triggers fire correctly
- [x] AC-0360: ayyamAlBeed + sixDaysShawwal triggers
- [x] AC-0361: dayOfArafah + firstNineDhulHijjah with Arafah priority on day 9
- [x] AC-0362: muharramFast tradition-adaptive (Sunni 9+10, Shia 9 only)
- [x] AC-0363: midShaban + mabath suppressed in engine when !isShiaMethod
- [x] AC-0364: Prohibition filter (Eid×2 + Tashriq×3) always wins over triggers

### US-0072 — UI Surfaces (banner + relabel) ✅ Done

**Acceptance Criteria:**
- [x] AC-0365: FastingLabelFormatter relabels Fajr↔Suhoor + Maghrib↔Iftar within 2h window with appropriate glyph
- [x] AC-0366: FastingBanner active-state rendering (Ramadan vs Nawafil tinting)
- [x] AC-0367: FastingBanner prohibition rendering
- [x] AC-0368: macOS menu bar + popover wiring
- [x] AC-0369: iOS hero card + row relabel + watchOS prayer tab relabel
- [x] AC-0370: Live Activity ContentState backward-compatible with v1.5

### US-0073 — Settings UI + tradition-aware gating ✅ Done

**Acceptance Criteria:**
- [x] AC-0371: Master toggle hides sub-controls when off
- [x] AC-0372: Muharram label adaptation + midShaban/mabath visibility driven by isShiaMethod
- [x] AC-0373: Friday-alone + Saturday-alone warnings
- [x] AC-0374: Toggle state persists across method changes
- [x] AC-0375: watchOS Settings shows master toggle + "Configure on iPhone/Mac" hint only

### US-0074 — Notifications + scheduling ✅ Done

**Acceptance Criteria:**
- [x] AC-0376: Suhoor + Iftar reminders with independent lead times (5–120 min)
- [x] AC-0377: Day-before reminder fires for Ramadan day 1 and Nawafil days, skipped for Ramadan days 2–30
- [x] AC-0378: 7-day rolling window with 500ms debounce
- [x] AC-0379: All reminders suppressed for hard-prohibited days
- [x] AC-0380: Permission-denied state shows deep link (iOS + macOS)

### US-0075 — Ja'fari calculation method ✅ Done

**Acceptance Criteria:**
- [x] AC-0381: .jafari case with Fajr 16°, Isha 14°, Maghrib 4° below horizon
- [x] AC-0382: isShiaMethod returns true for .tehran/.jafari, false otherwise; picker includes Ja'fari row

---

**EPIC-0017 Summary:**

| Story | Surfaces | Effort | AC count |
|---|---|---|---|
| US-0071 — Engine + settings | IqamahCore | M | 8 |
| US-0072 — UI surfaces | All | M | 6 |
| US-0073 — Settings UI | iOS+macOS+watchOS | M | 5 |
| US-0074 — Notifications | All | M | 5 |
| US-0075 — Ja'fari method | IqamahCore + UI | S | 2 |

**Total:** 26 acceptance criteria (AC-0357 – AC-0382), mapped 1:1 to TC-0044 – TC-0072 (plus TC-0073 for multi-platform smoke).
**Estimated effort:** 2–3 developer-weeks.

**Last Updated:** 2026-05-23 (EPIC-0017 closed — Fasting Mode shipped: 5 user stories, 26 ACs, Ja'fari method, 7-day debounced notification window on macOS/iOS/watchOS)

---

## EPIC-0018 — visionOS Native UI (ENH-0021)

**Status:** 🟡 Path 1 (iPad compat) implemented and simulator-verified. Path 2 (native spatial surfaces) is **scaffold only: it does not compile** (corrected 2026-11-28, BUG-0074).
- **Commit:** `36f3175`, #157, on develop, 2026-07-23.
- **Hardware:** no Vision Pro is available (decision 2026-11-27).
- **Version target:** v1.7 (deferred).

**Cross-references:**
- ENH-0021 in `docs/ENHANCEMENTS.md`.
- Design spec `docs/superpowers/specs/2026-07-20-enh-0021-visionos-design.md`; the full AC wording lives there.
- TC-0123–TC-0137 are **not** in `docs/TEST_CASES.md`. They exist only as the test-list header of `iqamahiOSUITests/IqamahvisionOSUITests.swift`.

**Correction (2026-11-28, Task 9c finding):**
- No scheme compiles `iqamah/iOS/visionOS/**`. `iqamah-iOS` is `SDKROOT = iphoneos`, so visionOS runs it as the iPad-compat binary.
- A standalone `swiftc -typecheck` against the xrsimulator SDK shows pre-existing errors:
  - `AdhanImmersiveView`: the RealityKit `ParticleEmitterComponent` API (`birthRate`, `lifeSpan`, `spreadingAngle`, `opacityOverLife`), and the async completion passed to `SpatialAdhanPlayer.play`;
  - `SpatialAdhanPlayer`: `AVAudioPlayerNode.NotificationToken`.
- Task 9c fixed the missing imports in `QiblaCalibrationState` and `QiblaVolumeView`. `NextPrayerOrnament`, `QiblaCalibrationState` and `QiblaVolumeView` now typecheck, but ship in no product.
- The earlier "11 pass / 4 skip" evidence came from the **iPad-compat** run of `IqamahvisionOSUITests`. It shows nothing about the Path-2 surfaces: the ornament, volume and immersive tests are among the skips or check the compat binary.

**Goal:** Run Iqamah on Apple Vision Pro, first via iPad compatibility mode (Path 1), then with native spatial surfaces (Path 2): a persistent ornament, a 3D Qibla volume with ARKit calibration, and an immersive Adhan space with spatial audio.

| Story | Scope | Priority | Effort | ACs | State |
|---|---|---|---|---|---|
| US-0076 — Path 1 visionOS compat | `UIRequiresFullScreen = NO`; iOS binary runs in a floating window | High | XS | AC-0383–0387 | AC-0383 ✅; AC-0384–0386 verified on visionOS 26.5 sim (2026-07-23); AC-0387 (enable visionOS in App Store Connect) pending next submission |
| US-0077 — Ornament + Fasting parity | Bottom ornament: next prayer, countdown, Hijri date; Suhoor/Iftar relabel | High | S | AC-0388–0391 | Source only (`NextPrayerOrnament`): typechecks, but no scheme compiles it, so it is **not** in any product and not sim-verified (BUG-0074) |
| US-0078 — Spatial Qibla volume | Volumetric window, 3D arrow, ARKit North calibration, bearing label, GPS-unavailable fallback | High | L | AC-0392–0397 | Source only (`QiblaVolumeView`, `QiblaCalibrationState`): typechecks after the 9c import fixes; not compiled into any product (BUG-0074). Calibration accuracy is not verifiable in the simulator anyway (synthetic anchors) |
| US-0079 — Immersive Adhan space | "Open in Space" from the Adhan banner; mixed-mode ImmersiveSpace; spatial audio source; auto-dismiss after 30 s; Digital Crown exit | Medium | M | AC-0398–0403 | Source only (`AdhanImmersiveView`, `SpatialAdhanPlayer`). It **does not compile**: RealityKit particle API, async completion and `AVAudioPlayerNode.NotificationToken` (BUG-0074). Spatial audio and ≥90 fps are hardware-gated |
| US-0080 — Hilal Watch sizing + Liquid Glass | 900×700 Hilal Watch window; `.glassBackgroundEffect()` / `.glassEffect()` chrome | Low | XS | AC-0404–0407 | Compat-binary parts sim-verified; any visionOS-only branch is unbuilt (BUG-0074) |

**Total:** 5 stories, 25 acceptance criteria (AC-0383–AC-0407).

**Known limitations:**
- ARKit calibration accuracy, spatial-audio localisation and frame rate (AC-0394, AC-0400, AC-0401) can only be confirmed on Vision Pro hardware. They do not block release.
- Before any of that matters, Path 2 needs:
  - a visionOS target or scheme that compiles `iqamah/iOS/visionOS/**`;
  - fixes for the compile errors in BUG-0074.
- Since EPIC-0019, the iPad-compat window (1280×720) resolves to the two-panel `sideBySide` layout. This has not been viewed on the Vision Pro simulator (AC-0436).

**Last Updated:** 2026-11-28 (Path-2 claims corrected; BUG-0074)

---

## EPIC-0019 — Localisation, latest-SDK support and adaptive layout (ENH-0019)

**Status:** 🟡 In progress / partially done (2026-11-28). The SDK, identity, localisation-plumbing, two-panel layout, pipeline and Arabic pilot stories are implemented on branch `feat/enh-0028-0029-test-coverage`. That branch is **not pushed** (81 commits ahead of origin before Task 18). Translation waves W1–W4 are **not started**: they were deferred by ruling R5 pending owner decisions (`docs/i18n/OWNER_DECISIONS.md`).
**Version Target:** v1.7 (deferred)
**Cross-references:**
- ENH-0019 in `docs/ENHANCEMENTS.md`.
- Supersedes US-0016 (and ENH-0019's Phase 1/Phase 2 split).
- Re-plans EPIC-0015 US-0066–US-0069, which keep their IDs and ACs under EPIC-0015.
- Corrects EPIC-0018's visionOS Path-2 claims (BUG-0074).
- Spec: `docs/superpowers/specs/2026-11-27-enh-0019-i18n-and-xcuitest-design.md` (v2 + addenda).
- Plan: `docs/superpowers/plans/2026-11-27-i18n-sdk-duo-xcuitest.md`.
- Evidence:
  - SDK and date work: `docs/SDK_COMPAT_RESULTS.md`, `docs/i18n/date-format-audit.md`.
  - Duo and the Arabic pilot: `docs/i18n/duo-audit.md`, `docs/i18n/ar-pilot/FINDINGS.md`, `docs/i18n/ar-pilot/TRANSLATION_NOTES.md`.
  - UI tests: `docs/i18n/xcuitest-traceability.md`.
- Tests: TC-0139–TC-0153.
- Bugs: BUG-0072–BUG-0085.

**Goal:**
- Build on the latest SDKs and test xOS 26.x without raising the minimum OS (iOS 17 / macOS 14 / watchOS 10).
- Make prayer identity independent of display text.
- Make every user-visible string localisable across six targets, with an iCloud-synced language setting.
- Give iPad, iPad mini and the iPhone Duo inner screen a two-panel layout.
- Prove a Claude-only translation pipeline (glossary, translation, an independent review by a different model, mechanical gates) on Arabic.
- Make the UI tests locale-independent.

**Checkbox rule:** `[x]` = done **and** verified by a recorded run (task report or ledger). Items that were built but never run are left `[ ]` with a note.

| Story | Scope | Priority | Effort | ACs | State |
|---|---|---|---|---|---|
| US-0081 — SDK / 26.x support + watch project regression fix | Phase A (spec §6.6) | High | M | AC-0408–AC-0414 | 🟡 Built and green on Xcode 27.2 (27.2 runtimes only). No 26.x/18/17 runtime is installed; CI changes have not run |
| US-0082 — Prayer identity and notification migration | Step 0 (§6.2, §6.3) | High | M | AC-0415–AC-0420 | ✅ Done (unit-verified) |
| US-0083 — Localisation plumbing | Step 0 (§6.1) | High | L | AC-0421–AC-0429 | 🟡 Done except the macOS restart prompt, which has no runtime check |
| US-0084 — Adaptive two-panel layout + iPhone Duo | §6.7 | High | M | AC-0430–AC-0437 | 🟡 iPad / iPad mini / Duo outer verified; Duo inner, half-open, widgets on Duo and visionOS compat **unverified** |
| US-0085 — Translation pipeline, glossary and gates | §6.4 | High | M | AC-0438–AC-0441 | 🟡 Gates pass locally; the CI job has not run (no push) |
| US-0086 — Arabic pilot (Beta) | §6.4, §7 step 4 | High | L | AC-0442–AC-0448 | 🟡 On the branch as **Beta**, every string `needs_review`. iPhone/iPad verified; macOS, watch UI, widgets, Live Activity and Duo inner unchecked. No native review |
| US-0087 — Translation waves W1–W4 | §4, §7 step 5 | Medium | XL | AC-0449–AC-0452 | 🟡 **Translated, independently reviewed and gated 2026-11-29** (29 languages, all Beta, no native review); see `docs/i18n/WAVE_RESULTS.md` |
| US-0088 — Locale-aware UI test harness | §6.5 | High | M | AC-0453–AC-0459 | 🟡 iOS / watch verified; macOS UI runner and hosted nightly unverified |
| *(EPIC-0015)* US-0066–US-0069 — XCUITest suites + nightly gate | §6.5, re-planned here | Medium | L | AC-0317–AC-0348 | 🟡 Implemented in Task 17 (TC-0091–TC-0122); see the EPIC-0015 status |

---

### US-0081 (EPIC-0019): As a maintainer, I want every target to build and test on the latest SDKs and on 26.x with the minimum OS unchanged, so that the app keeps shipping on current Xcode without dropping older devices.

**Priority:** High · **Estimate:** M · **Status:** 🟡 Partially verified
**Evidence:** Task 1 (`175e0d9`, `754dcae`), Task 2 (`6abc46e..43c0724`), Task 3 (`43c0724..f59007b`), Task 4 (`docs/SDK_COMPAT_RESULTS.md`), BUG-0080, BUG-0081.

**Acceptance Criteria:**
- [x] AC-0408: Every scheme builds on Xcode 27.2 SDKs with `CODE_SIGNING_ALLOWED=NO`: iqamah (macOS), iqamah-iOS, IqamahWatch (with IqamahWatchWidget), IqamahWidget, IqamahWidgetMac, IqamahLiveActivity, and iqamah-iOS on the Vision Pro simulator (iPad-compat variant). *(Task 2; the visionOS Path-2 sources are not in any scheme, see BUG-0074.)*
- [x] AC-0409: The `IqamahWatch` target's Sources phase again contains the five files that commit `3839704` removed. IqamahWatch links (`_main`), and `IqamahWatchTests` run. *(`175e0d9`; BUG-0080)*
- [x] AC-0410: The deployment targets of `iqamahIOSTests` and `IqamahvisionOSUITests` are lowered to iOS 17.0. `IqamahvisionOSUITests` has `XROS_DEPLOYMENT_TARGET = 1.0` and no `MACOSX_DEPLOYMENT_TARGET`. No 26.5 target remains.
- [x] AC-0411: Minimum OS is unchanged (iOS 17 / macOS 14 / watchOS 10). The five dead `@available(iOS 16.2)` checks and the dead `#available(macOS 13)` check are removed. `Packages/IqamahCore/Package.swift` declares `.watchOS(.v10)` and `.visionOS(.v1)`.
- [ ] AC-0412: CI runs on a named runner (`macos-15`) with a matrix of Xcode 26 (gating) and latest-stable (`continue-on-error`). *(Committed locally; **never run on GitHub**: nothing was pushed (ruling R2).)*
- [ ] AC-0413: Unit, UI and snapshot suites are run on **26.x** and latest simulators, with results recorded. *(Only the installed 27.2 runtimes were run, and they passed: `docs/SDK_COMPAT_RESULTS.md`. No 26.x/18/17 runtime is installed. A download needs owner approval and disk space (ruling R3).)*
- [x] AC-0414: `scripts/smoke-test.sh` matches the installed simulator names (`^iPhone 17$`, `^Apple Watch Series (11|12) \(46mm\)$`, `^iPad Pro 11`, `^iPad mini`). It exits non-zero when a simulator is missing or zero platforms ran. *(`aa3bb50`, `3fe3a55`, `47217e6`; BUG-0081)*

### US-0082 (EPIC-0019): As a user, I want my notifications and settings to keep working when the display language changes, so that a translation can never break prayer logic or create duplicate alerts.

**Priority:** High · **Estimate:** M · **Status:** ✅ Done (unit-verified)
**Evidence:** Task 5 (`a0b25c3..a8985cf`), Task 6 (`a8985cf..64bd038`), Task 7 (`64bd038..e04119b`). Tests: TC-0147, TC-0148.

**Acceptance Criteria:**
- [x] AC-0415: `PrayerID` (IqamahCore; the six daily prayers plus the Tahajjud/Duha IDs) is the only identity that logic, notification identifiers and Live Activity state use. Display names are never compared. *(PrayerIDTests)*
- [x] AC-0416: Notification identifiers are built from `PrayerID.rawValue` and keep the platform prefixes: iOS `prayer.<id>.<date>`, watch `watch.prayer.…`, macOS `macos.prayer.…`. *(NotificationIdentifierTests)*
- [x] AC-0417: On the first launch of the new version, iOS and watch remove pending legacy `prayer.<EnglishName>.<date>` requests and reschedule once, under `didMigratePrayerIDs`. There are no duplicates or orphans, and the flag stays unset when authorization is denied. On the watch, users with hilal off get no new permission prompt. *(NotificationMigrationTests, WatchNotificationMigrationTests)*
- [x] AC-0418: Persisted dictionaries and KVS keys (`prayerAdjustments`, `prayerAdhaanIds`, `mutedPrayers`, `enabledPrayers`) stay keyed by the legacy English name via `PrayerID.storageKey`, for cross-version iCloud compatibility. *(SettingsLegacyBlobTests. Separate pre-existing defect: BUG-0073.)*
- [x] AC-0419: Every `DateFormatter` / `dateFormat` site is classified as display or machine. Machine keys pin `en_US_POSIX` and the Gregorian calendar. The table is checked in at `docs/i18n/date-format-audit.md`. *(MachineDateFormatTests)*
- [x] AC-0420: Live Activity `ContentState` gains an optional `nextPrayerID`, and pre-change state still decodes. *(LiveActivityStateTests)*

### US-0083 (EPIC-0019): As a user, I want to choose the app language (or follow the system) and have it apply on every device and extension, so that the whole app speaks my language.

**Priority:** High · **Estimate:** L · **Status:** 🟡 Done except AC-0427
**Evidence:** Task 8 (`e04119b..69d5ba4`), Task 9a–9d (`69d5ba4..bde5f41`), Task 10 (`bde5f41..6ffbccd`), Task 11 (`6ffbccd..1370ae5`), Task 15e (`a170c1f`). Tests: TC-0143–TC-0146.

**Acceptance Criteria:**
- [x] AC-0421: One `L10n` helper in IqamahCore resolves strings for every target through the `<language>.lproj` sub-bundle. Unsupported languages and missing keys fall back to English. RTL is detected for `ar`, `ur`, `fa` and `ps`, including region/script suffixes. *(L10nTests)*
- [x] AC-0422: `AppLocale` builds the selected language plus the system region, the system numbering-system override (otherwise the CLDR default) and the app's 24-hour setting. Calendar, first weekday and measurement overrides are carried over. A bare `Locale(identifier: "ar")` is never used. *(AppLocaleTests)*
- [x] AC-0423: `appLanguage` (`"system"` or a shipped code) persists locally and syncs via iCloud KVS. A received code is validated against `L10n.coreBundle`. An unsupported code falls back to system and shows a one-line notice. No KVS write happens when the value is unchanged. *(AppLanguageSyncTests)*
- [x] AC-0424: String catalogs exist for six targets: IqamahCore, the app, IqamahWidget, IqamahLiveActivity, IqamahWatch and IqamahWatchWidget. User-visible strings route through them, and every entry has a comment and an English value. *(AppCatalogTests, CatalogExtractionTests. Residual literals left by decision in Task 9b/9d include the coordinate format, `AutoDetectMoveCheck.distanceKmString` and city names.)*
- [x] AC-0425: Settings → Language lists endonyms. A **Beta** badge is driven by the checked-in `nativeReviewed` set, which is empty; English is the source and is never Beta. A "Report a translation issue" `mailto:` carries the language, the app version and the string key. *(LanguagePickerModelTests, LanguagePickerProductionTests; screenshot `docs/i18n/ar-pilot/iphone17-settings.png`)*
- [x] AC-0426: A language change reschedules notifications immediately and applies to the UI at the next launch. *(LanguageChangeRescheduleTests)*
- [ ] AC-0427: macOS shows a "restart to apply" prompt and the status item/menu follow the new language after relaunch. *(Built; **not verified at runtime**: the macOS UI runner hangs on the development machine.)*
- [x] AC-0428: The watch receives `appLanguage` over WCSession, writes it to its own App Group for the watch widget, and reschedules its notifications on change (guarded: no prompt for users with no prayer notifications). *(WatchSessionManagerTests, WatchNotificationMigrationTests; Task 11 review clean.)*
  - On a language change, the phone and watch also call `WidgetCenter.reloadAllTimelines()`, and running Live Activities update via `startOrUpdateActivity` (Task 10/11).
  - That widget/Live Activity refresh is wired, but **not runtime-checked**: see AC-0447.
- [x] AC-0429: `"system"` resolves through **one** effective-language resolver (`L10n.effectiveLanguage`, the shipped localization that best matches the OS preferences) for strings, dates, times, Hijri month names and plurals. Users whose effective language is English get byte-identical output. *(EffectiveLanguageTests; `a170c1f`)*

### US-0084 (EPIC-0019): As an iPad, iPad mini or iPhone Duo user, I want prayer times and the Now/Qibla panel side by side or stacked when my screen is large, so that the space is used well in every posture.

**Priority:** High · **Estimate:** M · **Status:** 🟡 Partially verified
**Evidence:** Task 13 (`3fe3a55..9958650`), `docs/i18n/duo-audit.md`, spec §6.7 addendum (2026-11-28). Tests: TC-0139–TC-0142.

**Acceptance Criteria:**
- [x] AC-0430: `PanelArrangement.resolve(size:previous:)` follows three rules, with a 5% multiplicative hysteresis that favours the previous arrangement:
  - width < 600 gives `single`;
  - width ≥ 640, height ≥ 560 and width ≥ 1.1 × height gives `sideBySide`;
  - otherwise height ≥ 560 gives `stacked`, and anything else gives `single`.

  *(PanelArrangementTests, 11 table rows plus the boundaries)*
- [x] AC-0431: iPad and iPad mini show two panels: stacked in portrait and side by side in landscape. Panel 1 holds Today, Tomorrow and Sunnah; Panel 2 is `NowAndDirectionPanel` (hero card, bearing and compass). *(testIPadMiniPortraitStacksPanels, testIPadLandscapeSideBySide on iPad mini and iPad Pro 11 (M5))*
- [x] AC-0432: Only Today's table marks NEXT; the Tomorrow table never does. *(NextHighlightGatingTests, assertExactlyOneNextBadge; `9958650`)*
- [x] AC-0433: Ordinary iPhones stay portrait-only. A phone window whose shorter side is ≥ 600 pt may rotate, and iPad keeps every orientation. *(OrientationPolicyTests, testOrdinaryIPhoneStaysPortrait)*
- [x] AC-0434: The Duo outer screen (closed) keeps today's single-column phone layout. *(testDuoOuterScreenSingle, testDuoHalfOpenArrangementMatchesLitScreen with the outer screen lit)*
- [x] AC-0435: The Duo inner screen (open flat) shows two panels with no black bars and rotates; half-open uses the stacked arrangement when the lit screen is large enough. *(Verified 2026-11-29 with posture control: `testDuoInnerScreenTwoPanels` passes (inner open 951×669 side by side, 669×951 stacked), `testDuoHalfOpenArrangementMatchesLitScreen` passes closed, open and half-open at 130°. Caveat: `XCUIDevice.orientation` does not rotate the Duo simulator, so the in-test rotation step is conditional; rotation itself was confirmed with the simulator's rotate control.)*
- [ ] AC-0436: Widget and Live Activity are checked on both Duo screens, and the visionOS iPad-compat window is viewed in the two-panel layout. *(Partly done 2026-11-29. **Live Activity: verified** on the Duo outer and inner lock screens, and the **Dynamic Island** (compact and expanded) on iPhone 17. The island check found two defects, fixed in `IqamahLiveActivity/PrayerLiveActivityView.swift`: the compact timer was cut to `2:11…` and the expanded timer wrapped to two lines whenever an hour or more remained. The Live Activity needs `-liveActivityEnabled YES` (off by default); a stale activity from an older build hides the island until the app is uninstalled and reinstalled. **Widgets (Home Screen on the Duo; Lock Screen circular/rectangular on iPhone 17): they add from the gallery and render, but only the no-data placeholder.** Unsigned simulator builds carry no app-group entitlement (`codesign -d --entitlements` shows an empty dict), so the widget cannot read the seeded city; a real-data render needs a signed build. The Duo has a camera pill, not a Dynamic Island, so the island check does not apply there. Still unchecked: the widgets with real data and the visionOS window.)*
- [x] AC-0437: In RTL the panel order mirrors, but the compass stays left-to-right, so N/E/S/W and the Ka'bah bearing do not flip. *(F0 fixed in `2f0b379`; `docs/i18n/ar-pilot/ipadmini-*.png`. The iPhone `.rotationEffect` placement is still open: BUG-0078.)*

### US-0085 (EPIC-0019): As a maintainer, I want a repeatable translation pipeline with mechanical gates, so that adding a language is mechanical and errors are caught without native speakers.

**Priority:** High · **Estimate:** M · **Status:** 🟡 Gates pass locally; the CI job has not run
**Evidence:** Task 14 (`9958650..312f375`). Tests: TC-0149.

**Acceptance Criteria:**
- [x] AC-0438: The following are checked in: the glossary (`docs/i18n/glossary.md` + `glossary.json`), the CLDR plural table (`cldr-plurals.json`), the untranslatable allowlist (`untranslatable.json`) and the plural exemptions (`plural-exempt.json`). *(Concern: `cldr-plurals.json` was written from memory; verify fr/es/it/pt `many` and bs `few` before those waves.)*
- [x] AC-0439: `scripts/check_catalogs.py` gates all six catalogs on:
  - every key present for every shipped language;
  - placeholders identical, including positional ones;
  - the CLDR plural categories, and plural-needed rules;
  - no empty or untranslated values;
  - glossary terms;
  - the script/charset.

  *(scripts/tests/test_check_catalogs.py, CatalogGateTests; exit 0 on 2026-11-28)*
- [x] AC-0440: `NEEDS_REVIEW.<lang>.md` is generated from the `.xcstrings` `state` and never hand-edited. *(scripts/gen_needs_review.py, test_gen_needs_review.py; `docs/i18n/NEEDS_REVIEW.ar.md`)*
- [ ] AC-0441: The CI `Catalog gates` job runs the script tests and the gates on every PR. *(Committed in `d17805c` / `2bfb132`; **not run on GitHub**: no push.)*

### US-0086 (EPIC-0019): As an Arabic-speaking user, I want the app in Arabic with correct RTL, digits, dates and Hijri months, labelled Beta until a native review, so that I can use it in my language and know its status.

**Priority:** High · **Estimate:** L · **Status:** 🟡 On the branch as Beta; partially verified
**Evidence:** Task 15a–15e (commits `c239742..d125523`), `docs/i18n/ar-pilot/FINDINGS.md` (F0–F8), `docs/i18n/ar-pilot/TRANSLATION_NOTES.md`. Tests: TC-0150–TC-0152.

**Acceptance Criteria:**
- [x] AC-0442: `ar` translations exist for all six catalogs (IqamahCore 55, app 302, watch 50, widget and Live Activity entries), every entry in state `needs_review`. `ar` is in `knownRegions`, so every product ships `ar.lproj`. *(`6db4d03`, `694e68f`, `da3f403`, `5021c9d`, `7179c7b`)*
- [x] AC-0443: An independent review by a **different model**, given only source and translation, found 5 must-fix and ~34 other items. All 5 must-fix and all 24 should-improve items were applied, with the outcomes recorded in `TRANSLATION_NOTES.md`. *(Task 15b/15c; `bc66633`, `b8884f7`, `2740c27`)*
- [x] AC-0444: The Arabic catalogs pass every gate, including six CLDR plural forms where needed. *(`check_catalogs.py` exit 0)*
- [x] AC-0445: Under `ar` on iPhone 17 and iPad mini:
  - strings render in Arabic;
  - prayer rows, panels and the tab bar mirror;
  - dates, times and Hijri months are Arabic (F2/F3 fixed);
  - VoiceOver plurals and list separators are correct (F1/F5);
  - the compass does not mirror (F0).

  This holds for an explicit in-app choice. For a system-Arabic device (System Language), only the Arabic date headers are UI-tested (`testSystemLanguageArabicDeviceDateHeadersAreArabic`). Strings, plurals and dates on that path are unit-tested in EffectiveLanguageTests. *(TC-0150, TC-0146; screenshots in `docs/i18n/ar-pilot/`)*
- [x] AC-0446: Arabic is labelled **Beta** in the picker (`nativeReviewed` is empty, ruling R4).
- [ ] AC-0447: RTL and truncation are checked in the macOS window, popover and status item, the watch UI, widgets, the Live Activity, the Duo inner screen and the visionOS ornament. *(Not checked at runtime. The watch passes `testArabicLaunchShowsArabicAndMirrors`, TC-0151, but its header/layout was not reviewed visually. macOS has never run (TC-0152). Live Activity issues are known: BUG-0077.)*
- [ ] AC-0448: A native-speaker review is recorded, and Arabic drops the Beta label. *(No native reviewer is available: owner decision.)*

### US-0087 (EPIC-0019): As a user of another major Muslim-community language, I want the app in my language, so that I am not limited to English or Arabic.

**Priority:** Medium · **Estimate:** XL (about 2 large agent runs per language) · **Status:** 🔴 **Not started — deferred** (ruling R5, 2026-11-28)
**Why deferred:** The Arabic pilot proved the pipeline: translate, review independently with a different model, run the gates, then UI smoke. But each extra language adds more unreviewed text that system-language users get automatically, because iOS selects a bundled `.lproj` regardless of the Beta badge. Waves wait for the owner decisions in `docs/i18n/OWNER_DECISIONS.md`:
- Beta visibility for system-language users (F7);
- the brand (Iqamah vs إقامة);
- per-language cost.

**Acceptance Criteria:**
- [ ] AC-0449: Wave 1 (`ur`, `id`, `tr`, `fr`, `bn`, `fa`, `ms`) is translated, independently reviewed by a different model, gated, and smoke-tested per locale in the UI, then ships Beta-labelled. Open `needs_review` items are listed in the release notes.
- [ ] AC-0450: Wave 2 (`hi`, `ru`, `de`, `es`, `pt-BR`, `zh-Hans`, `sw`, `ha`) follows the same pipeline.
- [ ] AC-0451: The low-resource languages of Waves 3–4 (`ps`, `so`, `ha`, `uz`, `kk`, `az`, `sq`, `bs`, `ml`, plus the rest of W3/W4) stay held. They start only once the language spike and the first real "Report a translation issue" feedback justify them.
- [ ] AC-0452: Each wave adds a per-wave untranslated-English allowlist for Latin-script cognates (fr/de), so the script gate stays strict without false failures.

### US-0088 (EPIC-0019): As a maintainer, I want UI tests that query identifiers and run in any locale, so that the EPIC-0015 suites pass in English and in RTL/pilot languages.

**Priority:** High · **Estimate:** M · **Status:** 🟡 iOS / watch verified; macOS and hosted runs unverified
**Evidence:** Task 12 (`1370ae5..3fe3a55`), Task 17 (`d125523..2eaec86`), `docs/i18n/xcuitest-traceability.md`. Re-plans EPIC-0015 US-0066–US-0069 (TC-0091–TC-0122). Tests: TC-0153.

**Acceptance Criteria:**
- [x] AC-0453: Every UI query uses an accessibility identifier keyed on `PrayerID.storageKey` (e.g. `prayerRow-Fajr`, `adhaanPill-Fajr`, `nextBadge`, menu identifiers) or an element type, never visible text. The one exception is the Toronto city-data check.
- [x] AC-0454: `Tests/Shared/UILaunch.swift` builds the locale launch arguments: `--uitesting`, `--uilanguage=<code>`, `-AppleLanguages (<code>)`, forced RTL and pseudo-localisation. The app honours `--uilanguage` in memory only, and only under `--uitesting`. *(UILaunchTests; Core LaunchLanguage tests)*
- [x] AC-0455: `testPrayerRowMirrorsUnderForcedRTL` passes on iOS and watchOS.
- [ ] AC-0456: The macOS UI suite (US-0066, including its RTL and `ar` tests) runs at runtime. *(**Never run**: the runner hangs locally. It passed build-for-testing only.)*
- [x] AC-0457: `scripts/check_workflow_properties.py` proves the nightly's static properties: en + ar steps in every UI job, `set -o pipefail` before the first pipe, real `-only-testing` selectors, skipped testables enabled before they run, the summary naming each job's result, and the `needs` chain with `fail-fast: false`. *(102 script tests OK)*
- [ ] AC-0458: A hosted nightly run is green, and the forced-failure summary is checked (TC-0120). *(Not run: no push.)*
- [x] AC-0459: The `iqamahiOSUITests` Sources phase contains its test files, so the target actually executes tests. Before this fix 0 tests ran (BUG-0083).

---

**EPIC-0019 Summary Statistics (2026-11-28):**

| Story | ACs | Checked | Unchecked |
|---|---|---|---|
| US-0081 | 7 | 5 | 2 (AC-0412, AC-0413) |
| US-0082 | 6 | 6 | 0 |
| US-0083 | 9 | 8 | 1 (AC-0427) |
| US-0084 | 8 | 6 | 2 (AC-0435, AC-0436) |
| US-0085 | 4 | 3 | 1 (AC-0441) |
| US-0086 | 7 | 5 | 2 (AC-0447, AC-0448) |
| US-0087 | 4 | 0 | 4 (not started) |
| US-0088 | 7 | 5 | 2 (AC-0456, AC-0458) |
| **Total** | **52 (AC-0408–AC-0459)** | **38** | **14** |

**Known open items:**
1. **Unpushed branch.** No hosted CI or nightly run has verified the workflow changes (AC-0412, AC-0441, AC-0458).
2. **Runtime gaps** (BUG-0082):
   - no 26.x/18/17 runtimes;
   - the macOS UI runner hangs locally;
   - the Duo inner screen and half-open posture have not run;
   - visionOS compat in the two-panel layout has not been viewed.
3. **visionOS Path-2 sources do not compile** (BUG-0074). EPIC-0018's Path-2 claims were corrected.
4. **UI-test time budgets** (BUG-0072) await an owner decision.
5. **Translation waves** (US-0087) await owner decisions: F7 Beta visibility, the brand, cost.
6. **Pre-existing defects found during the work:**
   - BUG-0073: prayer adjustments are lost after an iCloud apply;
   - BUG-0075: the Toronto test seed does not match `cities.json`;
   - BUG-0076: English plurals;
   - BUG-0077: Live Activity Hijri text and times;
   - BUG-0078: Qibla rotation under RTL;
   - BUG-0084: the landscape heading orientation;
   - BUG-0085: the English Hijri day offset.
7. **Commit trailers.** 41 commits in `692590b..d125523` carry `Claude Opus 5.5` instead of `Claude Sonnet 5.5` (owner decision).

**Estimated effort remaining:**
- About 1–2 days: device/simulator verification and the BUG-0073/0074 fixes.
- US-0087 waves: about 2 large agent runs per language.

**Last Updated:** 2026-11-28 (EPIC-0019 created in Task 18)
