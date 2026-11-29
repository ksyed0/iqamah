# ENH-0019 + EPIC-0015 + SDK/Duo — Localisation (~30 languages), locale-aware UI tests, latest-SDK and iPhone Duo support

**Date:** 2026-11-27 (v2 — revised after Opus review; owner-approved scope)
**Promotion target:** EPIC-0019 (i18n/l10n); re-plan of EPIC-0015 US-0066–0069; SDK/OS and Duo work items
**Status:** 🟡 Design v2 — owner approved v1 scope; v2 folds in review fixes. Items marked *(call)* are my choices the owner may override.
**Supersedes:** US-0016; ENH-0019's Phase 1/Phase 2 split

---

## 1. Intent and why

Iqamah's audience is global and mostly not English-first. The owner wants native-language support for roughly the top 30 languages by relevance to Muslim users. The owner has **no native speakers**: all translation and review is done by Claude, so the design replaces human spot-checking with mechanical gates, labels languages **Beta** until natively reviewed, and is explicit about the quality ceiling.

Also in scope, in this order: (A) build on the latest SDKs and support/test xOS 26.x with minimum OS unchanged; (B) iPhone Duo support (simulator-only verification); (C) i18n pilot + waves; (D) the EPIC-0015 XCUITest suites, made locale-independent.

## 2. Goals / non-goals / anti-goals

**Goals**
1. Every user-visible string in all shipping targets is localisable and in a string catalog.
2. ~30 languages in waves (English baseline); RTL for Arabic, Urdu, Persian, Pashto.
3. Locale-correct numerals, dates, Hijri month names.
4. Repeatable pipeline: adding a language is mechanical.
5. UI tests are locale-independent; each wave adds automated per-locale checks.
6. Builds clean on the latest SDKs; supported and tested on 26.x; minimum OS unchanged (iOS 17 / macOS 14 / watchOS 10).
7. Correct on iPhone Duo in all postures (simulator-verified).

**Non-goals:** native-speaker sign-off; App Store listing/screenshot localisation (separate per-language task); mirroring the Qibla compass or Hilal Watch map; changing calculation logic; translating adhaan audio; raising minimum OS versions (decided: only 6 availability checks exist, and raising would exclude older-device users, who skew to Wave 1–4 audiences).

**Anti-goals:** a wrong/offensive religious term shipping unnoticed; truncated or overlapping text in widget/Live Activity/watch/menu bar; UI tests that pass only in English; catalog/code drift; **prayer logic or notification identity changing because a display string changed**.

## 3. Constraints and verified facts (2026-11-27)

- Toolchain: local Xcode 27.2 (27.2 SDKs); CI pins `XCODE_VERSION: "26"` on `macos-latest` (the image may lack Xcode 27 and the Duo simulator).
- Deployment targets: app/extension targets are iOS 17 / macOS 14 / watchOS 10. The only 26.5 targets are **`iqamahIOSTests` and `IqamahvisionOSUITests`** (pbxproj ~1536–1621), which prevents running tests on iOS 17/18 simulators.
- `IqamahWatch` does not link (`_main` undefined) because commit `3839704` removed `IqamahWatchApp.swift` and four other files from its Sources phase — a repo regression, not a toolchain issue; blocks `IqamahWatchTests` and, via embedding, `iqamah-iOS` test runs.
- Zero `String(localized:)` today; `knownRegions = (en, Base)`; `IqamahCore` already declares `defaultLocalization: "en"` and `.process("Resources")`. ~139 `Text("…")` + ~91 Button/Label/navigationTitle/Section literals.
- **Prayer names are logic keys:** ≥14 literal comparisons (`name != "Sunrise"` in `AppDelegate.swift`, `PrayerActivityManager.swift`; `name == "Fajr"/"Isha"` in `AdhaanBannerView.swift`), and notification identifiers are built as `"prayer.\(name).yyyy-MM-dd"` (`NotificationScheduler.swift`). 23+ `Text(name)`-style calls render model strings; `AdhaanBannerView` hardcodes `"Mghrb"`; `CalculationMethod` display names are plain strings.
- `DateFormatter`: 19 instances outside tests and 15 hardcoded `dateFormat` strings, including machine keys `"yyyy-MM-dd"` (≥5 sites: `AppDelegate`, `NotificationScheduler`, `WatchNotificationScheduler`, `FastingNotificationPlanner`) that set no POSIX locale/Gregorian calendar.
- The watch receives settings over **WCSession** (`WatchSessionManager`), not the App Group; the watch schedules its own notifications (`WatchNotificationScheduler`: `"Time for \(prayer.name)"`).
- Only 6 `@available`/`#available` checks exist (5× iOS 16.2, 1× macOS 13); all are dead under current minimums. There are no Liquid Glass/iOS 26 branches in code yet.
- Nightly CI covers macOS, iPhone, iPad, watchOS smoke (`scripts/smoke-test.sh`). iPhone Duo simulator is installed locally; iPhone UI is portrait-only; `TARGETED_DEVICE_FAMILY = "1,2"`; `UIRequiresFullScreen = NO`.

