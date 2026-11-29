# Urdu (ur) translation notes

Translator: Claude. Region/script: Urdu as used in Pakistan, Arabic script, neutral (not Nastaliq-specific), RTL. Every leaf is `needs_review`; no native review yet. The side files pass `apply_translations.py ur --check --require-complete`, and the six catalogs pass `check_catalogs.py --lang ur --require-glossary` on a scratch copy (the controller must re-run on the real catalogs).

## Decisions that apply everywhere

- **Register:** polite "آپ" form, imperative with "کریں". Urdu full stop "۔" and comma "،" are used in sentences.
- **Brand:** "Iqamah" stays Latin. Sentences are worded to start in Urdu script (ایپ Iqamah ...) so the bidi paragraph is RTL.
- **Apple terms** were taken from the Urdu resources in the iOS 27.2 simulator runtime: سیٹنگ (Settings), عام (General), رازداری اور تحفظ (Privacy & Security), لوکیشن کی خدمات (Location Services), لاک اسکرین, لائیو سرگرمیاں (Live Activities), اطلاعات (Notifications), شیئر کریں, میوٹ / اَن میوٹ, ری سیٹ کریں, برطرف کریں (Dismiss), بیٹا (Beta), ٹھیک ہے (OK), ہو گیا (Done). "Dynamic Island" and "Login Items" were not found in Urdu: Dynamic Island is kept Latin; "لاگ اِن آئٹمز" is my rendering. macOS has no Urdu System Settings on this Mac, so "سسٹم سیٹنگ ← عام ← لاگ اِن آئٹمز" is built from iOS terms.
- **Location** is the loanword لوکیشن (Apple's Urdu), not مقام.
- **Arrows:** `→` flipped to `←` (Calc'd ← ترمیم ← حتمی, Open main window ←, settings paths); `›` kept.
- **LRM (U+200E)** added before signed numbers (`%1$@%2$lld` in the Hijri day offset and the watch adjustment), around number ranges and `×` / `°` groups (13–15, 3072 × 2304, 2°×2°, 60°) and the coordinate ranges in `error.invalidCoordinates`. Needs a device pass in an Urdu locale.
- **Digits:** only literal ASCII digits (24, 25, 29ویں, 13:30, 737) appear; formatted numbers are left to specifiers.
- **Plurals:** Urdu has one/other; the noun منٹ / دن does not inflect after a numeral, so both forms are identical and keep `%arg` (the minus sign is never dropped).
- **Minute/hour abbreviations** (plural-exempt keys, watch, complication): full word منٹ for minutes; گھ for hours in `complication.countdown.hoursMinutes`.
- **Compass:** ش (north), ج (south), مش (east), مغ (west); intercardinals use a no-break space (ش مش, ش مغ, ج مش, ج مغ). The allowlist exempts compass keys only for Latin languages, so Urdu letters are required.
- **Uppercase-styled English** (CLOSE, STOP, NEXT, TIME FOR PRAYER) uses plain words.
- **Cognates:** none needed; `docs/i18n/cognates/ur.json` is left as is (empty). Latin words kept inside Urdu strings: Iqamah, GPS, ISNA, MWL, HMNAO, Dynamic Island, iPhone, Mac, ICOP, ARCL/ARCV, symbols q, W, V, A–F.

## Uncertain terms and strings

| id / key | English | choice | alternatives / why |
|---|---|---|---|
| glossary `duha`, `prayer.duha` | Duha | چاشت | ضحیٰ; چاشت is the common Pakistani name, ضحیٰ the Arabic form (alt). `sunnah.duha.subtitle` is "دن چڑھے کی نماز". |
| glossary `sunrise` | Sunrise | طلوع آفتاب | اشراق is the optional prayer after sunrise, not the time marker. |
| glossary `isha` | Isha | عشاء | عشا also common (alt). |
| glossary `hilal` / `moon-sighting`, `Hilal Watch` | Hilal Watch | رویت ہلال | Established Pakistani term (Ruet-e-Hilal); written without kasra. Alternative "ہلال نگرانی" rejected as unnatural. |
| glossary `laylat-al-baraah` | Laylat al-Bara'ah | شب برات | Established Urdu name; some scholars avoid it, flag for owner. |
| glossary `mabath` | Mab'ath an-Nabi | بعثت نبوی | Urdu usage varies (یوم بعثت, عید المبعث among some Shia communities). |
| glossary `calc-isna` | ISNA | اسلامک سوسائٹی آف شمالی امریکا | Common press form is "نارتھ امریکہ"; short label stays ISNA. |
| glossary `calc-egypt` | Egyptian General Authority of Survey | مصری جنرل اتھارٹی برائے سروے | Descriptive; no established Urdu name found. |
| `calc.method.karachi.name` | University of Islamic Sciences, Karachi | جامعہ علوم اسلامیہ، کراچی | The institution's own Urdu name; the English form is also widely used. |
| `calc.method.tehran.name` | Institute of Geophysics, University of Tehran | انسٹی ٹیوٹ آف جیو فزکس، جامعہ تہران | Transliterated "Geophysics". |
| `asr.method.standard`, watch `Standard` | Standard | معیاری | Translates the meaning; جمہور is an alt (as in ar). A lay user may not know what "معیاری" means for Asr, the phone label adds (شافعی/مالکی/حنبلی). |
| `Adjustments`, `Adj`, `Calc'd`, `Final` | adjustment | ترمیم / ترامیم, حساب شدہ, حتمی | "ایڈجسٹمنٹ" (loanword) is the alternative; ترمیم chosen for brevity. |
| `Settings` | Settings | سیٹنگ | Apple's own Urdu string is the singular سیٹنگ; "سیٹنگز" is the colloquial plural. |
| `Civil`, `Tabular` | Hijri calendar variants | سول, جدولی | "شہری" for Civil rejected as ambiguous. |
| `Fasting is forbidden today` | prohibited | آج روزہ رکھنا حرام ہے | fiqh wording; "منع" is milder. |
| `Friday alone is discouraged...` / Saturday | discouraged | پسندیدہ نہیں | "مکروہ" is the fiqh term (as in ar draft) but strong; softened wording, flag for a scholar. |
| `Shia tradition: commemoration day` | | شیعہ روایت کے مطابق: یادگاری دن | Check respectfulness / accuracy for Tasu'a. |
| `Annual: 6 days of Shawwal` | | شوال کے 6 روزے | "دن" is the literal; "روزے" matches the comment. |
| `Annual: Ashura (9+10 Muharram)` | | (9 اور 10 محرم) | "+" written as "اور" to avoid a bidi flip. |
| `Hilal Watch` family `hilal.visibility.*` | visibility categories | آسانی سے نظر آنے والا, اچھے حالات میں نظر آنے والا, بصری آلے کی ضرورت پڑ سکتی ہے, نظر نہیں آتا | Wording only. |
| `moon.phase.*Gibbous` | Gibbous | تقریباً پورا چاند | Technical "محدب" rejected as unfamiliar. |
| `moon.phase.newMoon` | New Moon | نیا چاند | Astronomical new moon, not a visible crescent. |
| `popover.moon.*` | very short labels | پہلی چوتھائی / آخری چوتھائی / پورا / نیا / گھٹتا / بڑھتا | "پہلی چوتھائی" (13 chars) may be long for the popover; check layout. |
| `hilal.criterion.odeh`, `yallop` | Odeh, Yallop | عودہ, یالوپ | Name transliterations; spelling of Yallop (یالوپ vs یلوپ) unverified. |
| `hilal.sighting.arcl` / `arcv` | Arc of Light / Vision | قوس نور / قوس رؤیت | Translated (same approach as ar after review); symbols ARCL/ARCV kept in the descriptions. |
| `The S-Curve` | | S کی شکل کا خم | Latin S inside Urdu text. |
| `Crescent visibility ... ecliptic` | | "ایکلپٹک" kept as a loanword | "ایکلپٹک"/"مدار شمس" alternative. |
| `Her Majesty's Nautical Almanac Office...` | HMNAO | ہر میجسٹی کے نوٹیکل المناک آفس (HMNAO) | Office name transliterated. |
| `Live Activity (Dynamic Island)` | | لائیو سرگرمی (Dynamic Island) | Apple's Urdu plural is لائیو سرگرمیاں; singular used for one toggle. Dynamic Island kept Latin (no Apple Urdu string found). |
| `Prayer haptics` | | نماز پر ہیپٹک | Apple writes ہیپٹک. |
| `complication.countdown.hoursMinutes` | 2h 14m | %1$lld گھ %2$lld منٹ | گھ for hours is not Apple style; "گھنٹے" is too long for a complication. |
| `%@ at %@`, `prayerRow.a11y.atTime`, `until %@ at %@`, `at %@ · %@` | "at <time>" | بوقت %@ (formal) | Alternative is "%@ پر"; chosen بوقت consistently. |
| `Today · %@` / `Tomorrow · %@` | | آج / کل | "کل" also means yesterday; context (iPad lists) makes it clear. |
| `NEXT` | next badge | اگلی | Feminine, agrees with the implied نماز. |
| `qiblah.panel.from` / `to` | From / To | آغاز / منزل | Labels above city names; plain "از" / "تک" alternatives are weaker. |
| `compass.*` | | ش ج مش مغ | Urdu has no one-letter distinction between مشرق and مغرب, so two letters are used; two-letter forms for intercardinals are my invention. |
| `moveAlert.currentLocationFallback` | your current location | موجودہ لوکیشن | Inserted into "آپ %@ میں ہیں"; reads "you are in current location". |
| `error.*` | developer-facing messages | straightforward | Arguments may stay English. |
| `betaNotice.title` | Translation preview | ابتدائی ترجمہ | Matches `settings.language.beta` (بیٹا). |
| `settings.launchAtLogin.*` | Login Items path | سسٹم سیٹنگ ← عام ← لاگ اِن آئٹمز | See Apple terms above; macOS path unverified in Urdu. |
| `e.g. 1:30 PM` | | مثلاً 1:30 PM | "PM" left Latin because the source is a literal example. |
| `29th` / `30th` | | 29ویں / 30ویں | Ordinal suffix ویں attached to the ASCII digits. |
