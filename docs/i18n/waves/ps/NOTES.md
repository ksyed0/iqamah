# Pashto (ps) translation notes

Translator: Claude (Sonnet 5.5). Low-resource, held language: no native review, nothing here is verified by a speaker. Every leaf is `needs_review`. Gates (check_catalogs source + `--lang ps --require-glossary`) were run on a scratch copy of the repo and pass; the shared catalogs were not touched.

## Decisions that apply everywhere
- **Variety and script:** Afghan standard Pashto, Arabic script with Pashto letters (ډ ټ ړ ښ ګ ږ ې ۍ ڼ). Pashto ک/ی/ې forms, not Arabic ك/ي. RTL.
- **Prayer names** are the time words used in Afghanistan: سهار, غرمه, مازیګر, ماښام, ماسخوتن (Isha), plus لمر راختل (sunrise), چاښت (Duha), تهجد. In running text "prayer" is لمونځ, genitive لمانځه.
- **Fasting vocabulary:** روژه, سحرۍ (Suhoor), افطار, رمضان. Eid is اختر: کوچنی اختر (al-Fitr), لوی اختر (al-Adha), Afghan usage.
- **Register:** polite plural imperative (کړئ / وکړئ), "tap" = ټک وکړئ; no slang.
- **Brand:** Iqamah stays Latin; no sentence starts with it (word order or a leading Pashto word such as اپلیکېشن / د).
- **Digits:** literal digits stay ASCII (24, 29, 13–15, 9+10, 3072 × 2304); formatted numbers come from specifiers.
- **Bidi:** U+200E (LRM) before signed numbers (`Hijri day offset`, watch `%@: %@%lldm`) and before literal negatives in `error.invalidCoordinates`. Arrows flipped (→ becomes ←: `Calc'd`, `Open main window`, System Settings path); `›` kept. Physical left/right in Qibla turn hints not mirrored (کیڼ / ښي).
- **Compass:** ش ج خ ل (N S E W; ختیځ / لوېدیځ), intercardinals with NBSP (ش خ, ش ل, ج خ, ج ل).
- **Minutes:** plural nodes use دقیقه (one) / دقیقې (other) and keep the number in every form. Plural-exempt strings (`Iftar lead time`, notifications, `prayerRow.a11y.adjusted`) use plain دقیقې; the "1 دقیقې" case is slightly ungrammatical. Watch/complication use the abbreviations دق (min) and س (h), unverified.
- **Apple terms:** Apple does not ship Pashto, so System Settings path, Login Items, Privacy & Security, Location Services, Dynamic Island, GPS, iPhone, Mac, Watch are kept in Latin. "Lock screen" = د لاک سکرین. "Live Activity" translated descriptively as ژوندۍ فعالیت.
- **Cognates file:** MWL, ISNA, HMNAO (acronyms used as whole values).