## 4. Languages (BCP-47 codes pinned)

Baseline `en`. Codes are the catalog/`.lproj` identifiers.

| Wave | Codes |
|---|---|
| Pilot | `ar` (Modern Standard Arabic) |
| 1 | `ur`, `id`, `tr`, `fr`, `bn`, `fa` (Iran), `ms` |
| 2 | `hi`, `ru`, `de`, `es` *(call: Latin-American-neutral, not `es-ES`)*, `pt-BR` *(call)*, `zh-Hans`, `sw`, `ha` |
| 3 | `uz` *(Latin script — call)*, `ps`, `so`, `az` *(Latin — call)*, `kk` *(Cyrillic — call)*, `ta`, `it`, `nl` |
| 4 | `ja`, `ko`, `zh-Hant`, `sq`, `bs` *(Latin — call)*, `ml` |

RTL: `ar`, `ur`, `fa`, `ps`. `id` and `ms` are separate catalogs. The low-resource languages (`ps`, `so`, `ha`, `uz`, `kk`, `az`, `sq`, `bs`, `ml`) are planned but **held** until the language spike and the first real "Report a translation issue" feedback justify them; they do not gate the release.

## 5. Approaches considered

A: all ~30 at once — rejected (errors multiply). **B: pilot then waves — chosen by the owner.** C: plumbing only — rejected.

## 6. Design

### 6.1 Language mechanism (decided)

- **Setting:** `appLanguage` in `SettingsManager`: `"system"` or a BCP-47 code from §4. **Synced via iCloud KVS** with other settings (owner decision). Sync the *preference*, never an applied state.
- **Validation on every device:** a received code is checked against `Bundle.main.localizations`; if unavailable (version skew — e.g. a newer iPhone build with a Wave 2 language an older Mac build lacks), fall back to system language and show a one-line notice in Settings. Guard against KVS echo loops (ignore a write equal to the current value).
- **Applying:** a language change takes effect at next launch on macOS and iOS (macOS shows a "restart to apply" prompt); notifications are rescheduled immediately. Resolution uses `LocalizedStringResource`/`String(localized:)` with an explicit `Locale`, plus explicit `\.layoutDirection` for RTL languages (SwiftUI `\.locale` alone does not affect `String(localized:)`, layout direction, or AppKit `NSStatusItem`/`NSMenu`). A single shared helper in `IqamahCore` (`L10n`) resolves strings for **all** targets, including the AppKit status item/menu, notifications, widgets and Live Activity.
- **Locale construction:** selected language + the **system region** + the **system numbering system and hour cycle** (via `Locale.Components`), so Moroccan/Algerian/UAE Arabic users keep Latin digits where the system uses them, `ur-PK` keeps Latin digits, and Persian uses extended Arabic-Indic digits. A bare `Locale(identifier: "ar")` is not used.
- **Extensions:** widget, Live Activity and watch widget read `appLanguage` from the App Group (`group.com.fablesoft.iqamah`). **The watch app does not share the App Group with the phone:** the language travels in the existing WCSession payload and the watch reschedules its own notifications on change. Live Activities carry stable prayer IDs in `ContentState` and localise in the extension; running activities update on language change.
- **Picker:** Settings → Language, listing endonyms (e.g. العربية, Türkçe), with a **Beta** badge on every language without confirmed native review. A first-task spike records which languages iOS/macOS/watchOS offer as system languages; the picker ships regardless.

