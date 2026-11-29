# Persian (fa, Iran) translation notes

Region and script: Persian as written in Iran, Arabic script, RTL. Calendar wording: the app's Hijri calendar is the lunar one, so "Hijri" is written «هجری قمری» (Iran's civil calendar is the solar Hijri / Jalali one, so bare «هجری» would be ambiguous). Prayer times are «اوقات شرعی». Digits: literal digits in the source stay ASCII; formatted numbers follow the locale. Arrows `→` flipped to `←`; `›` kept; signed numbers and the formulas carry U+200E. Latin brand "Iqamah" never starts a sentence. No cognates needed (`docs/i18n/cognates/fa.json` unchanged, empty). `apply_translations.py fa --check --require-complete` passes; `check_catalogs.py --lang fa --require-glossary` exits 0 on a scratch copy with the translation applied.

| Id / key | English | Choice | Alternatives / doubt |
|---|---|---|---|
| glossary fajr / `prayer.fajr` | Fajr | اذان صبح | فجر, نماز صبح. Iranian prayer-time tables use «اذان صبح»; used everywhere Fajr appears. |
| `prayer.sunrise` | Sunrise | طلوع آفتاب | طلوع |
| `prayer.tahajjud`, `sunnah.tahajjud.subtitle` | Tahajjud / Night Prayer | تهجد / نماز شب | In Iran «نماز شب» is the usual name; both used |
| `prayer.duha`, `sunnah.duha.subtitle` | Duha / Morning Prayer | ضحی / نماز چاشت | |
| glossary sunnah, `Sunnah Times` | Sunnah Times | اوقات نافله | سنت is also used by Sunnis; «نافله» is the Iranian term for optional prayers. 'Sunni Sunnah fast' = روزهٔ مستحبی اهل سنت |
| `Hilal Watch` / `menu.moonSighting` | Hilal Watch / Moon Sighting | both رؤیت هلال | One name for one feature (the menu item opens the Hilal Watch window). Alternative: دیده‌بانی هلال |
| `moon.phase.waxingGibbous` / `waningGibbous` | Gibbous | احدب فزاینده / احدب کاهنده | «احدب» is the astronomy term but not everyday; alternatives ماه رو به کمال / ماه رو به نقصان |
| `moon.phase.*Quarter`, `popover.moon.*` | First / Last Quarter | تربیع اول / تربیع آخر | تربیع دوم |
| `Eid al-Adha` | Eid al-Adha | عید قربان | عید اضحی (accepted as alt) |
| `Laylat al-Bara'ah` | | شب برات (15 شعبان) | شب نیمه شعبان |
| `Annual: 27 Rajab` | Mab'ath an-Nabi | مبعث پیامبر اکرم | |
| `Adj` | abbreviation of Adjustment | تعدیل (whole word, no abbreviation) | تنظیم was avoided because «تنظیمات» is Settings. «تعدیل» used consistently for all adjustment strings; a native speaker may prefer another word |
| `Friday alone is discouraged…` | discouraged | مکروه | fiqh term; wording kept neutral for both Sunni and Shia |
| `Fasting is forbidden today` | forbidden | حرام | faithful to source |
| `calc.method.mwl.name` | Muslim World League | رابطه العالم الاسلامی | رابطهٔ جهان اسلام; Iranian media usage varies |
| `calc.method.egypt.short` | Egyptian | مصر | |
| `asr.method.standard` | Standard | استاندارد (شافعی/مالکی/حنبلی) | no established Persian label; ar uses الجمهور |
| `hilal.criterion.odeh/yallop` | | عودة / یالوپ | transliterations, spelling not verified |
| `HMNAO` text | HM Nautical Almanac Office | دفتر سالنامهٔ دریایی اعلیحضرت (HMNAO) | |
| `settings.launchAtLogin.*`, `Approve in Login Items`, error.locationServices* | System Settings paths | تنظیمات سیستم ← عمومی ← موارد ورود; حریم خصوصی و امنیت ← خدمات مکان | No Persian macOS/iOS resources on this Mac, so Apple's Persian names could not be checked; best guess |
| `Live Activity (Dynamic Island)` | | فعالیت زنده (Dynamic Island) | Apple's Persian name unverified; Dynamic Island kept Latin |
| `qibla.visionOS.worldTrackingUnsupported` | World tracking | ردیابی محیط | |
| `qiblah.panel.bearing` | Bearing | زاویه | آزیموت |
| `compass.*` | | N ش, E شر, S ج, W غ, NE ش‌شر, NW ش‌غ, SE ج‌شر, SW ج‌غ (ZWNJ inside) | N and NE share the letter ش; conventions vary |
| `complication.countdown.*`, `Iftar lead time` etc. | h / m | س / د (complications), «دقیقه» spelled out elsewhere | abbreviations may not be recognised on a watch face |
| `%@ · finished` | | %@ · پایان یافت | |
| `Hi-res`, `Odeh formula` | | LRM added before digits / final full stop | needs a device check in fa-IR |
| `hilal.evening.d29` etc. | 29th Evening | غروب 29ام | ordinal suffix with ASCII digits is a compromise to keep literal digits |
| `settings.language.nextLaunchNote.iOS` | | uses «دفعهٔ بعد» | register slightly colloquial |
| `notification.fasting.tomorrow.body` | Suhoor preparations begin tonight | آماده‌سازی سحری از امشب آغاز می‌شود | |
| `OK` | | تأیید | باشه (too informal) |

Plural: Persian has `one`/`other`; where the English had plural variants they were given identical forms keeping `%arg`, so a sign is never dropped. Not translatable by me with confidence: nothing was left untranslated.
