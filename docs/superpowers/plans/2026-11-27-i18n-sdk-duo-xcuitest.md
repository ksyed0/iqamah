# Latest SDK + iPhone Duo + Localisation (Arabic pilot → waves) + Locale-independent XCUITest — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build Iqamah on the latest SDKs (minimum OS unchanged), support iPhone Duo, and ship localisation (Arabic pilot, then waves, Beta-labelled) with locale-independent UI tests.

**Architecture:** A stable `PrayerID` separates identity from display (persisted keys stay as they are); one `L10n` helper in `IqamahCore` resolves strings and builds the locale for every target, driven by an iCloud-synced `appLanguage` setting (the watch gets it via WCSession). Translations come from a glossary-driven pipeline whose correctness is enforced by CI gates, because there are no native reviewers.

**Tech Stack:** Swift, SwiftUI/AppKit, `.xcstrings` catalogs, Swift Testing + XCTest/XCUITest, Python 3 (gate scripts), GitHub Actions, Xcode 26 + latest (27.2 locally).

**Spec:** `docs/superpowers/specs/2026-11-27-enh-0019-i18n-and-xcuitest-design.md` (v2, with the 2026-11-27 plan-review addendum at its end). Read it first; § numbers refer to it.

**Scope note:** four sub-projects in strict order (A → B → C/D); each phase leaves the app shippable. Split into separate plan files at the `## Phase` headings if preferred.

## Global Constraints

- Minimum OS stays **iOS 17 / macOS 14 / watchOS 10** (CLAUDE.md); any Liquid Glass use must be wrapped in `@available(iOS 26.0, macOS 26.0, *)`.
- `IqamahCore` is a Swift package (`defaultLocalization: "en"`, `.process("Resources")`); `PrayerActivityAttributes.swift` is one multi-target file — never duplicate it.
- Edit `project.pbxproj` only for target membership / deployment targets and verify membership by searching it (CLAUDE.md "Project Structure Conventions"). The pre-commit hook blocks pbxproj edits while Xcode is open.
- Bundle ID `com.fablesoft.iqamah`; App Group `group.com.fablesoft.iqamah`; the **watch does not share the group with the phone** (WCSession only).
- Language codes (exact): pilot `ar`; W1 `ur id tr fr bn fa ms`; W2 `hi ru de es pt-BR zh-Hans sw ha`; W3 `uz az kk ps so ta it nl`; W4 `ja ko zh-Hant sq bs ml`. RTL: `ar ur fa ps`.
- Every language is **Beta**-labelled in the picker until it is in the checked-in `nativeReviewed` set (initially empty); App Store listing wording is "Preview translation".
- **Persistence/KVS keys, accessibility identifiers and `UserDefaults` dictionaries stay keyed by the legacy English name (`PrayerID.storageKey`, e.g. "Fajr")**, so older builds on the same iCloud account keep working. Only notification identifiers use `PrayerID.rawValue`.
- Prayer logic must use `PrayerID`, never display strings.
- Local test runs use `CODE_SIGNING_ALLOWED=NO` (the provisioning profile excludes this machine).
- Pushing branches, downloading simulator runtimes and other outward actions need explicit user approval at execution time.
- New artefact IDs: consult `docs/ID_REGISTRY.md` and update it on assignment (the registry is stale — Task 18 corrects it first).

## Review Focus

Each line has its test in the owning task:

1. **Upgrade with pending notifications** (Task 7): iOS and watch must leave no duplicate or orphan identifiers after migration.
2. **Machine date keys under `ar` / `fa` / Buddhist-calendar regions** (Task 5): `dayKey` unchanged.
3. **iCloud language code this build can't render / echo loop** (Task 8): falls back to system with `languageFallbackNotice`, no write loop.
4. **Digits by region** (Task 8): `ar-MA`/`ur-PK` Latin; `fa-IR` extended Arabic-Indic; `ar` with `en_US` region keeps the system's Latin.
5. **Old settings blob and old Live Activity state** (Tasks 6, 11): pre-change `prayerAdjustments`/`mutedPrayers` blobs and a `ContentState` without `nextPrayerID` still decode.
6. **Catalog drift** (Task 14): missing key, placeholder mismatch, wrong plural set, English left in a non-English entry, wrong script.

---

## Phase A — Latest SDK and xOS 26.x (spec §6.6)

### Task 1: Fix the `IqamahWatch` link failure on Xcode 27.x

