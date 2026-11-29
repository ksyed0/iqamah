# Arabic pilot: findings (Task 15a)

These are findings from wiring and runtime-checking the Arabic (`ar`) pilot. F0 was fixed in Task 15a; F1, F2, F3 and F5 were fixed in Task 15d (1762890, b5d961e, 3f99e35) and extended to system-language users whose effective language is `ar` in Task 15e. F4 and F6 stand as listed.

**Runtime setup:**
- iPhone 17 (57093A00…) and iPad mini (ACFD06D4…).
- Launch arguments: `--uitesting --uilanguage=ar -AppleLanguages (ar)`. The language override is in memory only.
- Screenshots are in this folder.

**Not checked:**
- macOS UI: the macOS UI runner hangs on this machine.
- iPhone Duo inner screen: cannot be lit headlessly.
- visionOS: not touched.
- Watch UI: verified by build and bundle contents only.
- Widgets, Live Activity and the menu bar in RTL.
- Hilal map: it is an MKMapView, so geographic and low risk, but it was not opened at runtime.

## F0: The Qibla compass mirrored under RTL (fixed in 2f0b379)
- **What happened:** on the iPhone Qiblah tab, the compass was drawn mirrored. East (ق) was on the left, the degree labels were swapped (315 upper-right), and the Ka'bah marker sat at the mirrored bearing, about 305° instead of 54.6°. Users would face the wrong direction.
- **Why:** the iPad two-panel view already pinned `.leftToRight` at its call site, but `QiblahView` did not.
- **Fix:** `QiblahCompassView` now pins `.environment(\.layoutDirection, .leftToRight)` itself. English rendering is unchanged.
- **Evidence:** `iphone17-qibla-before-fix.png` vs `iphone17-qibla.png` and `ipadmini-qibla.png`.
- **Wider risk:** the same bug class affects any forced-RTL or Urdu/Persian launch.

## F1: `String(format:)` with no locale ignores Arabic plural rules (FIXED in 1762890 + b5d961e, 3f99e35)
- **Fix:** both call sites now go through `L10n.format(L10n.string(…), language:, arguments:)` (IqamahCore `DisplayLocale.swift`). For an explicit non-English launch language it calls `String(format:locale:)` with `AppLocale.make(...)`; for `system`/English it is the exact old `String(format:)` call, so English stays byte-identical ("Full, 1 days old" included).
- **Evidence:** Core fixture tests and hosted iOS tests against the production `ar.lproj`: n = 1, 2, 3, 11 give one/two/few/many for `prayerRow.a11y.adjusted` and `moon.phase.a11y`. No other `String(format:)` formats a catalog plural (grep of all targets).
- **Still not verified:** the three SwiftUI `Text` plural keys (`%lld minute adjustment`, `Current adjustment: …`, `%@ adjustment: …`); they resolve through the injected `\.locale` and were not probed in VoiceOver.
- **Original finding:**
- **Call sites:**
  - `prayerRow.a11y.adjusted` in `iqamah/Views/PrayerTimesComponents.swift`
  - `moon.phase.a11y` in `iqamah/Views/PrayerTimesView.swift`
- **What happens:** both format the catalog value with `String(format:)` and no locale. A probe against the built `ar.lproj` resolved only one/other: n = 2 gave "2 يوم" (expected يومان) and n = 3 gave "3 يوم" (expected "3 أيام"). This happened even with `-AppleLanguages (ar)`.
- **What works:** `String(format:locale: Locale(identifier: "ar"), …)` selects all six forms.
- **Effect:** the six Arabic forms added for these keys do not take effect at runtime yet. Only Arabic VoiceOver is affected; English one = other, so it is unaffected.
- **Fix (not done):** pass the app's `AppLocale` to `String(format:locale:)`.
  - Safe for `prayerRow.a11y.adjusted`, which has no `%@`.
  - For `moon.phase.a11y`, a locale-aware format inserts U+2068/U+2069 isolates around `%@` and may localise digits. It needs an English VoiceOver/snapshot check.
- **Not verified:** keys resolved through SwiftUI `Text` (`%lld minute adjustment`, `Current adjustment: …`, `%@ adjustment: …`). They should follow the environment locale.