### 6.2 Identity vs display (Step 0)

- Introduce `PrayerID` (enum in `IqamahCore`: fajr, sunrise, dhuhr, asr, maghrib, isha, plus the Tahajjud/Duha sunnah IDs) as the **only** thing logic, persistence, notification identifiers and Live Activity state use. Display names come from `L10n` and are never compared.
- Notification identifiers become locale-independent and **migrated**: on first launch of the new version, pending requests under the old `prayer.<EnglishName>.<date>` scheme are removed and rescheduled under the new scheme, so there are no duplicates and no orphans. Tests on identifier format and migration are unit tests (snapshots cannot catch this).
- Country names use `Locale.localizedString(forRegionCode:)` from the ISO code in `cities.json`; city names stay as data (whether to localise them is left to the builder). `CalculationMethod` display names move to the catalog.

### 6.3 Date and number formatting audit

Every `DateFormatter`/`dateFormat` site is classified **display** (templates/`FormatStyle`, follows the selected locale) or **machine** (keys, identifiers, persistence: pin `en_US_POSIX` + Gregorian calendar). Hijri month names come from Foundation's localised names with no English fallback. The audit output is a checked-in table (file, line, classification).

### 6.4 Translation pipeline (Claude-only; gates are mechanical)

1. **Glossary first** (`docs/i18n/glossary.md` + machine-readable `glossary.json`): Islamic/prayer terms per language using the locale's established convention (Turkish İmsak/Öğle/İkindi/Akşam/Yatsı; Indonesian Subuh/Zuhur/Asar/Magrib/Isya), otherwise standard Arabic transliteration. Claude writes v1; an independent review checks it. The owner is not a blocking approver.
2. **Translate** per language, using each key's `comment:` as context.
3. **Independent review** by a pass that sees only source + translation, **run with a different model/configuration from the translator** to decorrelate errors; back-translates and flags drift, register and glossary problems.
4. **State of truth:** the `.xcstrings` per-string `state` (`needs_review`) is authoritative; `NEEDS_REVIEW.md` is *generated* from it, never hand-edited.
5. **CI gates:** every key present for every shipped language; format placeholders identical to source (incl. positional `%1$@`); CLDR plural categories required per language from a checked-in table (Arabic needs six); no empty/untranslated values; glossary terms present where required; a **script/charset check** (flags untranslated English or the wrong script).
6. **Beta:** every language is labelled **Beta** in the picker until a recorded native review exists. In App Store listings the wording is "Preview translation" *(call — "Beta" in a listing risks review friction under Guideline 2.2; owner may override)*. A wave may ship with open `needs_review` strings only because of the label; open items are listed in the wave's release notes.
7. **Report a translation issue** in Settings (`mailto:`, prefilled with language, app version and string key where available; no analytics).

Quality ceiling: good results expected for Wave 1–2; higher error risk in low-resource languages; religious terms are highest-risk. The pipeline reduces errors; it does not eliminate them.

### 6.5 Tests (EPIC-0015 re-planned)