**Files:** `iqamah.xcodeproj/project.pbxproj` (IqamahWatch Sources phase); root cause recorded in `docs/LESSONS.md`.
**Note on simulator IDs:** the UDIDs in this plan were wiped by a CoreSimulator reset on 2026-11-27 and the devices recreated with new UDIDs (iPhone 17 `57093A00-4A83-41B5-973C-0B6A7925BB6A`, iPad mini (A20 Pro) `ACFD06D4-EEFF-4A95-A7FD-7844C5C1E46F`, iPhone Duo `C75D8EE4-91C8-4A3C-8B0F-F7AE6CA73DFC` on the `iOS-27-2-iPhone19-4` runtime, Apple Watch Series 12 46mm `C63C5698-C149-4D8F-9D90-67633D5100F7`); prefer device **names** in scripts.
**Produces:** `IqamahWatch` builds and `IqamahWatchTests` / `iqamahIOSTests` run on Xcode 27.2.

- [ ] **Step 1: Reproduce.** `xcodebuild build -project iqamah.xcodeproj -scheme IqamahWatch -destination 'id=DC7242F9-D4DB-45B2-8967-A280D3131CC9' CODE_SIGNING_ALLOWED=NO` → expect `Undefined symbols: _main`.
- [ ] **Step 2: Root cause (already diagnosed 2026-11-27).** Commit `3839704` ("wire WatchNotificationScheduler+WatchSessionManager into IqamahWatchTests") removed five files from the **`IqamahWatch` app target's Sources phase** (`WA000000000000000000002`): `IqamahWatchApp.swift` (the only `@main`), `WatchLocationSetupView.swift`, `PrayerTimesTab.swift`, `QiblaTab.swift`, `SettingsTab.swift` — so no `_main` is linked. It also dropped the `IqamahWatchTests` → `IqamahWatch` target dependency and blanked `TEST_HOST`/`BUNDLE_LOADER` (deliberate, per that commit message). This is a repo regression, **not** an Xcode 27 problem. Record it in `docs/LESSONS.md`.
- [ ] **Step 3: Fix.** Re-add the five `PBXBuildFile` entries (`WA…050`, `WA…011`–`WA…014`, each pointing at its existing `…R` file reference) and list them in the `IqamahWatch` Sources phase. Do this with Xcode closed (pre-commit hook / Xcode overwrites). Verified in a scratch copy: `IqamahWatch` then builds, and `iqamah-iOS` builds for the visionOS simulator.
- [ ] **Step 4: Verify.** Re-run Step 1 → `** BUILD SUCCEEDED **`; `xcodebuild test -scheme IqamahWatch -only-testing:IqamahWatchTests -destination 'id=DC7242F9-D4DB-45B2-8967-A280D3131CC9' CODE_SIGNING_ALLOWED=NO` → `** TEST SUCCEEDED **`; `xcodebuild test -scheme iqamah-iOS -only-testing:iqamahIOSTests -destination 'id=D2DD73EE-41DA-4A3C-B239-04E54BC32342' CODE_SIGNING_ALLOWED=NO` → `** TEST SUCCEEDED **`.
- [x] **Step 4b (done 2026-11-27; `IqamahWatchTests` 19/19 and `iqamahIOSTests` all pass): Fix test isolation (found 2026-11-27 after applying the Step 3 fix).** With the fix applied, `IqamahWatchTests` runs 18/19 and `iqamahIOSTests` 10/11. The two failures share one cause: `WatchNotificationSchedulerTests.noRequestsWithoutCity` and `PrayerActivityManagerTests.returnsNilWithoutCity` build `SettingsManager()` (backed by `UserDefaults.standard`) expecting "no city saved", but `SettingsManager.watchStub()` and other tests `saveCity(...)` into the same shared defaults. Fix applied: `SettingsManager` already had `init(userDefaults:)`, so the tests now use a unique `UserDefaults.isolated()` suite each (no production change). Remaining weakness: `iqamahIOSTests` `NotificationScheduler`/`PrayerActivityManager` paths still read `SettingsManager.shared` and `schedulesAtLeastOneRequest` asserts nothing — strengthen when `L10n`/`PrayerID` work touches those tests; both tests must pass in any order and when run alone and together.
- [ ] **Step 5: Commit** `fix(watch): link IqamahWatch on Xcode 27`.

### Task 2: Clean builds on the latest SDK; test-target minimums; dead availability code

**Files:** `project.pbxproj`; `Packages/IqamahCore/Package.swift`; `IqamahLiveActivity/PrayerLiveActivityView.swift` (5× `@available(iOS 16.2, …)`) and the one `macOS 13.0` site (`grep -rnE '@available|#available' --include='*.swift' iqamah IqamahWatch IqamahWidget IqamahLiveActivity IqamahWatchWidget Packages/IqamahCore/Sources`).

