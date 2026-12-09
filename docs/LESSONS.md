# Hard-Won Lessons & Permanent Rules

Encodes bug fixes and hard-won lessons as permanent rules. Every AI mistake should only happen once.

---

## Format

> **"[Never/Always] [specific behaviour]."** *Learned when [brief description of failure].*

---

## Lessons by Category

### **Location Services**

*[No lessons recorded yet]*

### **Prayer Time Calculations**

*[No lessons recorded yet]*

### **UI/UX**

*[No lessons recorded yet]*

### **Settings & Persistence**

*[No lessons recorded yet]*

### **Date & Time Handling**

*[No lessons recorded yet]*

### **Thread Safety**

*[No lessons recorded yet]*

### **Error Handling**

*[No lessons recorded yet]*

### **Testing**

- **False-green CI.** **"Never trust a green CI step that pipes `xcodebuild` without `set -o pipefail` (placed before the first `|`), runs a scheme that marks the target `skipped`, or uses an `-only-testing` selector nobody checked exists; and always make a smoke or test script fail when it ran zero platforms or zero tests."** *Learned when:*
  - the nightly macOS and watch UI jobs had never run a test: the schemes skip those targets, so `-only-testing` exited 70 and `| xcpretty` hid it;
  - the iPad step named a nonexistent test;
  - the summary rows were always empty;
  - `smoke-test.sh` reported "all 0 platform(s)" with exit 0;
  - `iqamahiOSUITests` had an empty Sources phase, so 0 tests ran.

  This is now enforced by `scripts/check_workflow_properties.py` (BUG-0079, BUG-0081, BUG-0083).
- **Unverified at runtime.** **"Always record an item that was built or written but never run as unverified (unchecked AC, `Not Run` TC, or a BUG verification-gap entry); never report it as done or 'sim-verified'."** *Learned when:*
  - EPIC-0018 claimed the visionOS Path-2 surfaces were sim-verified, though no scheme compiles them and they have compile errors. The "11 pass" came from the iPad-compat binary.
  - The macOS UI suite, the Duo inner screen and hosted CI were also never run (BUG-0074, BUG-0082).

### **Build & Project Files**

- **Sources-phase regression.** **"Always diff every target's Sources phase in `project.pbxproj` after a membership edit, and build the app scheme, not only the test target you meant to change."** *Learned when:*
  - commit `3839704`, which only meant to add two watch files to `IqamahWatchTests`, removed five files from the **IqamahWatch app** Sources phase, including the only `@main`;
  - the watch app stopped linking (`_main` undefined), which blocked the iOS scheme that embeds it;
  - it was first blamed on Xcode 27.2 until the pbxproj history was diffed.

  Fixed in `175e0d9` (BUG-0080).
- **Xcode open.** **"Never edit `project.pbxproj` while Xcode has the project open; close Xcode first and validate with `plutil -lint`."** *Learned when:* the EPIC-0019 plan (Task 1 step 3, and the ledger rule "Xcode must stay CLOSED") required every pbxproj edit to be made with Xcode closed. An open Xcode writes the project back from its in-memory model and can overwrite hand edits. The plan also records a pre-commit hook for this; no such hook is installed in this checkout's `.git/hooks`, so the rule is manual. This is the same failure class as BUG-0080.

### **Localisation**

- **One language resolver.** **"Always resolve the `system` language through one effective-language resolver (the shipped localization that best matches the OS preferences) for strings, dates, times, Hijri months and plurals; never read `Locale.preferredLanguages.first` directly in one place and `Bundle.preferredLocalizations` in another."** *Learned when:* an Arabic-device user on System Language got Arabic bundle text next to English dates and English `L10n.string` values. For `["ur-PK", "ar-SA"]` the raw first preference was `ur`, which is not shipped. It was found in the Task 15 review, fixed in `a170c1f` and tested in EffectiveLanguageTests; there is no BUG because it never left the branch.
- **Verify "old behaviour" against the base commit.** **"Always establish the behaviour a no-change refactor must preserve by reading the base commit (`git show <base>:<file>`), never from the previous task's output or report."** *Learned when:* Task 5 pinned English display formatters to `en_US` and described them as unchanged, and Tasks 15d/15e preserved that pin as "byte-identical". The base (`3839704`) never set a locale: it used the current locale. The pin had changed en_GB/en_AU "pm" to "PM", replaced an en_SA user's own calendar on the date line with Gregorian, and dropped `@numbers=` overrides. It was found in the whole-branch review and fixed in the 15f wave with BaseLocaleBehaviourTests, which compare against a plain base-style formatter.
- **Independent translation review.** **"Never ship machine translations without a native reviewer unless an independent review by a different model (source + translation only) and mechanical catalog gates have both passed, and the language is labelled Beta."** *Learned when:*
  - the Arabic pilot had no native speaker available;
  - the different-model review found 5 must-fix errors that the translator's own pass missed;
  - the gates caught plural-form and placeholder drift (`docs/i18n/ar-pilot/TRANSLATION_NOTES.md`, `scripts/check_catalogs.py`).

  It is recorded under US-0086; there is no BUG.