## Uncertain items
| id / key | English | choice | alternatives / why unsure |
|---|---|---|---|
| dhuhr / `prayer.dhuhr`, `widget.prayer.dhuhrShort` | Dhuhr / Zuhr | غرمه | ماسپښین (Pakistani Pashto, also used for PM in `e.g. 1:30 PM`); the Zuhr widget label is the same word |
| isha | Isha | ماسخوتن | ماخستن |
| sunrise | Sunrise | لمر راختل | لمر ختل (also means "east") |
| duha | Duha | چاښت | ضحی |
| `sunnah.duha.subtitle` | Morning Prayer | د سهار نفل | Avoids صلاة الصبح (= Fajr); could be mistaken for Fajr, no better short term |
| `sunnah.tahajjud.subtitle` | Night Prayer | د شپې لمونځ | |
| eid / eid-al-fitr / eid-al-adha | Eid terms | اختر / کوچنی اختر / لوی اختر | عید الفطر / عید الاضحی (formal, understood) |
| laylat-al-baraah | Laylat al-Bara'ah | شب برات | Afghan/Persian-influenced; Arabic ليلة البراءة |
| mabath | Mab'ath an-Nabi | مبعث النبي | Pashto paraphrase د نبي بعثت |
| ayyam-al-beed | white days | ایام البیض | سپینې ورځې (plain Pashto) |
| arafah | Day of Arafah | د عرفې ورځ | genitive عرفې listed as alt |
| dhul-hijjah | Dhul-Hijjah | ذوالحجه | ذي الحجه |
| calc-mwl | Muslim World League | د اسلامي نړۍ رابطه | No established Pashto name found (calque of رابطة العالم الإسلامي); short label stays MWL |
| calc-isna / calc-egypt / calc-tehran etc. | method names | descriptive translations, city/country names in Pashto | Egyptian short = مصري |
| asr-standard / `Standard` | Standard | معیاري | Arabic uses الجمهور; معیاري may not tell lay users it is the majority (Shafi'i/Maliki/Hanbali) method |
| `asr.method.standard` | Standard (Shafi'i/Maliki/Hanbali) | معیاري (شافعي/مالکي/حنبلي) | |
| live-activity | Live Activity | ژوندۍ فعالیت | no Apple Pashto term exists |
| hilal / crescent / moon-sighting | Hilal, crescent, moon sighting | هلال everywhere; سپوږمۍ for "moon"; Moon Sighting = د هلال لیدل; Hilal Watch = د هلال کتنه | Pashto میاشت means both month and moon, avoided |
| `moon.phase.*` | quarter / gibbous | څلورمه, محدبه سپوږمۍ | "gibbous" (محدبه) is a scholarly calque; very uncertain |
| `popover.moon.firstQuarter` / `lastQuarter` | 1st Qtr / 3rd Qtr | لومړۍ ¼ / وروستۍ ¼ | Space-driven; reviewer may prefer a word |
| `Fasting is forbidden today` | | نن روژه نیول حرام دي | Faithful fiqh wording (حرام); alternative منع |
| Friday / Saturday alone discouraged | | مکروه دي | Weekday names Dari-derived (پنجشنبه, شنبه, جمعه); native Pashto names exist but are rarer in print |
| `Shia tradition: commemoration day` | | د شیعه ګانو په دود: د یادونې ورځ | Literal; check tone |
| `Sunni Sunnah fast` | | د سنیانو سنت روژه | |
| `Annual: Ashura (9+10 Muharram)` | | عاشورا (9+10 محرم) | Bidi of "9+10" in RTL should stay as one LTR run |
| `Auto-detect if I move > 25 km` | | rewritten in words | ">" not used |
| `Configure triggers + reminders on iPhone or Mac` | | د روژې ورځې او یادونې … | Follows the Arabic review (triggers = fasting days) |
| `Hi-res (3072 × 2304)` | Hi-res | لوړ ریزولیشن | |
| long About-Hilal strings (`Crescent visibility follows…`, Yallop, Odeh, HMNAO) | | technical wording (ایکلیپټیک, عرض البلد, د رڼا قوس / د لید قوس) | Astronomy terminology in Pashto is thin; HMNAO written as د شاهي بحري تقویم دفتر (HMNAO) |
| `hilal.criterion.odeh` / `yallop` | Odeh / Yallop | عوده / یالوپ | Transliteration |
| `qiblah.panel.to` / `from` | To / From | ته / له | Very short labels, may read oddly alone |
| `qiblah.panel.bearing` | Bearing | د لوري زاویه | |
| `settings.language.beta` | Beta | ازمېښتي | بېټا |
| `Keep current` | | اوسنی وساتئ | |
| `Day-before time` | | د مخکینۍ شپې وخت | |
| `Mute` family | | غږ بندول / غږ پرانیستل ("close/open the sound") | بې غږه کول |
| `e.g. 1:30 PM` | | لکه 1:30 ماسپښین | PM marker choice |
| `error.invalidCoordinates` | | ناسم مختصات … LRM before -90/-180 | |
| `moveAlert.currentLocationFallback` | your current location | اوسني موقعیت | inserted after "په … کې" in the alert; agreement unchecked |
| `watch.qibla.face` | Face %1$.0f° %2$@ | "%1$.0f° %2$@ ته مخ کړئ" | compass letters are single letters, the sentence is terse |
| `adhaan.name.tone_*`, `tone_hero` | alert tone names | descriptive Pashto (نرمه نسیم, د شیشې زنګ, اتل, نرم پینګ, سپک زنګ) | |
| `Done` / `OK` | | بشپړ / ښه | |
| `Continue` | | دوام ورکړئ | |
| `Privacy` | | محرمیت | |