- [ ] **Step 1:** Build schemes `iqamah`, `iqamah-iOS`, `IqamahWatch`, `IqamahWidget`, `IqamahLiveActivity`, `IqamahWatchWidget`, `IqamahWidgetMac` and a visionOS destination with `CODE_SIGNING_ALLOWED=NO`; record all warnings in `docs/progress.md`.
- [ ] **Step 2:** Fix new warnings/deprecations (no behaviour change).
- [ ] **Step 3:** Set `iqamahIOSTests` `IPHONEOS_DEPLOYMENT_TARGET = 17.0`; set `IqamahvisionOSUITests` `IPHONEOS_DEPLOYMENT_TARGET = 17.0`, `XROS_DEPLOYMENT_TARGET = 1.0` and **remove** its `MACOSX_DEPLOYMENT_TARGET` (pbxproj ~1536–1621). Remove the six dead availability checks.
- [ ] **Step 4:** Add `.watchOS(.v10), .visionOS(.v1)` to `Package.swift` `platforms`; confirm the `IqamahCore` resource bundle is embedded in the widget, Live Activity and watch products (list built `.appex`/`.app` contents).
- [ ] **Step 5: Verify** all schemes build and `swift test` in `Packages/IqamahCore` passes → commit.

### Task 3: CI toolchain

**Files:** `.github/workflows/ci.yml`, `.github/workflows/nightly.yml`.

- [ ] **Step 1:** Replace `macos-latest` with an explicit runner (e.g. `macos-26`) and add an Xcode matrix (`"26"` and latest); the latest leg is `continue-on-error: true` until stable. Comment that the iPhone Duo simulator is local-only until the image provides it.
- [ ] **Step 2: Verify** (needs user approval to push) that both legs run; record the run URL in `docs/progress.md` → commit.

### Task 4: Test on 26.x and older OS

**Files:** Create `docs/SDK_COMPAT_RESULTS.md`.

- [ ] **Step 1:** `xcrun simctl list runtimes` — no iOS 26.x / 17 / 18 runtimes are installed today (26.5 shows unavailable). With user approval, download the needed runtimes via Xcode Settings → Components; note if iOS 17 is not supported by Xcode 27.
- [ ] **Step 2:** Run unit + snapshot + UI smoke suites per available runtime (the iPhone Duo needs an iOS 27.1+ runtime); record pass/fail per platform/OS in `SDK_COMPAT_RESULTS.md`; file failures as BUGs per `ID_REGISTRY.md` → commit.

---

## Phase B — Localisation Step 0 (English only, no behaviour change; spec §6.1–6.5)

### Task 5: Machine date format, display-date audit, snapshot locale pinning

**Files:** Create `docs/i18n/date-format-audit.md`, `Packages/IqamahCore/Sources/IqamahCore/Services/MachineDateFormat.swift`, `Packages/IqamahCore/Tests/IqamahCoreTests/MachineDateFormatTests.swift`; Modify the sites from `grep -rn 'DateFormatter()\|dateFormat' --include='*.swift' iqamah IqamahWatch Packages/IqamahCore/Sources IqamahWidget IqamahLiveActivity IqamahWatchWidget`; hardcoded Hijri month arrays (`PrayerTimesView.swift:~422`, `IqamahWatch/PrayerTimesTab.swift:~91`); snapshot tests.

**Produces:** `enum MachineDateFormat { static func dayKey(_ date: Date, timeZone: TimeZone) -> String }` → `yyyy-MM-dd`, `en_US_POSIX` + Gregorian.

- [ ] **Step 1: Audit.** Classify every site **display** or **machine** in `date-format-audit.md` (file, line, class).
- [ ] **Step 2: Test (fails first).** `MachineDateFormatTests` — `dayKey(2026-11-27T12:00Z, UTC) == "2026-11-27"`; and a hazard test that a plain `DateFormatter` with `locale = ar_SA`, `calendar = .buddhist` produces a different string than `dayKey` for the same date, while `dayKey` is unchanged. (No process-level `Locale.current` override is used.)
- [ ] **Step 3:** Implement; replace all *machine* sites (≥5: `AppDelegate`, `iOS/NotificationScheduler`, `WatchNotificationScheduler`, `FastingNotificationPlanner`) with it.
- [ ] **Step 4:** Convert *display* sites to templates/`FormatStyle` and replace the two hardcoded Hijri month arrays with Foundation's localised names.
- [ ] **Step 5:** Pin snapshot-test locale to `en_US` explicitly (templates emit U+202F before AM/PM) and re-record only if the pin changes output; unit tests pass, snapshots unchanged → commit.

