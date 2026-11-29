# Date format audit (Task 5, ENH-0019 Step 0)

Classification: **machine** = keys/identifiers/persistence (now `MachineDateFormat.dayKey`, `en_US_POSIX` + Gregorian);
**display** = shown to the user. Task 5 pinned display sites that
would change English output under a template/`FormatStyle` to `Locale(identifier: "en_US")`
with `// TODO(i18n Task 9): use selected app locale`; those pins were later found to differ from the base and were removed (see the note below the table). Line numbers are post-change.

| File | Line | Formatter / format string | Class | Action |
|---|---|---|---|---|
| iqamah/AppDelegate.swift | ~263 | `yyyy-MM-dd` (announce key) | machine | `MachineDateFormat.dayKey(now, .current)` |
| iqamah/iOS/NotificationScheduler.swift | ~97 | `yyyy-MM-dd` (notification id) | machine | `MachineDateFormat.dayKey(day, .current)` |
| IqamahWatch/WatchNotificationScheduler.swift | ~41 | `yyyy-MM-dd` (notification id) | machine | `MachineDateFormat.dayKey(day, .current)` |
| Packages/IqamahCore/.../FastingNotificationPlanner.swift | ~77 | `yyyy-MM-dd` (identifier) | machine | `MachineDateFormat.dayKey(date, timezone)` |
| iqamah/Views/PrayerTimesView.swift | ~526 | `yyyy-MM-dd` (announce key, city tz) | machine | `MachineDateFormat.dayKey(now, tz)` |
| Packages/IqamahCore/.../Location.swift | ~150 | `ISO8601DateFormatter` | machine | none needed (already locale-independent) |
| Packages/IqamahCore/.../PrayerTimes.swift | ~40 | `HH:mm` / `h:mm a` | display | pinned en_US + TODO (template would change output). **Pin removed (fix wave): current locale for English, as base. Task 15d: follows launch language** (`timeFormatter(language:)` → `DisplayLocale.configureTime`) |
| Packages/IqamahCore/.../PrayerCalculator.swift | ~223 | `EEEE, MMMM d, yyyy` | display | pinned en_US + TODO. **Task 15d: follows launch language** (`formattedGregorianDate(language:)`; ar uses template `EEEEMMMMdyyyy`, Gregorian forced) |
| iqamah/FastingNotificationScheduler.swift | ~163 | `timeStyle = .short` | display | left on current locale + TODO (a pin would change 12h/24h for non-en_US regions). **Task 15d: follows the live app language** when explicit non-English; current locale otherwise |
| iqamah/Views/Shared/FastingBanner.swift | ~115 | `timeStyle = .short` | display | `fmt.locale = @Environment(\.locale)` (equals current locale in app; snapshots inject en_US). **Task 15d:** already follows the launch language via the Task 10 root injection; TODO removed |
| iqamah/Views/AdhaanBannerView.swift | ~151 | `HH:mm` / `h:mm a` | display | pinned en_US + TODO. **Task 15d: follows launch language** (`configureTime`) |
| iqamah/Views/MenuBarPopoverView.swift | ~251, ~253 | `EEEE, d MMM yyyy`; Hijri `d MMMM yyyy` | display | pinned en_US + TODO. **Task 15d: follows launch language** (template `EEEEdMMMyyyy` + `HijriDateText`); English unchanged incl. Foundation's "Jumada II" |
| iqamah/Views/HilalWatch/HilalWatchView.swift | ~136 | `MMMM yyyy` | display | pinned en_US + TODO. **Task 15d: follows launch language** (template `MMMMyyyy`) |
| iqamah/iOS/visionOS/NextPrayerOrnament.swift | ~77 | Hijri `d MMMM` | display | pinned en_US + TODO. **Task 15d: follows launch language** (template `dMMMM`; visionOS does not build, unverified) |
| IqamahWatch/PrayerTimesTab.swift | ~64, ~158 | `HH:mm` / `h:mm` | display | pinned en_US + TODO. **Task 15d: follows launch language** (`configureTime`) |
| IqamahWidget/IqamahWidget.swift | ~239 | `h:mm` | display | pinned en_US + TODO. **Task 15d: follows the entry's language** (`configureTime`) |
| IqamahWatchWidget/IqamahWatchWidget.swift | ~95 | `timeStyle = .short` | display | left on current locale + TODO. **Task 15d: follows the entry's language** when explicit non-English; current locale otherwise |
| IqamahWidget/InlineWidgetView.swift, IqamahLiveActivity/PrayerLiveActivityView.swift, IqamahWatch/PrayerTimesTab.swift (weekday) | various | `.formatted(.dateTime...)` | display | already FormatStyle; unchanged (Task 15d: watch weekday follows the launch language; widget/LA `.dateTime` still `Locale.current`) |
| iqamah/Views/PrayerTimesView.swift | ~422 | hardcoded Hijri month array | display | kept + TODO: Foundation English names differ ("Rabiʻ I", "Dhuʻl-Hijjah"). **Task 15d: follows launch language** via `HijriMonthNames`/`HijriDateText` (English array unchanged) |
| IqamahWatch/PrayerTimesTab.swift | ~94 | hardcoded Hijri month array (abbreviated, e.g. "Rabi' I") | display | kept + TODO (same reason). **Task 15d: follows launch language** via `HijriMonthNames.name(style: .short)` (English array unchanged) |
| Packages/IqamahCore/.../PrayerCalculator.swift | ~206 | hardcoded Hijri month array | display | kept + TODO (same reason; not in original brief list). **Task 15d: follows the given language** via `HijriMonthNames`/`HijriDateText` (English array unchanged) |
| Packages/IqamahCore/.../MoonHijriHelpers.swift | ~24 | hardcoded Hijri month array | display | kept + TODO (same reason; not in original brief list). **Task 15d: follows the given language** via `HijriMonthNames`/`HijriDateText` (English array unchanged) |