- **Step 0 identifier migration:** replace the ~7 text-matched queries (`"Fajr"`, `"Location"`, `"Set City Manually"`, `"Update via GPS"`) with accessibility identifiers (13 exist, e.g. `adhaanPill-Fajr`, `settingsCancelButton`, `hilalWatchButton`); add identifiers for prayer rows and key buttons on macOS, iOS and watch, built from `PrayerID` raw values, never display text.
- **Locale launch args:** the same test body runs for any locale via `--uilanguage=<code>` (in-app path) and `-AppleLanguages (<code>)` (system path). Because `-AppleLanguages (ar)` stays LTR English until `ar` exists in the bundle, RTL/pseudo checks also use `-NSForceRightToLeftWritingDirection YES`, `-NSDoubleLocalizedStrings YES`, `-NSAccentuateLocalizedStrings YES`.
- **Snapshot determinism:** snapshot-test locales are pinned explicitly (templates emit U+202F before AM/PM, which would otherwise break the "no behaviour change" proof for Step 0).
- **Catalog and identity unit tests:** the §6.4 gates as tests in `IqamahCoreTests` plus a CI script; `PrayerID` and notification-ID tests.
- **EPIC-0015 US-0066–0069 (TC-0074–0122):** written after Step 0 against identifiers, so locale-independent. Nightly runs English plus pilot/RTL locales, not all ~30.
- **Wave gates:** macOS + iPhone/iPad UI smoke are **hard**; watchOS smoke is best-effort until the link failure is fixed; Duo smoke becomes a hard iOS gate once the Duo work lands. RTL *mirroring* verification gates for the main app windows on macOS/iOS/iPad; the menu-bar status item and widgets in RTL are best-effort and logged. Truncation checks cover app, widget, Live Activity, watch and menu bar. RTL exceptions: the Qibla compass and Hilal map do not flip; timeline/progress bars (e.g. the Fajr→Isha fraction in `AdhaanBannerView`) **do** mirror; Urdu line height is checked in widgets.

### 6.6 SDK + xOS 26.x work items

1. Fix the `IqamahWatch` link failure on Xcode 27.x.
2. Build every scheme clean on the latest SDK (macOS, iOS, watchOS, visionOS, widgets, Live Activity); fix new warnings/deprecations.
3. **Lower `iqamahIOSTests` and `IqamahvisionOSUITests` deployment targets to 17.0** (the only 26.5 targets; leaving them blocks tests on iOS 17/18).
4. CI: choose and name the runner image/Xcode; run a matrix (Xcode 26 and latest) where the image allows. The Duo simulator may not exist on the hosted image, so Duo cannot gate in CI until it does.
5. Run unit + UI + snapshot suites on 26.x and latest simulators; record results.
6. Remove dead availability code (5× iOS 16.2, 1× macOS 13). There is no Liquid Glass branch to audit yet; future `.glassEffect()` use follows the CLAUDE.md `@available` rule.
7. Add `.watchOS(.v10)` and `.visionOS(.v1)` to `IqamahCore/Package.swift` platforms; verify the `IqamahCore` resource bundle (with its catalog) is embedded in the widget, Live Activity and watch extensions.

### 6.7 iPhone Duo and adaptive two-panel layout (owner-decided 2026-11-27; simulator-only)

**Decisions (owner):**
1. **Closed (outer screen):** unchanged — today's portrait tab layout.
2. **Open flat (Duo inner screen) and iPad including iPad mini:** one shared two-panel layout using the "dashboard" information set:
   - **Panel 1 — Prayer times list** (next prayer highlighted, adjustments as today; **keeps the Tomorrow column and Sunnah section** that the current iPad landscape view shows).
   - **Panel 2 — Now/Direction:** the existing `PrayerHeroCard` (countdown, Fasting banner, moon, Hijri date, Hilal Watch button) plus the Qibla compass and bearing.
   - Landscape → side by side (left/right); portrait → stacked (top/bottom). This extends EPIC-0014's landscape-only iPad two-column layout, so iPad portrait now also splits.
3. **Half-open (laptop posture):** uses the stacked arrangement **whenever the lit screen is large enough** (see rules below). No hinge/posture API is assumed; the layout reacts only to the window size iOS gives the app.