### Task 6: `PrayerID` and the model migration

**Files:** Create `Packages/IqamahCore/Sources/IqamahCore/Models/PrayerID.swift`; Modify `PrayerTimes` (`prayers: [(name: String, time: Date)]` → `(id: PrayerID, time: Date)`) and every user of it; Test `PrayerIDTests.swift`, `SettingsLegacyBlobTests.swift`.

**Produces:**
- `enum PrayerID: String, CaseIterable, Codable { case fajr, sunrise, dhuhr, asr, maghrib, isha, tahajjud, duha }`
- `var storageKey: String` (legacy English name, e.g. `"Fajr"`) used for persistence, KVS dictionaries and accessibility IDs (so `adhaanPill-Fajr` stays valid)
- `init?(legacyName: String)`; `func displayName(language: String) -> String` (added in Task 9)

- [ ] **Step 1: Tests (fail first).** `PrayerIDTests`: every legacy name round-trips via `init?(legacyName:)`; `rawValue`s unique; `storageKey` of each case equals the legacy English name. `SettingsLegacyBlobTests`: a fixture `prayerAdjustments`, `prayerAdhaanIds`, `mutedPrayers`, `enabledPrayers` blob keyed by "Fajr"… (as written by the current build) loads unchanged and round-trips through `SettingsManager` with identical keys.
- [ ] **Step 2:** Implement; change the tuple and every consumer. Completion gate: `grep -rnE '"(Fajr|Sunrise|Dhuhr|Asr|Maghrib|Isha)"' --include='*.swift' iqamah IqamahWatch IqamahWidget IqamahLiveActivity IqamahWatchWidget Packages/IqamahCore/Sources` → hits only in `PrayerID.swift` (this includes the `case "Fajr":` switches in `PrayerRowMobileView`, `NextPrayerOrnament`, `PrayerTimesComponents`, `SettingsSheetView` and literal arrays in `MenuBarPopoverView`, `NextPrayerOrnament`).
- [ ] **Step 3: Verify** unit, snapshot and smoke suites unchanged → commit.

### Task 7: Notification identifiers and migration

**Files:** Modify `iqamah/iOS/NotificationScheduler.swift` (`#if os(iOS)`), `IqamahWatch/WatchNotificationScheduler.swift`, `iqamah/AppDelegate.swift` (macOS uses `macos.prayer.<Name>…` with `trigger: nil`, so nothing is ever pending — rename only), `FastingNotificationScheduler.swift`; Test `iqamahIOSTests/NotificationMigrationTests.swift`, `IqamahWatchTests/WatchNotificationMigrationTests.swift`.

**Produces:** `func notificationIdentifier(_ id: PrayerID, dayKey: String, platform: String) -> String` where platform prefixes are preserved (`""` iOS, `"watch."`, `"macos."`): e.g. iOS `prayer.fajr.2026-11-27`, watch `watch.prayer.fajr.2026-11-27`; `SettingsManager.didMigratePrayerIDs: Bool`.

- [ ] **Step 1: Tests (fail first).** Using the existing `MockNotificationCenter`/watch mock: with pending legacy IDs (`prayer.Fajr.2026-11-27`; `watch.prayer.Fajr.2026-11-27`), after the first launch hook runs, no legacy-format ID remains and the new-format set equals exactly one reschedule (no duplicates). A second launch makes no changes (flag respected).
- [ ] **Step 2:** Implement. Migration = call the existing `rescheduleAll` (both iOS and watch already `removeAllPendingNotificationRequests()` first) once under `didMigratePrayerIDs`; call it from `iqamahApp_iOS` and `IqamahWatchApp` launch.
- [ ] **Step 3: Verify** both test targets pass → commit.

### Task 8: `L10n`, `AppLocale`, `appLanguage` with iCloud sync

**Files:** Create `Packages/IqamahCore/Sources/IqamahCore/Services/L10n.swift`, `AppLocale.swift`, `Packages/IqamahCore/Sources/IqamahCore/Resources/Localizable.xcstrings` (initial, with two keys + an `ar` fixture used only by tests); Modify `SettingsManager.swift`; Test `L10nTests.swift`, `AppLocaleTests.swift`, `AppLanguageSyncTests.swift`.