- **Brand in two scripts is an owner decision, not a Step 0 regression.** **"Always list every place the brand is displayed as a standalone title before changing it, and use the `Brand` type (Latin first, so the paragraph stays left-to-right) only there; never in running sentences, notifications, accessibility labels, widgets or the watch."** *Learned when:* the owner chose to show "Iqamah · إقامة" in every language (2026-11-29). English-effective users therefore now see the added Arabic name in the main header (`BrandTitle`), the About title and the macOS menu header. That is the one deliberate exception to "English users see no change". VoiceOver still reads only "Iqamah".
- **Display names that are persisted need a stable id.** **"Always keep the persisted English `displayName` and the stable `id` as they are, and localize the name at display time from the id (`Adhaan.localizedName(language:)`); never replace a stored name with a translated one."** *Learned when:* BUG-0086. `Adhaan` is `Codable` and the selected adhaan is saved with its English name, so translating the stored value would have changed saved settings and equality. Fixed with `localizedName`/`localizedShortName`, tested against the old English literals.

### **Simulator & Device Verification**

- **Stale install.** **"Always install the app from the same DerivedData path `xcodebuild` just built before judging a layout by hand; never trust an older `simctl install`."** *Learned when:* the Duo showed the old 62% split after the fix because the app launched by hand was an older install, while the UI test (built fresh) showed the new frames. The test's printed frames settled it.
- **No app group in unsigned simulator builds.** **"Always sign (or run from Xcode) before checking a widget with real data; never conclude a widget is broken from the placeholder an unsigned simulator build shows."** *Learned when:* with `CODE_SIGNING_ALLOWED=NO` and with ad-hoc signing, `codesign -d --entitlements` showed an empty dict, so the widget could not read the app-group city and showed `—` on both the Home and Lock Screen.
- **Rotation on the Duo.** **"Never rely on `XCUIDevice.orientation` to rotate the iPhone Duo simulator; make the test follow the window the app actually got, and rotate with the simulator's own rotate control."** *Learned when:* `testDuoInnerScreenTwoPanels` failed because the window stayed 951×669 (or 669×951) after the orientation was set.
- **Live Activity is off by default, and a stale one hides the island.** **"Always launch with `-liveActivityEnabled YES` to see a Live Activity, and uninstall/reinstall the app after changing the extension."** *Learned when:* the island did not appear after a rebuild until the app was uninstalled; an activity from the older binary was being adopted and updated invisibly.
- **Fixed width caps break with hours.** **"Always test a countdown at both mm:ss and H:MM:SS; never cap its width at the mm:ss size."** *Learned when:* the island timer was capped at 44 pt (compact) and 90 pt (expanded) and truncated or wrapped once an hour or more remained.

- **macOS UI tests need Developer mode and a real signature.** **"Always run `DevToolsSecurity -status` first, and sign the macOS test bundle with a real ad-hoc signature; never use `CODE_SIGNING_ALLOWED=NO` for a local run."** *Learned when:* the runner first \"hung before establishing connection\" (Developer mode off), then was killed (linker-only signature). Recipe and flags are in BUGS (macOS UI runner). **Check an admin tool's subcommand spelling against `strings <binary>` before trusting a silent success:** `automationmodetool enable-automation-mode-without-authentication` (wrong) just printed the status four times; the real name is `enable-automationmode-without-authentication`.
- **Local SwiftFormat is newer than CI.** **"Never run `swiftformat` over a whole file with the local 0.64 binary; CI pins 0.61.1, so it rewrites unrelated lines. Edit by hand and let CI decide."** *Learned when:* the local formatter reported a file as failing and reformatted 38 lines that CI accepts.