**Verified device facts (2026-11-27, from the simulator device profile):**
- The Duo is a **phone** (`ArtworkDeviceIdiom = phone`, `iPhone19,4`, supports Dynamic Island). Outer screen 1398×2034 px (≈466×678 pt @3x); inner screen 2007×2853 px (≈669×951 pt @3x, native rotation 270). It requires an iOS 27.1+ runtime.
- iPhone `UISupportedInterfaceOrientations` is **portrait only** and the `~ipad` key does not apply to the Duo, so the inner screen can never be landscape today.
- Phone idiom reports **compact horizontal size class in portrait** — size class alone cannot select the two-panel layout.

**Arrangement rules (replace the old "regular width + landscape" test):** resolved from the window size in points, not device idiom or size class:
- width < 600 → `single` (phones, Slide Over, narrow Split View, Duo outer screen).
- width ≥ 640 and width ≥ 1.1 × height → `sideBySide`.
- otherwise, if height ≥ 560 → `stacked`; else `single`.
- Hysteresis near square sizes so the layout does not flip back and forth during resize. Size class is only a documented tie-break.
- Because this must also let the Duo inner screen rotate, **orientation support changes**: iPhone orientations gain landscape left/right, with an app-delegate `supportedInterfaceOrientationsFor` that returns portrait unless the window's shorter side is ≥ 600 pt, so ordinary iPhones stay portrait-only.

**Implications:**
- iPad behaviour changes (portrait becomes two panels; Panel 2 gains Qibla). The iPad tests that cover this are new work, not updates — none exist today.
- The visionOS iPad-compat build uses the same binary and will show the two-panel layout in its regular-width window; the visionOS suite must be re-run.
- Hilal Watch keeps working from any panel via the existing `.openHilalWatch` notification and full-screen cover. All three tabs stay (the Qiblah tab remains the full-screen live compass; `--startTab=N` and visionOS tests rely on tab indices).
- RTL: side-by-side order mirrors via layout direction; the compass keeps `layoutDirection = .leftToRight` so N/E/S/W labels do not flip.
- Scroll position is lifted into `PrayerTimesView` so it survives a layout switch. The Live Activity is not driven by this layout.

**Work items:**
1. Baseline screenshots on iPad mini, iPad, and the Duo (record which screen is lit and its size in each posture).
2. Orientation support change (above).
3. `PanelArrangement.resolve(size:)` + `TwoPanelPrayerLayout` inside the iOS branch of `PrayerTimesView` (not `MainTabView`).
4. `NowAndDirectionPanel` = `PrayerHeroCard` + `QiblahCompassView` + bearing text, with one heading observer owned by the panel (no fork of `QiblahView`).
5. New tests: arrangement table, adaptive-layout UI tests (iPad, iPad mini, Duo), visionOS suite re-run.
6. Include Duo and iPad mini in the Arabic pilot RTL/truncation checks (Duo only once landscape is enabled).
7. Verify the widget and Live Activity on both Duo screens; macOS build stays green.

## 7. Sequencing

1. **SDK/OS work (§6.6)** — a green current toolchain comes first.
2. **Step 0, English only, no behaviour change:** `PrayerID` + notification-ID migration; `L10n` helper + `appLanguage` setting/sync + picker scaffold; date/number audit; identifier migration; catalog extraction; language-support spike. Proven by the existing snapshot + smoke suites passing unchanged.
3. **iPhone Duo + two-panel layout (§6.7)** alongside Step 0 (both touch iOS layout and identifiers).
4. **Pilot: Arabic** end to end (RTL, digits, glossary v1, all pipeline gates).
5. **Waves 1 → 2**, then the held low-resource languages once §4's conditions clear; each wave: translate → independent review → generated `needs_review` list → gates → per-locale UI smoke → ship (Beta-labelled).
6. **EPIC-0015 US-0066–0069** written alongside steps 2–4.

## 8. Calls made by me (owner may override)