**Produces:**
- `SettingsManager.appLanguage: String` (`"system"` or a supported code), `@Published`, persisted, KVS-synced; `SettingsManager.languageFallbackNotice: Bool`.
- `SettingsManager.applyRemoteLanguage(_ code: String)` — validates against `AppLocale.supportedLanguages(bundle:)`; unsupported → keeps `"system"` and sets `languageFallbackNotice = true`; a value equal to the current one writes nothing (no echo loop).
- `enum AppLocale { static func supportedLanguages(bundle: Bundle) -> [String] /* filters "Base" */; static func make(language: String, systemLocale: Locale) -> Locale }`. Rule: selected language + system region; numbering system = the system locale's explicit `@numbers=` override if present, otherwise the CLDR default for (language, region); hour cycle from `SettingsManager.use24HourTime`, not the system.
- `enum L10n { static func string(_ key: String, language: String, bundle: Bundle, comment: StaticString) -> String; static func layoutDirection(for language: String) -> LayoutDirection }` — resolves through the `<language>.lproj` sub-bundle (a plain `String(localized:locale:)` does not choose the language).

- [ ] **Step 1: Tests (fail first).** `AppLocaleTests`: `make("ar", system ar_MA)` and `make("ur", system ur_PK)` → Latin digits; `make("fa", system fa_IR)` → extended Arabic-Indic; `make("ar", system en_US)` → Latin (system region wins). `L10nTests`: with the fixture catalog, `string("greeting", language: "ar", …)` returns the Arabic value while the process runs in `en`; `layoutDirection` is RTL for `ar ur fa ps` and LTR otherwise. `AppLanguageSyncTests`: `applyRemoteLanguage("zz")` → `appLanguage == "system"` and `languageFallbackNotice`; applying the current value performs no write.
- [ ] **Step 2:** Implement per Produces; confirm `swift test` compiles the package `.xcstrings`.
- [ ] **Step 3: Verify** `swift test` → commit.

### Task 9: Catalog extraction (four review gates)

Each sub-task: add/extend `.xcstrings` (en source, `comment:` on every key), convert the strings, verify target membership of each catalog by searching `project.pbxproj`, run the existing snapshot + smoke suites (locale pinned in Task 5) unchanged, commit.

**9a — Core and notifications.** `Packages/IqamahCore` (`CalculationMethod` display names, `FastingLabelFormatter`, etc.), notification bodies (`NotificationScheduler`, `WatchNotificationScheduler` `"Time for \(prayer.name)"`, `FastingNotificationScheduler`). Produces `PrayerID.displayName(language:)` as a `switch` over **literal** keys (`"prayer.fajr"`, …) so catalog extraction sees each key, plus the `L10n.string(_:language:bundle:comment:)` overload from Task 8. Test: `"prayer.fajr"` resolves in the fixture; extraction finds all prayer keys.
**9b — macOS views and AppKit.** `iqamah/Views/*`, `AppDelegate` status item/menu, `MenuBarPopoverView`, `AdhaanBannerView` (`"Mghrb"` at ~line 319), the ~23 `Text(name)`-style calls; country names via `Locale.localizedString(forRegionCode:)`.
**9c — iOS and visionOS views.** `iqamah/iOS/*`, `iOS/visionOS/*`.
**9d — Extensions.** `IqamahWidget`, `IqamahLiveActivity`, `IqamahWatchWidget`, `IqamahWatch` views; each extension reads `appLanguage` from the App Group (watch: Task 11).

Gate for the whole task: `grep -rnE 'Text\((prayer|name|method)[^)]*\)' --include='*.swift' iqamah IqamahWatch IqamahWidget IqamahLiveActivity IqamahWatchWidget` returns only localised calls.

### Task 10: Applying the language, picker, Beta badge, report link

**Files:** Create `iqamah/Views/Shared/LanguagePickerView.swift`, `Packages/IqamahCore/Sources/IqamahCore/Resources/native-reviewed.json` (`[]`); Modify `iqamah/Views/SettingsSheetView.swift`, the iOS settings screen, and **every SwiftUI root** (`iqamahApp.swift` / `iqamahApp_iOS.swift` `WindowGroup`s, `AppDelegate` `NSPopover`/hosting controllers, `AdhaanBannerView` panel, widgets, Live Activity, watch) to inject `.environment(\.locale, AppLocale.make(…))` and `.environment(\.layoutDirection, L10n.layoutDirection(for:))` from a **launch-time snapshot** of `appLanguage` (so macOS "restart to apply" is real).