- **Picker tags must equal the catalog values.** **"Always bind a `Picker` selection to an element of the list it shows; never to a value built elsewhere that merely has the same name."** *Learned when:* the Settings city picker was blank because `City` is `Hashable` over all fields including latitude/longitude, and the bootstrap Toronto (43.6534, -79.3834) differs from the catalog's. `loadInitialState()` now selects the catalog copy matched by name.
- **The asset-catalog app icon is not loadable by name on iOS.** **"Always read the icon file name from Info.plist `CFBundleIcons` → `CFBundlePrimaryIcon` → `CFBundleIconFiles`; never call `UIImage(named: "AppIcon")`."** *Learned when:* the iOS header showed no icon in the simulator because that call returns nil.
- **Simulator control taps are in points.** **"Always convert screenshot pixels to points (iPhone 17 is 402×874) before tapping."** *Learned when:* taps computed from pixel coordinates missed their targets.
- **The "Location accuracy improved" migration alert covers first-launch screenshots.** **"Always dismiss it with Keep current before judging a layout."** *Learned when:* it hid the header in the first iPhone screenshots.
- **Verify a material fallback by gating, not by assuming.** **"Always test the pre-iOS 26 branch by temporarily gating `#available(iOS 99.0, *)`, then revert."** *Learned when:* only 27.x simulators were installed, so the `.ultraThinMaterial` / `.regularMaterial` fallback could not otherwise be seen.
- **macOS 27 hides status items when the menu bar is full.** **"Never conclude the status item is missing from the code before checking menu bar space."** *Learned when:* the Iqamah item was absent on a crowded menu bar.
- **CI SwiftFormat is strict about `#endif` indentation and `@ViewBuilder`.** **"Always re-indent content that follows an `#endif` inside a modifier chain, and drop `@ViewBuilder` on a computed property that does not need it."** *Learned when:* PR #168 failed SwiftFormat on exactly those two spots (fixed in `5ef54c0`).

- **Hardcoded `CFBundleVersion` in extension plists breaks uploads.** **"Always read `CFBundleVersion` of every `.app` and `.appex` inside the archive with PlistBuddy before exporting; never trust that a version bump reached every plist."** *Learned when:* the 1.9.0 (17) iOS export failed for the watch app, widget and Live Activity (build 15), and the macOS archive then showed `IqamahWidgetMac.appex` at 15. Plists that use `$(CURRENT_PROJECT_VERSION)` follow the bump; literals do not.
- **visionOS is iOS compatibility mode here.** **"Never try to archive `iqamah-iOS` for `generic/platform=visionOS`; the iOS archive is what Vision Pro runs."** *Learned when:* the destination was refused as a platform mismatch (target supports only iphoneos, `SUPPORTS_XR_DESIGNED_FOR_IPHONE_IPAD = YES`).
- **A TestFlight upload is a one-way step.** **"Never upload from a feature branch; merge the fix to `develop` first, then archive `develop`."** *Learned when:* the fix was verified in a local archive from a branch, then re-archived from `develop` after merge so the uploaded build matches what is on `develop`.

### **Working Tree**

- **Checkout discards uncommitted edits.** **"Never run `git checkout <file>` to drop a temporary test hack on a file that also holds uncommitted real edits; commit the real edits first, or remove the hack with an exact edit."** *Learned when:* reverting a temporary capture test with `git checkout` also discarded an uncommitted rename and assertion change in the same file, which had to be reapplied.
- **Never `git checkout <remote-ref> --` to peek at another branch.** **"Always use `git show <ref>:<path>` or a worktree; never detach HEAD in the working checkout."** *Learned when:* `git checkout -q origin/develop --` detached HEAD mid-session and needed a recovery checkout and a stash check.

---

## Self-Annealing Loop (AGENTS.md §7)

When a bug is resolved after significant debugging:

1. **Analyze** — Read the stack trace. Do not guess.
2. **Patch** — Fix the script in `tools/` using Swift.
3. **Test** — Verify the fix works.
4. **Update Architecture** — Record the learning in the relevant `architecture/` SOP so the error never repeats.

---

## Notes

- This file should grow over time as bugs are discovered and fixed
- Every lesson here must be referenced in the related BUG-XXXX entry
- Lessons should be actionable and specific, not vague principles
- Review this file before starting work on related areas

---

**Last Updated:** 2026-12-08 (release lessons: bundle versions, visionOS compat, upload from develop). Earlier: 2026-12-07 (iOS layout, icon and picker lessons; macOS 27 menu bar; SwiftFormat; git peek rule). Earlier: 2026-11-29 (simulator and device verification lessons from the iPad/Duo and Live Activity checks)