Note (corrected in the whole-branch review fix wave): the `en_US` pins above were **not** byte-identical to the base (`3839704`). The base set no locale on these formatters, so they used the user's current locale: en_GB/en_AU showed "pm" (the pin showed "PM"), an en_SA-style locale's own calendar applied to the date line (the pin forced Gregorian), and `@numbers=` overrides applied. The pins are removed. For an English effective language every fixed-pattern site now leaves `formatter.locale` unset, exactly as base did. A non-English effective language formats the same patterns in its own locale (`AppLocale.make`). Covered by `BaseLocaleBehaviourTests`.

Hijri month names from Foundation (`Calendar(identifier: .islamicUmmAlQura).monthSymbols`, en):
Muharram, Safar, Rabiʻ I, Rabiʻ II, Jumada I, Jumada II, Rajab, Shaʻban, Ramadan, Shawwal, Dhuʻl-Qiʻdah, Dhuʻl-Hijjah.
English keeps the app's own spellings (Task 15d outcome: `HijriMonthNames` English arrays unchanged); a non-English effective language uses Foundation's month names for its locale and never an English name (spec §6.3, Task 15e).

Snapshot tests (`Tests/SnapshotTests.swift`): render helpers now inject `.environment(\.locale, en_US)`.

## Task 15d update (Arabic pilot F2/F3)

One Foundation-only rule in `IqamahCore/Services/DisplayLocale.swift`: `"system"` and any English
code keep the exact pre-15d output (the `en_US` pin for fixed patterns, the current locale for
`timeStyle` sites); an explicit shipped non-English language (today `ar`) uses
`AppLocale.make(...)`. Gregorian dates switch to a localized template only on that path. Hijri
month names come from `HijriMonthNames` (English arrays unchanged; Foundation's Umm al-Qura
symbols for explicit languages) and full Hijri dates from `HijriDateText`. All
`TODO(i18n Task 9)` date markers are resolved.

## Task 15e update (effective language for "system")

`"system"` now resolves through `L10n.effectiveLanguage` (the shipped localization that best matches
the OS preferences, the same rule as `LanguageEnvironment.resolve`) in `L10n.string`, `DisplayLocale`,
`HijriMonthNames`, `HijriDateText` and `L10n.format`. A system user whose effective language is
English (`["en-GB"]`, `["fr"]`, `[]`, …) gets exactly the output above; one whose effective language is
Arabic (`["ar"]`, `["ur", "ar"]`, `["fr-FR", "ar"]`) gets the Arabic path, consistent with the
Arabic strings and RTL the system already shows.