**Produces:** `LanguagePickerView` listing endonyms from `supportedLanguages`; `isBeta(code) == !nativeReviewed.contains(code)`; a Settings row "Report a translation issue" (`mailto:` prefilled with language, app version, key if known); a one-line notice row when `languageFallbackNotice` is set.

- [ ] **Step 1: Tests (fail first).** Picker model: every non-`en` row `isBeta == true` while `native-reviewed.json` is empty; adding `"ar"` to the set flips only `ar`. Report URL contains the language code and version.
- [ ] **Step 2:** Implement; changing the language shows a restart prompt on macOS and reschedules notifications immediately.
- [ ] **Step 3: Verify** unit tests; simulator check that a launch with `appLanguage = ar` (fixture) renders the Arabic fixture string and RTL → commit.

### Task 11: Watch and Live Activity propagation

**Files:** `iqamah/iOS/iqamahApp_iOS.swift` (the `transferUserInfo` sender adds `appLanguage`), `IqamahWatch/WatchSessionManager.swift` (receives, validates via `applyRemoteLanguage`, **writes `appLanguage` to the watch-side App Group** so the watch widget reads it, reschedules `WatchNotificationScheduler`), `IqamahLiveActivity/PrayerActivityAttributes.swift` (add **optional** `nextPrayerID: String?` to `ContentState`; keep existing fields), `PrayerActivityManager` (update running activities on language change; `hijriDateString` regenerated); Test `IqamahWatchTests/WatchSessionManagerTests.swift` (extend), `iqamahIOSTests/LiveActivityStateTests.swift`.

- [ ] **Step 1: Tests (fail first).** Watch receives `appLanguage = "tr"` → manager applies it and triggers reschedule; an unsupported code → fallback notice. `LiveActivityStateTests`: JSON encoded by the **current** `ContentState` (no `nextPrayerID`) still decodes; new state round-trips.
- [ ] **Step 2:** Implement; Step 3: verify both targets → commit.

### Task 12: Identifier migration and locale-aware UI harness