## F2: Dates and times use the English format under ar (FIXED in 1762890 + 3f99e35)
- **Cause:** the Task 5 `en_US` pins, not the in-memory `--uilanguage` path.
- **Fix:** `DisplayLocale` in IqamahCore. `system` and English keep the exact old output (en_US for fixed patterns, the current locale for `timeStyle` sites); an explicit shipped non-English language uses `AppLocale.make`. Gregorian dates use a localized template (Gregorian calendar forced) on that path only. Every `TODO(i18n Task 9)` date marker is resolved; see `docs/i18n/date-format-audit.md`.
- **Evidence:** `iphone17-times.png` / `ipadmini-times.png` (re-captured; the iPad mini was in landscape) show «السبت، 28 نوفمبر، 2026» and «6:02 ص». UI test `testArabicLaunchDateHeadersAreArabic` (Arabic, no Latin) and `testEnglishDateHeadersHaveNoArabicScript` pass on iPhone 17 and iPad mini. macOS snapshots are unchanged.
- **Original finding:**
- **Seen on the Times tab:** "Saturday, November 28, 2026" and "6:02 AM" (no ص/م), on both devices. Settings shows "مثال: 1:30 م" only because that is a catalog string.
- **Undecided cause:** either the display formatters don't use `AppLocale` (spec §6.1 / §6.3; Task 5 pinned them to `en_US` with `TODO(i18n Task 9)` markers that were never revisited), or this is an artefact of the in-memory `--uilanguage` path. Needs investigation.

## F3: The Hijri month name is English and truncated (FIXED in 1762890 + 3f99e35)
- **Fix:** one Core function, `HijriMonthNames.name(month:language:style:)`, replaces the four arrays (phone/Mac, watch short spellings, PrayerCalculator, MoonHijriHelpers). English returns the old arrays exactly (tested for all 12 months, both styles); an explicit language returns Foundation's Umm al-Qura month symbols. `HijriDateText` formats the full date with the language's pattern and era, so the header reads «18 جمادى الآخرة، 1448 هـ» and fits on the iPhone. The macOS popover, widgets (entry language) and the Live Activity content (live language) use the same functions.
- **Original finding:**
- **Seen:** "18 Jumada al-Thani 144…" in the Times header under ar, truncated on the iPhone.
- **Expected:** spec §6.3 requires Foundation's localised Hijri month names, with no English fallback.
- **Likely cause:** same as F2 (the hardcoded English Hijri month arrays kept in Task 5).

## F4: Truncation and layout
- **Settings → Asr segmented control (iPhone):** "الجمهور (الشافعي/المالكي/الـ…" is truncated. Pre-existing: English "Standard (Shafi'i/Maliki…" is truncated too. The iPad shows it in full.
- **Settings → City picker:** shows no value in Arabic or English. Pre-existing and not related to Arabic (the `--uitesting` Toronto seed does not match `cities.json`).
- **iPhone Settings, Auto-detect toggle:** the label wraps to two lines. This is acceptable.
- **Calculation section header:** the SF Symbol `function` renders as Apple's localised «د(س)». This is expected system behaviour.
- **Language row:** shows «لغة النظام» plus the next-launch note under the in-memory override. This is expected: the override is never persisted.

## F5: VoiceOver labels are joined with a Latin comma (FIXED in b5d961e)
- **Fix:** catalog key `a11y.listSeparator` (en ", ", ar «، », needs_review). `ListFormatter` was rejected because it would change English to "a, b, and c". The grep found no other assembled label joined with ", ".
- **Original finding:**
`accessibilityDescription` in `PrayerTimesComponents.swift` joins its parts with `", "`. Arabic VoiceOver therefore gets a Latin comma, not «، ». Other assembled labels may do the same.

## F6: The plural exemption removal reaches other languages
Removing `prayerRow.a11y.adjusted` from `plural-exempt.json` means ru, fr, es, it, pt-BR and bs must also supply plural forms for it in their waves. This is intended.