- In-app language mechanism and relaunch-to-apply on macOS (§6.1); locale built from language + system region/numbering.
- `PrayerID` + notification migration as Step 0 scope (§6.2).
- BCP-47 choices for Spanish, Portuguese, Uzbek, Azerbaijani, Kazakh, Bosnian (§4).
- "Preview translation" wording in App Store listings instead of "Beta" (§6.4.6).
- Holding low-resource languages until justified.
- Different model/config for the review pass; `.xcstrings` state as source of truth.
- Nightly gate on English + pilot/RTL locales only.
- Lowering the two 26.5 test targets to 17.0.

## 9. Left to the builder

Catalog file layout and target membership per extension; exact `L10n` API shape; plural handling per language beyond the CLDR table; CI wiring and runner choice; identifier naming scheme; whether city names are ever localised.

---

## Addendum — plan-review corrections (2026-11-27)

Found while reviewing the implementation plan against the code; these override the sections they touch.

- **§6.2 persistence:** persisted dictionaries and KVS keys (`prayerAdjustments`, `prayerAdhaanIds`, `mutedPrayers`, `enabledPrayers`, in `SettingsManager`) are keyed by the legacy English name and **stay that way** via `PrayerID.storageKey`, so older builds on the same iCloud account keep working. Accessibility identifiers use `storageKey` too (e.g. `adhaanPill-Fajr` remains valid). `PrayerID.rawValue` (lowercase) is used only for notification identifiers.
- **§6.2 notifications:** there are three identifier schemes (iOS `prayer.<Name>.<date>`, watch `watch.prayer.<Name>.<date>`, macOS `macos.prayer.<Name>…` with no pending triggers). Platform prefixes are kept; migration = one `rescheduleAll` under a `didMigratePrayerIDs` flag on iOS and watch (macOS needs only the rename).
- **§6.1 locale rule:** numbering system comes from the system locale's explicit override if any, otherwise the CLDR default for the selected language + system region (so `ar` with an `en_US` region is not forced to Arabic-Indic digits). Hour cycle comes from the app's `use24HourTime`, not the system. String lookup goes through the `<language>.lproj` sub-bundle because `String(localized:locale:)` does not choose the language.
- **§6.1 watch:** the language reaches the watch only via WCSession (sender `iqamahApp_iOS.swift`); the watch writes it to its own App Group for the watch widget. `ContentState` gains an optional `nextPrayerID` (old state must still decode).
- **§6.5 tests:** `-AppleLanguages` takes two launch-argument elements; `--uilanguage` is applied in memory only under `--uitesting` (no KVS write); posture changes are not scriptable from XCUITest, so Duo posture runs use a script between two test phases.
- **§6.6:** `IqamahvisionOSUITests` also needs `XROS_DEPLOYMENT_TARGET = 1.0` and its `MACOSX_DEPLOYMENT_TARGET` removed; five of the six dead availability checks live in `IqamahLiveActivity/PrayerLiveActivityView.swift`; no iOS 26.x/17/18 simulator runtimes are installed (download needs approval).
- **§6.4:** the Beta badge is driven by a checked-in `nativeReviewed` set (initially empty), not "non-`en`".
- **Test IDs:** US-0066–0069 map to TC-0091–0122 (TC-0074–0090 belong to US-0064/65, already shipped). `ID_REGISTRY.md` is stale (EPIC-0018 already exists) and is corrected first.

**Duo runtime note (2026-11-27):** the iPhone Duo simulator requires an iOS **27.1+** runtime (`minRuntimeVersion 27.1`), so Duo work depends on the latest-SDK task and cannot run on 26.x runtimes.

**Correction (2026-11-27):** the `IqamahWatch` link failure is a project-file regression (commit `3839704`), not an Xcode 27 issue; see plan Task 1.

**Addendum (2026-11-28, Task 13 review):** the implemented `PanelArrangement.resolve` rule for side-by-side is "width ≥ 640 **and height ≥ 560** and width ≥ 1.1 × height" (the height floor keeps short Stage-Manager windows such as 900×450 on `single`, and matches the stacked floor; it affects no real device). Hysteresis is a 5% multiplicative slack on each threshold in favour of the previous arrangement. The Tomorrow table never shows a NEXT highlight in the two-panel layout (only Today's table marks the next prayer).