**Files:** `iqamahUITests/IqamahUITests.swift`, `iqamahiOSUITests/IqamahvisionOSUITests.swift`, `IqamahWatchUITests/IqamahWatchUITests.swift`; identifiers in `PrayerTimesComponents.swift`, `iOS/PrayerRowMobileView.swift`, `iOS/PrayerHeroCard.swift`, `WatchLocationSetupView.swift`, `PrayerTimesTab.swift`; Create `Tests/Shared/UILaunch.swift` (**add to all three UI-test targets' sources in `project.pbxproj`**); app-side parsing of `--uilanguage=`.

**Produces:** identifiers `prayerRow-<storageKey>`, `settingsButton`, `locationLabel`, `setCityManuallyButton`, `updateViaGPSButton` (`adhaanPill-<storageKey>` unchanged). `UILaunch.arguments(language: String?, forceRTL: Bool, pseudo: Bool) -> [String]` emitting `"--uitesting"`, `"--uilanguage=<code>"`, `"-AppleLanguages", "(<code>)"` (two elements), and for RTL/pseudo `"-NSForceRightToLeftWritingDirection", "YES"`, `"-NSDoubleLocalizedStrings", "YES"`, `"-NSAccentuateLocalizedStrings", "YES"`.

- [ ] **Step 1:** Replace the ~7 text-matched queries (`"Fajr"`, `"Location"`, `"Set City Manually"`, `"Update via GPS"`) with identifier queries; run all three UI suites in `en` → pass.
- [ ] **Step 2:** App parses `--uilanguage=` **in memory only (no KVS write) when `--uitesting` is present**.
- [ ] **Step 3:** One test per suite launches with `forceRTL: true` and asserts mirroring by comparing the prayer-name label's `frame.minX` to the time label's `frame.minX` in the same row (not the full-width row frame).
- [ ] **Step 4: Verify** → commit.

---

## Phase C — Adaptive two-panel layout: iPad (incl. mini) and iPhone Duo (spec §6.7; simulator-only)

### Task 13: Two-panel layout

**Decided (owner):** closed Duo = today's phone layout; open flat Duo and all iPads = two panels, side by side when wide and stacked when tall; half-open Duo = stacked when the lit screen is large enough; narrow windows keep the single-column tab layout. Rules and device facts: spec §6.7.

**Files:**
- Create `iqamah/iOS/PanelArrangement.swift`, `iqamah/iOS/TwoPanelPrayerLayout.swift`, `iqamah/iOS/NowAndDirectionPanel.swift` (each wrapped in `#if os(iOS)`), `iqamahIOSTests/PanelArrangementTests.swift`, `iqamahiOSUITests/IqamahAdaptiveLayoutUITests.swift` (add to `project.pbxproj`), `scripts/duo-smoke.sh`, `docs/i18n/duo-audit.md`.
- Modify `iqamah/Views/PrayerTimesView.swift` (the iOS `GeometryReader` at lines ~40–47: replace `isRegular && isLandscape`); `iqamah/Views/QiblahView.swift` (its size-class branch ~76–85, only to share the compass); `iqamah/iOS/Info.plist` + `iqamah/iOS/iqamahApp_iOS.swift` (orientations); `scripts/smoke-test.sh` (add `iPad mini (A20 Pro)` UDID `77D5F4A4-6C2E-41D6-9A1D-50F20AEDB52D`). Leave `MainTabView` and `PrayerHeroCard` unchanged unless a step below says otherwise.

**Produces:**
- `enum PanelArrangement { case single, sideBySide, stacked; static func resolve(size: CGSize, previous: PanelArrangement?) -> PanelArrangement }` — width < 600 → `.single`; width ≥ 640 and width ≥ 1.1 × height → `.sideBySide`; else height ≥ 560 → `.stacked`, else `.single`; `previous` provides hysteresis within ±5% of the boundaries.
- `struct TwoPanelPrayerLayout: View` (Panel 1 = existing prayer list incl. Tomorrow and Sunnah; Panel 2 = `NowAndDirectionPanel`).
- `struct NowAndDirectionPanel: View` = `PrayerHeroCard` + `QiblahCompassView(diameter:bearing:)` + bearing text, one heading observer owned by the panel (start on appear, stop on disappear); compass carries `.environment(\.layoutDirection, .leftToRight)` and a distinct accessibility identifier (not `qiblahCompass`).
- Scroll position lifted into `PrayerTimesView` via `.scrollPosition(id:)`.

- [ ] **Step 1: Baseline.** With user approval install an iOS 27.1+ runtime (the Duo needs it). Capture screenshots on iPad mini, iPad, and `iPhone Duo (FAD299FB-A3AB-4D27-B418-E7AD859BA6AC)` in closed / half-open / open postures into `duo-audit.md`, recording which screen is lit and its point size in each posture.
- [ ] **Step 2: Test (fails first).** `PanelArrangementTests` table (width×height → arrangement): 320×1000 single (Slide Over); 590×834 single (iPad half Split View); 798×834 stacked; 1180×820 sideBySide; 744×1133 stacked (iPad mini portrait); 466×678 single (Duo outer); 669×951 stacked; 951×669 sideBySide; 1280×720 sideBySide (visionOS compat); 900×450 single (short Stage Manager window); square 700×700 stacked; hysteresis: a size 3% across a boundary keeps `previous`.
- [ ] **Step 3: Orientation.** Add landscape left/right to `UISupportedInterfaceOrientations` and implement `application(_:supportedInterfaceOrientationsFor:)` returning `.portrait` unless the window's shorter side ≥ 600 pt. Verify an ordinary iPhone simulator stays portrait-only and the Duo inner screen has no black bars.
- [ ] **Step 4: Implement** `PanelArrangement`, `NowAndDirectionPanel`, `TwoPanelPrayerLayout`; wire into `PrayerTimesView`'s iOS branch; keep scroll position and selected tab across size changes. Wrap new files in `#if os(iOS)`; confirm the macOS scheme still builds.
- [ ] **Step 5: UI tests.** `IqamahAdaptiveLayoutUITests`: `testIPadMiniPortraitStacksPanels`, `testIPadLandscapeSideBySide`, `testDuoOuterScreenSingle`, `testDuoInnerScreenTwoPanels`, `testDuoHalfOpenArrangementMatchesLitScreen`. Detect the Duo with `SIMULATOR_MODEL_IDENTIFIER == "iPhone19,4"` and `XCTSkip` otherwise. `scripts/duo-smoke.sh` runs `-only-testing` phase 1, changes posture via the simulator control, then phase 2. There are no existing iPad snapshot/UI tests to update; the nightly iPad smoke only checks launch, so add the iPad mini device to it.
- [ ] **Step 6: visionOS.** Re-run the visionOS UI suite (it runs the iOS binary in a regular-width window and `testNoFlat2DCompassOnVisionOS` asserts `qiblahCompass` is absent); accept two panels on visionOS compat or force `.single` there, and record the choice.
- [ ] **Step 7: Verify** unit + UI tests, screenshots for every device/posture attached to `duo-audit.md`, widget and Live Activity checked on both Duo screens, macOS build green → commit.

---

## Phase D — Translation pipeline, pilot, waves, UI suites (spec §6.4, §7)

### Task 14: Glossary and catalog gates

**Files:** Create `docs/i18n/glossary.md`, `docs/i18n/glossary.json`, `docs/i18n/cldr-plurals.json`, `docs/i18n/untranslatable.json` (allowlist, e.g. ISNA, MWL), `scripts/check_catalogs.py`, `scripts/gen_needs_review.py`, `scripts/tests/test_check_catalogs.py` (Python `unittest`); Create `Packages/IqamahCore/Tests/IqamahCoreTests/CatalogGateTests.swift` (runs the script against the **real** catalogs only); Modify `.github/workflows/ci.yml`.

**Produces:** `check_catalogs.py --lang <code>...` exits non-zero and prints key + gate on failure; `gen_needs_review.py` writes `docs/i18n/NEEDS_REVIEW.<code>.md` from `.xcstrings` `state == "needs_review"`.

- [ ] **Step 1: Tests (fail first)** in `test_check_catalogs.py`, one fixture per gate: missing key; `%1$@` placeholder mismatch; Arabic with 2 of 6 plural forms; `ar` entry containing only Latin English (not in the allowlist); glossary term absent where required; empty value; plus a fully valid fixture that passes.
- [ ] **Step 2:** Write the glossary (spec §6.4 conventions), the plural table and the scripts; an independent review pass (different model/config) checks glossary v1 before use.
- [ ] **Step 3: Verify** `python3 -m unittest discover scripts/tests` and the CI step → commit.

### Task 15: Arabic pilot

**Files:** catalogs (`ar`), `project.pbxproj` (`ar` in `knownRegions`), `docs/i18n/ar-pilot/` screenshots, generated `NEEDS_REVIEW.ar.md`.

- [ ] **Step 1:** Translate every `en` key to `ar` (glossary + `comment:`), all entries `needs_review`.
- [ ] **Step 2:** Independent review by a different model/config (source + translation only; back-translation; flags); apply fixes; unresolved stay `needs_review`.
- [ ] **Step 3:** `check_catalogs.py --lang ar` passes; UI smoke with `--uilanguage=ar` on macOS, iPhone, iPad, iPad mini (both panels mirror in side-by-side) and, once landscape is enabled, the Duo inner screen; verify mirroring, that Qibla/Hilal do not flip, progress bars mirror, nothing truncates, Urdu-style line height n/a here; log menu-bar/widget RTL results (best-effort).
- [ ] **Step 4:** Confirm the Beta badge shows for `ar`; present flagged items to the owner → commit.

### Task 16: Wave template (run for W1, W2, then held languages when spec §4 conditions clear)

- [ ] **Step 1:** Per language: translate → independent review (different model/config) → `check_catalogs.py` → per-locale UI smoke (macOS + iPhone/iPad hard gates; watch best-effort) → RTL mirroring check for `ur fa ps`; for `ur`, check widget line height.
- [ ] **Step 2:** Generate `NEEDS_REVIEW` lists; put open items in that wave's release notes; each language shows Beta.
- [ ] **Step 3:** Commit per wave; update `docs/RELEASE_PLAN.md`.

### Task 17: EPIC-0015 XCUITest suites (US-0066–0069)

- [ ] **Step 1:** Implement TC-0091–TC-0122 (`docs/TEST_CASES.md`; TC-0074–0090 belong to the shipped US-0064/0065) against identifiers only: US-0066 macOS, US-0067 iPhone/iPad, US-0068 watchOS.
- [ ] **Step 2 (US-0069):** Extend nightly to run `en` + `ar` with `UILaunch`; watch best-effort until Task 1 is verified in CI.
- [ ] **Step 3:** Nightly green; mark TCs executed → commit.

### Task 18: Promote to EPIC-0019; fix the registry

**Files:** `docs/ID_REGISTRY.md`, `docs/RELEASE_PLAN.md`, `docs/ENHANCEMENTS.md`, `docs/BUGS.md`.

- [ ] **Step 1:** First correct `ID_REGISTRY.md` (EPIC-0018 already exists; next EPIC is 0019), **then** assign EPIC-0019 and its US/AC/TC IDs and update the registry.
- [ ] **Step 2:** Add EPIC-0019 to `RELEASE_PLAN.md` (stories for Phases A–D; cross-reference ENH-0019, US-0016 superseded, EPIC-0015); update ENH-0019 status and "What's Next" → commit.