## Remaining after Task 15d
- **System language on an Arabic device: FIXED in Task 15e.** `"system"` now resolves to the shipped localization that best matches the OS preferences (`L10n.effectiveLanguage`, the rule `LanguageEnvironment.resolve` and Foundation already used). `L10n.string`, dates, times, Hijri month names and plurals all follow it. Before the fix, `L10n.string` used the raw first preference, so `["ur-PK", "ar-SA"]` gave English strings next to the Arabic bundle text. Users whose effective language is English are byte-identical.
- **Live Activity:** `shortHijri` splits the Hijri string on spaces, so the Arabic text breaks as «18 جمادى» / «الآخرة،». The LA and the inline widget times use `.formatted(.dateTime…)` with `Locale.current`, not the app language. Not checked at runtime.
- **Hijri day offset:** English keeps the old unwrapped `day + offset` (it can show day 0 or 30/31). Arabic shifts the date, so it can cross a month boundary correctly. The two paths can therefore differ on boundary days with a non-zero offset.
- **Not visually checked:** the macOS popover, status item and adhaan banner in Arabic. The visionOS ornament does not build and is unverified. The watch has no language source until WCSession carriage (Task 11); its header code is covered by the Core tests only.
- **`moon.phase.a11y` in Arabic:** the locale-aware format adds U+2068/U+2069 isolates around the phase name. This is expected for Arabic VoiceOver and English is unaffected.

## F7: Beta label for system-language Arabic users (owner decision, not changed)
A user on System Language whose device is Arabic sees the Arabic UI. The Beta mark appears only on the picker rows («العربية · Beta»), because the badge is shown next to the selected value only when Arabic is chosen explicitly. Whether such users should see a Beta notice is an owner decision.

**Decided 2026-11-29 (owner: options b + a), implemented on `feat/i18n-waves-bug-0086`:** the System row gets the Beta mark ("System Language · Beta") whenever System resolves to a Beta language, and a one-time dismissible notice ("Translation preview", with "Report a translation issue" and OK) appears the first time the app runs in each Beta language (explicit pick, applied at the next launch, or via System). English-effective users see neither. Shown on iOS, iPadOS and macOS; not on the watch or in widgets. Seen state is local UserDefaults. UI-test launches skip it unless `--show-beta-notice` is passed.

## F8: Other follow-ups recorded in the 15a–15d review
- **iPhone Qibla rotation:** `.rotationEffect(-heading)` in `QiblahView.swift` (~113 portrait, ~131 iPad landscape) is applied outside `QiblahCompassView`'s left-to-right pin. A rotation should not mirror, but this has not been verified with a real heading under `ar`. It needs a device pass.
- **English plural bug kept on purpose:** `moon.phase.a11y` reads "Full, 1 days old" in English (the `one` form says "days"). It is preserved byte-identical for Step 0 and must be fixed deliberately later, together with its snapshot and VoiceOver check.

## F9: Strings that stay English under Arabic (BUG-0086)
- Adhaan and alert-tone names (`Adhaan.swift` ~L54–85) are English literals.
- `IqamahError` messages (`ModelsIqamahError.swift` ~L49–95) are English literals.
- The adhaan/alert pill VoiceOver labels in `PrayerRowMobileView.swift` (~L157, ~L161) put the English adhaan name into a translated sentence.

The Arabic UI therefore mixed languages in these places. Registered as BUG-0086.

**Fixed 2026-11-29 (branch `feat/i18n-waves-bug-0086`):** the names, the error messages and the pill labels now resolve through `L10n` (IqamahCore catalog keys `adhaan.name.*`, `error.*`), with `ar` values in state `needs_review`. The same macOS pill labels in `PrayerTimesComponents.swift` and the banner's "<name> · playing" line were fixed too. English output is byte-identical (tests compare with the old literals).

## F10: Qibla heading in landscape (BUG-0084)
`QiblahHeadingObserver` now sets `headingOrientation` from the interface orientation, for both the Qiblah tab and the iPad two-panel compass. The mapping is unit-tested, but the landscape heading has not been checked on a device.

## Verified OK
- Prayer rows mirror (also covered by `testArabicLaunchShowsArabicAndMirrors`).
- The iPad mini two panels mirror: today is on the right.
- The tab bar order mirrors.
- The moon-phase icon does not flip: same lit side as English.
- Arabic strings render throughout Times, Qibla and Settings, and the picker shows ar as Beta in the unit tests.
