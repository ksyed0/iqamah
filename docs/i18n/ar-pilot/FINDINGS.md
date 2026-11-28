# Arabic pilot: findings (Task 15a)

These are findings from wiring and runtime-checking the Arabic (`ar`) pilot. Only F0 is fixed; the rest are listed, not fixed.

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

## F1: `String(format:)` with no locale ignores Arabic plural rules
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

## F2: Dates and times use the English format under ar
- **Seen on the Times tab:** "Saturday, November 28, 2026" and "6:02 AM" (no ص/م), on both devices. Settings shows "مثال: 1:30 م" only because that is a catalog string.
- **Undecided cause:** either the display formatters don't use `AppLocale` (spec §6.1 / §6.3; Task 5 pinned them to `en_US` with `TODO(i18n Task 9)` markers that were never revisited), or this is an artefact of the in-memory `--uilanguage` path. Needs investigation.

## F3: The Hijri month name is English and truncated
- **Seen:** "18 Jumada al-Thani 144…" in the Times header under ar, truncated on the iPhone.
- **Expected:** spec §6.3 requires Foundation's localised Hijri month names, with no English fallback.
- **Likely cause:** same as F2 (the hardcoded English Hijri month arrays kept in Task 5).

## F4: Truncation and layout
- **Settings → Asr segmented control (iPhone):** "الجمهور (الشافعي/المالكي/الـ…" is truncated. Pre-existing: English "Standard (Shafi'i/Maliki…" is truncated too. The iPad shows it in full.
- **Settings → City picker:** shows no value in Arabic or English. Pre-existing and not related to Arabic (the `--uitesting` Toronto seed does not match `cities.json`).
- **iPhone Settings, Auto-detect toggle:** the label wraps to two lines. This is acceptable.
- **Calculation section header:** the SF Symbol `function` renders as Apple's localised «د(س)». This is expected system behaviour.
- **Language row:** shows «لغة النظام» plus the next-launch note under the in-memory override. This is expected: the override is never persisted.

## F5: VoiceOver labels are joined with a Latin comma
`accessibilityDescription` in `PrayerTimesComponents.swift` joins its parts with `", "`. Arabic VoiceOver therefore gets a Latin comma, not «، ». Other assembled labels may do the same.

## F6: The plural exemption removal reaches other languages
Removing `prayerRow.a11y.adjusted` from `plural-exempt.json` means ru, fr, es, it, pt-BR and bs must also supply plural forms for it in their waves. This is intended.

## Verified OK
- Prayer rows mirror (also covered by `testArabicLaunchShowsArabicAndMirrors`).
- The iPad mini two panels mirror: today is on the right.
- The tab bar order mirrors.
- The moon-phase icon does not flip: same lit side as English.
- Arabic strings render throughout Times, Qibla and Settings, and the picker shows ar as Beta in the unit tests.
